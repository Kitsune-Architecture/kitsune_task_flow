part of '../failures_responses_rules.dart';

/// Lo que implementa el código de un dominio para ser la clave de un fallo.
///
/// Cada dominio declara sus códigos como un `enum` en su `rules/data/`
/// (`KeyProjectsDataRule`, `KeyTasksDataRule`), porque **por qué falló algo en
/// un dominio lo sabe ese dominio**. La taxonomía solo declara la forma, así que
/// sigue siendo global y no conoce a ninguno.
abstract interface class KeyFailuresResponseRule {}
