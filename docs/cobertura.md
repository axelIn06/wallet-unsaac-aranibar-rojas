# Reporte de cobertura — Sesión 9 (Evidencia D5)

**Proyecto:** Wallet UNSAAC (`wallet_unsaac`, versión `9.0.0+9`)  
**Estudiante:** Axel Barnaby Aranibar Rojas (220547)  
**Asignatura:** Desarrollo de Software II (`IF616BIN`, Semestre 2026-II)

## 1. Comando ejecutado

```bash
flutter test --coverage
python3 tool/coverage_summary.py coverage/lcov.info
```

## 2. Resumen global

- **Pruebas unitarias y de widget:** 133 pruebas ejecutadas, 133 aprobadas (`+133: All tests passed!`).
- **Prueba de integración (`integration_test/app_test.dart`):** 1 prueba E2E ejecutada sobre el emulador Android `Medium_Phone_API_36.1` (`emulator-5554`).
- **Análisis estático (`flutter analyze`):** `No issues found!`.
- **Cobertura total de líneas:** **1 756 / 2 069 líneas (84.9 %)** distribuidas en 52 archivos de `lib/`.

## 3. Cobertura por capa y módulos críticos

| Módulo / archivo | Líneas cubiertas | Líneas totales | Cobertura |
| --- | ---: | ---: | ---: |
| `lib/features/dashboard/domain/entities/dashboard_data.dart` | 128 | 129 | **99.2 %** |
| `lib/features/weather/domain/failures/weather_failure.dart` | 11 | 11 | **100.0 %** |
| `lib/features/weather/presentation/widgets/weather_card.dart` | 84 | 84 | **100.0 %** |
| `lib/features/weather/data/weather_cache.dart` | 26 | 26 | **100.0 %** |
| `lib/features/wallet/domain/entities/movement.dart` | 25 | 25 | **100.0 %** |
| `lib/features/wallet/domain/entities/wallet_summary.dart` | 10 | 10 | **100.0 %** |
| `lib/features/wallet/data/repositories/in_memory_wallet_repository.dart` | 78 | 78 | **100.0 %** |
| `lib/navigation/wallet_router.dart` | 142 | 149 | **95.3 %** |
| `lib/features/auth/presentation/auth_form.dart` | 74 | 78 | **94.9 %** |
| `lib/features/wallet/presentation/bloc/movements_bloc.dart` | 66 | 70 | **94.3 %** |
| `lib/features/weather/data/repositories/open_meteo_weather_repository.dart` | 40 | 43 | **93.0 %** |
| `lib/features/auth/presentation/auth_bloc.dart` | 76 | 82 | **92.7 %** |
| `lib/features/wallet/presentation/pages/wallet_home_page.dart` | 148 | 173 | **85.5 %** |
| `lib/features/dashboard/presentation/pages/dashboard_page.dart` | 292 | 345 | **84.6 %** |
| `lib/features/exchange/data/repositories/open_er_exchange_rate_repository.dart` | 33 | 39 | **84.6 %** |
| `lib/features/weather/presentation/blocs/weather/weather_bloc.dart` | 19 | 24 | **79.2 %** |

## 4. Brechas detectadas y exclusiones justificadas

La cobertura se usa como termómetro de riesgo y no como meta ciega del 100 %. Los archivos con menor porcentaje corresponden a:

1. **`lib/features/auth/data/firebase_auth_repository.dart` (21.8 %)** y **`lib/features/wallet/data/repositories/firestore_wallet_repository.dart` (25.3 %):** adaptadores concretos de los SDK nativos de Firebase (`FirebaseAuth`, `FirebaseFirestore`). Sus contratos y lógica de dominio se prueban mediante `mocktail`, repositorios *in-memory* y las pruebas de reglas de Firestore (`tool/test_firestore_rules.py` y `rules_test/firestore.rules.test.mjs`), evitando acoplar las pruebas unitarias a la red ni a credenciales de producción.
2. **`lib/features/wallet/presentation/pages/ledger_page.dart` (2.3 %):** vista auxiliar de tabla histórica en la subruta `/settings/libro`; no contiene lógica de negocio propia porque reutiliza `MovementsBloc`.
3. **`lib/features/auth/presentation/account_menu.dart` (45.5 %):** diálogos interactivos de cambio de nombre y cierre de sesión que ya tienen su lógica verificada en `AuthBloc` (`92.7 %`).
4. **Ramas de UI en `dashboard_page.dart` (84.6 %):** corresponden al selector nativo `showDateRangePicker` y al estado de error total de carga sin datos previos.
