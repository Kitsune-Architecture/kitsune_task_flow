/// Barrel of the domain `projects/` of the structure `data/`.
///
/// The domain has more than one real file (the data rule and the codes of its
/// failures), so they live in `container/` and this barrel re-exports them.
library;

export 'container/key_projects_data_rule.dart';
export 'container/projects_data_rule.dart';
