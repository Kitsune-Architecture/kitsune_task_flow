/// **Los paquetes de fuera, cada uno en la capa de su trabajo** (§4.5, §8.4).
///
/// Qué hace un paquete no se lee en el código: si trae datos o pinta lo dice
/// quien añade la dependencia, aquí, con su porqué. Lo que se lee es **dónde
/// se importa**.
library;

/// **La capa de un paquete de fuera**, por su trabajo (§4.5).
enum LayerPackageArchitecture {
  /// **Trae o guarda datos**: la base de datos, la red, el disco, un formato.
  /// Solo en `core/infra/` y `core/uses/`: la implementación con una
  /// tecnología.
  core,

  /// **La tecnología de la interfaz**: pintar, el estado de la pantalla, las
  /// rutas, los diálogos. Solo en `interface/` y en los puntos de entrada.
  interface,

  /// **Puro**: no toca datos ni plataforma (colecciones, texto). Cualquier
  /// capa, `rules/` incluido. Lo que da un resultado distinto según el
  /// sistema en que se corre no es puro: las rutas de `path` son de `core`.
  pure,
}

/// **Los paquetes que importa la carpeta del código**, cada uno con su capa y
/// su porqué. Lo que nadie importa (una biblioteca nativa, una fuente) no se
/// declara: no puede estar en una capa que no le toca. Una declaración que ya
/// nadie importa se borra.
///
/// **Un paquete propio cuenta como de fuera** si está aparte, con su propio
/// `pubspec.yaml`, y no conoce el proyecto (§4.5).
const Map<String, (LayerPackageArchitecture, String)> packagesArchitecture = {
  'drift': (
    LayerPackageArchitecture.core,
    'La base de datos de los proyectos y sus tareas',
  ),
  'path_provider': (
    LayerPackageArchitecture.core,
    'Dónde vive el archivo de la base de datos',
  ),
  'path': (
    LayerPackageArchitecture.core,
    'Unir las rutas del disco: cómo se escriben depende del sistema en que '
        'se corre (Uri.base), y eso es plataforma',
  ),
  'flutter': (
    LayerPackageArchitecture.interface,
    'El framework de la interfaz',
  ),
  'hooks_riverpod': (
    LayerPackageArchitecture.interface,
    'El estado de las pantallas y los injections',
  ),
  'riverpod_annotation': (
    LayerPackageArchitecture.interface,
    'Las lógicas, generadas',
  ),
  'go_router': (LayerPackageArchitecture.interface, 'Las rutas'),
};

/// **Las bibliotecas del SDK, ya clasificadas**: cuentan igual que un paquete
/// (§4.5). Una que no esté aquí se declara en [packagesArchitecture], por su
/// URI (`dart:js_interop`).
const Map<String, LayerPackageArchitecture> sdkArchitecture = {
  'dart:core': LayerPackageArchitecture.pure,
  'dart:async': LayerPackageArchitecture.pure,
  'dart:collection': LayerPackageArchitecture.pure,
  'dart:convert': LayerPackageArchitecture.pure,
  'dart:math': LayerPackageArchitecture.pure,
  'dart:typed_data': LayerPackageArchitecture.pure,
  'dart:io': LayerPackageArchitecture.core,
  'dart:ffi': LayerPackageArchitecture.core,
  'dart:isolate': LayerPackageArchitecture.core,
  'dart:developer': LayerPackageArchitecture.core,
  'dart:ui': LayerPackageArchitecture.interface,
};

/// **Los archivos de `interface/` que enseñan un archivo del disco con
/// Flutter** (`Image.file`, `FileImage`, `ImmutableBuffer.fromFilePath`),
/// cada uno con su porqué. Es un recorrido entero cuya salida es de la
/// interfaz (§4.5): **la ruta la da siempre `core/`**.
///
/// El ejemplo no enseña archivos del disco: la lista nace vacía.
const Map<String, String> fileReadersArchitecture = {};

/// El paquete de [uri], tal como se declara: `package:drift/drift.dart` →
/// `drift`; una biblioteca del SDK, su URI entera (`dart:io`).
String packageOfArchitecture(String uri) => uri.startsWith('package:')
    ? uri.substring('package:'.length).split('/').first
    : uri;

/// La capa del paquete de [uri], o `null` si no está declarado.
LayerPackageArchitecture? layerOfArchitecture(String uri) {
  final name = packageOfArchitecture(uri);
  return sdkArchitecture[name] ?? packagesArchitecture[name]?.$1;
}

/// **Si el archivo de [path] puede importar un paquete de [layer]**: uno de
/// `core` en `core/infra/` y `core/uses/`; uno de `interface` en `interface/`
/// y en los puntos de entrada (los archivos de `lib/` mismo); uno puro, en
/// cualquier sitio.
bool mayImportArchitecture(String path, LayerPackageArchitecture layer) =>
    switch (layer) {
      LayerPackageArchitecture.pure => true,
      LayerPackageArchitecture.core =>
        path.startsWith('lib/core/infra/') || path.startsWith('lib/core/uses/'),
      LayerPackageArchitecture.interface =>
        path.startsWith('lib/interface/') || path.split('/').length == 2,
    };
