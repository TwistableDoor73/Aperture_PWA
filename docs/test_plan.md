# SA.5 — Plan y Reporte de Pruebas

**Proyecto:** Aperture PWA Ecosystem  
**Alumno:** Jesus Efrain Bocanegra Mata  
**Materia:** Desarrollo para Dispositivos Inteligentes  
**Fecha:** 2026-08-03  

---

## Matriz de Casos de Prueba (10 Casos)

| ID | Componente | Descripción de la Prueba | Pasos de Ejecución | Resultado Esperado | Estado |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **TC-01** | Wearable | Compilación en Emulador Wear OS | Compilar `aperture_wearable` en Wear OS 384x384 | La aplicación arranca sin errores de renderizado | **PASÓ** |
| **TC-02** | Wearable | Generación de Datos de Sensor (P2.6) | Iniciar simulación con botón Play/Pause | Se generan ritmo cardíaco, pasos y calorías cada 1 segundo | **PASÓ** |
| **TC-03** | Wearable | Tarjeta de Presentación QR | Deslizar hacia abajo o presionar botón QR | Muestra código QR púrpura con ícono móvil en el centro | **PASÓ** |
| **TC-04** | Smart TV | Configuración PWA y Service Worker | Cargar la app en navegador y revisar DevTools | `manifest.json` y `sw.js` activos con estrategia Cache-First | **PASÓ** |
| **TC-05** | Smart TV | Navegación D-pad Teclado (P3.1) | Usar flechas `ArrowUp/Down/Left/Right` en grid | El foco se mueve visiblemente con borde dorado resplandeciente | **PASÓ** |
| **TC-06** | Smart TV | Lógica de Límites de Grid (P3.2) | Presionar flecha izquierda en el borde izquierdo | El foco no se rompe ni se sale de pantalla | **PASÓ** |
| **TC-07** | Smart TV | Selección e Intercambio de Fondo (P3.3) | Presionar `Enter/OK` en una tarjeta de foto | Actualiza el recurso multimedia de fondo en alta resolución | **PASÓ** |
| **TC-08** | Smart TV | Modo Galería Infinita | Navegar a /gallery | Inicia carrusel automático de fotos cada 5s con reloj 9:41 AM | **PASÓ** |
| **TC-09** | PWA | Prueba Modo Offline | Desactivar la conexión de red en Chrome | La app carga la estructura e imágenes desde la caché local | **PASÓ** |
| **TC-10** | Ecosistema | Sincronización Multi-dispositivo | Cambiar foto activa en PWA o enviar NOTIFY wearable | La TV actualiza la métrica/foto sincronizada en menos de 2 segundos | **PASÓ** |

---

## Firma y Conformidad

**Nombre del Alumno:** Jesus Efrain Bocanegra Mata  
**Matricula:** Evaluacion II - Dispositivos Inteligentes  
**Fecha:** 16 de Junio de 2026 / 3 de Agosto de 2026  
**Firma:** *Jesus Efrain Bocanegra Mata*  
