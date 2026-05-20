{{ config(materialized='table', schema='marts') }}

WITH fechas AS (
    SELECT fecha_venta AS fecha
    FROM {{ ref('stg_ventas') }}
    WHERE fecha_venta IS NOT NULL

    UNION

    SELECT fecha_emision AS fecha
    FROM {{ ref('stg_pagos') }}
    WHERE fecha_emision IS NOT NULL

    UNION

    SELECT fecha_vencimiento AS fecha
    FROM {{ ref('stg_pagos') }}
    WHERE fecha_vencimiento IS NOT NULL

    UNION

    SELECT fecha_pago AS fecha
    FROM {{ ref('stg_pagos') }}
    WHERE fecha_pago IS NOT NULL
)

SELECT
    TO_CHAR(fecha, 'YYYYMMDD')::INT AS tiempo_key,
    fecha,
    EXTRACT(YEAR FROM fecha)::INT AS anio,
    EXTRACT(QUARTER FROM fecha)::INT AS trimestre,
    EXTRACT(MONTH FROM fecha)::INT AS mes,
    CASE EXTRACT(MONTH FROM fecha)::INT
        WHEN 1 THEN 'Enero'
        WHEN 2 THEN 'Febrero'
        WHEN 3 THEN 'Marzo'
        WHEN 4 THEN 'Abril'
        WHEN 5 THEN 'Mayo'
        WHEN 6 THEN 'Junio'
        WHEN 7 THEN 'Julio'
        WHEN 8 THEN 'Agosto'
        WHEN 9 THEN 'Septiembre'
        WHEN 10 THEN 'Octubre'
        WHEN 11 THEN 'Noviembre'
        WHEN 12 THEN 'Diciembre'
    END AS nombre_mes,
    EXTRACT(DAY FROM fecha)::INT AS dia,
    EXTRACT(ISODOW FROM fecha)::INT AS dia_semana,
    CASE EXTRACT(ISODOW FROM fecha)::INT
        WHEN 1 THEN 'Lunes'
        WHEN 2 THEN 'Martes'
        WHEN 3 THEN 'Miércoles'
        WHEN 4 THEN 'Jueves'
        WHEN 5 THEN 'Viernes'
        WHEN 6 THEN 'Sábado'
        WHEN 7 THEN 'Domingo'
    END AS nombre_dia,
    EXTRACT(WEEK FROM fecha)::INT AS semana_anio
FROM fechas
