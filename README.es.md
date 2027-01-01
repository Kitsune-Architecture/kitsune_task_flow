<p align="center">
  <a href="README.md">English</a> · <b>Español</b>
</p>

<p align="center">
  <img src="assets/images/logo_kitsune_architecture.png" alt="Kitsune Architecture" width="140">
</p>

<h1 align="center">Kitsune Task Flow</h1>

<p align="center">
  La app de referencia en Flutter de
  <a href="https://github.com/Kitsune-Architecture/kitsune-architecture"><b>Kitsune Architecture</b></a>.
  Implementa <b>Kitsune Architecture 3.0</b> y <b>Kitsune para pantallas 1.0</b>.
</p>

---

## Qué es

Una app pequeña pero completa que gestiona **proyectos y sus tareas**, guardados
en una base de datos local. El producto no es lo importante: existe para enseñar
**Kitsune Architecture en un proyecto Flutter real**. Cada carpeta, cada barril
y cada nombre siguen la especificación, y los comentarios explican por qué cada
archivo vive donde vive. Están en inglés, el idioma que declara `kitsune.json`;
los textos de la app, en español.

El tutorial de Flutter de Kitsune toma su código y sus capturas de este
repositorio, en la etiqueta de su versión (`v3.0.0`).

<p align="center">
  <img src="screenshots/images/projects_wide.png" alt="La lista de proyectos" width="640">
</p>

## Qué enseña de Kitsune 3.0

- **Policy rules** (`core/rules/policies/`): las reglas de negocio puras de cada
  dominio. Solo las llama el service use.
- **Fallos sin frases para personas**: `core/` dice *por qué* falló algo con el
  tipo del fallo o con un código de su dominio (`KeyProjectsDataRule`); la
  interfaz escribe la frase, en un solo sitio (`FailuresHelperShared`). Un
  **tipo refinado** lleva datos: `TooLongValidationFailuresResponseRule` es una
  validación con su límite.
- **La frontera de error** de cada service, en un solo sitio: lo capturado va al
  registro (`LogConsoleInfra`), no al fallo.
- **Un caso atómico entre dominios**: eliminar un proyecto elimina sus tareas en
  la misma transacción, declarado en `kitsune.json` (`atomic`).
- **Tres consumers coordinadores**, uno por cada cosa que puede pasar cuando un paso falla
  (`coordinators`): sin su copia, un proyecto no se borra, y el borrado la exige como
  comprobante; quitar las copias que sobran no impide abrirlo; y si al terminar todas las
  tareas no se guarda la copia, siguen terminadas y la pantalla lo dice.
- **Kitsune para pantallas**: layouts y páginas, vistas con sus sub-vistas y sus
  partes, el dueño en el nombre (`ProjectsPageHome`,
  `TaskListViewProjectDetail`), componentes independientes, navegación por
  nombre.
- **Pruebas de arquitectura** (`test/architecture/`), en cada pasada: la Base,
  comprobada por su herramienta, `kitsune_check_dart`, con las listas de
  `kitsune.json` (sus excepciones solo pueden vaciarse, y están vacías); y las
  pruebas que recomienda Kitsune para pantallas, con lo que añade Flutter.

```
lib/
├── main.dart                Archivo de arranque (fuera de las tres capas)
├── configs/                 Configuración global (nombre, versión, assets)
├── core/
│   ├── rules/               responses · data · policies · services · consumers
│   ├── uses/                services · origins · adapters
│   └── infra/               database (Drift) · files (copias) · console (el registro)
└── interface/
    ├── app/                 Widget raíz y router
    ├── layouts/home/        El marco con sus páginas: projects, about
    ├── pages/project_detail/  Una página independiente, con sus vistas y lógicas
    └── shared/              components · dialogs · extensions · helpers · injections
```

## Cómo empezar

Requiere **Flutter 3.44.7** (fijado con [FVM](https://fvm.app) en `.fvmrc`).
Con FVM, antepón `fvm` a cada comando.

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # Riverpod, Drift, go_router
flutter run
```

## Comprobaciones

```bash
flutter analyze
flutter test                 # pruebas unitarias, de widgets y de arquitectura
flutter test screenshots     # rehace las capturas del tutorial
```

Las capturas se guardan en `screenshots/images/`, con un `manifest.json` que
dice de qué versión del ejemplo salen.

## Licencia

**AGPL-3.0**, como el resto de los repositorios de Kitsune Architecture.

---

<p align="center">
  Parte de <a href="https://github.com/Kitsune-Architecture">Kitsune Architecture</a> ·
  <a href="https://github.com/Kitsune-Architecture/kitsune-architecture">Especificación</a>
</p>
