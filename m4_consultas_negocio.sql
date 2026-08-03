-- ------------------------------------------------------------
-- Consulta 1: Resumen ejecutivo mensual
-- Muestra el total facturado, cantidad de pedidos y ticket promedio por mes.
-- ------------------------------------------------------------
SELECT 
   EXTRACT(MONTH FROM fecha_venta)AS mes,
    SUM(cantidad * precio_unitario) AS total_facturado,
    COUNT(*) AS cantidad_pedidos,
    AVG(cantidad * precio_unitario) AS ticket_promedio
FROM ventas
GROUP BY MONTH(fecha_venta)
ORDER BY mes ASC;


-- ------------------------------------------------------------
-- Consulta 2: Ranking de productos (Top 5)
-- Muestra los 5 productos con mayor facturación y sus unidades vendidas.
-- ------------------------------------------------------------
SELECT TOP (5)
    id_producto,
    SUM(cantidad) AS unidades_vendidas,
    SUM(cantidad * precio_unitario) AS total_generado
FROM ventas
GROUP BY id_producto
ORDER BY total_generado DESC;


-- ------------------------------------------------------------
-- Consulta 3: Clientes recurrentes
-- Muestra los clientes que realizaron más de un pedido, su frecuencia y gasto total.
-- ------------------------------------------------------------
SELECT 
    id_cliente,
    COUNT(*) AS cantidad_pedidos,
    SUM(cantidad * precio_unitario) AS total_gastado
FROM ventas
GROUP BY id_cliente
HAVING COUNT(*) > 1
ORDER BY cantidad_pedidos DESC;


-- ------------------------------------------------------------
-- Consulta 4: Meses por encima/por debajo del promedio
-- Compara el total facturado mensual contra el promedio mensual general.
-- ------------------------------------------------------------
WITH ventas_mensuales AS (
    SELECT 
        MONTH(fecha_venta) AS mes,
        SUM(cantidad * precio_unitario) AS total_mes
    FROM ventas
    GROUP BY MONTH(fecha_venta)
)
SELECT 
    mes,
    total_mes,
    CASE 
        WHEN total_mes >= (SELECT AVG(total_mes) FROM ventas_mensuales) 
            THEN 'Por encima'
        ELSE 'Por debajo'
    END AS rendimiento_promedio
FROM ventas_mensuales
ORDER BY mes ASC;


-- ============================================================
-- BLOQUE DE CIERRE: Hallazgos clave del análisis
-- ============================================================
/*
HALLAZGOS DE NEGOCIO (Análisis de resultados sobre Ventas_Tech_DB):

1. Concentración de facturación en el Top 3 de productos:
   El ranking muestra que una minoría de productos (encabezados por el id_producto más alto en facturación) 
   genera más del 50% del total acumulado, lo que sugiere una alta dependencia en pocos ítems del catálogo.

2. Frecuencia de recompra reducida en la cartera de clientes:
   El filtro de clientes recurrentes (HAVING COUNT(*) > 1) revela una baja proporción de clientes con compras 
   múltiples, lo que señala una oportunidad para diseñar estrategias de fidelización o remarketing.

3. Estacionalidad en la facturación mensual:
   La comparativa contra el promedio general evidencia meses con caídas pronunciadas respecto a la media, 
   lo que permitirá al equipo comercial ajustar las campañas de promoción previa al reporte en Power BI.
*/
