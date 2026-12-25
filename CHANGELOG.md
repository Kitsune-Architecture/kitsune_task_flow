# Changelog

Todos los cambios notables de este proyecto se documentan en este archivo.

El formato sigue [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/)
y el proyecto se adhiere a [Versionado Semántico](https://semver.org/lang/es/).

## [Unreleased]

## [3.0.0] - 2026-12-25

El ejemplo pasa a **Kitsune Architecture 3.0** y sigue con **Kitsune para pantallas 1.0**.

### Added

- **`kitsune.json`** en la raíz: el contenedor de lo global (`shared`) y los contenedores de
  `interface/` que agrupan un tipo de elementos (§8.5).
- **Tres consumers coordinadores** (§5.8.2): borrar un proyecto con su copia, abrirlo quitando
  las copias que sobran, y terminar todas sus tareas con su copia. Con ellos, el dominio `backups`, su
  tabla y sus archivos, y `andThen` y `map` en la respuesta universal.
- **`ButtonComponentShared`**: un botón que se anima al pulsarlo, repartido en varios archivos
  (el tema, los ajustes y las animaciones, en su `container/`). Lo usan «Reintentar» y el diálogo de texto.

### Changed

- **La base de Drift se queda dentro de `infra/`** (§5.2.4): la clase que hereda del paquete es privada
  (`_AppDrift`), y `AppDatabaseInfra` solo tiene las operaciones escritas en ella. `kitsune.json` declara por su
  nombre lo que solo da el formato de una fila (`format`), y `avoid_dynamic_calls` está encendida (R51).
- **Los barriles de `infra/` escriben sus contenedores tal cual** (R11):
  `database_infras` → `database_infra`, `tables_database_infras` → `tables_database_infra`,
  `console_infras` → `console_infra`. La prueba de nombres ya no acepta `infras`.
- **Los comentarios ya no hablan de sub-capas**: en la 3.0 solo hay dos tipos de contenedor.

### Removed

- **La prueba de la parte de un service** (§5.2 de la 2.1): en la 3.0 un service que crece se
  divide en otros services, cada uno con su contrato.

## [2.1.0] - 2026-12-08

El ejemplo pasa a **Kitsune Architecture 2.1** y a **Kitsune para pantallas 1.0**. La
versión del ejemplo sigue a la de la especificación que implementa.

### Added

- **Policy rules** en `core/rules/policies/` (`ProjectsPolicyRule`,
  `TasksPolicyRule`): normalizan y validan el nombre y el título. Solo las
  llaman los service uses.
- **Claves de los fallos**: un `enum` de códigos por dominio
  (`KeyProjectsDataRule`, `KeyTasksDataRule`) y el constructor `.keyed` en los
  cinco tipos de la taxonomía.
- **Un tipo refinado**: `TooLongValidationFailuresResponseRule`, una validación
  que lleva su límite.
- **El registro de fallos** (`LogConsoleInfra`): la frontera de error de cada
  service registra lo capturado en un solo sitio.
- **`FailuresHelperShared`**: la única fuente de las frases de los fallos en la
  interfaz, con `switch` exhaustivos.
- **`TextDialogShared`**, el diálogo que comparten las dos pantallas, y
  **`FailureExtensionShared`**, que avisa de un fallo.
- **Pruebas de arquitectura** en `test/architecture/`: las reglas de la Base
  (estructura, dependencias, coordinación, respuestas, data rules, nombres,
  fallos y lógica de negocio en la interfaz) y las de Kitsune para pantallas.
- **Dobles de los services** en `test/doubles/`, y pruebas de la policy, del
  ayudante de los fallos y de las versiones.
- **El script de capturas** (`flutter test screenshots`), que genera las
  imágenes del tutorial con su manifiesto.
- **CI** con Flutter fijado: formato, código generado al día, análisis y
  pruebas.

### Changed

- **Los fallos no llevan frases**: `message` pasa a ser opcional y técnico, y la
  interfaz escribe lo que ve la persona. Lo capturado ya no viaja en el fallo
  (`e.toString()`).
- **La interfaz sigue Kitsune para pantallas**: el dueño en el nombre
  (`ProjectsPageHome`, `AboutPageHome`, `ProjectsLogicHome`), cada vista en su
  biblioteca (`ProjectListViewProjectsHome`, `HeaderViewProjectDetail`,
  `TaskListViewProjectDetail`, `NavigationViewHome`), las lógicas en
  `logic/<dominio>/` y la navegación por nombre. Los barriles llevan la
  cadena entera de sus dueños (`views_projects_home`, `layouts_interface`), y
  la aplicación es `AppInterface`.
- **La lógica de tareas** pasa de `shared/logic/` a su pantalla
  (`TasksLogicProjectDetail`): solo la usa el detalle.
- **Los estados de las lógicas llevan el fallo, no una frase**.
- `MessageViewComponentShared` pasa a `MessageComponentShared` y es
  independiente; los injections pasan a `*_injection_shared.dart`.
- Los data rules de cada dominio viven en `container/`, junto a sus códigos.

### Removed

- El estado `Initial` de la lista de proyectos: empieza en `Loading`.
- El botón «Acerca de» de la barra de la lista, que repetía la pestaña.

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

[Unreleased]: https://github.com/Kitsune-Architecture/kitsune_task_flow/compare/v3.0.0...HEAD
[3.0.0]: https://github.com/Kitsune-Architecture/kitsune_task_flow/compare/v2.1.0...v3.0.0
[2.1.0]: https://github.com/Kitsune-Architecture/kitsune_task_flow/compare/v1.0.0...v2.1.0
[1.0.0]: https://github.com/Kitsune-Architecture/kitsune_task_flow/releases/tag/v1.0.0
