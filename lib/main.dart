import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:kitsune_task_flow/interface/interface.dart';

/// The startup file of the process.
///
/// Outside the three layers. Its only responsibility is to start the app: wrap
/// the tree in a `ProviderScope` (required by Riverpod) and mount the root
/// widget `AppInterface` exposed by `interface/`.
void main() => runApp(const ProviderScope(child: AppInterface()));
