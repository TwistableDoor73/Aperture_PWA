import 'package:flutter_test/flutter_test.dart';

import 'package:aperture_mobile/core/constants/api_config.dart';
import 'package:aperture_mobile/utils/media_url.dart';

void main() {
  group('mediaUrl', () {
    final storageBase = ApiConfig.storageBaseUrl;

    test('resolves post paths to Laravel public storage', () {
      expect(
        mediaUrl('posts/example.jpg'),
        '$storageBase/storage/posts/example.jpg',
      );
    });

    test('does not duplicate the storage prefix', () {
      expect(
        mediaUrl('storage/avatars/avatar.jpg'),
        '$storageBase/storage/avatars/avatar.jpg',
      );
    });

    test('converts public paths to Laravel public storage', () {
      expect(
        mediaUrl('public/avatars/avatar.jpg'),
        '$storageBase/storage/avatars/avatar.jpg',
      );
    });
  });
}
