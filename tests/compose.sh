#!/usr/bin/env bash
# Installs this preset into a scratch Spec Kit project with the real CLI and
# checks what it does to each skill it appends to. The CLI version is whatever
# `specify` is on PATH: CI runs it pinned and against the latest release, which
# is how an upstream change to a core command shows up here before it shows up
# in a project.
#
# Usage:  tests/compose.sh [preset-dir]     default: this repository
#
# Everything is read from the preset's HEAD, like the archive installed below:
# uncommitted changes are not tested. tests/compose-test.sh drives this script
# against broken copies of the preset.
set -euo pipefail

PRESET="$(cd "${1:-$(dirname "${BASH_SOURCE[0]}")/..}" && pwd)"
work=$(mktemp -d)
server=
trap '[ -z "$server" ] || kill "$server" 2> /dev/null; rm -rf "$work"' EXIT
# Quiet on success, the whole output on failure: the CLI reports through a
# rich console on stdout, so silencing it blindly hides why CI failed.
quiet() {
  "$@" > "$work/last.log" 2>&1 || {
    echo "FAIL: $*"
    cat "$work/last.log"
    exit 1
  }
}
fail=0
problem() {
  echo "FAIL: $*"
  fail=1
}

# The specify CLI's own environment ships PyYAML; the system python3 may not.
PY="${SPECKIT_PYTHON_EXECUTABLE:-$(uv tool dir)/specify-cli/bin/python}"
description() {
  "$PY" -c 'import sys, yaml
text = open(sys.argv[1], encoding="utf-8").read()
print(yaml.safe_load(text.split("---")[1])["description"])' "$1"
}

# The manifest, as constitution I allows it: templates only, each an appended
# command. Its commands become one "speckit.x<TAB>commands/x.md" line each.
git -C "$PRESET" show HEAD:preset.yml > "$work/preset.yml"
"$PY" -c 'import sys, yaml
m = yaml.safe_load(open(sys.argv[1], encoding="utf-8"))
extra = sorted(set(m["provides"]) - {"templates"})
if extra:
    sys.exit("FAIL: preset.yml provides more than templates: " + ", ".join(extra))
for t in m["provides"]["templates"]:
    if t["type"] != "command" or t.get("strategy") != "append":
        sys.exit("FAIL: " + t["name"] + " is not an appended command")
    print(t["name"] + "\t" + t["file"])' "$work/preset.yml" > "$work/commands.tsv" || exit 1

mkdir "$work/fragments"
while IFS=$'\t' read -r name file; do
  frag="$work/fragments/$name.md"
  git -C "$PRESET" show "HEAD:$file" > "$frag"
  # An empty fragment would pass the tail comparison below. Frontmatter is
  # caught after install, by the description check: what counts as
  # frontmatter is the CLI's parser's call (it strips a BOM, reads CRLF), not
  # this script's.
  grep -q '[^[:space:]]' "$frag" || problem "$file is empty"
done < "$work/commands.tsv"

# The core passages the fragments build on, by name. An anchor for a command
# the manifest does not append to anchors nothing.
# awk 1 ends the last line: `read` drops a line with no newline, and with it
# the anchor.
git -C "$PRESET" show HEAD:tests/anchors.tsv | awk 1 | tail -n +2 > "$work/anchors.tsv"
while IFS=$'\t' read -r name passage; do
  cut -f1 "$work/commands.tsv" | grep -qxF "$name" ||
    problem "tests/anchors.tsv names $name, which preset.yml does not provide"
  # A passage of nothing but whitespace is found in any file, so it anchors
  # nothing.
  grep -q '[^[:space:]]' <<< "$passage" || problem "tests/anchors.tsv has an empty passage for $name"
done < "$work/anchors.tsv"
[ "$fail" -eq 0 ] || exit 1

# Installed the way a project installs it: GitHub's tag archive is a zip of the
# committed tree under one top-level directory, minus export-ignore paths, and
# `--from` downloads it. git archive builds the same shape from HEAD, and the
# CLI accepts plain HTTP from localhost only, so a local server stands in for
# GitHub.
mkdir "$work/www"
quiet git -C "$PRESET" archive --format=zip --prefix="$(basename "$PRESET")/" \
  -o "$work/www/preset.zip" HEAD
port=$(python3 -c 'import socket; s=socket.socket(); s.bind(("127.0.0.1", 0)); print(s.getsockname()[1])')
python3 -m http.server "$port" --bind 127.0.0.1 --directory "$work/www" > /dev/null 2>&1 &
server=$!
disown "$server"
for _ in $(seq 50); do
  curl -sf -o /dev/null "http://127.0.0.1:$port/preset.zip" && break
  sleep 0.1
done

cd "$work"
quiet git init -q project
cd project
# The skills are what is under test, not Claude Code, which a runner lacks:
# without this, init stops at "claude not found".
quiet specify init --here --force --integration claude --ignore-agent-tools
skill_of() { echo ".claude/skills/${1//./-}/SKILL.md"; }
mkdir ../core
while IFS=$'\t' read -r name _; do
  cp "$(skill_of "$name")" "../core/$name.md"
done < ../commands.tsv

while IFS=$'\t' read -r name passage; do
  grep -qF -- "$passage" "../core/$name.md" ||
    problem "core $name no longer says '$passage'; revise its fragment"
done < ../anchors.tsv

quiet specify preset add --from "http://127.0.0.1:$port/preset.zip"

while IFS=$'\t' read -r name _; do
  skill=$(skill_of "$name")
  # Appended: the whole core body survives verbatim, then the fragment closes
  # the file. Not compared line for line from the top: on composing, the CLI
  # re-serializes the frontmatter and adds a title heading.
  "$PY" -c 'import sys
body = lambda p: open(p, encoding="utf-8").read().split("---", 2)[2].strip()
sys.exit(body(sys.argv[1]) not in body(sys.argv[2]))' "../core/$name.md" "$skill" ||
    problem "$name lost or changed the core body"
  # Trailing whitespace aside, which the CLI trims when it composes.
  "$PY" -c 'import sys
read = lambda p: open(p, encoding="utf-8").read().rstrip()
sys.exit(not read(sys.argv[2]).endswith(read(sys.argv[1])))' "../fragments/$name.md" "$skill" ||
    problem "$name does not end with its fragment"
  # Compared as parsed YAML, because the CLI re-serializes the frontmatter
  # whenever it composes a skill.
  [ "$(description "$skill")" = "$(description "../core/$name.md")" ] ||
    problem "$name description changed, so frontmatter in its fragment replaced it: $(description "$skill")"
done < ../commands.tsv

[ "$fail" -eq 0 ] || exit 1
echo "ok: composes on specify $(specify version 2>&1 | grep -m1 -oE '[0-9]+\.[0-9]+\.[0-9]+')"
