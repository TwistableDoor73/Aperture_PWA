# Aperture Wear OS

Aplicacion Flutter para Wear OS dentro del ecosistema Aperture.

## Funcionalidades implementadas

- Pantalla principal con diseno del mockup: logo, avatar, nombre, username, likes y followers.
- QR dinamico del perfil del usuario conectado, que apunta a `https://aperture-taupe.vercel.app/<username>`.
- Boton de camara para abrir pantalla de sensores.
- Simulacion de sensores en tiempo real (1 actualizacion por segundo):
	- Lux (20-1200)
	- Temperatura (18-40 C)
	- Total Steps (acumulativo)
- Boton unico de Iniciar/Detener muestreo.
- Indicadores de estado para BLE y muestreo.
- Servicio BLE GATT desacoplado de UI con caracteristicas READ + NOTIFY.

## Arquitectura

La carpeta lib sigue una estructura modular:

- constants/
- models/
- providers/
- screens/
- services/
- widgets/

Separacion por responsabilidades:

- Interfaz: screens + widgets.
- Simulacion de sensores: services/sensor_simulation_service.dart.
- Sincronizacion de usuario (placeholder para integracion movil real): services/user_profile_service.dart.
- BLE GATT: services/ble_gatt_service.dart (Dart) + MainActivity.kt (Android nativo).

## UUIDs BLE compartidos

- Service UUID: 0000FA00-0000-1000-8000-00805F9B34FB
- Lux Characteristic UUID: 0000FA01-0000-1000-8000-00805F9B34FB
- Temperature Characteristic UUID: 0000FA02-0000-1000-8000-00805F9B34FB
- Steps Characteristic UUID: 0000FA03-0000-1000-8000-00805F9B34FB

## Ejecutar

1. Instalar dependencias:

```bash
flutter pub get
```

2. Ejecutar en emulador Wear OS:

```bash
flutter run
```

3. Validar analisis estatico:

```bash
flutter analyze
```

4. Construir APK debug:

```bash
flutter build apk --debug
```

## Integracion futura

El codigo ya esta preparado para sustituir las fuentes simuladas por datos reales provenientes de la app movil autenticada sin cambiar la UI, reemplazando las implementaciones en services/.
