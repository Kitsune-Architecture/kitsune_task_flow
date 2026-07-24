<p align="center">
  <b>English</b> · <a href="README.es.md">Español</a>
</p>

<p align="center">
  <img src="assets/images/logo_kitsune_architecture.png" alt="Kitsune Architecture" width="140">
</p>

<h1 align="center">Kitsune Task Flow</h1>

<p align="center">
  Reference project & task management app built with
  <a href="https://github.com/Kitsune-Architecture/kitsune-architecture"><b>Kitsune Architecture</b></a> (v2).
</p>

---

## What it is

Kitsune Task Flow is a small but complete Flutter application whose purpose is
not the product itself but to **demonstrate the Kitsune Architecture structure
in a real case**. It manages projects and the tasks that belong to each one,
persisting everything in a local database.

Every folder, every barrel and every name in the code follows the architecture's
rules, and each file's comments explain **why** it lives where it lives. It works
as a readable template for understanding how the specification translates into a
concrete Flutter project.

## Features

- List, create and view **projects**.
- Open a **project's detail** and manage its **tasks**: create, mark as done and
  list them.
- Local persistence with **Drift** (SQLite).
- Tab navigation (Projects / About) with **go_router**.
- Explicit state handling with typed states (`Initial`, `Loading`, `Empty`,
  `Loaded`, `Failure`) on top of **Riverpod**.

## Architecture

The project implements Kitsune's three fixed layers and their predefined
structures. Every container (except the Generic one) is exposed only through its
own **barrel file**; no internal file is imported directly from the outside.

```
lib/
├── main.dart                Entry point (outside the three layers)
├── configs/                 Global configuration
│   └── constants/           app/ (name, version) · assets/ (paths)
├── core/                    Business logic (UI-independent)
│   ├── rules/               Contracts: services · data · consumers · responses
│   │   └── responses/failures/container/   5 typed failures
│   ├── uses/                Implementations: services · origins · adapters
│   └── infra/               Infrastructure: Drift database (tables)
└── interface/               Presentation layer (Flutter)
    ├── app/                 Root widget + router (home, pages)
    ├── layouts/             Home layout with its pages (projects, about)
    ├── pages/               Standalone pages (project_detail)
    └── shared/              components · extensions · injections · logic
```

Points of the v2 spec that this example materializes:

- **Typed failures** in `core/rules/responses/failures/container/`:
  `not_found`, `validation`, `conflict`, `unauthorized`, `infrastructure`.
- **Origin as boundary DTO** and **adapter as firewall** between infrastructure
  and the domain.
- **Barrel always** in every container except the Generic one (`container/`).
- **Reference by identifier** between domains: `Tasks` stores `projectId`, with
  no embedding; isolation between domains is at the data level.
- **`shared/logic/`** for domain logic shared across pages (tasks are
  coordinated from the project detail via a global logic).
- Deterministic naming and a fixed structure at every level.

## Stack

| Area | Package |
|---|---|
| State / DI | `hooks_riverpod`, `flutter_hooks`, `riverpod_annotation` |
| Routing | `go_router` |
| Database | `drift`, `sqlite3_flutter_libs`, `path_provider`, `path` |
| Code generation | `build_runner`, `riverpod_generator`, `drift_dev`, `go_router_builder` |
| Lints | `flutter_lints` |

## Requirements

- **Flutter 3.44.7** (pinned with [FVM](https://fvm.app) in `.fvmrc`).
- **Dart SDK** `^3.12.2`.

## Getting started

```bash
# 1. Install dependencies
flutter pub get

# 2. Generate code (Riverpod, Drift, go_router)
dart run build_runner build --delete-conflicting-outputs

# 3. Run
flutter run
```

With FVM: prefix each command with `fvm` (`fvm flutter pub get`, etc.).

## Verification

```bash
flutter analyze      # static analysis (flutter_lints)
flutter test         # tests
```

## License

This project is released under **AGPL-3.0**, like the rest of the Kitsune
Architecture organization repos.

---

<p align="center">
  Part of the <a href="https://github.com/Kitsune-Architecture">Kitsune Architecture</a> ecosystem ·
  <a href="https://github.com/Kitsune-Architecture/kitsune-architecture">Specification</a>
</p>
