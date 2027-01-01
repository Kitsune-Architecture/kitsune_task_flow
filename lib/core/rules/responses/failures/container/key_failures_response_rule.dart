part of '../failures_responses_rules.dart';

/// What the code of a domain implements to be the key of a failure.
///
/// Each domain declares its codes as an `enum` in its `rules/data/`
/// (`KeyProjectsDataRule`, `KeyTasksDataRule`), because **why something failed
/// in a domain is known by that domain**. The taxonomy only declares the shape,
/// so it stays global and knows none of them.
abstract interface class KeyFailuresResponseRule {}
