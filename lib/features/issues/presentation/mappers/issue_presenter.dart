/// `yyyy-mm-dd`, or `—` when the API sent no date.
String issueDateLabel(DateTime? date) {
  if (date == null) return '—';
  final local = date.toLocal();
  final month = local.month.toString().padLeft(2, '0');
  final day = local.day.toString().padLeft(2, '0');
  return '${local.year}-$month-$day';
}

/// `3 of 5 tasks completed`, or null when the description has no tasks.
String? issueTaskProgress(int completed, int total) =>
    total <= 0 ? null : '$completed of $total tasks completed';
