# Política de Privacidad — Wallet UNSAAC

**Última actualización:** 22 de diciembre de 2026  
**Responsable:** Axel Barnaby Aranibar Rojas — Proyecto académico *Desarrollo de Software II* (UNSAAC, Cusco, Perú)  
**Contacto:** `estudiante@unsaac.edu.pe`

## 1. Datos que recopila la aplicación
Wallet UNSAAC recopila únicamente la información estrictamente necesaria para brindar sus funciones de control financiero personal:
1. **Correo electrónico:** empleado exclusivamente para autenticación y gestión de la cuenta del usuario mediante Firebase Authentication (o modo demostración local).
2. **Movimientos financieros registrados por el usuario:** descripción, categoría, monto, tipo (ingreso/egreso) y fecha, almacenados de forma aislada bajo el identificador único del usuario (`users/{uid}/transactions`) en Cloud Firestore cuando Firebase está habilitado.
3. **Ubicación aproximada fija (Cusco, Perú):** coordenadas institucionales fijas (`-13.5318, -71.9675`) enviadas en consultas de solo lectura a Open-Meteo para mostrar el clima local; la aplicación **no** solicita permisos de GPS ni rastrea la ubicación en segundo plano.

## 2. Uso y no compartición de datos
- Los datos **no se venden ni se comparten con terceros** con fines publicitarios o comerciales.
- Las comunicaciones con Firebase, Open-Meteo y ExchangeRate-API se realizan cifradas en tránsito mediante **HTTPS/TLS**.
- La exportación de resumen a CSV incluye únicamente totales agregados por categoría (`categoria,movimientos,total_soles`) y excluye correos, identificadores y descripciones individuales.

## 3. Seguridad y control del usuario
- El acceso a los documentos en Cloud Firestore está restringido al propietario autenticado (`request.auth.uid == uid`).
- El usuario puede editar o eliminar sus movimientos en cualquier momento y cerrar sesión desde la pestaña **Perfil**.
