-- Test singular: falla si lo cobrado del mart no cuadra con los cobros de raw
with cobros_raw as (
    select
        sum(cast(importe as decimal(12,2))) as cobrado_raw
    from {{ source('raw', 'cobros') }}
),
cobros_mart as (
    select
        sum(importe_cobrado) as cobrado_mart
    from {{ ref('mart_conciliacion_cobros') }}
)
select
    r.cobrado_raw,
    m.cobrado_mart,
    m.cobrado_mart - r.cobrado_raw as diferencia
from cobros_raw as r
cross join cobros_mart as m
where r.cobrado_raw <> m.cobrado_mart