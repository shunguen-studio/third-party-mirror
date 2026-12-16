# katago

KataGo, a Go engine by David J Wu ("lightvector") and contributors: the build for Windows x64 that
runs on the processor (Eigen, AVX2).

## Files

### katago-v1.18.1-eigenavx2-windows-x64.zip

- Version: v1.18.1, published 2026-08-24
- Original page: <https://github.com/lightvector/KataGo/releases/tag/v1.18.1>
- Original address:
  <https://github.com/lightvector/KataGo/releases/download/v1.18.1/katago-v1.18.1-eigenavx2-windows-x64.zip>
- Licence: MIT, and those of the libraries in it: [LICENSES.txt](LICENSES.txt)
- Size: 5899607 bytes
- SHA-256: `0d62ffa41ee04dd89dd1b80fe45e306c837231cb1e2dccb4f5780d0ca7c313db`, the same as the digest
  on the original page
- Our release: `katago-v1.18.1-r1`

Beside the program, the zip holds libraries and Microsoft's C++ runtime. The runtime may be passed on
only as part of a program, so its DLLs are never offered alone; [LICENSES.txt](LICENSES.txt) names the
terms.

## Where to look

<https://github.com/lightvector/KataGo/releases>. Take the `eigenavx2-windows-x64` zip, not the one
with `+bs50`, which is for boards up to 50x50 and uses much more memory. Read the first lines of the
newest release: some are for one kind of graphics card only.

Last looked: 2026-12-16. v1.18.1 is the newest for this build; v1.18.2 is for CUDA only.
