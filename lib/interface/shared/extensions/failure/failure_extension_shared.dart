import 'package:flutter/material.dart';
import 'package:kitsune_task_flow/core/core.dart';
import 'package:kitsune_task_flow/interface/shared/helpers/helpers_shared.dart';

/// Reports a failure with a `SnackBar`, with the sentence of the helper of the
/// failures.
extension FailureExtensionShared on BuildContext {
  /// Shows the sentence of [failure], if there is a failure and the screen is
  /// still mounted.
  void showFailure(FailuresResponseRule? failure) {
    if (failure == null || !mounted) {
      return;
    }
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(content: Text(FailuresHelperShared.sentence(failure))),
    );
  }
}
