# Changelog

Todos los cambios notables de este proyecto se documentan en este archivo.

El formato sigue [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/)
y el proyecto se adhiere a [Versionado Semántico](https://semver.org/lang/es/).

## [Unreleased]

## [1.0.0] - 2026-07-24

Primera versión de Kitsune Task Flow, app de referencia que implementa
Kitsune Architecture v2 en un proyecto Flutter completo.

### Added

- **Gestión de proyectos**: listar, crear y consultar proyectos.
- **Gestión de tareas** dentro de cada proyecto: crear, marcar como
  completadas y listar desde el detalle del proyecto.
- **Persistencia local** con Drift (SQLite): tablas `Projects` y `Tasks`,
  esta última con referencia por identificador (`projectId`).
- **Navegación** por pestañas (Proyectos / Acerca de) con go_router, más ruta
  de detalle de proyecto parametrizada por id.
- **Estado tipado** con Riverpod para cada pantalla (`Initial`, `Loading`,
  `Empty`, `Loaded`, `Failure`).
- **Fallos tipados** en `core/rules/responses/failures/container/`:
  `not_found`, `validation`, `conflict`, `unauthorized`, `infrastructure`.
- **Estructura Kitsune completa**: capas `configs/`, `core/` (`rules`, `uses`,
  `infra`) e `interface/`, con barrels en todo contenedor salvo el Genérico.
- **`shared/logic/`** para lógica de tareas compartida entre páginas.
- Documentación del repositorio: `README.md` y este `CHANGELOG.md`.

[Unreleased]: https://github.com/Kitsune-Architecture/kitsune-examples/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/Kitsune-Architecture/kitsune-examples/releases/tag/v1.0.0
