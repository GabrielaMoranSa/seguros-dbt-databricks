with movimientos as (
SELECT
poliza_id,
tipo_movimiento,
CAST(fecha_efecto AS date) AS desde, 
LEAD(fecha_efecto) OVER (PARTITION BY poliza_id ORDER BY fecha_efecto, movimiento_id) as hasta,
prima_anual
from {{ ref('stg_mov_polizas') }})
SELECT
poliza_id,
desde,
hasta,
prima_anual
from movimientos
where tipo_movimiento <> 'ANULACION'


