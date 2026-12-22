# Guion del video de demostración — Entregable E4 (3 a 5 minutos)

**Proyecto:** Wallet UNSAAC (`v10.0.0+10`)  
**Expositor:** Axel Barnaby Aranibar Rojas (220547)  
**Duración objetivo:** 4 minutos 15 segundos

---

| Bloque | Tiempo | Qué mostrar en pantalla | Guion / puntos clave a explicar |
| --- | :---: | --- | --- |
| **1. Presentación y problema** | 0:00 – 0:35 | Portada / app abierta en emulador o dispositivo (`Wallet UNSAAC`) | Presentar el proyecto **Wallet UNSAAC** para Desarrollo de Software II (UNSAAC). Explicar el problema: estudiantes universitarios necesitan registrar gastos diarios, visualizar tendencias y consultar datos útiles sin hojas de cálculo complejas. |
| **2. Acceso y billetera (CRUD)** | 0:35 – 1:35 | Pantalla **Iniciar sesión** → **Inicio** → alta de movimiento → privacidad → búsqueda/papelera | Iniciar sesión con la cuenta de prueba, mostrar el saldo disponible, ocultar/mostrar montos con `PrivacyCubit`, crear un movimiento nuevo en vivo y comprobar actualización reactiva instantánea vía `MovementsBloc`. |
| **3. APIs REST (Clima y Tipo de cambio)** | 1:35 – 2:10 | Tarjetas **Clima en Cusco** y **Tipo de cambio referencial** en **Inicio** | Consultar clima en Cusco (Open-Meteo) y tipo de cambio USD/PEN/EUR (ExchangeRate-API). Explicar manejo de errores traducidos, reintento y caché local ante desconexión. |
| **4. Panel financiero y exportación CSV** | 2:10 – 3:05 | Pestaña **Panel** → filtros **Todos / Egresos / Ingresos** → 3 gráficas → botón CSV | Recorrer las tres gráficas (`fl_chart`: circular por categoría, barras por mes y línea de saldo acumulado), activar filtro **Egresos** para mostrar coherencia de totales y copiar el resumen CSV sin datos personales. |
| **5. Calidad, seguridad y publicación** | 3:05 – 3:55 | Terminal con `flutter analyze`, 133 pruebas, cobertura 84.9 %, `jarsigner` del AAB y sabores `prod`/`dev` | Mostrar evidencia técnica: 0 observaciones en `flutter analyze`, 133 pruebas + 1 integración E2E, cobertura 84.9 %, reglas de Firestore aisladas por `uid`, AAB firmado/ofuscado (`10.0.0+10`) y CI en GitHub Actions. |
| **6. Cierre y aprendizajes** | 3:55 – 4:15 | Repositorio GitHub y resumen E4 | Cerrar destacando la importancia de separar dominio, medir antes de optimizar en `--profile` y proteger credenciales fuera de Git. |
