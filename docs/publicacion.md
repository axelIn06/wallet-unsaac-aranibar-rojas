# Guía de publicación en Google Play, verificación y sustentación — Sesión 10 (E4)

**Proyecto:** Wallet UNSAAC (`wallet_unsaac`, versión `10.0.0+10`, `applicationId: pe.edu.unsaac.wallet_unsaac`)  
**Estudiante:** Axel Barnaby Aranibar Rojas (220547)  
**Asignatura:** Desarrollo de Software II (`IF616BIN`, Semestre 2026-II)

---

## 1. Versionado y firma de producción

- **`pubspec.yaml`:** actualizado a `version: 10.0.0+10` (`versionName = 10.0.0`, `versionCode = 10`). Google Play exige incrementar `versionCode` en cada nueva subida; nunca se repite ni reduce.
- **Almacén de claves local (fuera de Git):** generado con `keytool` (RSA 2048 bits, validez 10 000 días, alias `wallet-unsaac`) en `android/keystore/wallet-unsaac.jks`.
- **Credenciales locales:** `android/key.properties` (creado a partir de la plantilla versionada `android/key.properties.example`). Tanto `android/keystore/` como `android/key.properties` están excluidos en `.gitignore` y verificados con `git check-ignore` y `tool/secret_scan.py`.
- **Firma condicional en Gradle (`android/app/build.gradle.kts`):** carga `android/key.properties` si existe para firmar `release` con `signingConfigs.getByName("release")`; solo recurre a `debug` si el desarrollador aún no ha configurado credenciales locales. **Nunca se sube a Google Play un AAB firmado con `debug`.**

---

## 2. Compilación y verificación del App Bundle (AAB) y APK

```bash
# 1. Verificación de calidad previa
flutter analyze --no-pub
flutter test --no-pub

# 2. Compilar AAB firmado y ofuscado (flavor prod)
flutter build appbundle --release \
  --flavor prod \
  --obfuscate \
  --split-debug-info=build/symbols

# 3. Verificar firma criptográfica del AAB
jarsigner -verify -certs build/app/outputs/bundle/prodRelease/app-prod-release.aab

# 4. Verificación con bundletool (cuando bundletool.jar está instalado)
bundletool build-apks \
  --bundle=build/app/outputs/bundle/prodRelease/app-prod-release.aab \
  --output=build/wallet.apks \
  --mode=universal \
  --ks=android/keystore/wallet-unsaac.jks \
  --ks-key-alias=wallet-unsaac
bundletool install-apks --apks=build/wallet.apks

# 5. Compilar y verificar APK release firmado (prod y dev)
flutter build apk --release --flavor prod --obfuscate --split-debug-info=build/symbols
apksigner verify --print-certs build/app/outputs/flutter-apk/app-prod-release.apk
flutter build apk --release --flavor dev
```

Los símbolos de depuración (`build/symbols/app.android-*.symbols`) se conservan fuera del repositorio público para simbolizar futuros *stack traces* ofuscados.

---

## 3. Ficha en Google Play Console, Seguridad de datos y Pista interna

### 3.1. Datos de la ficha listos para cargar
- **Nombre:** Wallet UNSAAC
- **Idioma predeterminado:** Español (Perú / Latinoamérica)
- **Categoría:** Finanzas · Gratuita
- **Ícono 512 × 512:** `store_assets/icon_512x512.png`
- **Gráfico destacado 1024 × 500:** `store_assets/feature_graphic_1024x500.png`
- **Capturas reales:** `informe/sesion-10/evidencias/` (1080 × 2400)
- **Política de privacidad:** `docs/politica_privacidad.md`

### 3.2. Declaración de Seguridad de los datos (Data Safety)

| Tipo de dato | Propósito | ¿Compartido con terceros? | Cifrado en tránsito |
| --- | --- | :---: | :---: |
| Correo electrónico | Autenticación y gestión de cuenta | No | Sí (HTTPS / TLS) |
| Movimientos financieros | Funcionalidad principal de la app (billetera y panel) | No | Sí (HTTPS / TLS) |
| Ubicación aproximada (coordenadas fijas de Cusco) | Consulta del clima actual (Open-Meteo) | No | Sí (HTTPS / TLS) |

### 3.3. Flujo en Play Console (requiere cuenta de desarrollador)
1. Crear aplicación en Play Console (`Wallet UNSAAC`, idioma español, aplicación gratuita) y aceptar declaraciones.
2. Completar ficha de tienda con los archivos de `store_assets/`, capturas y enlace a política de privacidad.
3. Completar cuestionario de **Clasificación de contenido** y formulario de **Seguridad de datos** (tabla 3.2).
4. Ir a **Pruebas → Prueba interna → Crear nueva versión**, subir `build/app/outputs/bundle/prodRelease/app-prod-release.aab`, agregar correos de *testers* (docente y estudiante), copiar el enlace de participación y verificar la instalación desde Play Store.

---

## 4. Retos de ampliación (Paso 14)

- **Reto 1 — Publicación pública controlada (avanzado):** se documenta la transición desde **Pista de prueba interna** → **Prueba cerrada** (mínimo de *testers* y validación sin datos reales) → **Producción**, considerando los tiempos reales de revisión de Google Play (de horas a varios días, sin agendar para el mismo día de la entrega) y la verificación obligatoria de `targetSdkVersion` vigente.
- **Reto 2 — Integración continua (intermedio):** implementado en `.github/workflows/ci_release.yml`. Ejecuta `flutter analyze --no-pub`, `flutter test --no-pub --coverage`, `python3 tool/secret_scan.py` y compila el AAB ofuscado (`--flavor prod`), guardando el `.aab` y `build/symbols/` como artefactos. Secretos requeridos en GitHub Actions (*Settings → Secrets and variables → Actions*): `KEYSTORE_BASE64` (salida de `base64 -i android/keystore/wallet-unsaac.jks`) y `KEY_PROPERTIES` (contenido de `android/key.properties`).
- **Reto 3 — Flavors de entorno (`dev` y `prod`, intermedio):** configurados en `android/app/build.gradle.kts` (`flavorDimensions += "env"`):
  - `prod`: `applicationId = pe.edu.unsaac.wallet_unsaac`, etiqueta `Wallet UNSAAC`.
  - `dev`: `applicationId = pe.edu.unsaac.wallet_unsaac.dev`, etiqueta `Wallet UNSAAC Dev`, `versionName = 10.0.0-dev`.
  - Ambas apps se instalan en paralelo en Android con directorios de datos (`SharedPreferences`) completamente aislados, e inyectan endpoints/claves por `--dart-define` (`OPEN_METEO_BASE_URL`, `EXCHANGE_RATE_BASE_URL`).

---

## 5. Errores frecuentes y soluciones

| Error frecuente | Causa | Solución |
| --- | --- | --- |
| `Keystore file not found` | Ruta mal resuelta en `key.properties` | `storeFile=../keystore/wallet-unsaac.jks` es relativa a `android/app/`, no a la raíz del proyecto. |
| Play rechaza `versionCode` | Se reutilizó el mismo código entero | Incrementar `+10` → `+11` en `pubspec.yaml` y recompilar. |
| Firma `debug` rechazada por Play | Falta `android/key.properties` | Verificar que `android/key.properties` exista antes de compilar el AAB y validar con `jarsigner -verify -certs`. |
| Mezcla de datos entre entornos | Un solo `applicationId` | Compilar desarrollo con `--flavor dev` (`pe.edu.unsaac.wallet_unsaac.dev`) y producción con `--flavor prod`. |

---

## 6. Preparación para sustentación individual (Paso 13)

1. **¿Por qué esta arquitectura?** Arquitectura limpia por *features* (`auth`, `wallet`, `weather`, `exchange`, `dashboard`) separando `domain`, `data` y `presentation`. Permite probar reglas de negocio (`DashboardCalculator`, validaciones, mappers) en milisegundos sin depender de Flutter, Firebase ni red.
2. **¿Cómo se protege una colección por usuario?** En `firestore.rules` se exige `request.auth != null && request.auth.uid == uid` bajo `users/{uid}/transactions/{id}`, junto con validación estricta de esquema (`valid(d)`) e inmutabilidad de `createdAt` y `createdBy`, verificado con pruebas automatizadas (`rules_test/firestore.rules.test.mjs`).
3. **¿Por qué un BLoC y no `setState`?** BLoC (`AuthBloc`, `MovementsBloc`, `WeatherBloc`, `ExchangeRateBloc`) separa eventos y estados inmutables, facilita pruebas deterministas con `bloc_test` + `mocktail`, evita fugas de suscripciones y permite compartir `MovementsBloc` entre `Inicio` y `Panel` sin duplicar consultas.
4. **¿Qué prueba cubre el error de red?** `test/mocktail_weather_bloc_test.dart`, `test/weather_repository_test.dart`, `test/weather_failure_messages_test.dart` y `test/exchange_rate_test.dart` verifican timeout, falta de red, conservación de caché y traducción estable de mensajes al español.
5. **¿Cómo se firmó el AAB?** Con un keystore RSA 2048 bits (`wallet-unsaac.jks`) generado por `keytool`, referenciado desde `android/key.properties` (ambos fuera de Git) y leído condicionalmente en `android/app/build.gradle.kts`, compilado con `flutter build appbundle --release --flavor prod --obfuscate --split-debug-info=build/symbols` y validado con `jarsigner`.
6. **¿Qué datos declara la app en Play?** Correo electrónico (autenticación, no compartido), movimientos financieros (funcionalidad, no compartido) y ubicación aproximada fija de Cusco para clima (no compartido), consistentes con `docs/politica_privacidad.md`.
7. **¿Qué mejorarías con más tiempo?** Despliegue de reglas/índices en un proyecto Firebase de producción con App Check, sincronización offline con resolución de conflictos, presupuestos mensuales con alertas locales y ejecución de pruebas en dispositivo físico de gama media.
