-- Esquema normalizado en 3FN para SQL Server (SSMS 20)

IF DB_ID(N'AnalisisTransaccionalDB') IS NULL
BEGIN
    CREATE DATABASE AnalisisTransaccionalDB;
END;
GO

USE AnalisisTransaccionalDB;
GO

IF OBJECT_ID(N'dbo.DetalleTransaccion', N'U') IS NOT NULL DROP TABLE dbo.DetalleTransaccion;
IF OBJECT_ID(N'dbo.Transacciones', N'U') IS NOT NULL DROP TABLE dbo.Transacciones;
IF OBJECT_ID(N'dbo.Productos', N'U') IS NOT NULL DROP TABLE dbo.Productos;
IF OBJECT_ID(N'dbo.Categorias', N'U') IS NOT NULL DROP TABLE dbo.Categorias;
IF OBJECT_ID(N'dbo.Sucursales', N'U') IS NOT NULL DROP TABLE dbo.Sucursales;
IF OBJECT_ID(N'dbo.Clientes', N'U') IS NOT NULL DROP TABLE dbo.Clientes;
GO

CREATE TABLE dbo.Clientes (
    id_cliente      VARCHAR(10)   NOT NULL,
    nombre_cliente  NVARCHAR(120) NOT NULL,
    email           NVARCHAR(120) NULL,
    ciudad          NVARCHAR(60)  NOT NULL CONSTRAINT DF_Clientes_Ciudad DEFAULT (N'Lima'),
    fecha_registro  DATE          NOT NULL CONSTRAINT DF_Clientes_FechaReg DEFAULT (GETDATE()),
    activo          BIT           NOT NULL CONSTRAINT DF_Clientes_Activo DEFAULT (1),
    CONSTRAINT PK_Clientes PRIMARY KEY CLUSTERED (id_cliente)
);
GO

CREATE TABLE dbo.Categorias (
    id_categoria      VARCHAR(10)   NOT NULL,
    nombre_categoria  NVARCHAR(80)  NOT NULL,
    descripcion       NVARCHAR(200) NULL,
    CONSTRAINT PK_Categorias PRIMARY KEY CLUSTERED (id_categoria),
    CONSTRAINT UQ_Categorias_Nombre UNIQUE (nombre_categoria)
);
GO

CREATE TABLE dbo.Productos (
    id_producto      VARCHAR(10)    NOT NULL,
    nombre_producto  NVARCHAR(150)  NOT NULL,
    id_categoria     VARCHAR(10)    NOT NULL,
    precio_unitario  DECIMAL(12, 2) NOT NULL,
    activo           BIT            NOT NULL CONSTRAINT DF_Productos_Activo DEFAULT (1),
    CONSTRAINT PK_Productos PRIMARY KEY CLUSTERED (id_producto),
    CONSTRAINT FK_Productos_Categorias FOREIGN KEY (id_categoria)
        REFERENCES dbo.Categorias (id_categoria),
    CONSTRAINT CK_Productos_Precio CHECK (precio_unitario > 0)
);
GO

CREATE TABLE dbo.Sucursales (
    id_sucursal      VARCHAR(10)  NOT NULL,
    nombre_sucursal  NVARCHAR(80) NOT NULL,
    region           NVARCHAR(60) NOT NULL,
    CONSTRAINT PK_Sucursales PRIMARY KEY CLUSTERED (id_sucursal),
    CONSTRAINT UQ_Sucursales_Nombre UNIQUE (nombre_sucursal)
);
GO

CREATE TABLE dbo.Transacciones (
    id_transaccion     VARCHAR(15)    NOT NULL,
    fecha_transaccion  DATE           NOT NULL,
    id_cliente         VARCHAR(10)    NOT NULL,
    id_sucursal        VARCHAR(10)    NOT NULL,
    metodo_pago        NVARCHAR(40)   NOT NULL,
    estado             NVARCHAR(20)   NOT NULL,
    monto_total        DECIMAL(12, 2) NOT NULL,
    CONSTRAINT PK_Transacciones PRIMARY KEY CLUSTERED (id_transaccion),
    CONSTRAINT FK_Transacciones_Clientes FOREIGN KEY (id_cliente)
        REFERENCES dbo.Clientes (id_cliente),
    CONSTRAINT FK_Transacciones_Sucursales FOREIGN KEY (id_sucursal)
        REFERENCES dbo.Sucursales (id_sucursal),
    CONSTRAINT CK_Transacciones_Monto CHECK (monto_total > 0),
    CONSTRAINT CK_Transacciones_Estado CHECK (estado IN (N'Completada', N'Pendiente', N'Anulada')),
    CONSTRAINT CK_Transacciones_Metodo CHECK (
        metodo_pago IN (N'Tarjeta Crédito', N'Tarjeta Débito', N'Transferencia', N'Yape / Plin', N'Efectivo')
    )
);
GO

CREATE TABLE dbo.DetalleTransaccion (
    id_detalle       INT            IDENTITY(1, 1) NOT NULL,
    id_transaccion   VARCHAR(15)    NOT NULL,
    id_producto      VARCHAR(10)    NOT NULL,
    cantidad         INT            NOT NULL,
    precio_unitario  DECIMAL(12, 2) NOT NULL,
    subtotal         AS (CAST(cantidad * precio_unitario AS DECIMAL(12, 2))) PERSISTED,
    CONSTRAINT PK_DetalleTransaccion PRIMARY KEY CLUSTERED (id_detalle),
    CONSTRAINT FK_Detalle_Transacciones FOREIGN KEY (id_transaccion)
        REFERENCES dbo.Transacciones (id_transaccion) ON DELETE CASCADE,
    CONSTRAINT FK_Detalle_Productos FOREIGN KEY (id_producto)
        REFERENCES dbo.Productos (id_producto),
    CONSTRAINT CK_Detalle_Cantidad CHECK (cantidad > 0),
    CONSTRAINT CK_Detalle_Precio CHECK (precio_unitario > 0)
);
GO

CREATE NONCLUSTERED INDEX IX_Transacciones_Fecha
    ON dbo.Transacciones (fecha_transaccion)
    INCLUDE (id_cliente, id_sucursal, monto_total, estado);
GO

CREATE NONCLUSTERED INDEX IX_Transacciones_Cliente
    ON dbo.Transacciones (id_cliente, fecha_transaccion)
    INCLUDE (monto_total);
GO

CREATE NONCLUSTERED INDEX IX_Transacciones_Sucursal
    ON dbo.Transacciones (id_sucursal, fecha_transaccion)
    INCLUDE (monto_total);
GO

CREATE NONCLUSTERED INDEX IX_Detalle_Transaccion_Producto
    ON dbo.DetalleTransaccion (id_transaccion, id_producto)
    INCLUDE (cantidad, precio_unitario, subtotal);
GO
