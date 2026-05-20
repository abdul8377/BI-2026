{{ config(materialized='table', schema='marts') }}

SELECT
    d.detalle_id AS venta_detalle_key,

    TO_CHAR(v.fecha_venta, 'YYYYMMDD')::INT AS tiempo_key,
    v.cliente_id AS cliente_key,
    d.producto_id AS producto_key,
    v.vendedor_id AS vendedor_key,
    v.almacen_id AS almacen_key,

    v.venta_id,
    d.detalle_id,

    v.tipo_doc,
    v.serie,
    v.numero_doc,
    v.estado,
    v.tipo_pago,
    v.zona_entrega,
    v.vehiculo,
    v.chofer,
    v.repartidor,

    v.fecha_venta,

    d.unidades,
    d.kilos,
    d.precio_venta,
    d.costo_unitario,
    d.descuento,
    d.igv_porcentaje,
    d.igv_monto,
    d.subtotal,
    d.total_linea,

    ROUND(
        CASE
            WHEN d.kilos IS NOT NULL AND d.kilos > 0
                THEN d.kilos * d.costo_unitario
            ELSE d.unidades * d.costo_unitario
        END,
    2) AS costo_total,

    ROUND(
        d.total_linea -
        CASE
            WHEN d.kilos IS NOT NULL AND d.kilos > 0
                THEN d.kilos * d.costo_unitario
            ELSE d.unidades * d.costo_unitario
        END,
    2) AS margen_bruto,

    ROUND(
        CASE
            WHEN d.total_linea > 0 THEN
                (
                    (
                        d.total_linea -
                        CASE
                            WHEN d.kilos IS NOT NULL AND d.kilos > 0
                                THEN d.kilos * d.costo_unitario
                            ELSE d.unidades * d.costo_unitario
                        END
                    ) / d.total_linea
                ) * 100
            ELSE 0
        END,
    2) AS porcentaje_margen,

    1 AS venta_count

FROM {{ ref('stg_detalle_ventas') }} d
INNER JOIN {{ ref('stg_ventas') }} v
    ON d.venta_id = v.venta_id
