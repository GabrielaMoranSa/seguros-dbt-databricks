-- Pagos por mes, para el informe mensual de Siniestros: una fila por mes (el de fecha_movimiento), con el número de pagos y lo pagado.
with pagos as (
    select
        cast(date_trunc('MONTH', fecha_movimiento) as date) as mes,
        pago
    from {{ ref('stg_mov_siniestros') }}
    where pago is not null  -- solo los movimientos que son pagos
)

select
    mes,
    count(*)  as n_pagos,
    sum(pago) as pagado
from pagos
group by mes
