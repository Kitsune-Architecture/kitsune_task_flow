/// **Lo que un data rule tiene con cuerpo y está bien que tenga**, escrito uno
/// por uno con su categoría (R22).
///
/// Qué **decide** una función no se lee en el texto, así que la clasificación
/// se hace a mano, y esta lista es esa clasificación, donde la prueba la lee.
///
/// **No es la lista de excepciones**: aquella dice lo que está mal y solo se
/// vacía; esta dice lo que está bien, y crece cada vez que alguien añade una
/// factory o un auxiliar. **Cada línea es la pregunta contestada**: *¿esto
/// construye un dato, o decide?* Lo que decide sobre otros datos, sobre una
/// colección o sobre el tiempo es una policy (R41).
library;

/// El inventario: `'<archivo> · <tipo>.<miembro>'` → su categoría.
const Map<String, KindInventoryArchitecture> inventoryDataArchitecture = {
  'lib/core/rules/data/projects/container/projects_data_rule.dart · ProjectsDataRule.fromParts':
      KindInventoryArchitecture.factory,
  'lib/core/rules/data/tasks/container/tasks_data_rule.dart · TasksDataRule.fromParts':
      KindInventoryArchitecture.factory,
};

/// **Por qué está bien que un data rule tenga algo con cuerpo.**
enum KindInventoryArchitecture {
  /// **Construye su propio tipo** a partir de sus partes, sin decidir sobre
  /// nada ajeno.
  factory,

  /// **Lee o escribe su propia forma guardada** (`fromJson`, `toJson`). La
  /// interfaz no la llama: lo guardado lo convierte el adapter (R24), y la
  /// interfaz lee un getter.
  form,

  /// **Una consulta** (R22): deriva un valor de sus propios campos, o, en un
  /// dato que apunta a otro —una posición a un bloque, una selección a dos
  /// posiciones—, lo resuelve contra él. **No es leer la forma guardada**, que
  /// es [form], **ni una función sobre datos de fuera**, que no lee los campos
  /// del dato. **Solo lee, y no cambia con el producto**: si el
  /// producto cambiara de opinión sobre cómo se comporta, la respuesta sería
  /// la misma. La interfaz la puede llamar. Si cambiaría, es una policy (R41).
  query,

  /// **Un auxiliar privado** de una factory, un getter o `copyWith`, **sobre
  /// sus propios campos**.
  helper,

  /// **Una factory para pedirle algo al núcleo** (caso F18 de Kitsune para
  /// Flutter): construye su tipo con lo que la interfaz leyó o midió —la
  /// posición que tocó la persona, lo que seleccionó, unas medidas—, y la
  /// interfaz la puede llamar. **No cambia el contenido**: lo que lo cambia lo
  /// construye el núcleo.
  request,
}
