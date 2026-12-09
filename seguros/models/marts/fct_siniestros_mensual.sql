with cortes as (
    SELECT
    MAX(fecha_movimiento) as corte
    from {{ ref('stg_mov_polizas') }}
),
cierres as (
    SELECT
    last_day(d.fecha) as fecha_cierre
    from {{ ref('dim_fecha') }} d
    CROSS JOIN cortes as c
    where d.fecha = last_day (d.fecha) and d.fecha <= c.corte),
movimientos as (
    SELECT
    m.siniestro_id,
    m.poliza_id,
    ci.fecha_cierre,
    m.fecha_movimiento,
    m.tipo_movimiento,
    m.cambio_reserva,
    m.pago
    FROM {{ ref('stg_mov_siniestros') }} as m
    JOIN cierres as ci
    ON m.fecha_movimiento <= ci.fecha_cierre
), tramos as (
    SELECT 
    siniestro_id,
    tipo_movimiento,
    fecha_movimiento as desde,
    LEAD(fecha_movimiento) OVER (PARTITION BY siniestro_id ORDER BY fecha_movimiento, movimiento_id) as hasta
    FROM {{ ref('stg_mov_siniestros') }} 
), estados as (
    select
        t.siniestro_id,
        ci.fecha_cierre,
        case when t.tipo_movimiento = 'CIERRE' then 'cerrado'
             else 'abierto'
        end as estado
    from tramos as t
    join cierres as ci
        on ci.fecha_cierre >= t.desde
        and (t.hasta is null or ci.fecha_cierre < t.hasta)
), importes as (
    select
        siniestro_id,
        poliza_id,
        fecha_cierre,
        sum(cambio_reserva) as reserva,
        sum(pago) as pagado_acumulado
    from movimientos
    group by siniestro_id, poliza_id, fecha_cierre
)
select
    i.siniestro_id,
    i.poliza_id,
    i.fecha_cierre,
    e.estado,
    i.reserva,
    i.pagado_acumulado
from importes as i
join estados as e
    on i.siniestro_id = e.siniestro_id
    and i.fecha_cierre = e.fecha_cierre