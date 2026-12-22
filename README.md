# Wallet UNSAAC · Sesión 10 · Publicación en Google Play y cierre (E4)

[Informe LaTeX, PDF y capturas](informe/sesion-10/) · [Registros de verificación](evidencias/sesion-10/) · [Guía de publicación](docs/publicacion.md) · [Checklist E4](docs/checklist_publicacion.md) · [Manual de usuario](docs/manual_usuario.md) · [Manual técnico](docs/manual_tecnico.md) · [Guion de video](docs/guion_video.md) · [Póster](docs/poster.md) · [Política de privacidad](docs/politica_privacidad.md).

La Sesión 10 cierra la Unidad Didáctica II y consolida el entregable integrador **E4** (`version: 10.0.0+10`, `applicationId: pe.edu.unsaac.wallet_unsaac`, `targetSdkVersion: 36`) con firma criptográfica de release, compilación ofuscada del **Android App Bundle (AAB)**, flavors aislados `dev`/`prod`, flujo de integración continua en GitHub Actions, activos gráficos para Google Play Console y documentación completa para la sustentación final.

### Firma release, AAB y comandos reproducibles

```bash
# 1. Calidad previa a publicación
flutter analyze --no-pub
flutter test --no-pub
python3 tool/secret_scan.py

# 2. Compilar AAB firmado y ofuscado (flavor prod, requiere android/key.properties local)
flutter build appbundle --release \
  --flavor prod \
  --obfuscate \
  --split-debug-info=build/symbols

# 3. Verificar firma criptográfica del AAB y APK
jarsigner -verify -certs build/app/outputs/bundle/prodRelease/app-prod-release.aab
apksigner verify --print-certs build/app/outputs/flutter-apk/app-prod-release.apk

# 4. Compilar flavor dev aislado (applicationId: pe.edu.unsaac.wallet_unsaac.dev)
flutter build apk --release --flavor dev
```

- **Artefactos verificados localmente (fuera de Git):**
  - `build/app/outputs/bundle/prodRelease/app-prod-release.aab` (44 MB, `jar verified.`, firmado con certificado RSA 2048 `CN=Axel Barnaby Aranibar Rojas, OU=EPIIS, O=UNSAAC, L=Cusco, ST=Cusco, C=PE`).
  - `build/app/outputs/flutter-apk/app-prod-release.apk` (53.1 MB, `versionCode=10`, `versionName=10.0.0`, `targetSdkVersion=36`).
  - `build/app/outputs/flutter-apk/app-dev-release.apk` (56.8 MB, `pe.edu.unsaac.wallet_unsaac.dev`, `versionName=10.0.0-dev`).
  - `build/symbols/` (`arm`, `arm64`, `x64`, excluidos de Git).
- **Activos listos para Google Play Console:** [`store_assets/icon_512x512.png`](store_assets/icon_512x512.png), [`store_assets/feature_graphic_1024x500.png`](store_assets/feature_graphic_1024x500.png), [`docs/politica_privacidad.md`](docs/politica_privacidad.md) y capturas reales en [`informe/sesion-10/evidencias/`](informe/sesion-10/evidencias/).

### Retos de ampliación y CI/CD

1. **Reto 1 — Publicación pública controlada:** flujo documentado de pista interna → prueba cerrada → producción y tiempos de revisión en [`docs/publicacion.md`](docs/publicacion.md).
2. **Reto 2 — Integración continua:** workflow [`.github/workflows/ci_release.yml`](.github/workflows/ci_release.yml) con `flutter analyze`, `flutter test --coverage`, `secret_scan.py`, compilación del AAB ofuscado y carga de artefactos/símbolos mediante `KEYSTORE_BASE64` y `KEY_PROPERTIES`.
3. **Reto 3 — Flavors `dev` y `prod`:** configurados en `android/app/build.gradle.kts` con `applicationIdSuffix = ".dev"` e instalados simultáneamente en `emulator-5554` sin mezclar datos.

### Checklist de publicación y brechas

- [x] `versionCode` incrementado (`10.0.0+10`), keystore RSA 2048 generado, `android/key.properties` fuera de Git (`0` secretos en escaneo).
- [x] AAB y APKs (`prod`/`dev`) compilados, firmados, ofuscados y verificados en el emulador Android (`133` pruebas en verde, `flutter analyze` limpio).
- [x] Manual de usuario, manual técnico, guion de video (3–5 min), póster académico, política de privacidad y preparación de sustentación (7 preguntas).
- [ ] **Paso manual en Google Play Console:** creación de ficha y subida del `app-prod-release.aab` a la **Pista de prueba interna** usando la cuenta de desarrollador del docente o del estudiante (ver guía paso a paso en [`docs/publicacion.md`](docs/publicacion.md) y [`docs/checklist_publicacion.md`](docs/checklist_publicacion.md)).

---

# Wallet UNSAAC · Sesión 09 · Pruebas, rendimiento y seguridad (D5)

[Informe LaTeX, PDF y capturas](informe/sesion-09/) · [Registros de verificación](evidencias/sesion-09/) · [Informe de rendimiento](docs/informe_rendimiento.md) · [Reporte de cobertura](docs/cobertura.md) · [Auditoría de seguridad](docs/seguridad.md).

Sobre la base de la Sesión 8, la Sesión 9 fortalece la calidad del producto (`version: 9.0.0+9`) mediante una pirámide de pruebas completa con `mocktail 1.0.5`, `bloc_test 10.0.0` e `integration_test`, medición de cobertura de líneas, perfilado real en modo `--profile` con Flutter DevTools, optimizaciones basadas en mediciones, compilación ofuscada y auditoría de reglas y secretos.

### Pirámide de pruebas y resultados

| Nivel | Archivos principales | Cantidad | Verificación |
| --- | --- | ---: | --- |
| Pruebas unitarias y de BLoC (`mocktail` + `bloc_test`) | `test/mocktail_auth_bloc_test.dart`, `test/mocktail_weather_bloc_test.dart`, `test/dashboard_edge_test.dart`, `test/weather_failure_messages_test.dart`, `test/dashboard_benchmark_test.dart` + base S8 | **133** | `+133: All tests passed!` |
| Prueba de integración E2E (dispositivo/emulador) | `integration_test/app_test.dart` | **1** | Aprobada en `emulator-5554` (`Medium_Phone_API_36.1`) |
| Reglas de Firestore automatizadas (Reto 1) | `rules_test/firestore.rules.test.mjs` (`@firebase/rules-unit-testing`) y `tool/test_firestore_rules.py` | **4 suites / 18 aserciones** | Lectura propia, aislamiento entre usuarios, anónimo y datos inválidos |
| Análisis estático | `flutter analyze --no-pub` | — | `No issues found!` |

### Cobertura y comandos reproducibles

```bash
flutter analyze --no-pub
flutter test --no-pub --coverage
python3 tool/coverage_summary.py coverage/lcov.info
flutter test integration_test/app_test.dart -d emulator-5554
python3 tool/secret_scan.py
# Alternativa con gitleaks:
# gitleaks detect --source . --verbose
# Reglas automatizadas con emulador de Firestore (Reto 1):
# cd rules_test && npm install && npm run test:emulators
```

- **Cobertura total:** **1 756 / 2 069 líneas (84.9 %)** en 52 archivos (`dashboard_data.dart` 99.2 %, `weather_failure.dart` 100 %, `wallet_router.dart` 95.3 %, `auth_bloc.dart` 92.7 %). Ver detalle y exclusiones justificadas en [`docs/cobertura.md`](docs/cobertura.md).

### Rendimiento, benchmark y optimizaciones

- **Perfilado `--profile` (`Medium_Phone_API_36.1`, Impeller OpenGLES):** Flutter DevTools registra **58 FPS promedio**; el hilo UI promedia **1.21 ms** (`BUILD` **0.09 ms**, `LAYOUT` **0.07 ms**, `PAINT` **0.20 ms**); el desplazamiento sobre gráficas con `RepaintBoundary` promedia **1.6 ms Raster / 0.5 ms UI**.
- **Optimización aplicada:** memoización de `DashboardCalculator.build` por `(summary, filter)` en `_DashboardPageState`, preservando `RepaintBoundary` en las tres gráficas.
- **Benchmark Reto 2 (`test/dashboard_benchmark_test.dart`):**
  - `1 000` movimientos: síncrono **2.845 ms** vs `compute` **13.086 ms** (no conviene `compute`).
  - `10 000` movimientos: síncrono **11.585 ms** vs `compute` **11.102 ms** (umbral de equilibrio).
- Detalle completo en [`docs/informe_rendimiento.md`](docs/informe_rendimiento.md).

### Seguridad, ofuscación y hallazgos de revisión por pares

- **Ofuscación verificada:** `flutter build apk --release --obfuscate --split-debug-info=build/symbols` generó `app-release.apk` (53.1 MB) y símbolos `arm`, `arm64` y `x64` excluidos de Git.
- **Escaneo de secretos (Reto 3):** `python3 tool/secret_scan.py` reportó **0 archivos sensibles** y **0 secretos expuestos** en el árbol actual y en todo el historial Git.
- **Hallazgos priorizados corregidos (revisión por pares):** (P1) endurecimiento explícito de `.gitignore` para `android/keystore/`, `android/key.properties` y `build/symbols/`; (P2) incorporación de `Key` estables (`login_email`, `login_password`, `login_submit`) en `AuthForm`; (P3) memoización del cálculo del Panel en `_DashboardPageState`. Ver [`docs/seguridad.md`](docs/seguridad.md).

---

# Wallet UNSAAC · Sesión 08 · Panel, gráficas y avance del proyecto (D4 / E3)

[Informe LaTeX, PDF y capturas](informe/sesion-08/) · [Registros de verificación](evidencias/sesion-08/).

Sobre la base de la Sesión 7 (CRUD reactivo + APIs REST de clima y tipo de cambio), la Sesión 8 añade la pestaña **Panel** (`/dashboard`) en el `StatefulShellRoute` con indicadores financieros, filtros por tipo y rango de fechas, y tres visualizaciones construidas con `fl_chart 1.3.2` a partir del mismo `MovementsBloc` sin duplicar la fuente de datos.

### Cálculo en el dominio y filtros

Toda la agregación vive en `lib/features/dashboard/domain/entities/dashboard_data.dart` (`DashboardCalculator`), sin importar `flutter/material.dart`, `fl_chart` ni Firestore:

1. **Filtrar antes de agregar:** `DashboardFilter` (`type`, `from`, `to`) filtra `WalletSummary.movements` antes de sumar ingresos, egresos y saldo, garantizando coherencia entre indicadores, contador y gráficas.
2. **Agregaciones y orden:** `byCategory` ordena categorías de mayor a menor monto; `byMonth` agrupa por año-mes en orden cronológico; `dailyBalances` (Reto 1) calcula el saldo acumulado diario; y `expenseComparison` (Reto 2) calcula la variación porcentual de egresos entre los dos últimos meses evitando la división por cero (`changePercent == null` si el mes anterior tuvo egresos iguales a cero).
3. **Exportación CSV segura (Reto 3):** `DashboardCsvExporter.toCsv` genera `categoria,movimientos,total_soles` y lo copia al portapapeles sin incluir datos personales (correo, UID, tokens ni descripciones privadas).

### Decisiones de diseño de gráficas

- **Gráfico circular (`PieChart`):** muestra participación porcentual por categoría con paleta Material 3 y oculta etiquetas en sectores menores al 8 % para evitar solapamientos; la leyenda lista todas las categorías y montos.
- **Gráfico de barras (`BarChart`):** compara ingresos y egresos por mes con eje Y desde cero, margen superior del 25 % (`maxY * 1.25`), etiquetas abreviadas (`nov 26`, `dic 26`) y grilla horizontal suave.
- **Gráfico de líneas (`LineChart`, Reto 1):** muestra la evolución diaria del saldo acumulado con área sombreada y estado vacío explícito (`No hay datos para estos filtros.`).

### Rendimiento y pruebas

- Cada gráfica recibe `DashboardData` ya agregado (no listas crudas) y está envuelta en `RepaintBoundary` para aislar su repintado. El cálculo ocurre únicamente cuando cambia `WalletSummary` o `DashboardFilter`. Siguiendo la regla de medir antes de optimizar, para conjuntos mayores se perfilará con `flutter run --profile` en DevTools antes de introducir `Isolate` o memoización adicional.
- **Verificación:** `flutter analyze --no-pub` sin observaciones y **118 pruebas aprobadas** (`test/dashboard_calculator_test.dart` y `test/dashboard_page_test.dart` incluidos).

### Avance E3 (50 % del proyecto integrador), brechas y plan de cierre

- **Demo de 5 minutos:** (1) Problema y usuario — 30 s; (2) Flujo en vivo: acceso, alta de movimiento, clima/tipo de cambio y pestaña Panel con filtros y exportación CSV — 2 min; (3) Arquitectura por capas, Firestore, APIs REST y `fl_chart` — 1 min; (4) Evidencias de 118 pruebas y reglas de seguridad — 45 s; (5) Brechas y plan de cierre — 45 s.
- **Brechas y plan de cierre:** despliegue de reglas e índices en proyecto Firebase de producción (S9), perfilado de rendimiento con grandes volúmenes en `--profile` (S9) y pruebas de integración de extremo a extremo previas a la entrega final.

---

# Wallet UNSAAC · Sesión 07 · APIs REST y manejo de errores (D4)

[Informe LaTeX, PDF y capturas](informe/sesion-07/) · [Registros de verificación](evidencias/sesion-07/).

Wallet UNSAAC integra fuentes REST externas sin acoplarlas al dominio financiero ni a Cloud Firestore. El panel principal mantiene el saldo, los movimientos y el CRUD intactos, e incorpora dos tarjetas independientes: el clima actual de Cusco (**Open-Meteo**) y el tipo de cambio referencial USD a PEN y EUR (**ExchangeRate-API Open Access**).

### Fuentes REST, origen y licencias

- **Clima (Open-Meteo):** `https://api.open-meteo.com/v1/forecast?latitude=-13.5318&longitude=-71.9675&current=temperature_2m,relative_humidity_2m,wind_speed_10m,weather_code&timezone=America/Lima`. Servicio público sin clave bajo licencia CC BY 4.0 para uso no comercial ([open-meteo.com/en/docs](https://open-meteo.com/en/docs)).
- **Tipo de cambio (Reto 1 — ExchangeRate-API Open Access):** `https://open.er-api.com/v6/latest/USD`. Servicio público sin clave con atribución *Rates By Exchange Rate API* ([exchangerate-api.com/docs/free](https://www.exchangerate-api.com/docs/free)).

### Taxonomía de errores y política de reintentos

| Motivo (`WeatherFailureReason`) | Origen técnico | ¿Reintenta? | Mensaje mostrado al usuario |
|---|---|---|---|
| `network` | `SocketException`, `http.ClientException` | Sí (1 intento, 400 ms) | Sin conexión. Revisa tu red e inténtalo de nuevo. |
| `timeout` | `TimeoutException` (8 s) | Sí (1 intento, 400 ms) | El servicio tardó demasiado. Inténtalo de nuevo. |
| `unauthorized` | HTTP 401 / 403 | No | El servicio rechazó la credencial de acceso. |
| `notFound` | HTTP 404 | No | No se encontró el recurso solicitado. |
| `server` | HTTP 500+ | Sí (1 intento, 400 ms) | El servicio externo no está disponible en este momento. |
| `invalidResponse` | `FormatException` o JSON incompleto | No | La respuesta del servicio no tiene el formato esperado. |
| `unknown` | Otros códigos HTTP | No | Ocurrió un error inesperado. |

La política de reintentos es **acotada y selectiva**: 1 reintento automático con retraso de `400 ms` únicamente para fallos transitorios (`network`, `timeout`, `server`), y botón manual **«Reintentar»** en la interfaz.

### Configuración con `--dart-define` y gestión de claves (Reto 3)

Las URLs base y claves opcionales se inyectan exclusivamente en tiempo de compilación mediante `String.fromEnvironment` en `lib/core/config/api_config.dart`:

```sh
# Ejecución estándar contra Open-Meteo
flutter run --dart-define=OPEN_METEO_BASE_URL=https://api.open-meteo.com

# Prueba de servidor apagado o host inválido
flutter run --dart-define=OPEN_METEO_BASE_URL=https://host-invalido.example

# Inyección de clave Bearer (nunca en el código ni en Git)
flutter run --dart-define=OPEN_METEO_API_KEY=... --dart-define=EXCHANGE_RATE_API_KEY=...
```

Si existe una clave no vacía, el repositorio añade `Authorization: Bearer <clave>`. Las claves nunca se versionan, no se escriben en logs y no se guardan en `SharedPreferences` (la caché del Reto 2 solo persiste campos públicos del clima). En producción se restringen por dominio/app y se rotan inmediatamente ante cualquier exposición (OWASP).

### Evidencia de servidor apagado y desacoplamiento

Cuando se desactiva la red en el emulador Android o se apunta a un host inválido, `WeatherBloc` emite `WeatherFailure` conservando la última lectura válida desde `SharedPrefsWeatherCache` con la etiqueta **«Desactualizado»** y el botón **«Reintentar»**. La billetera no se bloquea porque `MovementsBloc` (Firestore / repositorio financiero) y `WeatherBloc` / `ExchangeRateBloc` poseen contratos, repositorios y estados completamente separados en el árbol de widgets.

### Lista de verificación de D4

- [x] Servicio externo integrado (Open-Meteo + ExchangeRate-API).
- [x] JSON validado y transformado a entidades de dominio (`Weather`, `ExchangeRate`).
- [x] Estados de carga, éxito, error y caché desactualizado en la UI.
- [x] Reintento automático acotado (1 intento para red/timeout/5xx) y reintento manual.
- [x] URLs y claves gestionadas con `--dart-define` y cabecera `Authorization: Bearer`.
- [x] Servidor apagado / sin red probado y documentado en emulador Android.
- [x] Firestore y APIs REST desacoplados en capas independientes.
- [x] Pruebas con `MockClient`, `bloc_test` y pruebas de widgets.
- [x] `flutter analyze --no-pub` sin observaciones y **104 pruebas aprobadas**.
- [x] README, capturas reales en emulador e informe LaTeX/PDF completos.

---

# Wallet UNSAAC · Sesión 06 · CRUD reactivo y estados de interfaz

[Informe LaTeX, PDF y capturas](informe/sesion-06/) · [Registros de verificación](evidencias/sesion-06/).

Wallet UNSAAC permite registrar ingresos y egresos, corregirlos y enviarlos a una papelera por usuario. El formulario valida título, categoría e importe antes de emitir el evento. El saldo se calcula en céntimos en el dominio. La lista escucha los cambios del repositorio y conserva la identidad de cada fila incluso después de una restauración. La práctica incluye tres ampliaciones y pruebas que recorren los controles de la interfaz.

- **CRUD por usuario**. Alta y edición con formulario. Baja con confirmación y restauración por ID.
- **Estados y saldo**. Carga, datos, vacío y error. El saldo se calcula en WalletSummary.
- **Lista y respuesta visual**. Construcción diferida, claves por ID, indicador de guardado y reversión.
- **Pruebas y seguridad**. Análisis limpio, 86 pruebas Flutter y 18 controles de reglas en emulador.

Flutter 3.41.6, Dart 3.11.4, flutter_bloc y cloud_firestore 7.1.0. Android ejecutó la aplicación con Authentication y Firestore configurados para los emuladores locales del proyecto demo-wallet-unsaac. Las capturas provienen de widgets de la aplicación con datos de prueba reproducibles.

**Reto 1 — Alta optimista y reversión**. El formulario admite monto decimal con punto o coma. Al guardar, el bloc añade la fila por ID, marca isSaving y confirma el resultado del repositorio. Un fallo reconstruye el resumen anterior y activa el aviso de error. La prueba del bloc fuerza un fallo al guardar un ID nuevo y compara el estado provisional y el resumen recuperado. La prueba de widget envía primero el formulario vacío y luego registra un egreso de S/ 12,50.

**Reto 2 — Búsqueda y filtro**. La pantalla normaliza el texto y filtra las filas antes de construirlas con SliverList.builder. Cada fila utiliza el ID como clave estable. Esta búsqueda local no requiere un índice adicional en Firestore. La consulta internet deja un solo movimiento en el conjunto de prueba. Una consulta sin coincidencias muestra el estado vacío. Las pruebas del bloc comprueban que seleccionar un tipo conserva el resumen y el saldo.

**Reto 3 — Papelera y restauración**. La papelera escucha al repositorio. Restaurar envía MovementRestored con el ID original. El documento vuelve al historial y desaparece de la papelera. La prueba de widget confirma la baja de Plan de internet, abre la papelera, toca Restaurar y localiza la fila recuperada por su clave tx-001. El verificador de reglas comprueba que otra cuenta no puede modificar ese documento.

### Reglas de Firestore
Las operaciones se ejecutaron en los emuladores oficiales sobre `users/{uid}/transactions/{txId}`. A y B pueden gestionar sus movimientos. Las escrituras con tipo desconocido, monto negativo o autor modificado se deniegan. [Registro completo](evidencias/sesion-06/rules.txt).

![Verificación de reglas](informe/sesion-05/evidencias/reglas.png)

# Wallet UNSAAC · Sesión 05 · Datos por usuario con Cloud Firestore

[Informe LaTeX, PDF y capturas](informe/sesion-05/) · [Registros de verificación](evidencias/sesion-05/).

La sesión introduce una colección de movimientos para cada cuenta. La aplicación obtiene el UID de Firebase Authentication al construir el repositorio y utiliza el identificador del documento como identidad del movimiento. Un libro reactivo permite consultar todos los activos o elegir un mes. La interfaz muestra espera, datos, ausencia de resultados y error. La papelera conserva los movimientos retirados y permite reconstruirlos con su ID original. La verificación combina pruebas del modelo con solicitudes de dos cuentas independientes al emulador oficial. Se comprobó que cada titular puede operar sobre sus datos y que el servidor rechaza lecturas cruzadas, montos negativos y alteraciones de autoría.

- **Modelo**. title, category y type son cadenas; amount es numérico positivo y date es Timestamp. El ID pertenece al documento.
- **Caché**. El SDK Android conserva lecturas en caché. Una escritura local pendiente puede revertirse si el servidor la rechaza.
- **Aislamiento**. A y B leen sus propios documentos; se deniega el acceso cruzado y anónimo.
- **Publicación**. Reglas e índices incluidos. Pruebas de reglas ejecutadas en el emulador. El despliegue en un proyecto personal sigue pendiente.

Flutter 3.41.6, cloud_firestore 7.1.0, Firebase Authentication y Firestore Emulator. Proyecto de pruebas demo-wallet-unsaac. Las pruebas de permisos utilizan tokens de usuarios del emulador.

**Reto 1 — Consulta mensual**. watchMonth filtra deletedAt nulo y aplica dos condiciones sobre date. firestore.indexes.json declara deletedAt ascendente y date descendente. Una prueba usa diciembre y el primero de enero para comprobar tanto el cambio de año como el orden.

**Reto 2 — Borrado lógico**. watchSummary consulta activos y watchTrash devuelve los retirados. La ruta de papelera muestra su identificador. La prueba comprueba la transición de un elemento a cero y encuentra después el mismo ID en la papelera.

**Reto 3 — Auditoría de escrituras**. El repositorio usa marcas del servidor y las reglas comprueban campos permitidos, tipos y propietario. El emulador denegó modificar createdBy y createdAt, y aceptó la baja lógica y la restauración por el titular.

# Wallet UNSAAC · Sesión 04 · Navegación protegida con GoRouter

[Informe LaTeX, PDF y capturas](informe/sesion-04/) · [Registros de verificación](evidencias/sesion-04/).

La billetera conserva la autenticación de la sesión anterior y decide qué pantalla mostrar a partir de la URL y del usuario activo. Un enlace externo puede abrir el detalle de un movimiento. El mismo destino conduce al acceso cuando todavía no existe una sesión. Los formularios mantienen los datos durante una operación de autenticación pendiente. Inicio, perfil y ajustes conservan sus propias pilas de navegación. La matriz de pruebas cubre accesos públicos y privados, parámetros inexistentes y pérdida de identidad durante la navegación. La comprobación de la rama de ajustes vuelve a la pestaña después de visitar el perfil para verificar que conserva la sección seleccionada.

- **Acceso público**. Login y registro disponibles sin sesión; con identidad conducen a Inicio.
- **Acceso privado**. Inicio, perfil, ajustes y detalle requieren identidad.
- **Ruta desconocida**. Página de error con retorno al inicio.
- **Persistencia**. La identidad la restaura el SDK verificado en la sesión 03.

Flutter 3.41.6 y Dart 3.11.4. GoRouter 17.5.0 es compatible con el SDK instalado. La serie 18 indicada en la guía requiere Dart 3.12.

**Reto 1 — Enlace profundo**. El destino /movement/:id busca el documento por ID y permite volver a la pantalla anterior. El enlace de prueba es wallet://app/movement/tx-001. La suite abre la URL con y sin sesión y comprueba el título del movimiento.

**Reto 2 — Sesión expirada**. El guardián devuelve /login para una ruta privada sin identidad. Firebase administra los tokens. El cliente conserva únicamente los datos de presentación. Una prueba abre el perfil, emite la pérdida de sesión y comprueba el destino y el aviso. Otra confirma la salida voluntaria.

**Reto 3 — Ajustes con parámetros**. goNamed abre /settings/apariencia. El parámetro desconocido se representa mediante un mensaje explícito. Las pruebas vuelven a Ajustes después de visitar Perfil y comprueban la ruta conservada y el caso inválido.

# Wallet UNSAAC · Sesión 3

**Avance de D2.** Registro, acceso, cierre y restauración de sesión con Firebase Authentication, más recuperación de contraseña, edición del nombre y expiración. La billetera conserva las funciones de la sesión 2. Autor del entregable: Axel Barnaby Aranibar Rojas, código 220547. [Informe de la sesión 3 y capturas](informe/sesion-03/).

## Ejecutar en Android Studio

Abrir la carpeta que contiene este README y arrancar un AVD Android. El equipo de verificación utilizó Flutter 3.41.6, Dart 3.11.4 y Medium Phone API 36.1. El archivo de bloqueo fija firebase_auth 7.0.1 y firebase_core 5.1.0. Desde la terminal del proyecto:

```sh
flutter pub get
flutter analyze
flutter test
flutter devices
```

### Con el SDK y Firebase Authentication Emulator

Este es el entorno utilizado para las evidencias en Android. Instalar la CLI oficial con `npm install -g firebase-tools` si aún no está disponible. Abrir dos terminales en la raíz del proyecto:

```sh
# Terminal 1
firebase emulators:start --only auth --project demo-wallet-unsaac
```

```sh
# Terminal 2, con el AVD en ejecución
flutter run -d emulator-5554 --dart-define=AUTH_EMULATOR=true
```

Crear una cuenta ficticia desde **Registrarme**. El servidor de pruebas queda en el puerto 9099 de la máquina y el SDK de Android accede mediante 10.0.2.2. La excepción de tráfico HTTP se limita a esa dirección y a compilaciones de depuración. La modalidad emulada utiliza el proveedor de correo/contraseña del SDK; las solicitudes de recuperación quedan en el emulador. Para comprobar la persistencia, mantener el servidor encendido, cerrar el proceso Android y abrir la app desde el lanzador. El SDK restaura el usuario. Reiniciar el servidor sin exportar sus datos elimina las cuentas de prueba.

### Demostración solo en memoria

`flutter run` con la plantilla de opciones vacía abre el modo de práctica. Se puede registrar una cuenta temporal o usar la cuenta **ficticia pública de la guía**, `estudiante@unsaac.edu.pe` / `wallet123`. Las cuentas y la sesión desaparecen al terminar el proceso; la recuperación devuelve el mensaje genérico. Los datos introducidos no se escriben en disco. Usar únicamente datos de demostración en esta modalidad.

### Con un proyecto personal de Firebase

1. Iniciar sesión en Firebase CLI con `firebase login`. Identificar el proyecto del curso con `firebase projects:list`.
2. En Firebase Console → Authentication → Sign-in method, habilitar **Correo electrónico/contraseña** y guardar. El repositorio incluye la configuración del emulador. La habilitación en un proyecto personal queda a cargo de su titular.
3. Ejecutar `dart pub global activate flutterfire_cli` y luego `dart pub global run flutterfire_cli:flutterfire configure --project=ID_DEL_PROYECTO --platforms=android`. Verificar el paquete `pe.edu.unsaac.wallet_unsaac`. Las opciones de FlutterFire se generan localmente en `lib/firebase_options.dart`.
4. Ejecutar `flutter run` sin la variable del emulador. Registrar una cuenta de prueba y verificarla en **Authentication → Users**. La aplicación solo muestra «Práctica en memoria» cuando usa el repositorio local.
5. Conservar la plantilla pública en el repositorio. Revisar el diff antes de publicar opciones de un proyecto personal. Los archivos de servicio, claves de firma y google-services.json están excluidos.

[Documentación oficial de FlutterFire](https://firebase.google.com/docs/flutter/setup) · [Authentication en Flutter](https://firebase.google.com/docs/auth/flutter/start).

## Flujo de sesión

| Capa | Responsabilidad |
|---|---|
| `lib/features/auth/domain/` | AuthUser con igualdad por valor, contrato AuthRepository, motivos y mensajes de error |
| `lib/features/auth/data/` | Adaptador de Firebase y repositorio de simulación; traducción de errores |
| `lib/features/auth/presentation/` | AuthBloc, estados y eventos, AuthGate, formulario compartido, validadores y menú de cuenta |
| `lib/app.dart` | Inyección de repositorios y creación de una billetera en memoria por sesión autenticada |
| `lib/main.dart` | Selección de SDK emulado, SDK con opciones reales o simulación local |

AuthStarted escucha authStateChanges, incluida la emisión inicial. AuthGate mantiene el formulario mientras una operación espera respuesta. El botón se deshabilita durante el envío. Al recibir una identidad, la app monta la billetera. La confirmación «Salir» provoca el cierre voluntario. Al volver del segundo plano, se recarga el usuario del SDK. Una identidad inválida o deshabilitada sale de la billetera. Un error de red conserva al usuario y muestra el motivo.

**Reto 1.** Recuperar utiliza la misma confirmación para direcciones existentes y ausentes. Firebase gestiona el envío. Un fallo operativo de red permite reintentar.
**Reto 2.** El nombre se recorta y se rechaza si queda vacío. La cuenta conserva su UID y correo. El encabezado usa el nombre y una inicial.
**Reto 3.** Se distingue el cierre solicitado de la pérdida externa de la sesión. El aviso por expiración incluye «Volver a iniciar sesión». El SDK administra los tokens. Los estados de presentación contienen únicamente la identidad y un mensaje opcional.

## Mensajes por código del SDK

| Código | Respuesta de la aplicación |
|---|---|
| wrong-password, invalid-credential, invalid-login-credentials, user-not-found en acceso | Correo o contraseña incorrectos. |
| invalid-email | Ingresa un correo válido. |
| weak-password | Usa al menos 6 caracteres. |
| email-already-in-use al registrar | El correo ya está registrado. |
| user-disabled en acceso | La cuenta está deshabilitada. |
| network-request-failed | Revisa tu conexión e inténtalo de nuevo. |
| too-many-requests | Demasiados intentos. Inténtalo más tarde. |
| operation-not-allowed | El proveedor de acceso no está habilitado. |
| Otros códigos | No se pudo completar la operación. |

## Pruebas y lista de verificación de D2 parcial

| Grupo | Evidencia |
|---|---|
| 17 pruebas de AuthBloc | Estado inicial, restauración, registro, acceso, credenciales inválidas, recuperación, nombre, cierre normal/fallido, expiración y reanudación sin red |
| 13 de validación y traducción | Formato, mínimo de seis caracteres, confirmación, códigos conocidos y desconocidos |
| 5 de widgets de autenticación | Formularios, errores, registro, acceso, recuperación y acción tras expiración |
| 36 heredadas | Billetera, movimientos, filtros, tema y privacidad, con usuario inyectado en las pruebas de interfaz |

- [x] Registro, acceso y cierre con el SDK de Android y Authentication Emulator.
- [x] Persistencia después del cierre completo del proceso Android.
- [x] AuthGate muestra la pantalla apropiada y los errores están traducidos.
- [x] Tres retos implementados con pruebas y capturas.
- [x] Análisis sin observaciones y 71 pruebas aprobadas.
- [x] README con configuración y sin credenciales privadas versionadas.
- [ ] Activación y prueba en un proyecto de Firebase Console del estudiante, si se requiere validar en la nube.

[Resultados de la sesión 3](evidencias/sesion-03/) · [Informe anterior D1](informe/D1_AranibarRojas_AxelBarnaby_IF616BIN.pdf). La navegación con GoRouter y las cinco pruebas de rutas corresponden a la sesión 4.

Se utilizó OpenAI Codex para implementar, probar y documentar la práctica. La declaración de IA y el espacio de firma están en el informe.

Para recompilar el informe desde `informe/sesion-03/`, ejecutar dos veces `pdflatex D2_Parcial_AranibarRojas_AxelBarnaby_IF616BIN.tex`. La carpeta contiene todas las imágenes necesarias.

**Firestore y Authentication juntos.** Desde la raíz ejecutar \`firebase emulators:start --project demo-wallet-unsaac --only auth,firestore\` y después \`flutter run --dart-define=AUTH_EMULATOR=true\`. Abrir Ajustes → Libro de movimientos. Para repetir la matriz A/B ejecutar \`python3 tool/test_firestore_rules.py\`. Para el proyecto personal, revisar las reglas actuales y desplegar los archivos con \`firebase deploy --only firestore:rules,firestore:indexes --project ID_DEL_PROYECTO\`. La publicación en nube está pendiente.
