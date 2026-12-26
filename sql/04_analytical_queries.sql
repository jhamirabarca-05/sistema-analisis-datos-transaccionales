-- Consultas analíticas de negocio y KPIs (SQL Server / SSMS 20)

USE AnalisisTransaccionalDB;
GO

-- 1. Ticket promedio e ingresos por sucursal y categoría (ventas > S/ 1,000)
SELECT
    s.nombre_sucursal,
    cat.nombre_categoria,
    COUNT(DISTINCT t.id_transaccion)          AS total_transacciones,
    SUM(d.cantidad)                           AS unidades_vendidas,
    SUM(d.subtotal)                           AS ingresos_totales,
    CAST(AVG(t.monto_total) AS DECIMAL(12,2)) AS ticket_promedio
FROM dbo.Transacciones t
INNER JOIN dbo.Sucursales s         ON t.id_sucursal    = s.id_sucursal
INNER JOIN dbo.DetalleTransaccion d ON t.id_transaccion = d.id_transaccion
INNER JOIN dbo.Productos p          ON d.id_producto    = p.id_producto
INNER JOIN dbo.Categorias cat       ON p.id_categoria   = cat.id_categoria
WHERE t.estado = N'Completada'
GROUP BY s.nombre_sucursal, cat.nombre_categoria
HAVING SUM(d.subtotal) > 1000
ORDER BY ingresos_totales DESC;
GO

-- 2. Top 10 clientes por facturación acumulada y segmentación
SELECT TOP 10
    c.id_cliente,
    c.nombre_cliente,
    c.ciudad,
    COUNT(t.id_transaccion)                   AS frecuencia_compra,
    SUM(t.monto_total)                        AS facturacion_acumulada,
    CAST(AVG(t.monto_total) AS DECIMAL(12,2)) AS ticket_promedio,
    CASE
        WHEN SUM(t.monto_total) >= 5000 THEN N'VIP'
        WHEN SUM(t.monto_total) >= 2000 THEN N'Frecuente'
        ELSE N'Ocasional'
    END AS segmento_cliente
FROM dbo.Clientes c
INNER JOIN dbo.Transacciones t ON c.id_cliente = t.id_cliente
WHERE t.estado = N'Completada'
GROUP BY c.id_cliente, c.nombre_cliente, c.ciudad
ORDER BY facturacion_acumulada DESC;
GO

-- 3. Evolución mensual de ventas y variación porcentual (MoM %)
WITH VentasMensuales AS (
    SELECT
        FORMAT(fecha_transaccion, 'yyyy-MM') AS periodo,
        COUNT(id_transaccion)                AS total_tx,
        SUM(monto_total)                     AS ventas_mes
    FROM dbo.Transacciones
    WHERE estado = N'Completada'
    GROUP BY FORMAT(fecha_transaccion, 'yyyy-MM')
),
VentasConAnterior AS (
    SELECT
        periodo,
        total_tx,
        ventas_mes,
        LAG(ventas_mes) OVER (ORDER BY periodo) AS ventas_mes_anterior
    FROM VentasMensuales
)
SELECT
    periodo,
    total_tx,
    ventas_mes,
    ventas_mes_anterior,
    CAST(
        CASE
            WHEN ventas_mes_anterior IS NULL OR ventas_mes_anterior = 0 THEN NULL
            ELSE ((ventas_mes - ventas_mes_anterior) / ventas_mes_anterior) * 100.0
        END
    AS DECIMAL(8, 2)) AS variacion_mom_pct
FROM VentasConAnterior
ORDER BY periodo;
GO

-- 4. Anomalías: montos > promedio + 1.5 desviaciones estándar o pendientes de cobro
SELECT
    t.id_transaccion,
    t.fecha_transaccion,
    c.nombre_cliente,
    s.nombre_sucursal,
    t.monto_total,
    t.estado,
    CASE
        WHEN t.monto_total > (
            SELECT AVG(monto_total) + 1.5 * ISNULL(STDEV(monto_total), 0)
            FROM dbo.Transacciones
        ) THEN N'Alerta: Monto estadísticamente atípico'
        WHEN t.estado = N'Pendiente' THEN N'Alerta: Transacción pendiente de cobro'
        ELSE N'Revisar'
    END AS tipo_alerta
FROM dbo.Transacciones t
INNER JOIN dbo.Clientes c   ON t.id_cliente  = c.id_cliente
INNER JOIN dbo.Sucursales s ON t.id_sucursal = s.id_sucursal
WHERE t.monto_total > (
        SELECT AVG(monto_total) + 1.5 * ISNULL(STDEV(monto_total), 0)
        FROM dbo.Transacciones
      )
   OR t.estado = N'Pendiente'
ORDER BY t.monto_total DESC;
GO

-- 5. Participación porcentual por método de pago
SELECT
    metodo_pago,
    COUNT(id_transaccion) AS cantidad_operaciones,
    SUM(monto_total)      AS monto_acumulado,
    CAST(
        SUM(monto_total) * 100.0 / SUM(SUM(monto_total)) OVER ()
    AS DECIMAL(6, 2))     AS participacion_pct
FROM dbo.Transacciones
WHERE estado = N'Completada'
GROUP BY metodo_pago
ORDER BY monto_acumulado DESC;
GO

EXEC dbo.sp_ReporteMensualCategoriaSucursal @Anio = 2025;
EXEC dbo.sp_DetectarTransaccionesAtipicas @UmbralZScore = 1.80;
