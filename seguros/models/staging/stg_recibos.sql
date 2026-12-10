select
    cast(recibo_id as string)         as recibo_id,
    cast(poliza_id as bigint)         as poliza_id,
    cast(fecha_emision as date)       as fecha_emision,
    cast(fecha_vencimiento as date)   as fecha_vencimiento,
    cast(importe as decimal(12,2))    as importe
from {{ source('raw', 'recibos') }}
