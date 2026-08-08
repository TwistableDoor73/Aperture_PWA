import '../core/constants/api_config.dart';

String mediaUrl(String? path) {
  if (path == null || path.trim().isEmpty) {
    return '';
  }

  if (path.startsWith('http://') || path.startsWith('https://')) {
    return path;
  }

  final normalized = path
      .replaceAll('\\\\', '/')
      .replaceAll(RegExp(r'^/+'), '')
      .replaceAll(RegExp(r'^(storage|public)/'), '');

  return '${ApiConfig.storageBaseUrl}/api/media/$normalized';
}
