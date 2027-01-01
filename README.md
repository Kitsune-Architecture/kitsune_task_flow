<p align="center">
  <b>English</b> · <a href="README.es.md">Español</a>
</p>

<p align="center">
  <img src="assets/images/logo_kitsune_architecture.png" alt="Kitsune Architecture" width="140">
</p>

<h1 align="center">Kitsune Task Flow</h1>

<p align="center">
  The reference Flutter app of
  <a href="https://github.com/Kitsune-Architecture/kitsune-architecture"><b>Kitsune Architecture</b></a>.
  It implements <b>Kitsune Architecture 3.0</b> and <b>Kitsune for screens 1.0</b>.
</p>

---

## What it is

A small but complete app that manages **projects and their tasks**, stored in a
local database. The product is not the point: it exists to show **Kitsune
Architecture in a real Flutter project**. Every folder, barrel and name follows
the specification, and the comments explain why each file lives where it lives.
They are in English, the language `kitsune.json` declares; the texts of the app,
in Spanish.

The Flutter tutorial of Kitsune takes its code and its screenshots from this
repository, at the tag of its version (`v3.0.0`).

<p align="center">
  <img src="screenshots/images/projects_wide.png" alt="The list of projects" width="640">
</p>

## What it shows of Kitsune 3.0

- **Policy rules** (`core/rules/policies/`): the pure business rules of each
  domain. Only the service use calls them.
- **Failures without sentences for people**: `core/` says *why* something
  failed with the type of the failure or with a code of its domain
  (`KeyProjectsDataRule`); the interface writes the sentence, in one place
  (`FailuresHelperShared`). A **refined type** carries data:
  `TooLongValidationFailuresResponseRule` is a validation with its limit.
- **The error boundary** of each service, in one place: what it catches goes to
  the log (`LogConsoleInfra`), not into the failure.
- **An atomic case between domains**: deleting a project deletes its tasks in
  the same transaction, declared in `kitsune.json` (`atomic`).
- **Three coordinating consumers**, one for each thing that can happen when a step fails
  (`coordinators`): without its backup a project is not deleted, and deleting it asks for the
  backup as a proof; removing the backups left over does not stop it from opening; and if
  the backup is not saved after finishing all its tasks, they stay finished and the screen says
  so.
- **Kitsune for screens**: layouts and pages, views with their sub-views and
  parts, the owner in the name (`ProjectsPageHome`,
  `TaskListViewProjectDetail`), independent components, navigation by name.
- **Architecture tests** (`test/architecture/`), on every run: the Base,
  checked by its tool, `kitsune_check_dart`, with the lists of `kitsune.json`
  (its exceptions can only shrink, and are empty); and the tests Kitsune for
  screens recommends, with what Flutter adds.

```
lib/
├── main.dart                Startup file (outside the three layers)
├── configs/                 Global configuration (name, version, assets)
├── core/
│   ├── rules/               responses · data · policies · services · consumers
│   ├── uses/                services · origins · adapters
│   └── infra/               database (Drift) · files (backups) · console (the log)
└── interface/
    ├── app/                 Root widget and router
    ├── layouts/home/        The shell with its pages: projects, about
    ├── pages/project_detail/  A standalone page, with its views and logics
    └── shared/              components · dialogs · extensions · helpers · injections
```

## Getting started

Requires **Flutter 3.44.7** (pinned with [FVM](https://fvm.app) in `.fvmrc`).
With FVM, prefix each command with `fvm`.

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # Riverpod, Drift, go_router
flutter run
```

## Checks

```bash
flutter analyze
flutter test                 # unit, widget and architecture tests
flutter test screenshots     # regenerates the screenshots of the tutorial
```

The screenshots are written to `screenshots/images/`, with a `manifest.json`
that says which version of the example they come from.

## License

**AGPL-3.0**, like the rest of the Kitsune Architecture repositories.

---

<p align="center">
  Part of <a href="https://github.com/Kitsune-Architecture">Kitsune Architecture</a> ·
  <a href="https://github.com/Kitsune-Architecture/kitsune-architecture">Specification</a>
</p>
