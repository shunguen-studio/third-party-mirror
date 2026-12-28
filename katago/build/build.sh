#!/usr/bin/env bash
# Builds our zip of KataGo for Windows x64 from its source. The README of the folder above says what
# the zip is, how to check it and how to move to a newer version.
#
# Needs Windows x64, Git Bash and CMake 3.20 or newer. Everything else is downloaded, checked against
# the SHA-256 below and used from the work folder, so nothing is installed. The same sources and the
# same compiler give the same zip byte for byte, whatever the folder and the computer.
#
# Usage: katago/build/build.sh <work folder, new or empty>
set -euo pipefail

zip_name=katago-v1.19.0-selfbuilt-1-eigenavx2-windows-x64.zip
# When KataGo v1.19.0 was committed: the date in the program and of the files in the zip, which has to
# be the same every time.
export SOURCE_DATE_EPOCH=1797449531

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
[ $# -eq 1 ] || { echo "usage: $0 <work folder, new or empty>" >&2; exit 2; }
mkdir -p "$1"
[ -z "$(ls -A "$1")" ] || { echo "$1 is not empty" >&2; exit 2; }
command -v cmake > /dev/null || { echo "CMake is not on the PATH" >&2; exit 2; }
# C:/... and not /c/...: the compiler is a Windows program and writes these paths into its output.
work=$(cd "$1" && pwd -W)
# make does not find a path with other letters, and takes a part of one with a $ for a variable.
if LC_ALL=C grep -q '[^A-Za-z0-9/:._ ~-]' <<< "$work"; then
  echo "$work: the path may hold only letters without accents, digits, spaces and . _ ~ -" >&2
  exit 2
fi
cd "$work"

# fetch <folder it becomes> <SHA-256> <address>
fetch() {
  local file="download/${3##*/}"
  mkdir -p download "$1"
  curl --fail --silent --show-error --location --retry 3 --retry-all-errors --output "$file" "$3"
  echo "$2  $file" | sha256sum --check --quiet
  # The tar of Windows itself, which also reads zips: not every Git Bash has unzip.
  "$(cygpath --sysdir)/tar.exe" -xf "$file" -C "$1"
  # Each archive holds one folder; its content moves up.
  local inner=("$1"/*)
  mv "${inner[0]}" "$1.inner" && rmdir "$1" && mv "$1.inner" "$1"
}

echo "== downloading"
fetch katago f3f4529fa70a962805bb4e4de544bc447619ea753dfd142b88dc705387c1090b \
  https://github.com/lightvector/KataGo/archive/refs/tags/v1.19.0/KataGo-1.19.0.tar.gz
fetch eigen b93c667d1b69265cdb4d9f30ec21f8facbbe8b307cf34c0b9942834c6d4fdbe2 \
  https://gitlab.com/libeigen/eigen/-/archive/3.4.1/eigen-3.4.1.tar.gz
fetch zlib 02dd159783677a749c04adbdd02b55b8a2bcc7e054f51b76b549199a916ad584 \
  https://github.com/madler/zlib/releases/download/v1.4/zlib-1.4.tar.gz
fetch toolchain 3a8a99a53ba23f48e8f9c41214e3170a97aeb1b0b7d9dd2eb4e2c514669a2797 \
  https://github.com/mstorsjo/llvm-mingw/releases/download/20261215/llvm-mingw-20261215-ucrt-x86_64.zip

for change in libcxx utf16; do
  patch --strip=1 --directory=katago < "$here/$change.patch"
done

bin="$work/toolchain/bin"
PATH="$(cygpath "$bin"):$PATH"
# Keeps the folders of this computer, which may name a person, out of the program.
paths="-ffile-prefix-map=$work/=/"

echo "== building zlib"
mkdir zlib-build
for source in zlib/*.c; do
  x86_64-w64-mingw32-clang -O2 "$paths" -c "$source" -o "zlib-build/$(basename "$source" .c).o"
done
llvm-ar rcsD zlib-build/libz.a zlib-build/*.o

echo "== building KataGo"
# The manifest has Windows give the program its newer kind of memory heap. With the usual one v1.18.1
# lost half its speed within an hour of thinking with the strong network: see the README one folder up.
cp "$here/segment-heap.manifest" .
echo '1 24 "segment-heap.manifest"' > manifest.rc
x86_64-w64-mingw32-windres manifest.rc manifest.o

# EIGEN_MPL2_ONLY stops the build if it would take in a part of Eigen that is under the LGPL. libzip,
# which only training needs, is off so that one found on this computer does not get in.
cmake -S katago/cpp -B build -G "MinGW Makefiles" \
  -DCMAKE_MAKE_PROGRAM="$bin/mingw32-make.exe" \
  -DCMAKE_C_COMPILER="$bin/x86_64-w64-mingw32-clang.exe" \
  -DCMAKE_CXX_COMPILER="$bin/x86_64-w64-mingw32-clang++.exe" \
  -DCMAKE_CXX_FLAGS="\"$paths\" -DEIGEN_MPL2_ONLY" \
  -DCMAKE_EXE_LINKER_FLAGS="-static -s -Wl,--no-insert-timestamp \"$work/manifest.o\"" \
  -DCMAKE_BUILD_TYPE=Release \
  -DUSE_BACKEND=EIGEN -DUSE_AVX2=1 -DNO_GIT_REVISION=1 -DLIBZIP_LIBRARY=OFF \
  -DEIGEN3_INCLUDE_DIRS="$work/eigen" \
  -DZLIB_INCLUDE_DIR="$work/zlib" -DZLIB_LIBRARY="$work/zlib-build/libz.a" \
  > cmake.log || { cat cmake.log; exit 1; }
cmake --build build --parallel "$(nproc)" > build.log 2>&1 ||
  { grep -m 20 'error:' build.log || tail -50 build.log; exit 1; }

echo "== packing"
mkdir zip
cp build/katago.exe zip/
cp katago/cpp/configs/analysis_example.cfg zip/
cp katago/cpp/configs/gtp_example.cfg zip/default_gtp.cfg
cp "$here/../LICENSES.txt" "$here/README.txt" zip/
# Not compressed: two versions of a compressor may give different bytes.
"$work/toolchain/python/bin/python.exe" -I - "$zip_name" <<'PY'
import os, pathlib, sys, time, zipfile
date = time.gmtime(int(os.environ['SOURCE_DATE_EPOCH']))[:6]
with zipfile.ZipFile(sys.argv[1], 'w') as archive:
    for file in sorted(pathlib.Path('zip').iterdir()):
        entry = zipfile.ZipInfo(file.name, date)
        entry.create_system = 0
        archive.writestr(entry, file.read_bytes())
PY

sha256sum "$zip_name"
echo "size $(stat -c %s "$zip_name")"
