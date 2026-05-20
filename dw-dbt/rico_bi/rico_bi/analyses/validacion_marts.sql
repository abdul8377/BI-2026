-- =====================================================
-- validacion_marts.sql
-- VALIDACIÓN FINAL DE LA CAPA MARTS
-- Proyecto BI - Corporación Rico S.A.C.
-- PostgreSQL + dbt
-- =====================================================

-- =====================================================
-- 01. CONTEO GENERAL DE TABLAS MARTS
-- =====================================================

SELECT 'dim_cliente' AS tabla, COUNT(*) AS total FROM {{ ref('dim_cliente') }}
UNION ALL
SELECT 'dim_producto', COUNT(*) FROM {{ ref('dim_producto') }}
UNION ALL
SELECT 'dim_vendedor', COUNT(*) FROM {{ ref('dim_vendedor') }}
UNION ALL
SELECT 'dim_almacen', COUNT(*) FROM {{ ref('dim_almacen') }}
UNION ALL
SELECT 'dim_tiempo', COUNT(*) FROM {{ ref('dim_tiempo') }}
UNION ALL
SELECT 'fact_ventas', COUNT(*) FROM {{ ref('fact_ventas') }}
UNION ALL
SELECT 'fact_pagos', COUNT(*) FROM {{ ref('fact_pagos') }};

-- =====================================================
-- 02. VALIDACIÓN DE FACT_VENTAS CONTRA RAW
-- =====================================================

SELECT
    'raw.detalle_ventas' AS tabla,
    COUNT(*) AS total
FROM {{ source('raw', 'detalle_ventas') }}
UNION ALL
SELECT
    'marts.fact_ventas',
    COUNT(*)
FROM {{ ref('fact_ventas') }};

-- =====================================================
-- 03. VALIDACIÓN DE FACT_PAGOS CONTRA RAW
-- =====================================================

SELECT
    'raw.pagos' AS tabla,
    COUNT(*) AS total
FROM {{ source('raw', 'pagos') }}
UNION ALL
SELECT
    'marts.fact_pagos',
    COUNT(*)
FROM {{ ref('fact_pagos') }};

-- =====================================================
-- 04. VALIDACIÓN DE VENTAS TOTALES RAW VS MARTS
-- =====================================================

SELECT
    ROUND((SELECT SUM(total_linea) FROM {{ source('raw', 'detalle_ventas') }}), 2) AS ventas_raw,
    ROUND((SELECT SUM(total_linea) FROM {{ ref('fact_ventas') }}), 2) AS ventas_marts,
    ROUND(
        ABS(
            (SELECT SUM(total_linea) FROM {{ source('raw', 'detalle_ventas') }})
            -
            (SELECT SUM(total_linea) FROM {{ ref('fact_ventas') }})
        ),
    2) AS diferencia;

-- =====================================================
-- 05. VALIDACIÓN DE PAGOS TOTALES RAW VS MARTS
-- =====================================================

SELECT
    ROUND((SELECT SUM(monto_total) FROM {{ source('raw', 'pagos') }}), 2) AS pagos_raw,
    ROUND((SELECT SUM(monto_total) FROM {{ ref('fact_pagos') }}), 2) AS pagos_marts,
    ROUND(
        ABS(
            (SELECT SUM(monto_total) FROM {{ source('raw', 'pagos') }})
            -
            (SELECT SUM(monto_total) FROM {{ ref('fact_pagos') }})
        ),
    2) AS diferencia;

-- =====================================================
-- 06. INDICADORES GENERALES DE VENTAS
-- =====================================================

SELECT
    ROUND(SUM(total_linea), 2) AS ventas_totales,
    ROUND(SUM(costo_total), 2) AS costos_totales,
    ROUND(SUM(margen_bruto), 2) AS margen_bruto_total,
    ROUND((SUM(margen_bruto) / SUM(total_linea)) * 100, 2) AS porcentaje_margen_global,
    ROUND(AVG(porcentaje_margen), 2) AS porcentaje_margen_promedio,
    ROUND(SUM(kilos), 2) AS kilos_totales,
    ROUND(SUM(unidades), 2) AS unidades_totales,
    COUNT(*) AS lineas_venta,
    COUNT(DISTINCT venta_id) AS total_ventas
FROM {{ ref('fact_ventas') }};

-- =====================================================
-- 07. INDICADORES GENERALES DE PAGOS
-- =====================================================

SELECT
    ROUND(SUM(monto_total), 2) AS monto_total,
    ROUND(SUM(monto_pagado), 2) AS monto_pagado,
    ROUND(SUM(saldo_pendiente), 2) AS saldo_pendiente,
    ROUND((SUM(monto_pagado) / SUM(monto_total)) * 100, 2) AS porcentaje_cobrado,
    ROUND((SUM(saldo_pendiente) / SUM(monto_total)) * 100, 2) AS porcentaje_pendiente,
    ROUND(AVG(dias_mora), 2) AS dias_mora_promedio,
    COUNT(*) AS total_pagos
FROM {{ ref('fact_pagos') }};

-- =====================================================
-- 08. TOP 10 PRODUCTOS POR VENTAS
-- =====================================================

SELECT
    dp.nombre_producto,
    dp.categoria,
    ROUND(SUM(fv.total_linea), 2) AS ventas_totales,
    ROUND(SUM(fv.margen_bruto), 2) AS margen_bruto,
    ROUND(SUM(fv.kilos), 2) AS kilos_vendidos,
    ROUND(SUM(fv.unidades), 2) AS unidades_vendidas
FROM {{ ref('fact_ventas') }} fv
INNER JOIN {{ ref('dim_producto') }} dp
    ON fv.producto_key = dp.producto_key
GROUP BY
    dp.nombre_producto,
    dp.categoria
ORDER BY ventas_totales DESC
LIMIT 10;

-- =====================================================
-- 09. TOP 10 CLIENTES POR VENTAS
-- =====================================================

SELECT
    dc.razon_social,
    dc.tipo_cliente,
    dc.ciudad,
    ROUND(SUM(fv.total_linea), 2) AS ventas_totales,
    COUNT(DISTINCT fv.venta_id) AS cantidad_ventas
FROM {{ ref('fact_ventas') }} fv
INNER JOIN {{ ref('dim_cliente') }} dc
    ON fv.cliente_key = dc.cliente_key
GROUP BY
    dc.razon_social,
    dc.tipo_cliente,
    dc.ciudad
ORDER BY ventas_totales DESC
LIMIT 10;

-- =====================================================
-- 10. VENTAS POR VENDEDOR
-- =====================================================

SELECT
    dv.nombre_vendedor,
    dv.zona,
    ROUND(SUM(fv.total_linea), 2) AS ventas_totales,
    ROUND(SUM(fv.margen_bruto), 2) AS margen_bruto,
    COUNT(DISTINCT fv.venta_id) AS cantidad_ventas
FROM {{ ref('fact_ventas') }} fv
INNER JOIN {{ ref('dim_vendedor') }} dv
    ON fv.vendedor_key = dv.vendedor_key
GROUP BY
    dv.nombre_vendedor,
    dv.zona
ORDER BY ventas_totales DESC;

-- =====================================================
-- 11. VENTAS POR ALMACÉN
-- =====================================================

SELECT
    da.nombre_almacen,
    da.ciudad,
    ROUND(SUM(fv.total_linea), 2) AS ventas_totales,
    ROUND(SUM(fv.margen_bruto), 2) AS margen_bruto,
    COUNT(DISTINCT fv.venta_id) AS cantidad_ventas
FROM {{ ref('fact_ventas') }} fv
INNER JOIN {{ ref('dim_almacen') }} da
    ON fv.almacen_key = da.almacen_key
GROUP BY
    da.nombre_almacen,
    da.ciudad
ORDER BY ventas_totales DESC;

-- =====================================================
-- 12. VENTAS POR AÑO Y MES
-- =====================================================

SELECT
    dt.anio,
    dt.mes,
    dt.nombre_mes,
    ROUND(SUM(fv.total_linea), 2) AS ventas_totales,
    ROUND(SUM(fv.margen_bruto), 2) AS margen_bruto,
    COUNT(DISTINCT fv.venta_id) AS cantidad_ventas
FROM {{ ref('fact_ventas') }} fv
INNER JOIN {{ ref('dim_tiempo') }} dt
    ON fv.tiempo_key = dt.tiempo_key
GROUP BY
    dt.anio,
    dt.mes,
    dt.nombre_mes
ORDER BY
    dt.anio,
    dt.mes;

-- =====================================================
-- 13. COBRANZA POR ESTADO DE PAGO
-- =====================================================

SELECT
    estado_pago,
    COUNT(*) AS cantidad_pagos,
    ROUND(SUM(monto_total), 2) AS monto_total,
    ROUND(SUM(monto_pagado), 2) AS monto_pagado,
    ROUND(SUM(saldo_pendiente), 2) AS saldo_pendiente
FROM {{ ref('fact_pagos') }}
GROUP BY estado_pago
ORDER BY monto_total DESC;

-- =====================================================
-- 14. PAGOS AL CRÉDITO VS CONTADO
-- =====================================================

SELECT
    CASE
        WHEN es_credito = true THEN 'Crédito'
        ELSE 'Contado'
    END AS tipo_operacion,
    COUNT(*) AS cantidad_pagos,
    ROUND(SUM(monto_total), 2) AS monto_total,
    ROUND(SUM(monto_pagado), 2) AS monto_pagado,
    ROUND(SUM(saldo_pendiente), 2) AS saldo_pendiente,
    ROUND(AVG(dias_mora), 2) AS dias_mora_promedio
FROM {{ ref('fact_pagos') }}
GROUP BY
    CASE
        WHEN es_credito = true THEN 'Crédito'
        ELSE 'Contado'
    END;
