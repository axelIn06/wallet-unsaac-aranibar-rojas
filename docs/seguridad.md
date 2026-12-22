# Auditoría de seguridad, reglas y revisión por pares — Sesión 9 (Evidencia D5)

**Proyecto:** Wallet UNSAAC (`wallet_unsaac`, versión `9.0.0+9`)  
**Estudiante:** Axel Barnaby Aranibar Rojas (220547)  
**Asignatura:** Desarrollo de Software II (`IF616BIN`, Semestre 2026-II)

---

## 1. Revisión de reglas de Cloud Firestore (`firestore.rules`)

La colección de movimientos se aísla estrictamente por usuario bajo `users/{uid}/transactions/{id}`:

- **Aislamiento por propietario (`owner()`):** exige `request.auth != null && request.auth.uid == uid` en `read`, `create`, `update` y `delete`. No existen reglas abiertas en modo de prueba (`allow read, write: if true`).
- **Validación estricta de esquema (`valid(d)`):** verifica la lista exacta de 9 campos permitidos (`hasAll` y `hasOnly`), `title` no vacío ($\le 120$), `category` ($\le 60$), `amount` numérico y estrictamente mayor que cero, `type` restringido a `['income', 'expense']`, `date` tipo `timestamp`, `deletedAt` nulo o `timestamp`, `createdBy == uid` y `updatedAt == request.time`.
- **Inmutabilidad de auditoría:** en `create` se exige `createdAt == request.time` y `deletedAt == null`; en `update` se bloquea la modificación de `createdAt` y `createdBy`.
- **Verificación automatizada (Reto 1):** se implementó `rules_test/firestore.rules.test.mjs` con `@firebase/rules-unit-testing` (además de `tool/test_firestore_rules.py` vía REST sobre emuladores) para probar lectura propia, bloqueo entre usuarios (`alice` vs `bob`), rechazo anónimo y rechazo de cargas inválidas sin tocar producción.

---

## 2. Revisión de secretos, `.gitignore` y `--dart-define`

- **`lib/core/config/api_config.dart`:** todas las URL base y claves opcionales (`OPEN_METEO_BASE_URL`, `OPEN_METEO_API_KEY`, `EXCHANGE_RATE_BASE_URL`, `EXCHANGE_RATE_API_KEY`) se leen con `String.fromEnvironment(...)` en tiempo de compilación; no hay credenciales escritas en el código fuente.
- **`.gitignore`:** excluye `google-services.json`, `key.properties`, `android/key.properties`, `android/keystore/`, `build/symbols/`, `*.jks`, `*.keystore`, `serviceAccountKey.json`, `*-firebase-adminsdk-*.json` y `rules_test/node_modules/`.
- **Escaneo automatizado de secretos (Reto 3):** ejecutado con `python3 tool/secret_scan.py` (y compatible con `gitleaks detect --source . --verbose`) sobre el árbol rastreado y el historial completo de commits (`git log --all -p`):
  - **Archivos sensibles en Git:** 0.
  - **Secretos expuestos en árbol actual:** 0 (se verificó que `lib/main.dart:46` contiene únicamente un placeholder ficticio `ADemoProjectApiKey000000000000000000000` usado exclusivamente cuando se compila con `--dart-define=AUTH_EMULATOR=true`).
  - **Secretos expuestos en el historial Git:** 0.
- **Logs y capturas:** no se imprimen tokens JWT, contraseñas ni `uid` en `print`/`debugPrint`; el exportador CSV (`DashboardCsvExporter`) solo incluye totales agregados por categoría (`categoria,movimientos,total_soles`) y omite descripciones privadas y correos.

---

## 3. Ofuscación y símbolos de depuración (Paso 12)

Comando verificado en esta sesión:

```bash
flutter build apk --release \
  --obfuscate \
  --split-debug-info=build/symbols
```

- **Artefacto generado:** `build/app/outputs/flutter-apk/app-release.apk` (53.1 MB).
- **Símbolos generados (fuera de Git):**
  - `build/symbols/app.android-arm.symbols` (2.7 MB)
  - `build/symbols/app.android-arm64.symbols` (3.2 MB)
  - `build/symbols/app.android-x64.symbols` (3.1 MB)
- **Alcance:** la ofuscación dificulta la ingeniería inversa del código Dart en el cliente, pero **no reemplaza** las reglas de seguridad de Firestore ni la validación en el servidor. Los archivos `.symbols` se conservan fuera del repositorio público para simbolizar futuros *stack traces*.

---

## 4. Checklist de seguridad (Firebase Security Checklist y OWASP MASVS)

| Control | Referencia | Estado | Evidencia / verificación |
| --- | --- | :---: | --- |
| Aislamiento de datos por `request.auth.uid` | Firebase / MASVS-AUTH | Cumple | `firestore.rules` + `rules_test/firestore.rules.test.mjs` |
| Validación de esquema y tipos en servidor | Firebase / MASVS-CODE | Cumple | Función `valid(d)` con `hasAll`/`hasOnly` y `amount > 0` |
| Sin reglas en modo prueba en producción | Firebase | Cumple | Sin bloques `allow read, write: if true` |
| Sin secretos ni llaves en Git o historial | MASVS-STORAGE | Cumple | `tool/secret_scan.py` (0 hallazgos) + `.gitignore` |
| Configuración de APIs por `--dart-define` | MASVS-STORAGE | Cumple | `lib/core/config/api_config.dart` |
| Comunicación externa por HTTPS | MASVS-NETWORK | Cumple | Open-Meteo y ExchangeRate-API sobre `https://` |
| Contraseñas ocultas y sin autocompletado | MASVS-AUTH | Cumple | `obscureText: true`, `autocorrect: false` en `AuthForm` |
| Sin PII en exportación CSV ni logs | MASVS-STORAGE | Cumple | `test/dashboard_edge_test.dart` verifica ausencia de descripciones privadas |
| Ofuscación de binario Dart en release | MASVS-RESILIENCE | Cumple | `--obfuscate --split-debug-info=build/symbols` verificado |
| Respaldo seguro de símbolos y keystore | MASVS-CRYPTO | Cumple | `build/symbols/` y `android/keystore/` en `.gitignore` |

---

## 5. Revisión por pares y hallazgos priorizados (Paso 14)

Durante la revisión cruzada de código, pruebas, rendimiento y seguridad se ejecutaron `flutter analyze` (0 observaciones), `flutter test --coverage` (133/133 pruebas, 84.9 % de cobertura) y el escáner de secretos, registrando tres hallazgos priorizados:

| Prioridad | Categoría | Hallazgo identificado | Acción aplicada / estado |
| :---: | --- | --- | --- |
| **P1 (Alta)** | Seguridad / configuración | `.gitignore` cubría `*.jks` y `key.properties`, pero no listaba explícitamente `android/keystore/`, `android/key.properties` ni `build/symbols/`, aumentando el riesgo de subir símbolos o llaves locales en Sesión 10. | **Corregido:** se añadieron reglas explícitas en `.gitignore` y se incorporó `tool/secret_scan.py` (Reto 3) para auditar árbol e historial. |
| **P2 (Media)** | Pruebas / confiabilidad | El formulario `AuthForm` carecía de `Key` estables (`login_email`, `login_password`, `login_submit`), obligando a localizar campos por índice de `TextFormField`, lo que fragiliza las pruebas de integración E2E. | **Corregido:** se agregaron claves semánticas en `auth_form.dart` y se verificó el flujo completo en `integration_test/app_test.dart` sobre `emulator-5554`. |
| **P3 (Media)** | Rendimiento | `_DashboardView.build()` invocaba `DashboardCalculator.build()` en cada reconstrucción del árbol (incluso ante cambios de tema o notificaciones), sin memoización ni evidencia cuantitativa sobre el umbral de `compute`. | **Corregido:** se memoizó el cálculo por `(summary, filter)` en `_DashboardPageState`, se mantuvieron los `RepaintBoundary` en las tres gráficas y se validó con benchmark de 1 000 y 10 000 movimientos (Reto 2). |
