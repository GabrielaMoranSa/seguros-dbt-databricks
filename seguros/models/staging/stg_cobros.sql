-- recibo_id: si llega vacío, se deja en NULL, venga en raw como NULL o como texto vacío ('')
select
    cast(cobro_id as string)                      as cobro_id,
    nullif(trim(cast(recibo_id as string)), '')   as recibo_id,
    cast(poliza_id as bigint)                     as poliza_id,
    cast(fecha_cobro as date)                     as fecha_cobro,
    cast(importe as decimal(12,2))                as importe
from {{ source('raw', 'cobros') }}
