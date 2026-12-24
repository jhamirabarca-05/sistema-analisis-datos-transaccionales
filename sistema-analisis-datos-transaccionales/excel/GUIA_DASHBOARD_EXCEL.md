# Guía para construir el Dashboard en Excel

Pasos para armar el tablero de KPIs a partir de `data/processed/transacciones_limpias.csv` (442 registros válidos).

## 1. Importar los datos

1. En un libro nuevo de Excel, ve a **Datos → Obtener datos → Desde un archivo → Desde texto/CSV**.
2. Selecciona `data/processed/transacciones_limpias.csv`.
3. Verifica que el origen sea **65001: Unicode (UTF-8)** y el delimitador sea **Coma**.
4. Carga los datos en una hoja llamada `Datos_Limpios` y asigna a la tabla el nombre `tb_Transacciones` (**Diseño de tabla → Nombre de tabla**).

## 2. Hoja de parámetros y columnas calculadas

Crea una hoja llamada `Parametros` con una tabla de referencia por sucursal (`A1:C7`):

| id_sucursal | region | meta_mensual |
|---|---|---|
| SUC-01 | Lima Metropolitana | 25000 |
| SUC-02 | Lima Metropolitana | 20000 |
| SUC-03 | Lima Metropolitana | 18000 |
| SUC-04 | Lima Provincias | 12000 |
| SUC-05 | Sur | 15000 |
| SUC-06 | Norte | 15000 |

Agrega estas columnas calculadas al final de `tb_Transacciones`:

- **Segmento de ticket (`SI` anidados):**
  ```excel
  =SI([@[estado]]<>"Completada";"No Completada";SI([@[monto_total]]>=2000;"Ticket Alto";SI([@[monto_total]]>=500;"Ticket Medio";"Ticket Bajo")))
  ```
- **Región (`BUSCARV` o `BUSCARX`):**
  ```excel
  =BUSCARV([@[id_sucursal]];Parametros!$A$2:$C$7;2;FALSO)
  ```
  *(En Excel 365/2021+ también puedes usar `=BUSCARX([@[id_sucursal]];Parametros!$A$2:$A$7;Parametros!$B$2:$B$7;"Sin región")`).*
- **Periodo (`yyyy-mm`):**
  ```excel
  =TEXTO([@[fecha_transaccion]];"yyyy-mm")
  ```

## 3. Tablas dinámicas

En una hoja `Tablas_Dinamicas`, crea cuatro tablas dinámicas apuntando a `tb_Transacciones` (filtrando `estado = "Completada"` en las de ventas):

1. **Ventas por mes:** Filas: `fecha_transaccion` (agrupado por años y meses) | Valores: Suma de `monto_total`, Recuento de `id_transaccion` y Promedio de `monto_total`.
2. **Sucursal vs. Categoría:** Filas: `sucursal` | Columnas: `categoria` | Valores: Suma de `monto_total`.
3. **Top 10 clientes:** Filas: `nombre_cliente` (filtro *Diez mejores* por Suma de `monto_total`) | Valores: Suma de `monto_total` y Recuento de `id_transaccion`.
4. **Métodos de pago:** Filas: `metodo_pago` | Valores: Suma de `monto_total` (mostrar como `% del total general`).

## 4. Dashboard y segmentadores

1. En una hoja `Dashboard`, coloca en la parte superior tarjetas con los KPIs principales: **Ingresos Totales (S/.)**, **Transacciones Válidas (442)**, **Ticket Promedio** y **Tasa de Anomalías (11.6%)**.
2. Inserta gráficos enlazados a las tablas dinámicas: líneas para evolución mensual, barras horizontales para categorías/sucursales y Top 10 clientes, y anillos para métodos de pago.
3. Agrega segmentadores (**Analizar tabla dinámica → Insertar segmentación de datos**) para `sucursal`, `categoria`, `metodo_pago` y `estado`, y conéctalos a todas las tablas desde **Conexiones de informes**.
