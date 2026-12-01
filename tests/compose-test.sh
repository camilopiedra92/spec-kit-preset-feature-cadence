#!/usr/bin/env bash
# Drives tests/compose.sh against copies of this preset, each broken in one
# way, and checks it refuses each for its own reason; an unbroken copy must
# pass. compose.sh is what every fragment is trusted on, so its refusals are
# seen to work here rather than assumed.
#
# Usage:  tests/compose-test.sh      from the repository root
#
# Each case is a clone of HEAD with one commit on top, because compose.sh reads
# the committed tree, as a release archive would.
set -euo pipefail

PRESET="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
fail=0

# The fragment and manifest entry the cases break: the first the manifest names.
fragment=$(sed -n 's/^ *file: "\(.*\)"$/\1/p' "$PRESET/preset/preset.yml" | head -1)
[ -n "$fragment" ] || {
  echo "FAIL: preset.yml names no fragment to break"
  exit 1
}
# The manifest's paths are the preset directory's; the cases run at the root.
fragment=preset/$fragment

# case <name> <expected text in the output, or "" for a copy that must pass>
# The breakage is read from stdin as a shell snippet run inside the copy.
case_() {
  local name=$1 want=$2 dir="$work/$1" out status=0
  git clone -q "$PRESET" "$dir"
  (cd "$dir" && bash -euo pipefail)
  git -C "$dir" -c user.name=t -c user.email=t@t commit -q -a --allow-empty -m "$name"
  out=$("$PRESET/tests/compose.sh" "$dir" 2>&1) || status=$?
  if [ -z "$want" ]; then
    [ "$status" -eq 0 ] || {
      echo "FAIL: $name: refused an unbroken preset:"
      echo "$out"
      fail=1
      return
    }
    echo "ok: $name"
  elif [ "$status" -eq 0 ]; then
    echo "FAIL: $name: accepted a broken preset"
    fail=1
  elif ! grep -qF -- "$want" <<< "$out"; then
    echo "FAIL: $name: refused, but not for '$want':"
    echo "$out"
    fail=1
  else
    echo "ok: $name"
  fi
}

case_ unbroken '' <<< ':'
case_ frontmatter 'frontmatter in its fragment replaced it' << EOF
{ printf -- '---\ndescription: replaced\n---\n'; cat '$fragment'; } > f.tmp
mv f.tmp '$fragment'
EOF
# The same breakage, for the check that the skill ends with its fragment.
case_ frontmatter-tail 'does not end with its fragment' << EOF
{ printf -- '---\ndescription: replaced\n---\n'; cat '$fragment'; } > f.tmp
mv f.tmp '$fragment'
EOF
# The CLI's own parser strips a BOM and reads CRLF, so this is frontmatter too.
case_ frontmatter-bom-crlf 'frontmatter in its fragment replaced it' << EOF
{ printf '\357\273\277---\r\ndescription: replaced\r\n---\r\n'; cat '$fragment'; } > f.tmp
mv f.tmp '$fragment'
EOF
case_ empty 'is empty' <<< "printf '\n  \n' > '$fragment'"
case_ replace 'not an appended command' <<< \
  "sed -i.bak 's/strategy: \"append\"/strategy: \"replace\"/' preset/preset.yml && rm preset/preset.yml.bak"
case_ extra-provides 'provides more than templates' <<< \
  "awk '{ print } /^provides:\$/ { print \"  scripts: []\" }' preset/preset.yml > p.tmp && mv p.tmp preset/preset.yml"
case_ anchor-gone 'no longer says' <<< \
  "printf 'passage\tspeckit.converge\ta passage upstream never wrote\n' >> tests/anchors.tsv"
case_ anchor-gone-no-newline 'no longer says' <<< \
  "printf 'passage\tspeckit.converge\ta passage upstream never wrote' >> tests/anchors.tsv"
case_ anchor-empty 'empty passage' <<< \
  "printf 'passage\tspeckit.converge\t\n' >> tests/anchors.tsv"
case_ anchor-blank 'empty passage' <<< \
  "printf 'passage\tspeckit.converge\t \n' >> tests/anchors.tsv"
case_ anchor-unprovided 'does not provide' <<< \
  "printf 'passage\tspeckit.analyze\tGoal\n' >> tests/anchors.tsv"
case_ anchor-kind 'unknown kind' <<< \
  "printf 'quote\tspeckit.converge\tGoal\n' >> tests/anchors.tsv"

exit "$fail"
