import '../core/constants/api_config.dart';

String mediaUrl(String? path) {
  if (path == null || path.trim().isEmpty) {
    return '';
  }

  final storageBase = ApiConfig.storageBaseUrl.replaceAll(RegExp(r'/+$'), '');

  if (path.startsWith('http://') || path.startsWith('https://')) {
    final mediaUri = Uri.tryParse(path);
    if (mediaUri != null) {
      const loopbackHosts = {'localhost', '127.0.0.1', '0.0.0.0', '10.0.2.2'};
      if (loopbackHosts.contains(mediaUri.host)) {
        final storageUri = Uri.tryParse(storageBase);
        if (storageUri != null) {
          return storageUri
              .replace(
                path: mediaUri.path,
                query: mediaUri.hasQuery ? mediaUri.query : null,
              )
              .toString();
        }
      }
    }
    return path;
  }

  var normalized = path.replaceAll('\\\\', '/').replaceAll(RegExp(r'^/+'), '');

  if (normalized.startsWith('api/media/')) {
    return '$storageBase/$normalized';
  }

  if (normalized.startsWith('storage/')) {
    return '$storageBase/$normalized';
  }

  if (normalized.startsWith('public/')) {
    normalized = normalized.substring('public/'.length);
  }

  return '$storageBase/storage/$normalized';
}
