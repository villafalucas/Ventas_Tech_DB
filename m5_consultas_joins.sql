/* PREENTREGA 5 - RetailPro */

IF DB_ID('RetailPro_DB') IS NOT NULL
    DROP DATABASE RetailPro_DB;
GO
CREATE DATABASE RetailPro_DB;
GO
USE RetailPro_DB;
GO

/* 1) Tablas (PK / FK) */

-- Clientes
CREATE TABLE clientes (
    id_cliente INT IDENTITY(1,1) PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    email VARCHAR(120) UNIQUE,
    fecha_registro DATE NOT NULL,
    segmento VARCHAR(50) NOT NULL
);

-- Territorios
CREATE TABLE territorios (
    id_territorio INT IDENTITY(1,1) PRIMARY KEY,
    region VARCHAR(50) NOT NULL
);

-- Productos
CREATE TABLE productos (
    id_producto INT IDENTITY(1,1) PRIMARY KEY,
    nombre VARCHAR(120) NOT NULL,
    categoria VARCHAR(50) NOT NULL,
    precio DECIMAL(12,2) NOT NULL
);

-- Ventas Online
CREATE TABLE ventas_online (
    id_venta INT IDENTITY(1,1) PRIMARY KEY,
    id_cliente INT NOT NULL,
    id_producto INT NOT NULL,
    id_territorio INT NOT NULL,
    cantidad INT NOT NULL,
    monto_total DECIMAL(18,2) NOT NULL,
    fecha DATE NOT NULL,
    canal VARCHAR(20) NOT NULL DEFAULT 'Online',
    CONSTRAINT fk_online_cliente FOREIGN KEY (id_cliente)
        REFERENCES clientes(id_cliente),
    CONSTRAINT fk_online_producto FOREIGN KEY (id_producto)
        REFERENCES productos(id_producto),
    CONSTRAINT fk_online_territorio FOREIGN KEY (id_territorio)
        REFERENCES territorios(id_territorio)
);

-- Ventas Presenciales
CREATE TABLE ventas_presenciales (
    id_venta INT IDENTITY(1,1) PRIMARY KEY,
    id_cliente INT NOT NULL,
    id_producto INT NOT NULL,
    id_territorio INT NOT NULL,
    cantidad INT NOT NULL,
    monto_total DECIMAL(18,2) NOT NULL,
    fecha DATE NOT NULL,
    canal VARCHAR(20) NOT NULL DEFAULT 'Presencial',
    CONSTRAINT fk_presenciales_cliente FOREIGN KEY (id_cliente)
        REFERENCES clientes(id_cliente),
    CONSTRAINT fk_presenciales_producto FOREIGN KEY (id_producto)
        REFERENCES productos(id_producto),
    CONSTRAINT fk_presenciales_territorio FOREIGN KEY (id_territorio)
        REFERENCES territorios(id_territorio)
);

GO

/*2) Datos de prueba) */

-- Territorios
INSERT INTO territorios (region) VALUES
('Centro'), ('Litoral'), ('Cuyo');

-- Clientes (incluyo 1 cliente sin ventas para que la Consulta 2 encuentre “sin ventas”)
INSERT INTO clientes (nombre, email, fecha_registro, segmento) VALUES
('María López',  'maria@mail.com',  '2024-01-05', 'Retail'),
('Carlos Ruiz',  'carlos@mail.com', '2024-01-10', 'B2B'),
('Ana Gómez',    'ana@mail.com',    '2024-02-01', 'Retail'),
('Pedro Sanz',   'pedro@mail.com',  '2024-02-15', 'B2C'),
('Laura Torres', 'laura@mail.com',  '2024-03-01', 'Retail'); -- si dejamos este sin ventas -> Consulta 2 lo lista

-- Productos (incluyo 1 producto sin ventas para que la Consulta 3 lo encuentre)
INSERT INTO productos (nombre, categoria, precio) VALUES
('Laptop Pro 15',        'Computación',   1200.00),
('Mouse Inalámbrico',   'Accesorios',     28.00),
('Monitor 4K 27"',      'Computación',   450.00),
('Auriculares BT Pro',  'Audio',          120.00),
('Teclado Mecánico',    'Accesorios',     95.00),
('SSD Externo 1TB',     'Almacenamiento', 130.00); -- si dejamos este sin ventas -> Consulta 3 lo lista

GO

/*3) Ventas online/presenciales*/

-- Online: id_cliente 1-4, id_producto 1-5 (dejamos 6 sin ventas)
INSERT INTO ventas_online (id_cliente, id_producto, id_territorio, cantidad, monto_total, fecha)
VALUES
(1, 1, 1, 2, 2400.00, '2024-03-05'),
(2, 2, 2, 5, 140.00,  '2024-03-06'),
(3, 3, 2, 900.00,  '2024-03-07'),
(4, 4, 1, 120.00,  '2024-03-08');

-- Presencial: agrega otras combinaciones
INSERT INTO ventas_presenciales (id_cliente, id_producto, id_territorio, cantidad, monto_total, fecha)
VALUES
(1, 5, 1, 1, 95.00,  '2024-03-10'),
(2, 2, 3, 2, 56.00,  '2024-03-11'),
(3, 4, 3, 360.00,  '2024-03-12'),
(4, 1, 1, 1200.00, '2024-03-13');

GO

/*4) Validaciones mínimas*/
PRINT 'Validación: conteos';
SELECT 'clientes' AS tabla, COUNT(*) AS cant FROM clientes
UNION ALL SELECT 'territorios', COUNT(*) FROM territorios
UNION ALL SELECT 'productos', COUNT(*) FROM productos
UNION ALL SELECT 'ventas_online', COUNT(*) FROM ventas_online
UNION ALL SELECT 'ventas_presenciales', COUNT(*) FROM ventas_presenciales;

PRINT 'Validación: FKs (si hay violaciones, el INSERT ya falló)';
SELECT
    SUM(CASE WHEN c.id_cliente IS NULL THEN 1 ELSE 0 END) AS online_clientes_null
FROM ventas_online v
LEFT JOIN clientes c ON c.id_cliente = v.id_cliente;

SELECT
    SUM(CASE WHEN p.id_producto IS NULL THEN 1 ELSE 0 END) AS online_productos_null
FROM ventas_online v
LEFT JOIN productos p ON p.id_producto = v.id_producto;

GO

/*(m5_consultas_joins.sql)*/

-- Consulta 1:
WITH ventas_unificadas AS (
    SELECT 
        vo.id_venta,
        vo.id_cliente,
        vo.id_producto,
        vo.id_territorio,
        vo.cantidad,
        vo.fecha,
        vo.monto_total,
        'Online' AS canal
    FROM ventas_online vo

    UNION ALL

    SELECT 
        vp.id_venta,
        vp.id_cliente,
        vp.id_producto,
        vp.id_territorio,
        vp.cantidad,
        vp.fecha,
        vp.monto_total,
        'Presencial' AS canal
    FROM ventas_presenciales vp
)
SELECT 
    v.fecha,
    c.nombre AS nombre_cliente,
    c.segmento,
    t.region,
    p.nombre AS nombre_producto,
    p.categoria,
    v.cantidad,
    p.precio AS precio_unitario,
    (v.cantidad * p.precio) AS total_venta,
    v.canal
FROM ventas_unificadas v
INNER JOIN clientes c 
    ON v.id_cliente = c.id_cliente
INNER JOIN productos p 
    ON v.id_producto = p.id_producto
INNER JOIN territorios t 
    ON v.id_territorio = t.id_territorio;



-- Consulta 2: 
SELECT 
    c.nombre AS nombre_cliente,
    c.email,
    c.fecha_registro
FROM clientes c
LEFT JOIN ventas_online v 
    ON c.id_cliente = v.id_cliente
LEFT JOIN ventas_presenciales vp
    ON c.id_cliente = vp.id_cliente
WHERE v.id_venta IS NULL AND vp.id_venta IS NULL;

-- Consulta 3:
SELECT 
    p.nombre AS nombre_producto,
    p.categoria,
    p.precio
FROM productos p
LEFT JOIN ventas_online v 
    ON p.id_producto = v.id_producto
LEFT JOIN ventas_presenciales vp
    ON p.id_producto = vp.id_producto
WHERE v.id_venta IS NULL AND vp.id_venta IS NULL;

-- Consulta 4: 
WITH ventas_consolidadas AS (
    SELECT 
        id_venta,
        cantidad,
        monto_total,
        'Online' AS canal
    FROM ventas_online

    UNION ALL

    SELECT 
        id_venta,
        cantidad,
        monto_total,
        'Presencial' AS canal
    FROM ventas_presenciales
)
SELECT 
    canal,
    COUNT(id_venta) AS total_transacciones,
    SUM(cantidad) AS cantidad_unidades,
    SUM(monto_total) AS total_ventas
FROM ventas_consolidadas
GROUP BY canal;
GO
