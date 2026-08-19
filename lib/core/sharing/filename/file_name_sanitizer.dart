class FileNameSanitizer {
  static String sanitize(String name) {
    final safe = name
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s\-]'), '')
        .replaceAll(RegExp(r'\s+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'-+'), '-');
    final trimmed =
        safe.replaceAll(RegExp(r'^[_\-]+|[_\-]+$'), '').trim();
    final truncated = trimmed.length > 50 ? trimmed.substring(0, 50) : trimmed;
    return truncated.isEmpty ? 'provider.bh' : '$truncated.bh';
  }
}
