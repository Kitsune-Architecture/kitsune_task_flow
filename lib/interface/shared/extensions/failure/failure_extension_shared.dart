import 'package:flutter/material.dart';
import 'package:kitsune_task_flow/core/core.dart';
import 'package:kitsune_task_flow/interface/shared/helpers/helpers_shared.dart';

/// Avisa de un fallo con un `SnackBar`, con la frase del ayudante de los fallos.
extension FailureExtensionShared on BuildContext {
  /// Enseña la frase de [failure], si hay fallo y la pantalla sigue montada.
  void showFailure(FailuresResponseRule? failure) {
    if (failure == null || !mounted) {
      return;
    }
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(content: Text(FailuresHelperShared.sentence(failure))),
    );
  }
}
