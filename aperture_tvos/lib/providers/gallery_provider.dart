import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/photo_item.dart';

class GalleryProvider extends ChangeNotifier {
  static const String _apiOverride = String.fromEnvironment('API_BASE_URL');
  static const String _storageOverride = String.fromEnvironment('STORAGE_BASE_URL');

  static String get baseUrl {
    final host = _apiHost;
    return '$host/api';
  }

  static String get storageUrl {
    final host = _storageHost;
    return '$host/storage';
  }

  static String get mediaApiUrl {
    final host = _storageHost;
    return '$host/api/media';
  }

  static String get _apiHost {
    if (_apiOverride.isNotEmpty) {
      return _apiOverride;
    }

    if (kIsWeb) {
      return 'http://localhost:8000';
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }

    return 'http://127.0.0.1:8000';
  }

  static String get _storageHost {
    if (_storageOverride.isNotEmpty) {
      return _storageOverride;
    }
    return _apiHost;
  }

  static const List<String> projectPostImages = [
    'posts/BmRha0A89ICPAmrpUTWdWX03xHOXEUUNN2tr0qa6.jpg',
    'posts/Gg7migKXwpg2uytQovg1iLYKLG8Va7WbIgH4Bxof.jpg',
    'posts/ZgLoAEwIbQH47isCCHbRCZPGWtDEwYclaXormdgb.png',
    'posts/ZlPzUhjLiRAI6AhNY98R4NdX3BsffrpB9hbW1zJT.jpg',
    'posts/fNNEHSeyaFPKOzAuBVvXksMifKTJcLL7eWyYVcGB.jpg',
    'posts/kpWTjKVyvCSUVsPkFiGXXCWimq90nRDaSey3mSbH.jpg',
  ];

  static const List<String> projectAvatarImages = [
    'avatars/2pMzxADEcc6DZg57lXk13lAYifED0TvejjewAxa9.jpg',
    'avatars/AXxv3bYC9jwFcG001N8yErmrfHBQ6d0jUmm83u7E.png',
    'avatars/cbxUcaoRiPIMNocWK00WUmtVCifzC0WSEl7VHaIL.jpg',
    'avatars/kjYFy8O8Mey3m1TvrvO8uSwZV4N2BhyjD1r88JUQ.jpg',
  ];

  static const List<String> availableCities = ['Mexico City', 'Los Angeles', 'New York', 'London', 'Tokyo'];
  static const Map<String, int> cityUtcOffsets = {
    'Mexico City': -6,
    'Los Angeles': -7,
    'New York': -4,
    'London': 1,
    'Tokyo': 9,
  };

  static String resolveStorageUrl(String? imagePath) {
    if (imagePath == null || imagePath.trim().isEmpty) {
      return '';
    }

    var normalized = imagePath.trim().replaceAll('\\\\', '/');

    if (normalized.startsWith('http://') || normalized.startsWith('https://')) {
      final uri = Uri.tryParse(normalized);
      final apiMedia = _resolveFromAbsoluteUri(uri);
      return apiMedia ?? normalized;
    }

    normalized = normalized.replaceAll(RegExp(r'^/+'), '');
    normalized = normalized.replaceAll(RegExp(r'^storage/+'), '');
    normalized = normalized.replaceAll(RegExp(r'^public/+'), '');

    return '$mediaApiUrl/$normalized';
  }

  static String? _resolveFromAbsoluteUri(Uri? uri) {
    if (uri == null) {
      return null;
    }

    final storageMarker = '/storage/';
    final path = uri.path;
    final markerIndex = path.indexOf(storageMarker);

    if (markerIndex == -1) {
      return null;
    }

    final relative = path.substring(markerIndex + storageMarker.length);
    final safeRelative = relative.replaceAll(RegExp(r'^/+'), '');

    if (safeRelative.isEmpty) {
      return null;
    }

    return '${uri.scheme}://${uri.authority}/api/media/$safeRelative';
  }

  List<PhotoItem> _items = [];
  int _selectedIndex = 0;
  bool _isLoading = false;
  String? _error;
  bool _isLoggedIn = false;
  String? _token;
  int _selectedCityIndex = 0;

  String _currentUser = 'TwistableDoor73';
  String _currentName = 'Jesus Efrain';
  String _currentEmail = 'usuario@aperture.com';
  String _userAvatar = 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?q=80&w=400&auto=format&fit=crop';
  String _userBio = 'Fotógrafo profesional | Aperture Creator';

  int _heartRate = 75;
  int _steps = 8420;
  int _calories = 340;
  bool _isWearableConnected = true;

  Timer? _slideshowTimer;
  Timer? _liveSyncTimer;
  bool _isSlideshowActive = false;

  GalleryProvider();

  List<PhotoItem> get items => _items;
  int get selectedIndex => _selectedIndex;
  PhotoItem? get selectedItem => _items.isNotEmpty ? _items[_selectedIndex] : null;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _isLoggedIn;
  String get currentUser => _currentUser;
  String get currentName => _currentName;
  String get currentEmail => _currentEmail;
  String get userAvatar => _userAvatar;
  String get userBio => _userBio;
  int get heartRate => _heartRate;
  int get steps => _steps;
  int get calories => _calories;
  bool get isWearableConnected => _isWearableConnected;
  bool get isSlideshowActive => _isSlideshowActive;
  String get selectedCity => availableCities[_selectedCityIndex];
  int get selectedCityIndex => _selectedCityIndex;
  DateTime get currentCityDateTime {
    final hourOffset = cityUtcOffsets[selectedCity] ?? 0;
    return DateTime.now().toUtc().add(Duration(hours: hourOffset));
  }

  void nextCity() {
    _selectedCityIndex = (_selectedCityIndex + 1) % availableCities.length;
    notifyListeners();
  }

  void previousCity() {
    _selectedCityIndex = (_selectedCityIndex - 1 + availableCities.length) % availableCities.length;
    notifyListeners();
  }

  Future<bool> login(String loginInput, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
        body: jsonEncode({
          'login': loginInput.trim(),
          'password': password.trim(),
        }),
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final token = data['token'];
        if (token == null || token.toString().isEmpty) {
          _error = 'La API no devolvió un token válido.';
          _isLoading = false;
          notifyListeners();
          return false;
        }

        _token = token.toString();
        final userData = data['user'];

        if (userData != null) {
          _currentUser = userData['username'] ?? loginInput;
          _currentName = userData['name'] ?? _currentUser;
          _currentEmail = userData['email'] ?? '';
          _userBio = userData['bio'] ?? 'Fotógrafo profesional';
          if (userData['avatar'] != null && userData['avatar'].toString().isNotEmpty) {
            final avatarPath = userData['avatar'].toString();
            _userAvatar = resolveStorageUrl(avatarPath);
          }
        }

        _isLoggedIn = true;
        _isLoading = false;
        await fetchPosts();
        _startLiveSync();
        notifyListeners();
        return true;
      }

      _error = _decodeApiError(response.body, 'Credenciales inválidas');
      if (_error == 'Credenciales inválidas' && response.statusCode != 401) {
        _error = 'La API respondió con error ${response.statusCode}: ${response.body}';
      }
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (error) {
      _error = 'No se pudo conectar con el backend Laravel en $baseUrl. Detalle: $error';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> fetchPosts({bool silent = false}) async {
    final previousSelectedPostId = selectedItem?.postId;

    if (!silent) {
      _isLoading = true;
      _error = null;
      notifyListeners();
    }

    try {
      final headers = <String, String>{'Accept': 'application/json'};
      if (_token == null || _token!.isEmpty) {
        _items = [];
        if (!silent) {
          _error = 'Inicia sesión para cargar el feed de Aperture.';
          _isLoading = false;
          notifyListeners();
        }
        return;
      }

      headers['Authorization'] = 'Bearer $_token';

      final response = await http.get(
        Uri.parse('$baseUrl/posts'),
        headers: headers,
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = jsonDecode(response.body);
        final loaded = jsonList.map((json) {
          final userMap = json['user'] is Map<String, dynamic>
              ? json['user'] as Map<String, dynamic>
              : null;
          final metadata = json['photo_metadata'] is Map<String, dynamic>
            ? json['photo_metadata'] as Map<String, dynamic>
            : null;
          final imgPath = json['image_url'] ?? '';
          final authorName = userMap?['username'] ?? 'Usuario';
          final authorAvatar = userMap?['avatar'] != null && userMap!['avatar'].toString().isNotEmpty
              ? resolveStorageUrl(userMap['avatar'].toString())
              : _userAvatar;

          final postId = _asInt(json['id']);
          final likesCount = _asInt(json['likes_count']);
          final isoValue = metadata?['iso'];
          final focalLength = metadata?['focal_length'];

          return PhotoItem(
          id: postId.toString(),
          postId: postId,
            title: json['description'] != null && json['description'].toString().isNotEmpty
                ? json['description']
                : 'Publicación de $authorName',
            author: authorName,
            authorAvatar: authorAvatar,
            imageUrl: resolveStorageUrl(imgPath),
            category: 'Fotografía',
          likes: likesCount,
          views: 0,
          likedByCurrentUser: json['liked_by_current_user'] == true,
          cameraModel: (metadata?['model']?.toString().trim().isNotEmpty ?? false)
            ? metadata!['model'].toString().trim()
            : 'Modelo no disponible',
          lens: (metadata?['lens_model']?.toString().trim().isNotEmpty ?? false)
            ? metadata!['lens_model'].toString().trim()
            : 'Lente no disponible',
          iso: isoValue != null ? 'ISO $isoValue' : 'ISO no disponible',
          aperture: (metadata?['aperture']?.toString().trim().isNotEmpty ?? false)
            ? metadata!['aperture'].toString().trim()
            : 'Apertura no disponible',
          shutterSpeed: (metadata?['exposure_time']?.toString().trim().isNotEmpty ?? false)
            ? metadata!['exposure_time'].toString().trim()
            : 'Exposición no disponible',
          resolution: focalLength != null
            ? 'Focal: $focalLength'
            : 'Focal no disponible',
          fileSize: '',
          );
        }).toList();

        _items = loaded;
        if (previousSelectedPostId != null && _items.isNotEmpty) {
          final selectedAfterRefresh = _items.indexWhere((item) => item.postId == previousSelectedPostId);
          if (selectedAfterRefresh != -1) {
            _selectedIndex = selectedAfterRefresh;
          } else if (_selectedIndex >= _items.length) {
            _selectedIndex = _items.length - 1;
          }
        } else if (_selectedIndex >= _items.length && _items.isNotEmpty) {
          _selectedIndex = _items.length - 1;
        }

        if (_items.isEmpty) {
          if (!silent) {
            _error = 'La API no devolvió publicaciones para este usuario.';
          }
        }
      } else if (response.statusCode == 401) {
        _items = [];
        if (!silent) {
          _error = 'Tu sesión de Aperture expiró. Inicia sesión nuevamente.';
        }
        _isLoggedIn = false;
        _token = null;
        _stopLiveSync();
      } else {
        if (!silent) {
          _items = [];
          _error = _decodeApiError(response.body, 'La API de Aperture no respondió correctamente.');
        }
      }
    } catch (error) {
      if (!silent) {
        _items = [];
        _error = 'No se pudo conectar con la API de Aperture. Detalle: $error';
      }
    }

    if (!silent) {
      _isLoading = false;
    }
    notifyListeners();
  }

  void _startLiveSync() {
    _stopLiveSync();
    _liveSyncTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (_isLoggedIn) {
        fetchPosts(silent: true);
      }
    });
  }

  void _stopLiveSync() {
    _liveSyncTimer?.cancel();
    _liveSyncTimer = null;
  }

  String _decodeApiError(String body, String fallback) {
    try {
      final data = jsonDecode(body);
      if (data is Map<String, dynamic>) {
        return data['error'] ?? data['message'] ?? fallback;
      }
      return fallback;
    } catch (_) {
      return fallback;
    }
  }

  int _asInt(dynamic value) {
    if (value is int) {
      return value;
    }

    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  Future<void> toggleLikeSelectedPost() async {
    if (_selectedIndex < 0 || _selectedIndex >= _items.length || _token == null || _token!.isEmpty) {
      return;
    }

    final item = _items[_selectedIndex];
    final shouldLike = !item.likedByCurrentUser;

    try {
      final headers = <String, String>{
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_token',
      };

      late final http.Response response;
      if (shouldLike) {
        response = await http.post(
          Uri.parse('$baseUrl/likes'),
          headers: headers,
          body: jsonEncode({'post_id': item.postId}),
        ).timeout(const Duration(seconds: 8));
      } else {
        response = await http.delete(
          Uri.parse('$baseUrl/likes/${item.postId}'),
          headers: headers,
        ).timeout(const Duration(seconds: 8));
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final payload = jsonDecode(response.body);
        final newLikesCount = _asInt(payload['likes_count']);
        final liked = payload['liked'] == true;

        _items[_selectedIndex] = item.copyWith(
          likes: newLikesCount,
          likedByCurrentUser: liked,
        );
        notifyListeners();
      } else {
        _error = _decodeApiError(response.body, 'No se pudo actualizar el like.');
        notifyListeners();
      }
    } catch (_) {
      _error = 'No se pudo actualizar el like por un error de red.';
      notifyListeners();
    }
  }

  List<PhotoItem> _buildProjectDataset() {
    final authors = ['TwistableDoor73', 'ApertureLab', 'NoaStudio', 'EmberLens', 'TierraFrame'];
    final data = <PhotoItem>[];

    for (var i = 0; i < projectPostImages.length; i++) {
      data.add(
        PhotoItem(
          id: 'project-${i + 1}',
          postId: i + 1,
          title: i % 2 == 0 ? 'Aperture Story ${i + 1}' : 'Light & Texture ${i + 1}',
          author: authors[i % authors.length],
          authorAvatar: resolveStorageUrl(projectAvatarImages[i % projectAvatarImages.length]),
          imageUrl: resolveStorageUrl(projectPostImages[i]),
          category: 'Aperture TV',
          likes: 15000 + (i * 1250),
          views: 85000 + (i * 9500),
          cameraModel: 'Sony A7R IV',
          lens: '24-70mm GM',
          iso: 'ISO ${100 + i * 50}',
          aperture: i % 2 == 0 ? 'f/2.8' : 'f/4.0',
          shutterSpeed: i % 2 == 0 ? '1/500s' : '1/250s',
        ),
      );
    }

    data.shuffle();
    return data;
  }

  void selectIndex(int index) {
    if (_items.isEmpty) return;
    final safeIndex = index % _items.length;
    _selectedIndex = safeIndex;
    notifyListeners();
  }

  void nextPhoto() {
    if (_items.isEmpty) return;
    _selectedIndex = (_selectedIndex + 1) % _items.length;
    notifyListeners();
  }

  void previousPhoto() {
    if (_items.isEmpty) return;
    _selectedIndex = (_selectedIndex - 1 + _items.length) % _items.length;
    notifyListeners();
  }

  void startSlideshow() {
    _isSlideshowActive = true;
    _slideshowTimer?.cancel();
    _slideshowTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      nextPhoto();
    });
    notifyListeners();
  }

  void stopSlideshow() {
    _isSlideshowActive = false;
    _slideshowTimer?.cancel();
    notifyListeners();
  }

  void logout() {
    _isLoggedIn = false;
    _token = null;
    _stopLiveSync();
    stopSlideshow();
    notifyListeners();
  }

  @override
  void dispose() {
    _stopLiveSync();
    _slideshowTimer?.cancel();
    super.dispose();
  }
}
