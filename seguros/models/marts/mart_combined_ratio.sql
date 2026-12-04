-- grano: una fila por mes (mes)
-- El combined ratio suma al loss ratio el ratio de gastos: los gastos de adquisicion y de administracion sobre la prima devengada.
-- Lee de mart_siniestralidad (una fila por mes y region) y del seed gastos_sinteticos (una fila por mes).
with siniestralidad_mes as (
    select
        mes,
        sum(prima_devengada) as prima_devengada,
        sum(incurrido)       as incurrido
    from {{ ref('mart_siniestralidad') }}
    group by mes
),

gastos_mes as (
    select
        mes,
        datos_hasta,
        gastos_adquisicion + gastos_administracion as gastos
    from {{ ref('gastos_sinteticos') }}
)

select
    s.mes,
    g.datos_hasta,
    s.prima_devengada,
    s.incurrido,
    g.gastos,
    round(s.incurrido / s.prima_devengada, 4)             as loss_ratio,
    round(g.gastos / s.prima_devengada, 4)                as ratio_gastos,
    round((s.incurrido + g.gastos) / s.prima_devengada, 4) as combined_ratio
from siniestralidad_mes as s
left join gastos_mes as g
    on s.mes = g.mes
