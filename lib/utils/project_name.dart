/// The name for a new project: [base] when the user has no project by that
/// name yet, else `base 2`, `base 3`, … — the first one not in [taken].
/// Names compare trimmed and case-insensitively.
String uniqueProjectName(String base, Iterable<String> taken) {
  final used = {for (final n in taken) n.trim().toLowerCase()};
  if (!used.contains(base.toLowerCase())) return base;
  for (var i = 2; ; i++) {
    final candidate = '$base $i';
    if (!used.contains(candidate.toLowerCase())) return candidate;
  }
}
