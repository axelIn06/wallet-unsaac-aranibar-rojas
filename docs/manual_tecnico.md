# Manual técnico — Wallet UNSAAC (v10.0.0)

**Repositorio:** `https://github.com/axelIn06/wallet-unsaac-aranibar-rojas`  
**Versión:** `10.0.0+10` · **Flutter:** `3.41.6` · **Dart:** `3.11.4`

---

## 1. Arquitectura del proyecto

Wallet UNSAAC aplica una arquitectura limpia modular por *features*, separando dominio puro, acceso a datos y presentación reactiva con BLoC y `go_router`:

```text
lib/
├── app.dart                         # Composición de providers (Auth, Theme, Weather, ExchangeRate)
├── main.dart                        # Bootstrap Firebase / emulador / modo en memoria
├── core/
│   ├── config/                      # ApiConfig (--dart-define), FirebaseBootstrap, FirebaseStatus
│   ├── theme/                       # AppTheme Material 3, ThemeCubit, ThemePreferences
│   └── utils/                       # MoneyFormat (céntimos enteros -> S/ X,XXX.XX)
├── navigation/wallet_router.dart    # GoRouter con guards de sesión y StatefulShellRoute (4 ramas)
└── features/
    ├── auth/                        # AuthRepository, FirebaseAuthRepository, InMemory, AuthBloc, AuthForm
    ├── wallet/                      # Movement, WalletSummary, Firestore/InMemory repo, MovementsBloc, UI
    ├── weather/                     # OpenMeteoWeatherRepository, WeatherCache, WeatherBloc, WeatherCard
    ├── exchange/                    # OpenErExchangeRateRepository, ExchangeRateBloc, ExchangeRateCard
    └── dashboard/                   # DashboardCalculator, DashboardCsvExporter, DashboardPage (fl_chart)
```

---

## 2. Configuración del entorno y variables (`--dart-define`)

- **Requisitos:** Flutter SDK $\ge 3.41$, Android SDK (API 35/36), JDK 17/21 (incluido en Android Studio JBR).
- **Inyección de configuración REST (`lib/core/config/api_config.dart`):**
  ```bash
  flutter run --flavor dev \
    --dart-define=OPEN_METEO_BASE_URL=https://api.open-meteo.com \
    --dart-define=EXCHANGE_RATE_BASE_URL=https://open.er-api.com
  ```
- **Firebase opcional:** si `google-services.json` no está presente, la app opera en modo demostración en memoria; con `--dart-define=AUTH_EMULATOR=true` se conecta a Firebase Auth Emulator (`9099`) y Firestore Emulator (`8080`).

---

## 3. Estrategia de pruebas y calidad

| Verificación | Comando | Resultado |
| --- | --- | --- |
| Análisis estático | `flutter analyze --no-pub` | `No issues found!` |
| Suite unitaria y de widget | `flutter test --no-pub --coverage` | **133 pruebas aprobadas**, **84.9 % cobertura** |
| Integración E2E en Android | `flutter test integration_test/app_test.dart -d <id>` | **1 prueba E2E aprobada** |
| Reglas de Firestore | `cd rules_test && npm run test:emulators` | 4 suites (`alice`/`bob`/anónimo/inválidos) |
| Escaneo de secretos | `python3 tool/secret_scan.py` | **0 secretos** en árbol e historial Git |

---

## 4. Flavors, firma Gradle y compilación de release

- **Flavors configurados (`android/app/build.gradle.kts`):**
  - `prod`: `pe.edu.unsaac.wallet_unsaac` (`Wallet UNSAAC`).
  - `dev`: `pe.edu.unsaac.wallet_unsaac.dev` (`Wallet UNSAAC Dev`).
- **Firma release:** copiar `android/key.properties.example` a `android/key.properties`, generar `android/keystore/wallet-unsaac.jks` con `keytool` y compilar:
  ```bash
  flutter build appbundle --release \
    --flavor prod \
    --obfuscate \
    --split-debug-info=build/symbols
  ```
- **CI/CD (`.github/workflows/ci_release.yml`):** automatiza análisis, pruebas, escaneo de secretos y compilación del AAB firmado mediante `KEYSTORE_BASE64` y `KEY_PROPERTIES` en GitHub Secrets.
