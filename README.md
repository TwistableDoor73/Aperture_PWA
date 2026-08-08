# Aperture — Ecosistema PWA Flutter (Smart TV, Wearable & Mobile)

Este repositorio contiene la solución completa para la plataforma **Aperture**, convertida en un ecosistema PWA con Flutter para tres pantallas inteligentes: **Smart TV (`aperture_tvos`)**, **Wearable (`aperture_wearable`)** y **Teléfono Móvil (`aperture_mobile`)**, cumpliendo con los requerimientos del **Nivel SA — SATISFACTORIO**.

---

## 📸 Diseños e Interfaces Desarrolladas

### 1. Smart TV PWA (`aperture_tvos`)
- **Pantalla 1 — Login TV:** Presentación *"Let the light in"* a la izquierda con tarjetas inclinadas y formulario en modo oscuro a la derecha.
- **Pantalla 2 — Home / Explore Grid:** Título principal de 88px (visible a 3m), barra superior de navegación y grid 2x2 con borde de foco dorado D-pad (`#FFD700`).
- **Pantalla 3 — Sidebar / Explore Detail:** Menú lateral flotante (*Homepage, Gallery Mode, Settings, Leave app*) con la foto seleccionada y metadatos EXIF completos.
- **Pantalla 4 — Gallery Mode:** Modo cine inmersivo a pantalla completa, reloj de gran tamaño (*9:41 AM*), rotación automática cada 5 segundos e identificación del autor (*TwistableDoor73*).

### 2. App Wearable (`aperture_wearable`)
- **Pantalla 1 — Perfil Circular:** Formato Wear OS (384x384), foto de perfil central de *TwistableDoor73*, contadores de reacciones (`❤️ 200k` / `👤 +1M`), simulador de sensores en tiempo real (*Ritmo cardíaco, Pasos, Calorías*) y control Iniciar/Detener.
- **Pantalla 2 — Tarjeta de Presentación QR:** Código QR morado con efecto resplandor radial e ícono de smartphone al centro para vincular al perfil profesional.

---

## 📁 Estructura del Repositorio

```
Evaluacion_II/
├── aperture_tvos/          # PWA para Smart TV (1920x1080, D-pad, 10-foot UI, Service Worker, CSP)
├── aperture_wearable/      # App Flutter para Wear OS (384x384, Sensores, GATT NOTIFY, QR Card)
├── aperture_mobile/        # App Flutter para Teléfono Móvil
├── docs/
│   ├── security_and_compliance.md  # SA.4: LFPDPPP, event.origin, Aviso de Privacidad, Checklist
│   ├── tool_and_emulator_report.md # SA.6: Reporte de Flutter, Android Studio y Emuladores
│   └── test_plan.md                # SA.5: Plan de 10 casos de prueba firmados
└── README.md               # Instrucciones de ejecución del ecosistema
```

---

## 🚀 Cómo Ejecutar los Proyectos

### 1. Smart TV PWA (`aperture_tvos`)

```bash
cd aperture_tvos
flutter pub get
flutter run -d chrome --web-renderer canvaskit --web-port 8080
```

> **Verificación PWA & D-pad en Chrome DevTools:**
> 1. Abre `http://localhost:8080`
> 2. Abre Chrome DevTools (`F12` o `Cmd+Option+I`)
> 3. Modifica la resolución a **1920 x 1080**
> 4. Usa las flechas del teclado (`ArrowUp`, `ArrowDown`, `ArrowLeft`, `ArrowRight`) y `Enter` para navegar por el grid.

### 2. App Wearable (`aperture_wearable`)

```bash
cd aperture_wearable
flutter pub get
flutter run -d wear_os_emulator
```

> **Verificación en Emulador Wear OS (384x384):**
> 1. Inicia un emulador Android Wear OS Round desde Android Studio Device Manager.
> 2. Ejecuta `flutter run` seleccionando el dispositivo Wear OS.
> 3. Toca el botón Play/Pause para controlar los sensores o desliza hacia la pantalla QR.

### 3. App Teléfono Móvil (`aperture_mobile`)

```bash
cd aperture_mobile
flutter pub get
flutter run
```

---

## 🛡️ Lista de Verificación de Seguridad y Limpieza

- [x] Sin archivos `.env` o credenciales sensibles en commits.
- [x] Service Worker (`sw.js`) registrado y activo con estrategia Cache-First para estáticos y Network-First para API.
- [x] Meta tag de Content Security Policy (CSP) activo en `index.html`.
- [x] Validación de origen `event.origin` aplicada en comunicación `BroadcastChannel`.
- [x] Cumplimiento de LFPDPPP y Aviso de Privacidad documentado en `docs/security_and_compliance.md`.
