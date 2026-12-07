with pagos as (
    SELECT
    cast(date_trunc('WEEK', fecha_ocurrencia) as date) as semana_ocurrencia,
    cast(datediff(
        cast(date_trunc('WEEK',fecha_movimiento) as date), 
        cast(date_trunc('WEEK',fecha_ocurrencia)as date)
    )/7 as int) as semana_desarrollo,
    sum(pago) as pagado
from  {{ ref('stg_mov_siniestros') }}
where tipo_movimiento = 'PAGO'
GROUP BY semana_ocurrencia,semana_desarrollo
)
select
    c.semana_ocurrencia,
    c.semana_desarrollo,
    c.semana_pago,
    case when c.ha_pasado then coalesce(p.pagado, 0) end                 as pagado,
    case when c.ha_pasado then
        sum(coalesce(p.pagado, 0)) over (partition by c.semana_ocurrencia order by c.semana_desarrollo)
    end                                                             as acumulado
from {{ ref('int_triangulo_casillas') }} as c
left join pagos as p
    on  c.semana_desarrollo = p.semana_desarrollo
    and c.semana_ocurrencia = p.semana_ocurrencia