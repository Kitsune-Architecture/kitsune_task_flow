/// **Los archivos de `interface/` que enseñan un archivo del disco con
/// Flutter** (`Image.file`, `FileImage`, `ImmutableBuffer.fromFilePath`),
/// cada uno con su porqué. Es un recorrido entero cuya salida es de la
/// interfaz (§4.5): **la ruta la da siempre `core/`**.
///
/// Es una lista de Flutter, no de la Base: la capa de cada paquete de fuera la
/// declara `kitsune.json` (`packages`), y la comprueba la herramienta.
///
/// El ejemplo no enseña archivos del disco: la lista nace vacía.
library;

/// El archivo → por qué enseña un archivo del disco.
const Map<String, String> fileReadersArchitecture = {};
