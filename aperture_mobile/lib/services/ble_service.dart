import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';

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
        _controller.add(const BleUpdate(state: BleConnectionStateUi.error, error: 'Bluetooth disabled'));
        _isRunning = false;
        return;
      }

      _controller.add(const BleUpdate(state: BleConnectionStateUi.searching));
      await _scanAndConnect();
    } catch (e) {
      _controller.add(BleUpdate(state: BleConnectionStateUi.error, error: e.toString()));
      _isRunning = false;
    }
  }

  Future<void> restart() async {
    await stop();
    await start();
  }

  Future<void> stop() async {
    _isRunning = false;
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

    await FlutterBluePlus.startScan(
      withServices: [target],
      timeout: const Duration(seconds: 10),
    );

    _scanSub = FlutterBluePlus.scanResults.listen((results) async {
      for (final result in results) {
        if (_matchesService(result, target)) {
          await FlutterBluePlus.stopScan();
          await _connect(result.device);
          return;
        }
      }
    }, onError: (Object e) {
      _controller.add(BleUpdate(state: BleConnectionStateUi.error, error: e.toString()));
    });
  }

  bool _matchesService(ScanResult result, Guid target) {
    final uuids = result.advertisementData.serviceUuids;
    return uuids.any((u) => u.str.toLowerCase() == target.str.toLowerCase());
  }

  Future<void> _connect(BluetoothDevice device) async {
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
