# Manual de usuario — Wallet UNSAAC (v10.0.0)

**Aplicación:** Wallet UNSAAC (`pe.edu.unsaac.wallet_unsaac`)  
**Público objetivo:** Estudiantes universitarios de la UNSAAC que desean llevar un control claro de sus ingresos y egresos diarios.

---

## 1. Acceso y cuenta

1. Al abrir **Wallet UNSAAC**, se muestra la pantalla **Iniciar sesión**.
2. Ingresa tu correo electrónico y tu contraseña (mínimo 6 caracteres) y pulsa **Iniciar sesión**.
   - *Modo demostración local:* `estudiante@unsaac.edu.pe` / `wallet123`.
3. Si aún no tienes cuenta, pulsa **Registrarme**, completa correo, contraseña y confirmación, y pulsa **Crear cuenta**.
4. Si olvidaste tu clave, pulsa **¿Olvidaste tu contraseña?** para solicitar instrucciones de recuperación.

## 2. Billetera principal (`Inicio`)

- **Tarjeta de saldo:** muestra el **Saldo disponible**, total de **Ingresos** y total de **Egresos**. El ícono de ojo oculta o muestra los montos (*modo privacidad*).
- **Registrar movimiento:** pulsa **+ Ingreso**, **− Egreso** o el botón flotante **+**. Completa descripción, categoría, monto y fecha.
- **Buscar y filtrar:** utiliza la barra de búsqueda por título/categoría o los filtros rápidos **Todos**, **Ingresos** y **Egresos**.
- **Papelera y restauración:** al eliminar un movimiento se envía a la papelera (ícono de papelera en la barra superior), donde puede restaurarse conservando su identificador.

## 3. Clima en Cusco y Tipo de cambio referencial

Desplazándote hacia abajo en la pestaña **Inicio**, encontrarás dos tarjetas independientes:
- **Clima en Cusco (Open-Meteo):** pulsa **Consultar clima** para ver temperatura actual, condición y velocidad del viento. Si no hay conexión, la app conserva la última lectura guardada en caché.
- **Tipo de cambio referencial (ExchangeRate-API):** pulsa **Consultar tipo de cambio** para ver la equivalencia referencial de 1 USD a soles (PEN) y euros (EUR).

## 4. Panel financiero (`Panel`)

1. Toca la pestaña **Panel** en la barra inferior.
2. Filtra por tipo (**Todos**, **Ingresos**, **Egresos**) o por **rango de fechas** con el botón **Todo el período**.
3. Revisa:
   - Tarjetas de **Ingresos**, **Egresos** y **Saldo** coherentes con el filtro.
   - **Comparación mensual** de egresos respecto al mes anterior.
   - **Distribución por categoría** (gráfico circular con leyenda y montos).
   - **Ingresos y egresos por mes** (gráfico de barras comparativo).
   - **Saldo acumulado por día** (gráfico de líneas).
4. Pulsa el ícono de descarga superior derecho para **exportar el resumen agregado en formato CSV** al portapapeles (sin datos personales).

## 5. Perfil y Ajustes (`Perfil` y `Ajustes`)

- **Perfil:** muestra el nombre y correo de la cuenta activa, permite editar el nombre visible y cerrar sesión de forma segura.
- **Ajustes:** acceso al **Libro de movimientos** y a **Apariencia** (cambio entre tema claro/oscuro/sistema y paleta de color Material 3 desde la barra superior).

## 6. Problemas frecuentes

- **«Sin conexión. Revisa tu red e inténtalo de nuevo.»:** ocurre al consultar clima o tipo de cambio sin Internet. Verifica tu Wi-Fi o datos móviles y pulsa **Reintentar**; tus movimientos siguen disponibles.
- **«No hay datos para estos filtros.» en el Panel:** el tipo o rango de fechas elegido no tiene movimientos. Pulsa **Todos** o **Quitar fechas**.
- **Saldo oculto (`••••`):** toca nuevamente el ícono del ojo en la tarjeta superior de **Inicio**.
