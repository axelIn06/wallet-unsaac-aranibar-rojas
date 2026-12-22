# Checklist de publicación y entrega E4 — Sesión 10

**Proyecto:** Wallet UNSAAC (`10.0.0+10`)  
**Estudiante:** Axel Barnaby Aranibar Rojas (220547)

| N.º | Verificación | Estado | Evidencia / nota |
| :---: | --- | :---: | --- |
| 1 | `versionCode` incrementado (`10.0.0+10`) | [x] | `pubspec.yaml` y `evidencias/sesion-10/aapt2_prod.txt` |
| 2 | Keystore RSA 2048 generado y respaldado localmente | [x] | `android/keystore/wallet-unsaac.jks` (excluido de Git) |
| 3 | `android/key.properties` fuera de Git y plantilla versionada | [x] | `android/key.properties.example` + `git check-ignore` + `tool/secret_scan.py` |
| 4 | Firma `release` condicional en Gradle | [x] | `android/app/build.gradle.kts` |
| 5 | AAB firmado y ofuscado compilado (`flavor prod`) | [x] | `build/app/outputs/bundle/prodRelease/app-prod-release.aab` + `build/symbols/` |
| 6 | Firma del AAB y APK verificadas (`jarsigner` / `apksigner` / `aapt2`) | [x] | `evidencias/sesion-10/verify_aab_signature.txt` y `verify_apk_signature.txt` |
| 7 | Flavors `dev` y `prod` verificados en emulador sin mezclar datos | [x] | `pe.edu.unsaac.wallet_unsaac` y `pe.edu.unsaac.wallet_unsaac.dev` instalados |
| 8 | Flujo CI/CD configurado (Reto 2) | [x] | `.github/workflows/ci_release.yml` |
| 9 | Activos gráficos para ficha Play Console listos | [x] | `store_assets/icon_512x512.png`, `feature_graphic_1024x500.png`, `docs/politica_privacidad.md` |
| 10 | Manual de usuario, manual técnico, guion de video y póster | [x] | `docs/manual_usuario.md`, `manual_tecnico.md`, `guion_video.md`, `poster.md` |
| 11 | Sustentación individual preparada (7 preguntas) | [x] | `docs/publicacion.md` §6 |
| 12 | App creada en Google Play Console, ficha y Seguridad de datos | [ ] | **Acción manual del estudiante/docente** (requiere cuenta de desarrollador Google Play) |
| 13 | Subida del AAB a Pista de prueba interna e instalación desde Play | [ ] | **Acción manual del estudiante/docente** usando `app-prod-release.aab` ya generado y firmado |
