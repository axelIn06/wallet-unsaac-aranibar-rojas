# Informe de rendimiento — Sesión 9 (Evidencia D5)

**Proyecto:** Wallet UNSAAC (`wallet_unsaac`, versión `9.0.0+9`)  
**Estudiante:** Axel Barnaby Aranibar Rojas (220547)  
**Asignatura:** Desarrollo de Software II (`IF616BIN`, Semestre 2026-II)

---

## 1. Entorno y modo de medición

- **Dispositivo / emulador:** Android Emulator `Medium_Phone_API_36.1` (`sdk gphone64 arm64`, resolución `1080 × 2400`, Android API 36.1, backend gráfico **Impeller OpenGLES**).
- **Modo de compilación:** `flutter run --profile -d emulator-5554` (`app-profile.apk`, 35.6 MB) — compilación AOT sin sobrecarga de debug.
- **Herramientas:** **Flutter DevTools → Performance**, **Flutter Performance Overlay** (`ext.flutter.showPerformanceOverlay`) y extracción directa de eventos del **Dart VM Service Timeline** (`evidencias/sesion-09/vm_timeline_profile.txt`).

---

## 2. Flujo medido

1. Inicio de sesión con la cuenta de demostración (`estudiante@unsaac.edu.pe` / `wallet123`).
2. Carga de la billetera principal (`/home`) y desplazamiento hasta las tarjetas de **Clima en Cusco** y **Tipo de cambio referencial**.
3. Apertura de la pestaña **Panel** (`/dashboard`) con tres gráficas `fl_chart` (`PieChart`, `BarChart`, `LineChart`).
4. Cambio iterativo de filtros (`Todos` → `Egresos` → `Ingresos` → `Todos`) y desplazamiento vertical repetido a través de las tres gráficas.

---

## 3. Métricas reales obtenidas (`--profile`)

### 3.1. Dart VM Service Timeline (32 544 eventos, 344 frames)

| Métrica | Muestras ($N$) | Promedio (ms) | Mediana P50 (ms) | P90 (ms) | P95 (ms) | Máximo (ms) | Frames > 16.67 ms |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `Animator::BeginFrame` (hilo UI) | 344 | **1.21** | 0.84 | 2.11 | 2.67 | 21.65 | **1 (0.3 %)** |
| `BUILD` (construcción de widgets) | 480 | **0.09** | 0.05 | 0.17 | 0.22 | 5.70 | **0 (0.0 %)** |
| `LAYOUT` (maquetación) | 341 | **0.07** | 0.00 | 0.14 | 0.26 | 7.25 | **0 (0.0 %)** |
| `PAINT` (comandos de dibujo) | 341 | **0.20** | 0.16 | 0.45 | 0.61 | 3.19 | **0 (0.0 %)** |
| `Rasterizer::DoDraw` (hilo Raster/GPU) | 341 | **4.93** | 1.81 | 16.42 | 17.47 | 62.85 | **33 (9.7 %)** |

### 3.2. Capturas de DevTools y Performance Overlay

- **Flutter DevTools → Performance** (`informe/sesion-09/evidencias/10_devtools_performance.png`): registra **58 FPS (promedio)** con **Impeller**, barras de UI y Raster estables por debajo de 7 ms en estado estacionario.
- **Performance Overlay durante cambio de filtro** (`07_panel_perf_overlay.png`): pico inicial de rasterización al activar animación de sectores (`Raster max 62.5 ms/frame, avg 6.6 ms/frame`; `UI max 21.6 ms/frame, avg 0.9 ms/frame`).
- **Performance Overlay en desplazamiento sobre gráficas** (`08_panel_graficas_perf_overlay.png`): **`Raster max 5.5 ms/frame, avg 1.6 ms/frame`** y **`UI max 3.2 ms/frame, avg 0.5 ms/frame`** (0 frames lentos).
- **Performance Overlay en Inicio + Clima/Tipo de cambio** (`09_home_clima_overlay.png`): **`Raster max 6.9 ms/frame, avg 1.6 ms/frame`** y **`UI max 1.8 ms/frame, avg 0.7 ms/frame`**.

---

## 4. Hallazgos y optimizaciones aplicadas con criterio

1. **Memoización en `_DashboardPageState` (`dashboard_page.dart`):**
   - *Antes:* `_DashboardView.build()` ejecutaba `DashboardCalculator.build(summary, ...)` en cada reconstrucción del árbol, incluso cuando `summary` y `_filter` no habían cambiado (p. ej., al abrir/cerrar un `SnackBar` o cambiar de pestaña).
   - *Cambio aplicado:* se agregó caché por referencia/igualdad `_dashboardFor(summary)` en `_DashboardPageState` memorizando `(_lastSummary, _lastFilter) -> _cachedData`.
   - *Resultado:* el tiempo promedio de `BUILD` en el Panel bajó a **0.09 ms** (P95 = 0.22 ms) y `Animator::BeginFrame` se mantuvo en **1.21 ms promedio** con solo 1 frame > 16.67 ms en toda la sesión.
2. **Aislamiento de repintado (`RepaintBoundary`):**
   - Las tres gráficas (`_CategoryChart`, `_MonthlyChart`, `_BalanceLineChart`) están envueltas en `RepaintBoundary`, evitando repintar las gráficas al interactuar con los `ChoiceChip` o el botón de exportación CSV. En desplazamiento sobre barras y líneas se obtuvo **Raster avg = 1.6 ms / max = 5.5 ms**.
3. **Constructores `const`, `ListView.builder` y `ValueKey`:**
   - Se verificó el uso de constructores `const` en iconos, espaciadores y etiquetas estáticas, así como listas perezosas y `ValueKey(user.uid)` en la sesión del router.

---

## 5. Benchmark de cálculo del panel y decisión sobre `compute` (Reto 2)

Ejecutado mediante `flutter test test/dashboard_benchmark_test.dart`:

| Volumen de movimientos ($N$) | `DashboardCalculator.build` síncrono (prom. 10 corridas) | `compute(...)` en Isolate (1 corrida) | Decisión técnica |
| ---: | ---: | ---: | --- |
| **1 000 movimientos** | **2.845 ms** | **13.086 ms** | **No usar `compute`**: el costo de crear/serializar hacia el Isolate (~10 ms) hace a `compute` **4.6× más lento** que el cálculo síncrono. |
| **10 000 movimientos** | **11.585 ms** | **11.102 ms** | **Punto de equilibrio**: recién cerca de 10 000 registros (borde del presupuesto de 16.67 ms a 60 fps) `compute` iguala al hilo principal. |

**Decisión documentada:** para el dominio real de una billetera universitaria personal (decenas a pocos cientos de movimientos, e incluso hasta ~5 000), mantener `DashboardCalculator.build` síncrono + memoizado en `_DashboardPageState` es **más rápido, más simple y evita jank por serialización**. Se documenta el umbral de **> 10 000 movimientos** como condición objetiva para introducir `compute` en versiones futuras.

---

## 6. Limitaciones

- La medición se realizó en emulador Android (`arm64` con `gfxstream` sobre macOS), cuyo hilo de rasterización presenta picos iniciales más altos que una GPU móvil física (los 33 frames de raster > 16.67 ms ocurrieron principalmente durante la primera compilación de shaders y animaciones de transición).
- Se recomienda repetir una toma rápida en un dispositivo Android físico de gama media antes de pasar a producción abierta.
