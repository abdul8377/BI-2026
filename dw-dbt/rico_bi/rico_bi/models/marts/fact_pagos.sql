{{ config(materialized='table', schema='marts') }}

SELECT
    p.pago_id AS pago_key,

    TO_CHAR(p.fecha_emision, 'YYYYMMDD')::INT AS tiempo_key,
    v.cliente_id AS cliente_key,
    v.vendedor_id AS vendedor_key,
    v.almacen_id AS almacen_key,

    p.pago_id,
    p.venta_id,

    v.tipo_doc,
    v.serie,
    v.numero_doc,
    p.tipo_pago,
    p.estado_pago,

    p.fecha_emision,
    p.fecha_vencimiento,
    p.fecha_pago,

    p.plazo_dias,
    p.monto_total,
    p.monto_pagado,
    p.saldo_pendiente,
    p.dias_mora,
    p.es_credito,

    1 AS pago_count

FROM {{ ref('stg_pagos') }} p
INNER JOIN {{ ref('stg_ventas') }} v
    ON p.venta_id = v.venta_id
