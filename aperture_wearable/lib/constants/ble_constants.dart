class BleConstants {
  BleConstants._();

  static const String serviceUuid = '0000FA00-0000-1000-8000-00805F9B34FB';
  static const String luxCharacteristicUuid = '0000FA01-0000-1000-8000-00805F9B34FB';
  static const String temperatureCharacteristicUuid =
      '0000FA02-0000-1000-8000-00805F9B34FB';
  static const String stepsCharacteristicUuid = '0000FA03-0000-1000-8000-00805F9B34FB';

  static const String bleMethodChannel = 'aperture_wearable/ble_gatt';
  static const String startGattServerMethod = 'startGattServer';
  static const String stopGattServerMethod = 'stopGattServer';
  static const String notifyMetricsMethod = 'notifyMetrics';
}
