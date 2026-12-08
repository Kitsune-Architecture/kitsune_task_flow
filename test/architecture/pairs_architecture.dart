/// **Lo que el proyecto declara** para que las reglas entre dominios sepan qué
/// está permitido (§8.4): el kernel, los consumers coordinadores, los casos
/// atómicos y los comprobantes.
///
/// **Cada entrada lleva su porqué.** Declarar es decidir, y una declaración sin
/// motivo es una excepción con otro nombre.
library;

/// **Los dominios declarados como shared kernel** (§5.10), que R38 y R43 dejan
/// importar a cualquiera. El ejemplo no tiene ninguno: sus dos dominios no
/// comparten tipos.
const Set<String> kernelArchitecture = {};

/// **Los consumers coordinadores** (R49): cada uno con los dominios cuyos
/// contratos recibe. El ejemplo no tiene ninguno.
const Map<String, Set<String>> coordinatorsArchitecture = {};

// #region atomic
/// **Los casos atómicos entre dominios** (§5.9): el archivo del service que
/// posee la operación y los dominios en que escribe dentro de su transacción.
const Map<String, Set<String>> atomicArchitecture = {
  // Eliminar un proyecto elimina sus tareas en la misma transacción: si se
  // borrara el proyecto y no sus tareas, quedarían tareas de nadie.
  'lib/core/uses/services/projects/projects_service_use.dart': {'tasks'},
};
// #endregion atomic

/// **Los comprobantes** (R48): el tipo y el dominio que lo construye. El
/// ejemplo no tiene ninguno.
const Map<String, String> proofsArchitecture = {};
