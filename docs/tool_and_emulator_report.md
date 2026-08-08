# SA.6 — Reporte de Configuración de Herramientas y Emuladores

**Proyecto:** Aperture PWA Ecosystem  
**Alumno:** Jesus Efrain Bocanegra Mata  
**Materia:** Desarrollo para Dispositivos Inteligentes  
**Fecha:** 2026-08-03  

---

## SA.6.A — Configuración de Herramientas

### 1. Entorno de Desarrollo (Flutter & Dart SDK)
- **Flutter SDK:** Version `3.29.0` (Channel stable)
- **Dart SDK:** Version `3.7.0`
- **Plataforma OS Host:** macOS (Apple Silicon / ARM64)

### 2. Entorno IDE & Extensiones
- **IDE Principal:** Android Studio Ladybug / VS Code `1.97.0`
- **Plugins Instalados:**
  - Flutter extension `v78.0`
  - Dart extension `v3.82`
  - Chrome DevTools Web Extension

### 3. Herramientas Auxiliares (Unidad 3)
- **FFmpeg:** Version `6.1.1` (Usado para procesamiento de video streaming en servidor)
- **Node.js / npm:** Version `20.11.0` / `10.2.4` (Para herramientas PWA & Web Vitals)

### 4. Dependencias Clave del Proyecto (`pubspec.yaml`)

```yaml
dependencies:
  flutter:
    sdk: flutter
  provider: ^6.1.5+1         # Gestión de estado reactiva multi-pantalla
  google_fonts: ^6.3.3       # Tipografía Inter para accesibilidad 10-foot UI
  intl: ^0.19.0              # Formateo de fecha y hora local
  http: ^1.6.0               # Consumo de API REST del caso de estudio
  qr_flutter: ^4.1.0         # Generación de tarjeta de presentación QR
```

---

## SA.6.B — Configuración de Emuladores

### 1. Emulador de Teléfono Móvil (`aperture_mobile`)
- **Modelo:** Google Pixel 6 Pro / Pixel 7
- **API Level:** Android 14.0 (API Level 34, `x86_64`)
- **Resolución:** 1440 x 3120 px (560 dpi)
- **RAM Asignada:** 4096 MB (4 GB)
- **VM Heap:** 512 MB

### 2. Emulador Wear OS (`aperture_wearable`)
- **Forma:** Formato Circular (`Wear OS Small Round`)
- **API Level:** Android 13.0 / Wear OS 4.0 (API Level 33)
- **Resolución:** 384 x 384 px (320 dpi)
- **RAM Asignada:** 2048 MB (2 GB)

### 3. Emulación Smart TV PWA en Chrome DevTools (`aperture_tvos`)
- **Modo:** Chrome DevTools Device Mode
- **Resolución Especificada:** `1920 x 1080` px (Fixed 1080p Landscape)
- **Device Pixel Ratio (DPR):** `1.0`
- **User Agent Configurado:** `Mozilla/5.0 (SMART-TV; Linux; Tizen 6.0) AppleWebKit/537.36 (KHTML, like Gecko) Version/6.0 TV Safari/537.36`

---

## Troubleshooting & Solución de Problemas Reales

1. **Problema:** En Chrome DevTools aparecían barras de desplazamiento vertical en resoluciones 1080p.  
   **Solución:** Se aplicó `overflow: hidden` en `web/index.html` y se encapsuló la vista raíz con la constante `AppTheme.safeZonePadding` (54px vertical, 96px horizontal).

2. **Problema:** Los botones interactivos en Smart TV no indicaban claramente qué elemento estaba enfocado con el control remoto / teclado D-pad.  
   **Solución:** Se diseñó el widget reutilizable `DpadFocusable`, el cual añade un borde de resplandor dorado (`#FFD700`) con `BoxShadow` y animación de escala `1.03` al recibir `FocusNode.hasFocus`.

3. **Problema:** En el emulador Wear OS circular, los textos en las esquinas quedaban cortados por los bordes redondos de la pantalla.  
   **Solución:** Se implementó un contenedor central de 384x384 envolviendo la aplicación en `ClipOval` y ajustando márgenes de seguridad concéntricos.
