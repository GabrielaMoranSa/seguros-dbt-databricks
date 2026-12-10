with corte as (
    select max(fecha_movimiento) as corte
    from {{ ref('stg_mov_polizas') }}
),
recibos as (
    select r.*
    from {{ ref('stg_recibos') }} as r
    cross join corte as c
    where r.fecha_vencimiento <= c.corte
),
cobros_por_recibo as (
    select
        recibo_id,
        count(*) as n_cobros,
        sum(importe) as importe_cobrado
    from {{ ref('stg_cobros') }}
    group by recibo_id
),
recibos_cobrados as (
    select
        r.recibo_id,
        r.poliza_id,
        r.fecha_vencimiento,
        r.importe as importe_recibo,
        coalesce(cr.n_cobros, 0) as n_cobros,
        coalesce(cr.importe_cobrado, 0) as importe_cobrado
    from recibos as r
    left join cobros_por_recibo as cr
        on r.recibo_id = cr.recibo_id
),
filas_recibos as (
    select
        recibo_id,
        cast(null as string) as cobro_id,
        poliza_id,
        fecha_vencimiento,
        importe_recibo,
        n_cobros,
        importe_cobrado,
        case
            when importe_cobrado >= importe_recibo then 'cobrado'
            when importe_cobrado > 0 then 'parcial'
            else 'pendiente'
        end as estado
    from recibos_cobrados
),
filas_sin_recibo as (
    select
        c.recibo_id,
        c.cobro_id,
        c.poliza_id,
        cast(null as date) as fecha_vencimiento,
        cast(null as decimal(12,2)) as importe_recibo,
        1 as n_cobros,
        c.importe as importe_cobrado,
        'sin_recibo' as estado
    from {{ ref('stg_cobros') }} as c
    left join {{ ref('stg_recibos') }} as r
        on c.recibo_id = r.recibo_id
    where r.recibo_id is null
)
select * from filas_recibos
union all
select * from filas_sin_recibo