/// `now`, `42m`, `5h`, `Yesterday`, `3d`.
String relativeTime(DateTime time, {DateTime? now}) {
  final diff = (now ?? DateTime.now()).difference(time);
  if (diff.inMinutes < 1) return 'now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m';
  if (diff.inHours < 24) return '${diff.inHours}h';
  if (diff.inHours < 48) return 'Yesterday';
  return '${diff.inDays}d';
}
