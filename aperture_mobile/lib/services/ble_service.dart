import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/api_config.dart';
import '../models/activity_metrics.dart';

enum BleConnectionStateUi { searching, connected, disconnected, error }

class BleUpdate {
  final BleConnectionStateUi? state;
  final ActivityMetrics? metrics;
  final String? error;

  const BleUpdate({this.state, this.metrics, this.error});
}

class BleService {
  final _controller = StreamController<BleUpdate>.broadcast();

  Stream<BleUpdate> get stream => _controller.stream;

  BluetoothDevice? _device;
  StreamSubscription<List<ScanResult>>? _scanSub;
  final List<StreamSubscription<dynamic>> _notifySubs = [];
  StreamSubscription<BluetoothConnectionState>? _connectionSub;
  Timer? _bridgePollTimer;
  Timer? _profileSyncTimer;
  bool _usingEmulatorBridge = false;

  final Map<String, String> _characteristicMetricBinding = {};
  ActivityMetrics _latest = const ActivityMetrics();

  bool _isRunning = false;

  Future<void> start() async {
    if (_isRunning) {
      return;
    }
    _isRunning = true;

    try {
      final adapterState = await FlutterBluePlus.adapterState.first;
      if (adapterState != BluetoothAdapterState.on) {
        final fallbackOk = await _startEmulatorBridgeFallback();
        if (!fallbackOk) {
          _controller.add(const BleUpdate(state: BleConnectionStateUi.error, error: 'Bluetooth disabled'));
          _isRunning = false;
          return;
        }
      }

      _controller.add(const BleUpdate(state: BleConnectionStateUi.searching));
      unawaited(_syncUserProfileToWearable());
      await _scanAndConnect();
    } catch (e) {
      final fallbackOk = await _startEmulatorBridgeFallback();
      if (!fallbackOk) {
        _controller.add(BleUpdate(state: BleConnectionStateUi.error, error: e.toString()));
        _isRunning = false;
      }
    }
  }

  Future<void> restart() async {
    await stop();
    await start();
  }

  Future<void> stop() async {
    _isRunning = false;
    _bridgePollTimer?.cancel();
    _bridgePollTimer = null;
    _profileSyncTimer?.cancel();
    _profileSyncTimer = null;
    _usingEmulatorBridge = false;

    await FlutterBluePlus.stopScan();
    await _scanSub?.cancel();
    await _connectionSub?.cancel();
    for (final sub in _notifySubs) {
      await sub.cancel();
    }
    _notifySubs.clear();
    if (_device != null) {
      await _device!.disconnect();
    }
    _device = null;
  }

  Future<void> _scanAndConnect() async {
    final target = Guid(ApiConfig.bleServiceUuid);
    final completer = Completer<BluetoothDevice>();

    await _scanSub?.cancel();
    await FlutterBluePlus.startScan(
      withServices: [target],
      timeout: const Duration(seconds: 10),
    );

    _scanSub = FlutterBluePlus.scanResults.listen((results) async {
      for (final result in results) {
        if (_matchesService(result, target)) {
          if (!completer.isCompleted) {
            completer.complete(result.device);
          }
          return;
        }
      }
    }, onError: (Object e) {
      if (!completer.isCompleted) {
        completer.completeError(e);
      }
    });

    try {
      final device = await completer.future.timeout(const Duration(seconds: 12));
      await FlutterBluePlus.stopScan();
      await _scanSub?.cancel();
      _scanSub = null;
      await _connect(device);
    } catch (_) {
      await FlutterBluePlus.stopScan();
      await _scanSub?.cancel();
      _scanSub = null;

      final fallbackOk = await _startEmulatorBridgeFallback();
      if (!fallbackOk) {
        _controller.add(const BleUpdate(
          state: BleConnectionStateUi.error,
          error: 'BLE scan timeout and emulator bridge unavailable',
        ));
        _isRunning = false;
      }
    }
  }

  bool _matchesService(ScanResult result, Guid target) {
    final uuids = result.advertisementData.serviceUuids;
    return uuids.any((u) => u.str.toLowerCase() == target.str.toLowerCase());
  }

  Future<void> _connect(BluetoothDevice device) async {
    _usingEmulatorBridge = false;
    _bridgePollTimer?.cancel();
    _bridgePollTimer = null;

    _device = device;

    await _connectionSub?.cancel();
    _connectionSub = device.connectionState.listen((state) async {
      if (state == BluetoothConnectionState.connected) {
        _controller.add(const BleUpdate(state: BleConnectionStateUi.connected));
      } else if (state == BluetoothConnectionState.disconnected) {
        _controller.add(const BleUpdate(state: BleConnectionStateUi.disconnected));
        if (_isRunning) {
          _controller.add(const BleUpdate(state: BleConnectionStateUi.searching));
          await _scanAndConnect();
        }
      }
    });

    await device.connect(timeout: const Duration(seconds: 12));
    unawaited(_syncUserProfileToWearable());
    _startPeriodicProfileSync();

    final services = await device.discoverServices();

    for (final service in services) {
      for (final characteristic in service.characteristics) {
        if (characteristic.properties.notify || characteristic.properties.indicate) {
          await characteristic.setNotifyValue(true);
          final sub = characteristic.onValueReceived.listen((value) {
            _onCharacteristicValue(characteristic, value);
          });
          _notifySubs.add(sub);
        }
      }
    }
  }

  Future<bool> _startEmulatorBridgeFallback() async {
    if (_usingEmulatorBridge) {
      return true;
    }

    final fetched = await _pullFromBridge();
    if (!fetched) {
      return false;
    }

    _usingEmulatorBridge = true;
    _controller.add(const BleUpdate(state: BleConnectionStateUi.connected));

    _bridgePollTimer?.cancel();
    _bridgePollTimer = Timer.periodic(const Duration(seconds: 1), (_) async {
      if (!_isRunning) {
        return;
      }
      final ok = await _pullFromBridge();
      if (!ok) {
        _controller.add(const BleUpdate(
          state: BleConnectionStateUi.disconnected,
          error: 'Emulator bridge disconnected',
        ));
      }
    });

    _startPeriodicProfileSync();

    return true;
  }

  void _startPeriodicProfileSync() {
    _profileSyncTimer?.cancel();
    _profileSyncTimer = Timer.periodic(const Duration(seconds: 8), (_) {
      if (!_isRunning) {
        return;
      }
      unawaited(_syncUserProfileToWearable());
    });
  }

  Future<void> _syncUserProfileToWearable() async {
    try {
      final profilePayload = await _buildProfilePayload();
      if (profilePayload == null) {
        return;
      }

      final uri = Uri.parse(ApiConfig.wearableBridgeProfileUrl);
      await http.post(
        uri,
        headers: <String, String>{
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(profilePayload),
      ).timeout(const Duration(seconds: 3));
    } catch (_) {
      // Profile sync is best-effort; transport updates keep running.
    }
  }

  Future<Map<String, dynamic>?> _buildProfilePayload() async {
    final prefs = await SharedPreferences.getInstance();
    final rawUser = prefs.getString('auth_user');
    if (rawUser == null || rawUser.isEmpty) {
      return null;
    }

    final dynamic decoded = jsonDecode(rawUser);
    if (decoded is! Map<String, dynamic>) {
      return null;
    }

    final username = decoded['username']?.toString() ?? '';
    if (username.isEmpty) {
      return null;
    }

    final name = decoded['name']?.toString() ?? username;
    final followers = (decoded['followers_count'] as num?)?.toInt() ?? 0;
    final avatarRaw = decoded['avatar']?.toString() ?? '';
    final avatarUrl = _toMediaUrl(avatarRaw);
    final likes = await _fetchLikes(username, prefs.getString('auth_token'));

    return <String, dynamic>{
      'fullName': name,
      'username': username,
      'avatarUrl': avatarUrl,
      'followers': followers,
      'likes': likes,
      'profileUrl': 'https://aperture.app/u/$username',
    };
  }

  Future<int> _fetchLikes(String username, String? token) async {
    try {
      final uri = Uri.parse('${ApiConfig.apiBaseUrl}/posts')
          .replace(queryParameters: <String, String>{'username': username});

      final response = await http.get(
        uri,
        headers: <String, String>{
          'Accept': 'application/json',
          if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 4));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        return 0;
      }

      final dynamic list = jsonDecode(response.body);
      if (list is! List) {
        return 0;
      }

      return list.whereType<Map<String, dynamic>>().fold<int>(0, (sum, post) {
        return sum + ((post['likes_count'] as num?)?.toInt() ?? 0);
      });
    } catch (_) {
      return 0;
    }
  }

  String _toMediaUrl(String rawPath) {
    if (rawPath.isEmpty) {
      return '';
    }

    if (rawPath.startsWith('http://') || rawPath.startsWith('https://')) {
      return rawPath;
    }

    final normalized = rawPath
        .replaceAll('\\\\', '/')
        .replaceAll(RegExp(r'^/+'), '')
        .replaceAll(RegExp(r'^(storage|public)/'), '');

    return '${ApiConfig.storageBaseUrl}/api/media/$normalized';
  }

  Future<bool> _pullFromBridge() async {
    try {
      final uri = Uri.parse(ApiConfig.wearableBridgeMetricsUrl);
      final response = await http.get(uri).timeout(const Duration(seconds: 3));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return false;
      }

      final json = jsonDecode(response.body);
      if (json is! Map<String, dynamic>) {
        return false;
      }

      _latest = _latest.copyWith(
        lux: (json['lux'] as num?)?.toDouble(),
        temperature: (json['temperature'] as num?)?.toDouble(),
        steps: (json['steps'] as num?)?.toInt(),
      );

      _controller.add(BleUpdate(metrics: _latest));
      return true;
    } catch (_) {
      return false;
    }
  }

  void _onCharacteristicValue(BluetoothCharacteristic c, List<int> bytes) {
    if (bytes.isEmpty) {
      return;
    }

    final key = _resolveMetricKey(c.uuid.str, bytes);
    if (key == null) {
      return;
    }

    final parsed = _parseValue(key, bytes);
    if (parsed == null) {
      return;
    }

    if (key == 'lux') {
      _latest = _latest.copyWith(lux: parsed.toDouble());
    } else if (key == 'temperature') {
      _latest = _latest.copyWith(temperature: parsed.toDouble());
    } else if (key == 'steps') {
      _latest = _latest.copyWith(steps: parsed.round());
    }

    _controller.add(BleUpdate(metrics: _latest));
  }

  String? _resolveMetricKey(String uuid, List<int> bytes) {
    if (_characteristicMetricBinding.containsKey(uuid)) {
      return _characteristicMetricBinding[uuid];
    }

    final normalized = uuid.toLowerCase();
    if (normalized.contains('lux') || normalized.endsWith('fff1')) {
      return _characteristicMetricBinding[uuid] = 'lux';
    }
    if (normalized.contains('temp') || normalized.endsWith('fff2')) {
      return _characteristicMetricBinding[uuid] = 'temperature';
    }
    if (normalized.contains('step') || normalized.endsWith('fff3')) {
      return _characteristicMetricBinding[uuid] = 'steps';
    }

    final text = _tryDecodeText(bytes)?.toLowerCase() ?? '';
    if (text.contains('lux')) {
      return _characteristicMetricBinding[uuid] = 'lux';
    }
    if (text.contains('temp')) {
      return _characteristicMetricBinding[uuid] = 'temperature';
    }
    if (text.contains('step')) {
      return _characteristicMetricBinding[uuid] = 'steps';
    }

    const fallback = ['lux', 'temperature', 'steps'];
    for (final candidate in fallback) {
      if (!_characteristicMetricBinding.containsValue(candidate)) {
        return _characteristicMetricBinding[uuid] = candidate;
      }
    }

    return null;
  }

  double? _parseValue(String key, List<int> bytes) {
    final asText = _tryDecodeText(bytes);
    if (asText != null && asText.isNotEmpty) {
      final valueInText = _extractNumeric(asText);
      if (valueInText != null) {
        return valueInText;
      }
    }

    if (bytes.length >= 4) {
      final data = ByteData.sublistView(Uint8List.fromList(bytes.take(4).toList()));
      final floatValue = data.getFloat32(0, Endian.little);
      if (floatValue.isFinite && floatValue.abs() < 1000000) {
        if (key == 'steps') {
          return floatValue.roundToDouble();
        }
        return floatValue;
      }

      final intValue = data.getInt32(0, Endian.little).toDouble();
      return key == 'steps' ? intValue.roundToDouble() : intValue;
    }

    final intValue = bytes.fold<int>(0, (acc, b) => (acc << 8) + b);
    return intValue.toDouble();
  }

  String? _tryDecodeText(List<int> bytes) {
    try {
      final text = utf8.decode(bytes, allowMalformed: true).trim();
      if (text.isEmpty) {
        return null;
      }
      return text;
    } catch (_) {
      return null;
    }
  }

  double? _extractNumeric(String text) {
    final match = RegExp(r'-?\d+(\.\d+)?').firstMatch(text);
    if (match == null) {
      return null;
    }
    return double.tryParse(match.group(0)!);
  }
}
