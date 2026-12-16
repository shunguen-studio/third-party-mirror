#!/usr/bin/env bash
# Checks what build.sh made in a work folder.
#
# Usage: katago/build/check.sh <work folder> record|answers
#   record   the zip is the file that katago/README.md records, by its size and SHA-256
#   answers  the program passes KataGo's own tests and answers as its author's program does; this
#            downloads that program and three networks (about 220 MB) into the work folder
set -euo pipefail

usage="usage: $0 <work folder> record|answers"
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
[ $# -eq 2 ] || { echo "$usage" >&2; exit 2; }
cd "$1"
zips=(katago-*.zip)
zip=${zips[0]}

if [ "$2" = record ]; then
  sha256=$(sha256sum "$zip" | cut -d' ' -f1)
  size=$(stat -c %s "$zip")
  echo "$zip: $size bytes, SHA-256 $sha256"
  if ! grep -q "$zip" "$here/../README.md" || ! grep -q "$sha256" "$here/../README.md" ||
    ! grep -q "Size: $size bytes" "$here/../README.md"; then
    # GitHub shows a line of this form on the page of the run.
    echo "::error::katago/README.md records another file than $zip, $size bytes, SHA-256 $sha256"
    exit 1
  fi
  exit
fi
[ "$2" = answers ] || { echo "$usage" >&2; exit 2; }

# get <SHA-256> <address>
get() {
  local file="download/${2##*/}"
  [ -f "$file" ] || curl --fail --silent --show-error --location --retry 3 --retry-all-errors \
    --remove-on-error --output "$file" "$2"
  echo "$1  $file" | sha256sum --check --quiet
}
author=katago-v1.18.1-eigenavx2-windows-x64.zip
get 0d62ffa41ee04dd89dd1b80fe45e306c837231cb1e2dccb4f5780d0ca7c313db \
  "https://github.com/lightvector/KataGo/releases/download/v1.18.1/$author"
networks=https://github.com/shunguen-studio/third-party-mirror/releases/download/katago-networks-2026-12-16
fast=kata1-b10c128-s1141046784-d204142634.txt.gz
strong=kata1-b18c384nbt-s9996604416-d4316597426.bin.gz
human=b18c384nbt-humanv0.bin.gz
get 3d8a24697ba25fe4da39af4c2b6bd405907b0ad8295322f5a550fa2d8fe4a2f4 "$networks/$fast"
get 9d7a6afed8ff5b74894727e156f04f0cd36060a24824892008fbb6e0cba51f1d "$networks/$strong"
get 637746e44f0efe00ad1245a50aa9bbf0716efe364c43965ead97bd6835d84ab5 "$networks/$human"

rm -rf author ours
mkdir author ours
"$(cygpath --sysdir)/tar.exe" -xf "download/$author" -C author
"$(cygpath --sysdir)/tar.exe" -xf "$zip" -C ours
ours/katago.exe version
grep -q '>SegmentHeap<' ours/katago.exe || { echo "segment-heap.manifest is not in it" >&2; exit 1; }

echo "== KataGo's own tests"
# run <author|ours> <tests>: in the folder where the tests find their files
run() {
  (cd katago/cpp && "../../$1/katago.exe" "$2") > "$2-$1.log" 2>&1 ||
    { tail -40 "$2-$1.log"; exit 1; }
}
run ours runtests
# These only print what they find: scores, and searches without a network. It has to be what the
# author's program prints, but for the sign of a zero and for the part that ours leaves out.
run author runoutputtests
run ours runoutputtests
plain() { sed -E '/^All task parsing tests passed!/d; s/-(0(\.0+)?)([^0-9.]|$)/\1\3/g' "$1"; }
diff <(plain runoutputtests-author.log) <(plain runoutputtests-ours.log) > runoutputtests.diff ||
  { head -40 runoutputtests.diff; exit 1; }
echo "the same $(wc -l < runoutputtests-ours.log) lines from runoutputtests"
for network in "$fast" "$strong"; do
  ours/katago.exe testbackendreference -config ours/default_gtp.cfg -model "download/$network" \
    -override-config logDir= > reference.log 2>&1 || { tail -40 reference.log; exit 1; }
  grep -h 'reference test PASSED' reference.log
done

echo "== the same positions, its author's program and ours"
python=toolchain/python/bin/python.exe
"$python" -Iu "$here/compare.py" author/katago.exe ours/katago.exe ours/analysis_example.cfg \
  "download/$strong" "download/$human"
"$python" -Iu "$here/compare.py" author/katago.exe ours/katago.exe ours/analysis_example.cfg \
  "download/$fast"
