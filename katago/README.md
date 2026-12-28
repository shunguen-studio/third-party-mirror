# katago

KataGo, a Go engine by David J Wu ("lightvector") and contributors. This is **our own build** for
Windows x64, for the processor (Eigen, AVX2). KataGo's authors did not make it and do not answer for
it; their releases are at <https://github.com/lightvector/KataGo/releases>.

## Files

### katago-v1.19.0-selfbuilt-1-eigenavx2-windows-x64.zip

- Version: v1.19.0 of 2026-12-17, commit `c246917335c8537714dcbf5b07a833d1a4552c4f`
- Original page: <https://github.com/lightvector/KataGo/releases/tag/v1.19.0>
- Source: <https://github.com/lightvector/KataGo/archive/refs/tags/v1.19.0/KataGo-1.19.0.tar.gz>,
  with two changes of four lines each: [libcxx.patch](build/libcxx.patch), which our compiler needs,
  and [utf16.patch](build/utf16.patch), which lets the program start in a folder whose name holds an
  emoji
- Built with: Eigen 3.4.1, zlib 1.4 and the compiler llvm-mingw 20261215 (LLVM 23.1.8), by
  [build.sh](build/build.sh)
- Also in the program: [segment-heap.manifest](build/segment-heap.manifest), which has Windows give
  it the newer kind of memory heap. Without it, our build of v1.18.1 lost half its speed within an
  hour of steady work with the strong network, until it was started again (see Measurements).
  v1.19.0 was not measured without it. Windows 10 before version 2004 does not know this setting and
  gives the usual heap.
- Licence: MIT, and those of the libraries in it: [LICENSES.txt](LICENSES.txt)
- Size: 9299696 bytes
- SHA-256: `805eac42c9b29de595a927493c42e4e26f14ba6b0ce11ba1e447809f1c89a352`
- Our release: `katago-v1.19.0-selfbuilt-1`

The zip holds the program, two of KataGo's settings files, a short README and the licences. Our
release also holds the archives of KataGo, Eigen and zlib that `build.sh` downloads, each with its
own licences in it: when an original goes away or changes, put the address of our copy there. The
compiler is not among them. If it goes away, another one can build the program, but not the same
file.

## Why our own build

- The author's zip holds DLLs of Microsoft's C++ runtime. Microsoft lets others pass them on only as
  part of a program, and only when the maker of that program permits it. We found no such permission
  from KataGo's author. Ours needs no DLL that is not part of Windows 10 or 11.
- It is faster on the processor, with the same answers: see Measurements.

Left out is what KataGo needs only to train networks: sending games to its training server, and
writing training data as `.npz` files.

## Building and checking

On Windows x64, with Git Bash and CMake 3.20 or newer:

```bash
katago/build/build.sh ../katago-work            # builds the zip; the folder must be new or empty
katago/build/check.sh ../katago-work record     # the zip is the one recorded above
katago/build/check.sh ../katago-work answers    # it works as the author's program does
```

A [workflow](../.github/workflows/katago.yml) does all three on GitHub for every pull request that
changes this folder.

`answers` checks four things:

- The manifest is in the program.
- KataGo's own tests: `runtests`, and `testbackendreference` with the fast and the strong network
  (with the human-style one, the author's program fails it too).
- `runoutputtests`, which prints scores and searches without a network: ours prints what the
  author's program prints, but for the sign of a zero and the part that is left out.
- [compare.py](build/compare.py): both programs answer about the same positions, from games on 9x9,
  13x13 and 19x19, with all three networks of [katago-networks](../katago-networks). On 1350
  positions without a search, no answer may differ by more than 0.01 points in the lead and 0.0001
  in the chance of winning. On 30 with a search, only the mean of the differences has a limit (1
  point in the lead and 0.05 in the chance of winning), since a search differs from itself when it
  is run again.

## Measurements

Made on 2026-12-28 on an Intel Core i5-14400 with Windows 11, beside the author's program.

- **Answers without a search.** On the 1350 positions, with each network, the two programs differ by
  at most 0.0001 points in the lead and 0.00001 in the chance of winning.
- **Answers with a search.** On the 30 positions, they differ by 0.13 points in the lead on average
  with the strong network and 0.36 with the fast one. For scale: on 60 other positions, the author's
  v1.18.1 differed from itself by 0.17 when a search with the strong network was run again.
- **Speed**, in visits per second by `katago.exe benchmark -t 12 -n 8`, with `-v 100` for the strong
  network and `-v 400` for the fast one, the median of three runs in turns:

  | Network                               | Author's | Ours | Ours, v1.18.1 |
  | ------------------------------------- | -------- | ---- | ------------- |
  | kata1-b18c384nbt-s9996604416 (strong) | 71.2     | 89.5 | 45.3          |
  | kata1-b10c128-s1141046784 (fast)      | 828      | 1027 | 578           |

  With v1.18.1, a build by Microsoft's compiler, as the author's is, was no faster than the
  author's, and Eigen 5.0.1 gave the same speed as 3.4.1.

- **Speed over an hour.** The author's program and ours took turns at the same questions, of 100
  visits by 12 threads with the strong network, until each had made 150,000 visits. "Worked" is the
  time the program itself had spent on them by then; the speed and the threads at work (processor
  time by time worked) are means of the last ten minutes by the clock.

  | Visits  | Author's: worked | visits/s | threads | Ours: worked | visits/s | threads |
  | ------- | ---------------- | -------- | ------- | ------------ | -------- | ------- |
  | 24,000  | 6 min            | 72.5     | 10.6    | 4 min        | 90.8     | 10.7    |
  | 74,000  | 17 min           | 75.4     | 10.5    | 13 min       | 94.8     | 10.6    |
  | 125,000 | 28 min           | 77.8     | 10.4    | 22 min       | 96.2     | 10.4    |
  | 150,000 | 33 min           | 77.3     | 10.2    | 27 min       | 93.7     | 10.3    |

  Alone, ours then answered such questions for 53 minutes without a pause, 330,000 visits: 88 visits
  per second in the first ten minutes and more in each ten after them, 122 at the end, as more of
  the positions asked about were already in memory.

- **Why the manifest.** On 2026-12-17, our build of v1.18.1 with the manifest and the same build
  without it answered such questions in turns, measured in the same way:

  | Visits  | Without it: worked | visits/s | threads | With it: worked | visits/s | threads |
  | ------- | ------------------ | -------- | ------- | --------------- | -------- | ------- |
  | 9,000   | 3 min              | 45.4     | 10.6    | 3 min           | 45.4     | 10.6    |
  | 84,000  | 30 min             | 47.0     | 10.5    | 30 min          | 49.2     | 10.5    |
  | 120,000 | 45 min             | 38.2     | 9.2     | 42 min          | 50.4     | 10.5    |
  | 136,000 | 55 min             | 22.2     | 4.6     | 47 min          | 48.7     | 10.6    |
  | 205,000 | 1 h 51 min         | 18.8     | 3.5     | 1 h 9 min       | 56.0     | 10.3    |
  | 305,000 | 3 h 31 min         | 15.2     | 2.6     | 1 h 38 min      | 64.2     | 10.3    |

  Without it, more and more threads waited for the one lock of Windows' usual heap, where each step
  of the network took memory and gave it back. A freshly started program was fast again. With it,
  the speed moved between 45 and 64; it rose as more of the positions asked about were already in
  memory. In another run, after about 139,000 visits, the author's program had gone from 29.5 visits
  per second to 26.3, and ours without the manifest from 44.2 to 20.5. With the fast network, ours
  without the manifest kept its speed for 280,000 visits.

  Alone, for four hours, the program with the manifest answered 7,671 questions of several kinds,
  one in ten cut short, without an error and without getting slower.

- **The same file.** Two builds, in folders of different names, gave the same zip.
- **A folder with an emoji.** Started by its full path in one, as an app does it, our build of
  v1.18.1, which has no `utf16.patch`, ends at once. This one runs, reads its networks and settings
  from there and writes its log there.

## Where to look

<https://github.com/lightvector/KataGo/releases>. Read the first lines of the newest release: some
are for one kind of graphics card only. Look also for newer releases of
[Eigen](https://gitlab.com/libeigen/eigen/-/releases), [zlib](https://zlib.net) and
[llvm-mingw](https://github.com/mstorsjo/llvm-mingw/releases); one that mends a security fault is a
reason for a new build of the same KataGo.

Last looked: 2026-12-28. v1.19.0 is the newest version, and zlib 1.4 and llvm-mingw 20261215 are the
newest of theirs. Eigen 5.0.1 is newer than ours; its notes name no security fault.

## A newer version

1. In `build.sh`, change the addresses, the SHA-256, the name of the zip and `SOURCE_DATE_EPOCH`
   (the time of the version's commit); in `check.sh`, the name, the address and the SHA-256 of the
   author's zip; in `LICENSES.txt` and `README.txt`, the version and the name of our release.
   Compare each SHA-256 with the digest GitHub shows for the file; the archives of KataGo and Eigen
   have none, but `git get-tar-commit-id` gives the commit they were made from.
2. Build in a new folder. When a patch no longer applies, see whether it is still needed, and make
   it again or take it out.
3. Read the licences again, now that the work folder holds them: `katago/LICENSE` and what the
   program includes from `katago/cpp/external`, `eigen/COPYING.*`, `zlib/LICENSE`,
   `toolchain/LICENSE.TXT` and `toolchain/x86_64-w64-mingw32/share/mingw32/COPYING.*`. The `.d`
   files under `build` name every header KataGo was built from, and a header may have a licence of
   its own. `-Wl,-Map,<file>`, added to the linker's flags, lists the parts of the libraries in the
   program. When `LICENSES.txt` changes, build again in a new folder: it is in the zip.
4. Bring everything under "Files" above up to date, and run both checks. Measure the speed beside
   the author's program, also after 150,000 visits with the strong network, and bring "Measurements"
   up to date. Try the app with the new zip.
5. Go on with step 3 of "Adding a file" in [the rules](../README.md#adding-a-file). Attach the zip,
   `LICENSES.txt`, and from the work folder's `download` the archives of KataGo, Eigen and zlib. The
   zip may come from your computer or from the workflow's run (GitHub packs it in a zip of its own):
   its SHA-256 has to be the one recorded here.
