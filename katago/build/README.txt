KataGo v1.19.0 for Windows x64: an unofficial build

KataGo is a Go engine by David J Wu ("lightvector") and contributors:
https://github.com/lightvector/KataGo

This program was built from the source of KataGo v1.19.0 by Shunguen Studio. It
is not a release of KataGo's authors, and they do not answer for it. The source
has two changes, of four lines each. One is needed by a different compiler. The
other lets the program work in a folder whose name holds an emoji. The program
also asks Windows for its newer kind of memory heap (Windows 10 version 2004 and
later have it), so that it does not get slower over hours of thinking. The
changes and the script that builds the same file are here:
https://github.com/shunguen-studio/third-party-mirror/tree/katago-v1.19.0-selfbuilt-1/katago

It runs on the processor, which needs AVX2 and FMA. It is built without what
KataGo needs only to train networks: sending games to its training server, and
writing training data.

Files:
  katago.exe             the program
  analysis_example.cfg   KataGo's settings for "katago.exe analysis"
  default_gtp.cfg        KataGo's settings for "katago.exe gtp" and "benchmark"
  LICENSES.txt           the licences of KataGo and of the libraries in it

A network is needed too: https://katagotraining.org/networks/
