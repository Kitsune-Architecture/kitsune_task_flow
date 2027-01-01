/// Barrel of the domain `tasks/` of the structure `data/`.
///
/// The domain has more than one real file (its data rules and the codes of its
/// failures), so they live in `container/` and this barrel re-exports them.
library;

export 'container/finished_tasks_data_rule.dart';
export 'container/key_tasks_data_rule.dart';
export 'container/tasks_data_rule.dart';
