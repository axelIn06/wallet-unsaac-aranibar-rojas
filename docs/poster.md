# Estructura del póster académico — Entregable E4

**Formato sugerido:** Vertical A1 (`594 × 841 mm`) o presentación horizontal 16:9 de alta resolución, paleta institucional UNSAAC (`#7A1F2B` guinda, `#F5EDEE` rosa suave, `#222222` texto).

---

## Encabezado
- **Institución:** Universidad Nacional de San Antonio Abad del Cusco — Escuela Profesional de Ingeniería Informática y de Sistemas.
- **Título:** **Wallet UNSAAC: Aplicación móvil multiplataforma para finanzas personales universitarias con arquitectura limpia, analítica visual y entrega lista para Google Play**
- **Autor:** Axel Barnaby Aranibar Rojas (Código 220547) · **Docente:** Mtro. Ing. Yover Collantes Valer · **Asignatura:** Desarrollo de Software II (`IF616BIN`, 2026-II).

## Bloque 1 — Problema y usuario objetivo
- **Problema:** Los estudiantes universitarios manejan becas, ingresos parciales y gastos diarios dispersos (alimentación, transporte, estudios, servicios) sin visibilidad oportuna de su saldo ni de sus categorías de mayor gasto.
- **Usuario:** Estudiantes de pregrado de la UNSAAC con teléfonos Android que requieren rapidez, privacidad de montos en espacios públicos y funcionamiento confiable aun con red intermitente.

## Bloque 2 — Solución implementada
- Registro y edición reactiva de movimientos con papelera y restauración lógica.
- Modo privacidad de montos, búsqueda y filtros instantáneos.
- Integración desacoplada de **Open-Meteo** (clima de Cusco con caché) y **ExchangeRate-API** (tipo de cambio USD/PEN/EUR).
- **Panel financiero** con filtros por tipo y fecha, gráfico circular por categoría, barras mensuales, línea de saldo acumulado, comparación mensual y exportación CSV segura.

## Bloque 3 — Arquitectura y seguridad
- **Capas:** `Presentation (Flutter + BLoC + GoRouter)` → `Domain (Entidades + DashboardCalculator)` → `Data (Firestore / InMemory + REST HTTP)`.
- **Seguridad:** aislamiento por `uid` en `firestore.rules`, validación estricta de esquema, secretos por `--dart-define`, escaneo limpio del historial Git y binario release ofuscado con símbolos separados.

## Bloque 4 — Evidencias de calidad y publicación
- `flutter analyze`: **0 observaciones**.
- **133 pruebas unitarias/widget** (`mocktail`, `bloc_test`) + **1 prueba de integración E2E** en Android + **84.9 % de cobertura**.
- Perfilado `--profile` en DevTools: **58 FPS promedio**, `BUILD` **0.09 ms**, `RepaintBoundary` y memoización validados.
- **AAB release firmado (`10.0.0+10`)**, flavors `dev`/`prod` y workflow CI en GitHub Actions.
- *(Incluir 4 capturas clave: Inicio, Panel con 3 gráficas, DevTools Performance y Launcher con `Wallet UNSAAC` prod/dev).*

## Bloque 5 — Acceso y código QR
- **Repositorio GitHub (QR principal):** `https://github.com/axelIn06/wallet-unsaac-aranibar-rojas/tree/sesion-10`
- **Pista de prueba interna (QR secundario):** enlace de participación de Google Play Console generado al publicar el AAB en la cuenta de prueba.
