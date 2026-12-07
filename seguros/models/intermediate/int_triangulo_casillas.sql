-- int_triangulo_casillas: las casillas del triángulo de desarrollo, sin ningún importe. Dado; va en seguros/models/intermediate/.
-- Una fila por semana de ocurrencia y semana de desarrollo:
--   semana_ocurrencia  el lunes de la semana ISO en que ocurrieron los siniestros (una fecha)
--   semana_desarrollo  cuántas semanas de calendario van de la de ocurrencia a la de la casilla (un entero: 0 es la misma semana)
--   semana_pago        el lunes de la semana de la casilla (semana_ocurrencia más 7 días por cada semana de desarrollo)
--   ha_pasado          verdadero si esa semana ya había empezado el último día cargado (la última fecha_movimiento de stg_mov_siniestros)
-- Semanas de ocurrencia: todas, de la del primer siniestro a la del último día cargado. Semanas de desarrollo: de 0 a tantas como quepan
-- entre esas dos. Orígenes y desarrollos se cruzan (cross join): existe cada casilla, tenga pagos o no.
with limites as (
    select
        cast(date_trunc('WEEK', min(fecha_ocurrencia)) as date) as primera_semana,
        cast(date_trunc('WEEK', max(fecha_movimiento)) as date) as semana_del_corte
    from {{ ref('stg_mov_siniestros') }}
),

semanas as (
    select distinct cast(date_trunc('WEEK', f.fecha) as date) as semana
    from {{ ref('dim_fecha') }} as f
    cross join limites as l
    where f.fecha between l.primera_semana and l.semana_del_corte
),

origenes as (
    select semana as semana_ocurrencia
    from semanas
),

desarrollos as (
    select cast(datediff(s.semana, l.primera_semana) / 7 as int) as semana_desarrollo
    from semanas as s
    cross join limites as l
)

select
    o.semana_ocurrencia,
    d.semana_desarrollo,
    date_add(o.semana_ocurrencia, 7 * d.semana_desarrollo)                       as semana_pago,
    date_add(o.semana_ocurrencia, 7 * d.semana_desarrollo) <= l.semana_del_corte as ha_pasado
from origenes as o
cross join desarrollos as d
cross join limites as l
