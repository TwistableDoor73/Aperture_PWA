package com.example.aperture_wearable

import android.Manifest
import android.annotation.SuppressLint
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothGatt
import android.bluetooth.BluetoothGattCharacteristic
import android.bluetooth.BluetoothGattDescriptor
import android.bluetooth.BluetoothGattServer
import android.bluetooth.BluetoothGattServerCallback
import android.bluetooth.BluetoothGattService
import android.bluetooth.BluetoothManager
import android.bluetooth.le.AdvertiseCallback
import android.bluetooth.le.AdvertiseData
import android.bluetooth.le.AdvertiseSettings
import android.bluetooth.le.BluetoothLeAdvertiser
import android.content.pm.PackageManager
import android.os.Build
import android.os.ParcelUuid
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.nio.charset.Charset
import java.util.UUID

class MainActivity : FlutterActivity() {
	private lateinit var channel: MethodChannel

	private var bluetoothManager: BluetoothManager? = null
	private var gattServer: BluetoothGattServer? = null
	private var gattService: BluetoothGattService? = null
	private var advertiser: BluetoothLeAdvertiser? = null
	private var advertiseCallback: AdvertiseCallback? = null
	private var luxCharacteristicUuid: String? = null
	private var temperatureCharacteristicUuid: String? = null
	private var stepsCharacteristicUuid: String? = null

	private val characteristicMap = mutableMapOf<String, BluetoothGattCharacteristic>()
	private val connectedDevices = mutableSetOf<BluetoothDevice>()

	private val gattCallback = object : BluetoothGattServerCallback() {
		override fun onConnectionStateChange(device: BluetoothDevice, status: Int, newState: Int) {
			if (newState == BluetoothGatt.STATE_CONNECTED) {
				connectedDevices.add(device)
			} else if (newState == BluetoothGatt.STATE_DISCONNECTED) {
				connectedDevices.remove(device)
			}
		}

		override fun onCharacteristicReadRequest(
			device: BluetoothDevice,
			requestId: Int,
			offset: Int,
			characteristic: BluetoothGattCharacteristic,
		) {
			val value = characteristic.value ?: byteArrayOf()
			gattServer?.sendResponse(device, requestId, BluetoothGatt.GATT_SUCCESS, offset, value)
		}
	}

	override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
		super.configureFlutterEngine(flutterEngine)

		channel = MethodChannel(
			flutterEngine.dartExecutor.binaryMessenger,
			"aperture_wearable/ble_gatt",
		)

		channel.setMethodCallHandler { call, result ->
			when (call.method) {
				"startGattServer" -> {
					val serviceUuid = call.argument<String>("serviceUuid")
					val luxUuid = call.argument<String>("luxUuid")
					val temperatureUuid = call.argument<String>("temperatureUuid")
					val stepsUuid = call.argument<String>("stepsUuid")

					if (serviceUuid == null || luxUuid == null || temperatureUuid == null || stepsUuid == null) {
						result.error("INVALID_ARGS", "Missing UUID arguments", null)
						return@setMethodCallHandler
					}

					val started = startGattServer(
						serviceUuid = serviceUuid,
						luxUuid = luxUuid,
						temperatureUuid = temperatureUuid,
						stepsUuid = stepsUuid,
					)
					result.success(started)
				}

				"stopGattServer" -> {
					stopGattServer()
					result.success(null)
				}

				"notifyMetrics" -> {
					val lux = call.argument<Double>("lux")
					val temperature = call.argument<Double>("temperature")
					val steps = call.argument<Int>("steps")

					if (lux == null || temperature == null || steps == null) {
						result.error("INVALID_ARGS", "Missing sensor values", null)
						return@setMethodCallHandler
					}

					notifyMetrics(lux, temperature, steps)
					result.success(true)
				}

				else -> result.notImplemented()
			}
		}
	}

	private fun hasBlePermissions(): Boolean {
		if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
			val hasConnect =
				checkSelfPermission(Manifest.permission.BLUETOOTH_CONNECT) == PackageManager.PERMISSION_GRANTED
			val hasAdvertise =
				checkSelfPermission(Manifest.permission.BLUETOOTH_ADVERTISE) == PackageManager.PERMISSION_GRANTED
			return hasConnect && hasAdvertise
		}

		val hasBluetooth =
			checkSelfPermission(Manifest.permission.BLUETOOTH) == PackageManager.PERMISSION_GRANTED
		val hasBluetoothAdmin =
			checkSelfPermission(Manifest.permission.BLUETOOTH_ADMIN) == PackageManager.PERMISSION_GRANTED
		return hasBluetooth && hasBluetoothAdmin
	}

	@SuppressLint("MissingPermission")
	private fun startGattServer(
		serviceUuid: String,
		luxUuid: String,
		temperatureUuid: String,
		stepsUuid: String,
	): Boolean {
		if (!hasBlePermissions()) {
			return false
		}

		bluetoothManager = getSystemService(BLUETOOTH_SERVICE) as BluetoothManager
		val adapter = bluetoothManager?.adapter ?: return false

		if (!adapter.isEnabled) {
			return false
		}

		stopGattServer()

		return try {
			val openedServer = bluetoothManager?.openGattServer(this, gattCallback) ?: return false
			gattServer = openedServer

			val service = BluetoothGattService(
				UUID.fromString(serviceUuid),
				BluetoothGattService.SERVICE_TYPE_PRIMARY,
			)

			val luxCharacteristic = buildMetricCharacteristic(UUID.fromString(luxUuid), "0")
			val tempCharacteristic = buildMetricCharacteristic(UUID.fromString(temperatureUuid), "0")
			val stepsCharacteristic = buildMetricCharacteristic(UUID.fromString(stepsUuid), "0")

			service.addCharacteristic(luxCharacteristic)
			service.addCharacteristic(tempCharacteristic)
			service.addCharacteristic(stepsCharacteristic)

			characteristicMap.clear()
			characteristicMap[luxUuid] = luxCharacteristic
			characteristicMap[temperatureUuid] = tempCharacteristic
			characteristicMap[stepsUuid] = stepsCharacteristic
			luxCharacteristicUuid = luxUuid
			temperatureCharacteristicUuid = temperatureUuid
			stepsCharacteristicUuid = stepsUuid

			val added = openedServer.addService(service)
			gattService = service

			if (added) {
				startAdvertising(adapter, UUID.fromString(serviceUuid))
			}

			added
		} catch (_: SecurityException) {
			false
		} catch (_: IllegalArgumentException) {
			false
		}
	}

	private fun buildMetricCharacteristic(
		uuid: UUID,
		initialValue: String,
	): BluetoothGattCharacteristic {
		val characteristic = BluetoothGattCharacteristic(
			uuid,
			BluetoothGattCharacteristic.PROPERTY_READ or BluetoothGattCharacteristic.PROPERTY_NOTIFY,
			BluetoothGattCharacteristic.PERMISSION_READ,
		)

		characteristic.value = initialValue.toByteArray(Charset.defaultCharset())

		val cccd = BluetoothGattDescriptor(
			UUID.fromString("00002902-0000-1000-8000-00805F9B34FB"),
			BluetoothGattDescriptor.PERMISSION_READ or BluetoothGattDescriptor.PERMISSION_WRITE,
		)
		characteristic.addDescriptor(cccd)
		return characteristic
	}

	@SuppressLint("MissingPermission")
	private fun startAdvertising(adapter: BluetoothAdapter, serviceUuid: UUID) {
		advertiser = adapter.bluetoothLeAdvertiser
		val localAdvertiser = advertiser ?: return

		val settings = AdvertiseSettings.Builder()
			.setAdvertiseMode(AdvertiseSettings.ADVERTISE_MODE_LOW_LATENCY)
			.setConnectable(true)
			.setTimeout(0)
			.setTxPowerLevel(AdvertiseSettings.ADVERTISE_TX_POWER_HIGH)
			.build()

		val data = AdvertiseData.Builder()
			.setIncludeDeviceName(true)
			.addServiceUuid(ParcelUuid(serviceUuid))
			.build()

		advertiseCallback = object : AdvertiseCallback() {}
		try {
			localAdvertiser.startAdvertising(settings, data, advertiseCallback)
		} catch (_: SecurityException) {
			// Ignore; caller reads BLE readiness from Dart side.
		}
	}

	@SuppressLint("MissingPermission")
	private fun stopGattServer() {
		try {
			advertiseCallback?.let { callback ->
				advertiser?.stopAdvertising(callback)
			}
		} catch (_: SecurityException) {
		}

		advertiseCallback = null
		advertiser = null

		gattServer?.close()
		gattServer = null
		gattService = null
		characteristicMap.clear()
		luxCharacteristicUuid = null
		temperatureCharacteristicUuid = null
		stepsCharacteristicUuid = null
		connectedDevices.clear()
	}

	@SuppressLint("MissingPermission")
	private fun notifyMetrics(lux: Double, temperature: Double, steps: Int) {
		if (!hasBlePermissions()) {
			return
		}

		val gatt = gattServer ?: return

		val luxCharacteristic = characteristicMap[luxCharacteristicUuid]
		val tempCharacteristic = characteristicMap[temperatureCharacteristicUuid]
		val stepsCharacteristic = characteristicMap[stepsCharacteristicUuid]

		val updates = listOf(
			luxCharacteristic to lux.toInt().toString(),
			tempCharacteristic to String.format("%.1f", temperature),
			stepsCharacteristic to steps.toString(),
		)

		updates.forEach { (characteristic, value) ->
			characteristic ?: return@forEach
			characteristic.value = value.toByteArray(Charset.defaultCharset())
			connectedDevices.forEach { device ->
				gatt.notifyCharacteristicChanged(device, characteristic, false)
			}
		}
	}

	override fun onDestroy() {
		stopGattServer()
		super.onDestroy()
	}
}
