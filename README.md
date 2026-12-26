# Sistema de Análisis y Control de Datos Transaccionales

Proyecto práctico de análisis de datos enfocado en validar calidad de información, modelarla en una base relacional en SQL Server y explotarla mediante KPIs en Microsoft Excel.

## Qué problema resuelve

En operaciones comerciales reales, los archivos exportados suelen llegar con duplicados, fechas mal formateadas, montos negativos, valores nulos o registros atípicos que distorsionan cualquier reporte si se cargan directo a un dashboard.

Este proyecto implementa un flujo completo de control y análisis en cuatro etapas:

```text
CSV crudo (data/raw/transacciones_raw.csv)
   │
   ▼
Validador en Java (POO) ──▶ Separa registros válidos de anomalías
   │
   ├──▶ data/processed/transacciones_limpias.csv ──▶ Excel (Dashboard de KPIs)
   │                                              └──▶ SQL Server (3FN, Vistas, SPs y Consultas)
   └──▶ data/processed/reporte_anomalias.csv
```

## Resultados del validador sobre el dataset actual

Al procesar los **500 registros** de `data/raw/transacciones_raw.csv`, el módulo Java separa:

- **Registros válidos (`transacciones_limpias.csv`):** 442 (88.4%)
- **Registros rechazados (`reporte_anomalias.csv`):** 58 (11.6%)
  - Monto atípico (outlier estadístico por IQR): 19
  - Fecha inválida o mal formateada: 10
  - Monto negativo o cero: 10
  - Campo crítico nulo o vacío: 10
  - ID de transacción duplicado: 9

## Tecnologías usadas

- **Java 17+** (POO, `List`, `Set`, `Map`, `LocalDate` con validación estricta, cálculo de umbral por IQR).
- **Microsoft SQL Server / T-SQL (SSMS 20)** (modelo en 3FN, restricciones `CHECK`, índices, vistas, procedimientos almacenados, CTEs y funciones de ventana).
- **Microsoft Excel** (Power Query / importación UTF-8, `SI` anidados, `BUSCARV`/`BUSCARX`, tablas dinámicas y segmentadores).

## Estructura del proyecto

```text
sistema-analisis-datos-transaccionales/
├── data/
│   ├── raw/transacciones_raw.csv
│   └── processed/
│       ├── transacciones_limpias.csv
│       └── reporte_anomalias.csv
├── sql/
│   ├── 01_schema_ddl.sql
│   ├── 02_seed_data.sql
│   ├── 03_views_and_sp.sql
│   └── 04_analytical_queries.sql
├── java-validator/
│   ├── pom.xml
│   └── src/main/java/com/analisis/
├── excel/
│   └── GUIA_DASHBOARD_EXCEL.md
└── docs/
    └── screenshots/
```

## Cómo ejecutarlo

### 1. Validador en Java

Requisitos: JDK 17 o superior instalado.

Desde la carpeta `java-validator/`:

```bash
javac -encoding UTF-8 -d out src/main/java/com/analisis/model/*.java src/main/java/com/analisis/service/*.java src/main/java/com/analisis/Main.java
java -cp out com.analisis.Main
```

*(En Windows PowerShell puedes usar `/` o `\` en las rutas de `src`).*  
Si tienes Maven instalado:

```bash
mvn compile exec:java -Dexec.mainClass="com.analisis.Main"
```

### 2. Base de datos y consultas en SQL Server (SSMS 20)

Abre SQL Server Management Studio y ejecuta los scripts en orden:

1. `sql/01_schema_ddl.sql`: crea la base `AnalisisTransaccionalDB`, las 6 tablas en 3FN (`Clientes`, `Categorias`, `Productos`, `Sucursales`, `Transacciones`, `DetalleTransaccion`) y sus índices.
2. `sql/02_seed_data.sql`: carga los catálogos base y transacciones de muestra (incluye un bloque `BULK INSERT` comentado por si deseas importar `transacciones_limpias.csv`).
3. `sql/03_views_and_sp.sql`: crea las vistas `vw_DetalleTransaccionesCompleto` y `vw_ResumenVentasMensuales`, además de los procedimientos `sp_ReporteMensualCategoriaSucursal` y `sp_DetectarTransaccionesAtipicas`.
4. `sql/04_analytical_queries.sql`: ejecuta 5 consultas de negocio (ticket promedio por sucursal/categoría, Top 10 clientes con segmentación, variación mensual MoM %, detección de anomalías por desviación estándar y participación por método de pago).

### 3. Dashboard en Excel

Revisa la guía en [`excel/GUIA_DASHBOARD_EXCEL.md`](excel/GUIA_DASHBOARD_EXCEL.md) para importar `data/processed/transacciones_limpias.csv` y armar las tablas dinámicas, columnas calculadas y segmentadores.

## Capturas

Guarda tus capturas en `docs/screenshots/` y enlázalas aquí antes de publicar:

- **Consola del validador Java:** `docs/screenshots/01_validador_java.png` *(pendiente)*
- **Resultados en SSMS:** `docs/screenshots/02_consultas_sql.png` *(pendiente)*
- **Dashboard en Excel:** `docs/screenshots/03_dashboard_excel.png` *(pendiente)*

## Autor

**Jhamir Alexander Abarca Sanchez**  
- GitHub: [github.com/jhamirabarca-05](https://github.com/jhamirabarca-05)
- LinkedIn: [linkedin.com/in/jhamir-abarca](https://www.linkedin.com/in/jhamir-abarca)
