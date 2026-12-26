-- Carga de catálogos base y transacciones válidas de muestra (2025 - 2026)

USE AnalisisTransaccionalDB;
GO

INSERT INTO dbo.Categorias (id_categoria, nombre_categoria, descripcion) VALUES
('CAT-01', N'Tecnología',           N'Equipos de cómputo, monitores y almacenamiento'),
('CAT-02', N'Accesorios',           N'Periféricos y accesorios de escritorio'),
('CAT-03', N'Oficina',              N'Mobiliario y equipos de impresión'),
('CAT-04', N'Redes & Conectividad', N'Routers, switches y cableado estructurado'),
('CAT-05', N'Software & Licencias', N'Licencias de productividad y seguridad');
GO

INSERT INTO dbo.Sucursales (id_sucursal, nombre_sucursal, region) VALUES
('SUC-01', N'Lima Centro', N'Lima Metropolitana'),
('SUC-02', N'Lima Norte',  N'Lima Metropolitana'),
('SUC-03', N'Lima Sur',    N'Lima Metropolitana'),
('SUC-04', N'Huacho',      N'Lima Provincias'),
('SUC-05', N'Arequipa',    N'Sur'),
('SUC-06', N'Trujillo',    N'Norte');
GO

INSERT INTO dbo.Clientes (id_cliente, nombre_cliente, email, ciudad) VALUES
('CLI-001', N'Carlos Mendoza Quispe',      N'carlos.mendoza@correo.pe',   N'Lima'),
('CLI-002', N'Lucía Fernández Rojas',      N'lucia.fernandez@correo.pe',  N'Lima'),
('CLI-003', N'Jorge Luis Paredes Vega',    N'jorge.paredes@correo.pe',    N'Huacho'),
('CLI-004', N'María Elena Torres Chávez',  N'maria.torres@correo.pe',     N'Arequipa'),
('CLI-005', N'Andrés Castillo Huamán',     N'andres.castillo@correo.pe',  N'Trujillo'),
('CLI-006', N'Valeria Gutiérrez Salazar',  N'valeria.gutierrez@correo.pe',N'Lima'),
('CLI-007', N'Diego Alejandro Flores Díaz',N'diego.flores@correo.pe',     N'Lima'),
('CLI-008', N'Sofía Navarro Morales',      N'sofia.navarro@correo.pe',    N'Huacho'),
('CLI-009', N'Ricardo Ramírez León',       N'ricardo.ramirez@correo.pe',  N'Lima'),
('CLI-010', N'Camila Herrera Vargas',      N'camila.herrera@correo.pe',   N'Arequipa'),
('CLI-011', N'Fernando Quispe Mamani',     N'fernando.quispe@correo.pe',  N'Lima'),
('CLI-012', N'Gabriela Sánchez Cruz',      N'gabriela.sanchez@correo.pe', N'Trujillo');
GO

INSERT INTO dbo.Productos (id_producto, nombre_producto, id_categoria, precio_unitario) VALUES
('PRD-001', N'Laptop Lenovo IdeaPad 15',               'CAT-01', 2450.00),
('PRD-002', N'Monitor Samsung 24 pulgadas',            'CAT-01',  620.00),
('PRD-003', N'Mouse Inalámbrico Logitech M185',        'CAT-02',   55.00),
('PRD-004', N'Teclado Mecánico Redragon',              'CAT-02',  165.00),
('PRD-005', N'Impresora Multifuncional Epson L3250',   'CAT-03',  780.00),
('PRD-006', N'Silla Ergonómica Ejecutiva',             'CAT-03',  490.00),
('PRD-007', N'Disco SSD NVMe 1TB Kingston',            'CAT-01',  310.00),
('PRD-008', N'Router Wi-Fi 6 TP-Link AX1800',          'CAT-04',  290.00),
('PRD-009', N'Switch Gigabit 8 Puertos',               'CAT-04',  135.00),
('PRD-010', N'Licencia Microsoft 365 Personal 1 Año',  'CAT-05',  240.00),
('PRD-011', N'Antivirus Kaspersky Total Security',     'CAT-05',  110.00),
('PRD-012', N'Audífonos HyperX Cloud Stinger',         'CAT-02',  195.00),
('PRD-013', N'Webcam Full HD 1080p',                   'CAT-02',  140.00),
('PRD-014', N'Escritorio Melamina 120cm',              'CAT-03',  380.00),
('PRD-015', N'Cable Red Cat6 10m',                     'CAT-04',   38.00);
GO

INSERT INTO dbo.Transacciones (id_transaccion, fecha_transaccion, id_cliente, id_sucursal, metodo_pago, estado, monto_total) VALUES
('TX-2025001', '2025-01-12', 'CLI-001', 'SUC-01', N'Tarjeta Crédito', N'Completada', 2450.00),
('TX-2025002', '2025-01-25', 'CLI-002', 'SUC-02', N'Yape / Plin',     N'Completada',  330.00),
('TX-2025003', '2025-02-08', 'CLI-003', 'SUC-04', N'Transferencia',   N'Completada', 1240.00),
('TX-2025004', '2025-02-19', 'CLI-004', 'SUC-05', N'Tarjeta Débito',  N'Completada',  780.00),
('TX-2025005', '2025-03-05', 'CLI-005', 'SUC-06', N'Efectivo',        N'Completada',  490.00),
('TX-2025006', '2025-03-22', 'CLI-001', 'SUC-01', N'Tarjeta Crédito', N'Completada',  930.00),
('TX-2025007', '2025-04-11', 'CLI-006', 'SUC-03', N'Transferencia',   N'Completada', 4900.00),
('TX-2025008', '2025-04-27', 'CLI-007', 'SUC-01', N'Yape / Plin',     N'Completada',  290.00),
('TX-2025009', '2025-05-14', 'CLI-008', 'SUC-04', N'Tarjeta Débito',  N'Pendiente',   760.00),
('TX-2025010', '2025-06-03', 'CLI-009', 'SUC-02', N'Tarjeta Crédito', N'Completada', 1560.00),
('TX-2025011', '2025-07-18', 'CLI-010', 'SUC-05', N'Transferencia',   N'Completada', 2450.00),
('TX-2025012', '2025-08-09', 'CLI-011', 'SUC-01', N'Yape / Plin',     N'Completada',  480.00),
('TX-2025013', '2025-09-21', 'CLI-012', 'SUC-06', N'Tarjeta Débito',  N'Completada',  620.00),
('TX-2025014', '2025-10-15', 'CLI-002', 'SUC-02', N'Tarjeta Crédito', N'Completada', 2450.00),
('TX-2025015', '2025-11-28', 'CLI-003', 'SUC-04', N'Transferencia',   N'Completada', 1470.00),
('TX-2025016', '2025-12-10', 'CLI-001', 'SUC-01', N'Tarjeta Crédito', N'Completada', 3070.00),
('TX-2026001', '2026-01-14', 'CLI-004', 'SUC-05', N'Transferencia',   N'Completada', 2450.00),
('TX-2026002', '2026-02-06', 'CLI-006', 'SUC-03', N'Tarjeta Débito',  N'Completada',  870.00),
('TX-2026003', '2026-03-19', 'CLI-007', 'SUC-01', N'Yape / Plin',     N'Completada',  390.00),
('TX-2026004', '2026-04-22', 'CLI-009', 'SUC-02', N'Tarjeta Crédito', N'Completada', 7350.00),
('TX-2026005', '2026-05-11', 'CLI-011', 'SUC-01', N'Transferencia',   N'Pendiente',  1240.00),
('TX-2026006', '2026-06-29', 'CLI-005', 'SUC-06', N'Efectivo',        N'Completada',  580.00);
GO

INSERT INTO dbo.DetalleTransaccion (id_transaccion, id_producto, cantidad, precio_unitario) VALUES
('TX-2025001', 'PRD-001', 1, 2450.00),
('TX-2025002', 'PRD-004', 2,  165.00),
('TX-2025003', 'PRD-002', 2,  620.00),
('TX-2025004', 'PRD-005', 1,  780.00),
('TX-2025005', 'PRD-006', 1,  490.00),
('TX-2025006', 'PRD-007', 3,  310.00),
('TX-2025007', 'PRD-001', 2, 2450.00),
('TX-2025008', 'PRD-008', 1,  290.00),
('TX-2025009', 'PRD-014', 2,  380.00),
('TX-2025010', 'PRD-005', 2,  780.00),
('TX-2025011', 'PRD-001', 1, 2450.00),
('TX-2025012', 'PRD-010', 2,  240.00),
('TX-2025013', 'PRD-002', 1,  620.00),
('TX-2025014', 'PRD-001', 1, 2450.00),
('TX-2025015', 'PRD-006', 3,  490.00),
('TX-2025016', 'PRD-001', 1, 2450.00),
('TX-2025016', 'PRD-002', 1,  620.00),
('TX-2026001', 'PRD-001', 1, 2450.00),
('TX-2026002', 'PRD-008', 3,  290.00),
('TX-2026003', 'PRD-012', 2,  195.00),
('TX-2026004', 'PRD-001', 3, 2450.00),
('TX-2026005', 'PRD-002', 2,  620.00),
('TX-2026006', 'PRD-008', 2,  290.00);
GO

/*
-- Carga masiva opcional desde data/processed/transacciones_limpias.csv (ajustar ruta local)
CREATE TABLE dbo.StagingTransaccionesLimpias (
    id_transaccion     VARCHAR(15),
    fecha_transaccion  DATE,
    id_cliente         VARCHAR(10),
    nombre_cliente     NVARCHAR(120),
    id_sucursal        VARCHAR(10),
    sucursal           NVARCHAR(80),
    id_producto        VARCHAR(10),
    producto           NVARCHAR(150),
    categoria          NVARCHAR(80),
    cantidad           INT,
    precio_unitario    DECIMAL(12,2),
    monto_total        DECIMAL(12,2),
    metodo_pago        NVARCHAR(40),
    estado             NVARCHAR(20)
);

BULK INSERT dbo.StagingTransaccionesLimpias
FROM 'C:\ruta\local\sistema-analisis-datos-transaccionales\data\processed\transacciones_limpias.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    CODEPAGE = '65001',
    TABLOCK
);
*/
