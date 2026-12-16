# third-party-mirror

Files of software made by others. The apps of Shunguen Studio download them from here, so that the
apps keep working when an original moves or goes away. Most are unmodified copies. Where we build a
program from its author's source ourselves, its name and its record say so.

| Package                            | What it is                                 |
| ---------------------------------- | ------------------------------------------ |
| [katago](katago)                   | KataGo, a Go engine: our build for Windows |
| [katago-networks](katago-networks) | Neural networks for KataGo                 |

The files are in [Releases](../../releases). Each folder is the record of one package: where its
files come from, their licences, which release holds them, how to look for a newer version and what
was found the last time.

We did not write this software and have no connection with its authors. For help or a newer version,
go to the original. A fault that only our own build has is ours, not theirs.

## Rules

- A copy is kept exactly as its author published it. Nothing is repacked or taken out of a zip.
- A program we build has `selfbuilt` in its name and in the tag of its release. A script in its
  folder builds the same file byte for byte, and a workflow on GitHub runs that script. The record
  names every change we made to the source.
- A file comes in only when its licence lets us pass it on, and the licence goes with it, in the
  folder and in the release.
- The files of a published release are never changed or deleted: apps already installed use their
  addresses and check their content. A newer version is a new release. The one reason to delete a
  release is a licence that turns out to forbid it.
- A mistake in a record is put right in the folder and, when it is about a licence, told in the text
  of the release too. A mistake in a file that is also in the zip of our own build takes a new
  build.

## Looking for a newer version

1. Follow "Where to look" in the package's folder.
2. Write the date and what you found under "Last looked" there, also when nothing changes.

## Adding a file

1. Read its licence at that version and, for a program, the licence of each library in the zip and
   of each library built into the program: the libraries may change from one version to the next. A
   file whose terms are not known stays out.
2. Download the file from the original address. Compare its SHA-256 with the one the author
   publishes or, when there is none, with a second copy by the author. For a program we build, write
   scripts as [katago](katago) has, or follow "A newer version" there. Try the app with it.
3. Bring the folder and its licence file up to date. A newer version takes the place of the older
   one, whose record stays at the tag of its release. A new package gets a folder with the same
   headings and a line in the table above. "Our release" names the tag: `<package>-<version>` for a
   copy, `<package>-<version>-selfbuilt-1` for a build of ours, whose last number counts our builds
   of that version, or `<package>-<date>` for a package without a version of its own. A tag can be
   used only once, even when its release is deleted.
4. Merge this into `main`, then draft a release with exactly that tag: GitHub puts it on the newest
   commit of `main`. Attach the new files, the licence file and, for a program we build, the
   archives of its source and its libraries. Write the original page and the licence in its text,
   and publish it.
5. Change what the app holds of the file: its address, size and SHA-256, the list of the files in a
   zip, and the licences it shows.
