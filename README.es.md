<p align="center">
  <a href="README.md">English</a> · <b>Español</b>
</p>

<p align="center">
  <img src="assets/images/logo_kitsune_architecture.png" alt="Kitsune Architecture" width="140">
</p>

<h1 align="center">Kitsune Task Flow</h1>

<p align="center">
  App de referencia de gestión de proyectos y tareas construida con
  <a href="https://github.com/Kitsune-Architecture/kitsune-architecture"><b>Kitsune Architecture</b></a> (v2).
</p>

---

## Qué es

Kitsune Task Flow es una aplicación Flutter mínima pero completa cuyo propósito
no es el producto en sí, sino **demostrar la estructura de Kitsune Architecture
en un caso real**. Gestiona proyectos y las tareas que pertenecen a cada uno,
persistiendo todo en una base de datos local.

Cada carpeta, cada barrel y cada nombre del código sigue las reglas de la
arquitectura, y los comentarios de cada archivo explican **por qué** vive donde
vive. Sirve como plantilla legible para entender cómo se traduce la
especificación a un proyecto Flutter concreto.

## Funcionalidad

- Listar, crear y consultar **proyectos**.
- Abrir el **detalle de un proyecto** y gestionar sus **tareas**: crear,
  marcar como completadas y listar.
- Persistencia local con **Drift** (SQLite).
- Navegación por pestañas (Proyectos / Acerca de) con **go_router**.
- Manejo de estado explícito con estados tipados (`Initial`, `Loading`,
  `Empty`, `Loaded`, `Failure`) sobre **Riverpod**.

## Arquitectura

El proyecto implementa las tres capas fijas de Kitsune y sus estructuras
predefinidas. Todo contenedor (salvo el Genérico) se expone únicamente a través
de su **barrel file**; ningún archivo interno se importa directamente desde
fuera.

```
lib/
├── main.dart                Punto de entrada (fuera de las tres capas)
├── configs/                 Configuración global
│   └── constants/           app/ (nombre, versión) · assets/ (rutas)
├── core/                    Lógica de negocio (independiente de UI)
│   ├── rules/               Contratos: services · data · consumers · responses
│   │   └── responses/failures/container/   5 fallos tipados
│   ├── uses/                Implementaciones: services · origins · adapters
│   └── infra/               Infraestructura: base de datos Drift (tablas)
└── interface/               Capa de presentación (Flutter)
    ├── app/                 Widget raíz + router (home, pages)
    ├── layouts/             Layout home con sus páginas (projects, about)
    ├── pages/               Páginas independientes (project_detail)
    └── shared/              components · extensions · injections · logic
```

Puntos de la spec v2 que este ejemplo materializa:

- **Fallos tipados** en `core/rules/responses/failures/container/`:
  `not_found`, `validation`, `conflict`, `unauthorized`, `infrastructure`.
- **Origin como DTO de frontera** y **adapter como firewall** entre la
  infraestructura y el dominio.
- **Barrel siempre** en todo contenedor salvo el Genérico (`container/`).
- **Referencia por identificador** entre dominios: `Tasks` guarda `projectId`,
  sin embebidos; el aislamiento entre dominios es a nivel de dato.
- **`shared/logic/`** para lógica de dominio compartida entre páginas
  (las tareas se coordinan desde el detalle del proyecto con una logic global).
- Nomenclatura determinista y estructura fija en cada nivel.

## Stack

| Área | Paquete |
|---|---|
| Estado / DI | `hooks_riverpod`, `flutter_hooks`, `riverpod_annotation` |
| Routing | `go_router` |
| Base de datos | `drift`, `sqlite3_flutter_libs`, `path_provider`, `path` |
| Generación de código | `build_runner`, `riverpod_generator`, `drift_dev`, `go_router_builder` |
| Lints | `flutter_lints` |

## Requisitos

- **Flutter 3.44.7** (fijado con [FVM](https://fvm.app) en `.fvmrc`).
- **Dart SDK** `^3.12.2`.

## Puesta en marcha

```bash
# 1. Instalar dependencias
flutter pub get

# 2. Generar el código (Riverpod, Drift, go_router)
dart run build_runner build --delete-conflicting-outputs

# 3. Ejecutar
flutter run
```

Con FVM: antepón `fvm` a cada comando (`fvm flutter pub get`, etc.).

## Verificación

```bash
flutter analyze      # análisis estático (flutter_lints)
flutter test         # pruebas
```

## Licencia

Este proyecto se publica bajo **AGPL-3.0**, igual que el resto de repos de la
organización Kitsune Architecture.

---

<p align="center">
  Parte del ecosistema <a href="https://github.com/Kitsune-Architecture">Kitsune Architecture</a> ·
  <a href="https://github.com/Kitsune-Architecture/kitsune-architecture">Especificación</a>
</p>
