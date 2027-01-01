/// UI-only derivations for projects (kept out of the domain layer).
enum AvatarTone { purple, blue, orange, green }

/// Stable colour per project: the same path always gets the same tone.
AvatarTone avatarToneFor(String projectPath) {
  var h = 0;
  for (final c in projectPath.codeUnits) {
    h = (h * 31 + c) & 0xFFFFFFFF;
  }
  return AvatarTone.values[(h >> 11) % AvatarTone.values.length];
}

/// First letter of the repository name (`acme/web-checkout` -> `W`).
String projectInitial(String projectPath) {
  final name = projectPath.split('/').last;
  return name.isEmpty ? '?' : name[0].toUpperCase();
}

/// `Updated 2h ago` / `Updated 3d ago` for a project row footer.
String projectUpdatedLabel(DateTime time, {DateTime? now}) {
  final diff = (now ?? DateTime.now()).difference(time);
  if (diff.inMinutes < 1) return 'Updated just now';
  if (diff.inMinutes < 60) return 'Updated ${diff.inMinutes}m ago';
  if (diff.inHours < 24) return 'Updated ${diff.inHours}h ago';
  return 'Updated ${diff.inDays}d ago';
}
