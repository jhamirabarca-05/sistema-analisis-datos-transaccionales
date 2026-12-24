-- Vistas analíticas y Stored Procedures parametrizados (SQL Server / SSMS 20)

USE AnalisisTransaccionalDB;
GO

CREATE OR ALTER VIEW dbo.vw_DetalleTransaccionesCompleto AS
SELECT
    t.id_transaccion,
    t.fecha_transaccion,
    YEAR(t.fecha_transaccion)  AS anio,
    MONTH(t.fecha_transaccion) AS mes,
    FORMAT(t.fecha_transaccion, 'yyyy-MM') AS periodo_ym,
    c.id_cliente,
    c.nombre_cliente,
    c.ciudad                   AS ciudad_cliente,
    s.id_sucursal,
    s.nombre_sucursal,
    s.region,
    cat.id_categoria,
    cat.nombre_categoria,
    p.id_producto,
    p.nombre_producto,
    d.cantidad,
    d.precio_unitario,
    d.subtotal,
    t.monto_total,
    t.metodo_pago,
    t.estado
FROM dbo.Transacciones t
INNER JOIN dbo.Clientes c            ON t.id_cliente  = c.id_cliente
INNER JOIN dbo.Sucursales s          ON t.id_sucursal = s.id_sucursal
INNER JOIN dbo.DetalleTransaccion d  ON t.id_transaccion = d.id_transaccion
INNER JOIN dbo.Productos p           ON d.id_producto = p.id_producto
INNER JOIN dbo.Categorias cat        ON p.id_categoria = cat.id_categoria;
GO

CREATE OR ALTER VIEW dbo.vw_ResumenVentasMensuales AS
SELECT
    YEAR(t.fecha_transaccion)              AS anio,
    MONTH(t.fecha_transaccion)             AS mes,
    FORMAT(t.fecha_transaccion, 'yyyy-MM') AS periodo,
    COUNT(DISTINCT t.id_transaccion)       AS total_transacciones,
    SUM(t.monto_total)                     AS ventas_totales,
    CAST(AVG(t.monto_total) AS DECIMAL(12,2)) AS ticket_promedio,
    MIN(t.monto_total)                     AS ticket_minimo,
    MAX(t.monto_total)                     AS ticket_maximo
FROM dbo.Transacciones t
WHERE t.estado = N'Completada'
GROUP BY
    YEAR(t.fecha_transaccion),
    MONTH(t.fecha_transaccion),
    FORMAT(t.fecha_transaccion, 'yyyy-MM');
GO

CREATE OR ALTER PROCEDURE dbo.sp_ReporteMensualCategoriaSucursal
    @Anio        INT         = NULL,
    @IdCategoria VARCHAR(10) = NULL,
    @IdSucursal  VARCHAR(10) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        v.anio,
        v.mes,
        v.periodo_ym,
        v.nombre_sucursal,
        v.nombre_categoria,
        COUNT(DISTINCT v.id_transaccion)             AS num_transacciones,
        SUM(v.cantidad)                              AS unidades_vendidas,
        SUM(v.subtotal)                              AS ingresos_totales,
        CAST(AVG(v.subtotal) AS DECIMAL(12, 2))      AS promedio_por_linea
    FROM dbo.vw_DetalleTransaccionesCompleto v
    WHERE v.estado = N'Completada'
      AND (@Anio IS NULL OR v.anio = @Anio)
      AND (@IdCategoria IS NULL OR v.id_categoria = @IdCategoria)
      AND (@IdSucursal IS NULL OR v.id_sucursal = @IdSucursal)
    GROUP BY
        v.anio,
        v.mes,
        v.periodo_ym,
        v.nombre_sucursal,
        v.nombre_categoria
    ORDER BY
        v.anio DESC,
        v.mes DESC,
        ingresos_totales DESC;
END;
GO

CREATE OR ALTER PROCEDURE dbo.sp_DetectarTransaccionesAtipicas
    @UmbralZScore DECIMAL(5, 2) = 2.00,
    @FechaInicio  DATE          = NULL,
    @FechaFin     DATE          = NULL
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH Estadisticas AS (
        SELECT
            AVG(CAST(monto_total AS FLOAT))   AS media_monto,
            STDEV(CAST(monto_total AS FLOAT)) AS desv_estandar
        FROM dbo.Transacciones
        WHERE (@FechaInicio IS NULL OR fecha_transaccion >= @FechaInicio)
          AND (@FechaFin    IS NULL OR fecha_transaccion <= @FechaFin)
    )
    SELECT
        t.id_transaccion,
        t.fecha_transaccion,
        c.nombre_cliente,
        s.nombre_sucursal,
        t.metodo_pago,
        t.estado,
        t.monto_total,
        CAST(e.media_monto AS DECIMAL(12, 2)) AS media_historica,
        CAST(e.desv_estandar AS DECIMAL(12, 2)) AS desviacion_estandar,
        CAST(
            CASE
                WHEN e.desv_estandar = 0 OR e.desv_estandar IS NULL THEN 0
                ELSE (t.monto_total - e.media_monto) / e.desv_estandar
            END
        AS DECIMAL(6, 2)) AS z_score,
        CASE
            WHEN e.desv_estandar > 0
             AND ABS((t.monto_total - e.media_monto) / e.desv_estandar) >= @UmbralZScore
                THEN N'Monto Atípico (Outlier)'
            WHEN t.estado = N'Pendiente' AND DATEDIFF(DAY, t.fecha_transaccion, GETDATE()) > 30
                THEN N'Pendiente Vencida (>30 días)'
            ELSE N'Normal'
        END AS clasificacion_anomalia
    FROM dbo.Transacciones t
    INNER JOIN dbo.Clientes c   ON t.id_cliente  = c.id_cliente
    INNER JOIN dbo.Sucursales s ON t.id_sucursal = s.id_sucursal
    CROSS JOIN Estadisticas e
    WHERE (@FechaInicio IS NULL OR t.fecha_transaccion >= @FechaInicio)
      AND (@FechaFin    IS NULL OR t.fecha_transaccion <= @FechaFin)
      AND (
            (e.desv_estandar > 0 AND ABS((t.monto_total - e.media_monto) / e.desv_estandar) >= @UmbralZScore)
            OR (t.estado = N'Pendiente' AND DATEDIFF(DAY, t.fecha_transaccion, GETDATE()) > 30)
          )
    ORDER BY ABS((t.monto_total - e.media_monto) / NULLIF(e.desv_estandar, 0)) DESC;
END;
GO
