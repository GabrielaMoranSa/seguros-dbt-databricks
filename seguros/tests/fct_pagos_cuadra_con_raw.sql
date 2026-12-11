-- Test singular: falla si fct_pagos no cuadra con los movimientos PAGO de raw, en número de pagos o en importe pagado
-- El pago de raw se pasa a decimal(12,2) antes de sumar, como en stg_mov_siniestros
{{ config(severity = 'error') }}
with pagos_raw as (
    select
        count(*)                         as pagos,
        sum(cast(pago as decimal(12,2))) as pagado
    from {{ source('raw', 'mov_siniestros') }}
    where tipo = 'PAGO'
),
pagos_fct as (
    select
        count(*)  as pagos,
        sum(pago) as pagado
    from {{ ref('fct_pagos') }}
)
select
    r.pagos  as pagos_raw,
    f.pagos  as pagos_fct,
    r.pagado as pagado_raw,
    f.pagado as pagado_fct
from pagos_raw as r
cross join pagos_fct as f
where r.pagos <> f.pagos
   or r.pagado <> f.pagado
