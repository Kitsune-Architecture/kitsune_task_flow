# Changelog

Every notable change to this project is documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/)
and the project adheres to [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [3.0.0] - 2027-01-01

The example moves to **Kitsune Architecture 3.0** and stays on **Kitsune for screens 1.0**.

### Added

- **`kitsune.json`** at the root: the container of what is global (`shared`) and the containers of
  `interface/` that group one type of elements (§8.5).
- **Three coordinating consumers** (§5.8.2): deleting a project with its backup, opening it while
  removing the backups that are left over, and finishing all its tasks with its backup. With them, the
  domain `backups`, its table and its files, and `andThen` and `map` in the universal response.
- **`ButtonComponentShared`**: a button that animates when pressed, split into several files
  (the theme, the settings and the animations, in its `container/`). "Retry" and the text dialog use it.

### Changed

- **The Drift database stays inside `infra/`** (§5.2.4): the class that inherits from the package is private
  (`_AppDrift`), and `AppDatabaseInfra` only has the operations written in it. `kitsune.json` declares by its
  name what only gives the format of a row (`format`), and `avoid_dynamic_calls` is on (R51).
- **The barrels of `infra/` write their containers as they are** (R11):
  `database_infras` → `database_infra`, `tables_database_infras` → `tables_database_infra`,
  `console_infras` → `console_infra`. The test of names no longer accepts `infras`.
- **The comments no longer speak of sub-layers**: in 3.0 there are only two types of container.
- **The comments, the names of the tests and this file are in English**, the language `kitsune.json`
  declares (`language`, §8.5). The texts the person reads are still in Spanish: they belong to the product.

### Removed

- **The test of the part of a service** (§5.2 of 2.1): in 3.0 a service that grows is
  divided into other services, each one with its contract.

## 2.1.0 (not released)

**This version was never released**: Kitsune Architecture 2.1 was developed after 2.0 and was not
published, and 3.0 takes its place. 3.0.0 includes what is listed here.

The example moves to **Kitsune Architecture 2.1** and to **Kitsune for screens 1.0**. The
version of the example follows that of the specification it implements.

### Added

- **Policy rules** in `core/rules/policies/` (`ProjectsPolicyRule`,
  `TasksPolicyRule`): they normalize and validate the name and the title. Only
  the service uses call them.
- **Keys of the failures**: an `enum` of codes per domain
  (`KeyProjectsDataRule`, `KeyTasksDataRule`) and the `.keyed` constructor in the
  five types of the taxonomy.
- **A refined type**: `TooLongValidationFailuresResponseRule`, a validation
  that carries its limit.
- **The log of failures** (`LogConsoleInfra`): the error boundary of each
  service logs what it catches in a single place.
- **`FailuresHelperShared`**: the only source of the sentences of the failures in
  the interface, with exhaustive `switch`es.
- **`TextDialogShared`**, the dialog the two screens share, and
  **`FailureExtensionShared`**, which reports a failure.
- **Architecture tests** in `test/architecture/`: the rules of the Base
  (structure, dependencies, coordination, responses, data rules, names,
  failures and business logic in the interface) and those of Kitsune for screens.
- **Doubles of the services** in `test/doubles/`, and tests of the policy, of the
  helper of the failures and of the versions.
- **The screenshots script** (`flutter test screenshots`), which generates the
  images of the tutorial with their manifest.
- **CI** with Flutter pinned: format, generated code up to date, analysis and
  tests.

### Changed

- **The failures carry no sentences**: `message` becomes optional and technical, and
  the interface writes what the person sees. What is caught no longer travels in the
  failure (`e.toString()`).
- **The interface follows Kitsune for screens**: the owner in the name
  (`ProjectsPageHome`, `AboutPageHome`, `ProjectsLogicHome`), each view in its
  library (`ProjectListViewProjectsHome`, `HeaderViewProjectDetail`,
  `TaskListViewProjectDetail`, `NavigationViewHome`), the logics in
  `logic/<domain>/` and navigation by name. The barrels carry the whole
  chain of their owners (`views_projects_home`, `layouts_interface`), and
  the application is `AppInterface`.
- **The logic of the tasks** moves from `shared/logic/` to its screen
  (`TasksLogicProjectDetail`): only the detail uses it.
- **The states of the logics carry the failure, not a sentence**.
- `MessageViewComponentShared` becomes `MessageComponentShared` and is
  independent; the injections become `*_injection_shared.dart`.
- The data rules of each domain live in `container/`, next to their codes.

### Removed

- The `Initial` state of the list of projects: it starts in `Loading`.
- The "About" button in the bar of the list, which repeated the tab.

## [1.0.0] - 2026-07-24

First version of Kitsune Task Flow, a reference app that implements
Kitsune Architecture v2 in a complete Flutter project.
### Added

- **Project management**: listing, creating and consulting projects.
- **Task management** inside each project: creating, marking as
  completed and listing from the detail of the project.
- **Local persistence** with Drift (SQLite): tables `Projects` and `Tasks`,
  the latter with a reference by identifier (`projectId`).
- **Navigation** by tabs (Projects / About) with go_router, plus a route
  for the detail of a project parameterized by id.
- **Typed state** with Riverpod for each screen (`Initial`, `Loading`,
  `Empty`, `Loaded`, `Failure`).
- **Typed failures** in `core/rules/responses/failures/container/`:
  `not_found`, `validation`, `conflict`, `unauthorized`, `infrastructure`.
- **Complete Kitsune structure**: layers `configs/`, `core/` (`rules`, `uses`,
  `infra`) and `interface/`, with barrels in every container except the Generic one.
- **`shared/logic/`** for the logic of tasks shared between pages.
- Documentation of the repository: `README.md` and this `CHANGELOG.md`.

[Unreleased]: https://github.com/Kitsune-Architecture/kitsune_task_flow/compare/v3.0.0...HEAD
[3.0.0]: https://github.com/Kitsune-Architecture/kitsune_task_flow/compare/v1.0.0...v3.0.0
[1.0.0]: https://github.com/Kitsune-Architecture/kitsune_task_flow/releases/tag/v1.0.0
