# AGENTS.md

Kitsune Task Flow is **the reference Flutter app of Kitsune Architecture**. It
follows **Kitsune Architecture 3.0** and **Kitsune for screens 1.0**; the
versions are declared in `kitsune.json` (`"base": "3.0"`, and Kitsune for
screens 1.0 in the note of `interface`), and a test checks that both READMEs
say the same. `kitsune.json` is also **the map of interface/**: what each
container is, what it holds and what it does. Read it before adding a folder
there.

The product (projects and their tasks) is not the point: **the structure is**.
Every folder, barrel and name follows the specification, and a change that
works but bends a rule is a wrong change here.

## Before writing code

- **The specification**, in Markdown:
  <https://kitsune-architecture.github.io/kitsune-architecture/en/spec/>. The
  rules in a single file: `kitsune-rules.md` next to it. Cite them by id (R41,
  §5.9).
- **Before writing a screen, Kitsune for screens**:
  <https://kitsune-architecture.github.io/kitsune-architecture/en/implementations/screens/kitsune-screens/>.
- **The Flutter tutorial builds this app step by step** and takes its code
  from it: <https://kitsune-architecture.github.io/kitsune-architecture/en/tutorials/flutter/kitsune-task-flow/>.
  Its last chapter, *Flutter and Dart*, gathers what Flutter, Dart and this
  app's packages add to Kitsune for screens.

## The norms

- **What the specification does not cover is not decided: it is asked** of the
  maintainer before going on, and the answer is written down.
- **Before saying that Kitsune does not allow something, cite the rule.** If
  there is no rule, it is not a prohibition: it is an open case.
- **A table of what there is, is an inventory, not a rule.**
- **Business logic goes in a policy** (`lib/core/rules/policies/`, R41), never
  in a data rule or in the interface.
- **No deviations**: no invented layer, no skipped barrel, no file where it is
  convenient, no "just this once".
- **In the structure, Kitsune wins**, also over Flutter's or a package's own
  guides.
- **An agent never signs off a commit.** `Signed-off-by` certifies the origin of
  the work, and only a person can do it: never write it, nor run
  `git commit -s`
  ([how to contribute](https://github.com/Kitsune-Architecture/.github/blob/main/CONTRIBUTING.md#sign-off-the-commits)).
- **The comments say why each file lives where it lives**, in English, the
  `language` of `kitsune.json` (§8.5). A new file comes with its comment.

## The architecture tests

`test/architecture/` checks, on every run, the Base with its tool,
`kitsune_check_dart` (`kitsune_architecture_test.dart`), and the tests Kitsune
for screens recommends, with what Flutter adds. To see every fault of the Base
at once: `dart run kitsune_check_dart`.

- **Run `flutter test` before calling a piece of work finished.** A piece of
  work with an architecture test in red is not finished.
- **The lists of the Base are in `kitsune.json`**, next to the map, each entry
  with its reason (§8.4, §8.5):
  - **`exceptions`** is **empty**. It only shrinks: never add an entry to make
    the tests pass. This app is the reference, so it complies.
  - **`atomic`, `coordinators`, `proofs` and `kernel`**: adding one is a design
    decision. Propose it and ask.
  - **`inventory`** (R22): a new factory or helper in a data rule is
    classified there.
  - **`packages`** (§4.5): each outside package with its layer (core,
    interface, both or pure) and its reason. A new dependency the code imports
    is declared there; one nobody imports any more is deleted.
- **The exceptions of the screens tests** are in
  `test/architecture/exceptions_architecture.dart`, and that list is empty
  too.
- **Which files of interface/ show a file of the disk** (Flutter) is in
  `test/architecture/file_readers_architecture.dart`.

## The tutorial takes code from here

- Code between `// #region <name>` and `// #endregion <name>` is **included in
  the Flutter tutorial**, from the tag `v3.0.0`. Do not rename, move or
  delete a region without changing the tutorial in `kitsune-architecture` too.
- The screenshots of the tutorial come from `flutter test screenshots`, written to
  `screenshots/images/` with a `manifest.json`. Regenerate them when a screen
  that appears in them changes.

## Commands

Flutter **3.44.7**, pinned in `.fvmrc` (with FVM, prefix each command with
`fvm`). CI runs the same steps.

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # generated code is committed
dart format lib test screenshots
flutter analyze
flutter test                 # unit, widget and architecture tests
flutter test screenshots     # the screenshots of the tutorial
```
