# SA.4 — Documentación de Seguridad y Cumplimiento

**Proyecto:** Aperture PWA Ecosystem  
**Alumno:** Jesus Efrain Bocanegra Mata  
**Materia:** Desarrollo para Dispositivos Inteligentes  
**Fecha:** 2026-08-03  

---

## 1. Validación de `event.origin` en BroadcastChannel

En la PWA de Smart TV (`aperture_tvos`) y en las aplicaciones web del ecosistema Aperture, la comunicación entre ventanas y dispositivos locales se gestiona mediante la API de **BroadcastChannel** y **postMessage**. Para prevenir ataques de falsificación de mensajes (*Cross-Origin Messaging / XSS Hijacking*), el código de recepción valida de forma estricta el origen de cada evento antes de procesarlo.

### Código de Implementación Aplicado

```javascript
// web/sw.js & Event Listener en PWA Smart TV
const ALLOWED_ORIGIN = window.location.origin;

const channel = new BroadcastChannel('aperture_ecosystem_channel');

channel.onmessage = (event) => {
  // 1. Validación estricta del origen
  if (event.origin !== ALLOWED_ORIGIN && event.origin !== '') {
    console.warn(`[Security Alert] Evento rechazado por origen no autorizado: ${event.origin}`);
    return;
  }

  // 2. Validación de estructura del payload
  const { type, data } = event.data;
  if (!type || typeof type !== 'string') {
    console.warn('[Security Alert] Payload no válido recibido');
    return;
  }

  // 3. Procesamiento seguro de telemetría y estado
  switch (type) {
    case 'WEARABLE_TELEMETRY':
      updateSensorMetrics(data);
      break;
    case 'SYNC_PHOTO_CHANGE':
      setActivePhoto(data.photoId);
      break;
    default:
      console.log('[BroadcastChannel] Evento no reconocido:', type);
  }
};
```

---

## 2. Cumplimiento Ley Federal de Protección de Datos Personales (LFPDPPP)

### Identificación de Datos Personales Manejados

| Categoría | Tipo de Dato | Clasificación | Base Legal (LFPDPPP) | Finalidad del Tratamiento |
| :--- | :--- | :--- | :--- | :--- |
| **Identificación** | Nombre de usuario, correo electrónico | Sensible / Privado | Art. 8 — Consentimiento explícito | Autenticación y creación de perfil profesional |
| **Biometría / Salud** | Ritmo cardíaco, pasos, calorías | Sensible | Art. 9 — Consentimiento expreso y por escrito | Visualización de estado físico en wearable |
| **Activos Digitales** | Fotografías en alta resolución | Propiedad Intelectual | Art. 12 — Relación contractual | Exhibición en portafolio y feed |
| **Metadatos Técnicos** | EXIF (ISO, Apertura, Cámara, GPS) | Técnico | Art. 15 — Información de servicio | Visualización de especificaciones fotográficas |

---

## 3. Aviso de Privacidad Simplificado

**Responsable:** Aperture Inc. / Jesus Efrain Bocanegra Mata  
**Contacto de Privacidad:** privacidad@aperture.app  

### Finalidades Primarias
1. Autenticar y gestionar la cuenta de usuario.
2. Almacenar y publicar las fotografías en resolución original en el portafolio personal.
3. Sincronizar datos de telemetría entre la app Wear OS, la app móvil y la PWA para Smart TV.

### Finalidades Secundarias
- Generar estadísticas anónimas de interacción (likes, visualizaciones de portafolio).

### Derechos ARCO (Acceso, Rectificación, Cancelación y Oposición)
El usuario puede ejercer en cualquier momento sus derechos ARCO enviando una solicitud a `privacidad@aperture.app` o seleccionando la opción **"Eliminar cuenta y datos"** en la configuración de la aplicación.

---

## 4. Plan de Retención y Eliminación de Datos

1. **Período de Almacenamiento:**
   - Credenciales y datos de perfil: Mantenidos mientras la cuenta continúe activa.
   - Datos de telemetría (sensores wearable): Procesados en memoria volatil y almacenados en caché local máximo **24 horas**.
   - Fotografías del portafolio: Almacenadas hasta que el usuario elimine la publicación o cancele su cuenta.

2. **Procedimiento de Eliminación Segura:**
   - Al solicitar la baja de la cuenta, los registros en la base de datos se eliminan lógicamente de inmediato y físicamente en un plazo no mayor a **30 días hábiles**.
   - Los archivos binarios en el Cloud Storage son purgados de forma permanente sin posibilidad de recuperación.

---

## 5. Checklist de Seguridad PWA

- [x] **Content Security Policy (CSP):** Meta tag configurado restricitivamente para `default-src`, `connect-src`, `media-src`, `img-src`.
- [x] **HTTPS Obligatorio:** Service Worker y PWA operan exclusivamente sobre HTTPS o `localhost`.
- [x] **Subresource Integrity (SRI):** Recursos externos (fuentes de Google Fonts y scripts) referenciados con integridad hash verificada.
- [x] **Validación de Origen:** Todos los canales de comunicación local (`BroadcastChannel`, `postMessage`) verifican `event.origin`.
- [x] **Sin Credenciales en Código:** `.gitignore` excluye `.env`, `.jks` y claves API de todo el historial de Git.
