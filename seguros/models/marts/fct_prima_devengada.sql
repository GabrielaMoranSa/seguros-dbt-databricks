with cortes as (
    SELECT
    MAX(fecha_movimiento) as corte
    from {{ ref('stg_mov_polizas') }}
),
dias as (
    select
        t.poliza_id,
        f.fecha,
        t.prima_anual
    from {{ ref('int_poliza_tramos') }} as t
    join {{ ref('dim_fecha') }} as f
        on f.fecha >= t.desde
        and (t.hasta is null or f.fecha < t.hasta)
    cross join cortes as c
    where f.fecha <= c.corte
)
select
    poliza_id,
    cast(date_trunc('MONTH', fecha) as date) as mes,
    count(*) as dias_en_vigor,
    sum(prima_anual)/365 as prima_devengada
from dias
group by poliza_id, cast(date_trunc('MONTH', fecha) as date)