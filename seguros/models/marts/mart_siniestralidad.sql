with prima as (
SELECT
f.mes,
d.codigo_region,
sum(f.prima_devengada) as prima_devengada
from {{ref('fct_prima_devengada') }} as f
LEFT JOIN {{ ref('dim_poliza') }} as d
on f.poliza_id=d.poliza_id 
GROUP BY d.codigo_region, f.mes
), siniestros as (
SELECT
d.codigo_region,
cast(date_trunc('MONTH', s.fecha_movimiento) as date) as mes,
sum(s.pago) AS pagado,
SUM(s.cambio_reserva) AS reserva
from {{ ref('stg_mov_siniestros') }} as s
LEFT JOIN  {{ref('dim_poliza') }} as d
on s.poliza_id=d.poliza_id 
GROUP BY mes, d.codigo_region
)
SELECT
p.mes,
p.codigo_region,
p.prima_devengada,
COALESCE(s.pagado,0) as pagado,
COALESCE(s.reserva,0) as reserva,
COALESCE(s.pagado,0)+COALESCE(s.reserva,0) as incurrido,
ROUND((COALESCE(s.pagado,0)+COALESCE(s.reserva,0))/p.prima_devengada,4) as loss_ratio
from prima as p
LEFT JOIN siniestros as s
on p.mes = s.mes
and p.codigo_region = s.codigo_region