# AGENTS.md

Kitsune Task Flow is **the reference Flutter app of Kitsune Architecture**. It
follows **Kitsune Architecture 2.1** and **Kitsune for screens 1.0**; the
versions are declared in `pubspec.yaml` (`kitsune: spec: "2.1"`,
`screens: "1.0"`), and a test checks that both READMEs say the same.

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
- **The comments say why each file lives where it lives**, in Spanish like the
  rest of the code's comments. A new file comes with its comment.

## The architecture tests

`test/architecture/` checks the rules of the Base and of Kitsune for screens,
with what Flutter adds, on every run.

- **Run `flutter test` before calling a piece of work finished.** A piece of
  work with an architecture test in red is not finished.
- **The exceptions** are in `test/architecture/exceptions_architecture.dart`,
  and the list is **empty**. It only shrinks: never add an entry to make the
  tests pass. This app is the reference, so it complies.
- **The atomic cases, coordinators, proofs and shared kernel** are in
  `test/architecture/pairs_architecture.dart`, each entry with its reason.
  Adding one is a design decision: propose it and ask.
- **The inventory of data rules** (R22) is in
  `test/architecture/inventory_architecture.dart`: a new factory or helper in a
  data rule is classified there.
- **The outside packages** (§4.5) are in
  `test/architecture/packages_architecture.dart`, each one with its layer
  (core, interface or pure) and its reason. A new dependency the code imports
  is declared there; one nobody imports any more is deleted.

## The tutorial takes code from here

- Code between `// #region <name>` and `// #endregion <name>` is **included in
  the Flutter tutorial**, from the tag `v2.1.0`. Do not rename, move or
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
