-- Cuántos siniestros hay por región y número de pagos, con 0 donde no hay ninguno.

WITH pagos_por_siniestro AS (
  SELECT
    siniestro_id,
    poliza_id,
    COUNT(CASE WHEN tipo_movimiento = 'PAGO' THEN 1 END) AS n_pagos
  FROM {{ ref('stg_mov_siniestros') }}
  GROUP BY
    siniestro_id,
    poliza_id
),
max_pagos AS (
  SELECT COALESCE(MAX(n_pagos), 0) AS max_n
  FROM pagos_por_siniestro
),
numeros AS (
  SELECT
    ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) - 1 AS n_pagos
  FROM {{ ref('stg_mov_siniestros') }}
),
rango_n_pagos AS (
  SELECT n.n_pagos
  FROM numeros n
  CROSS JOIN max_pagos m
  WHERE n.n_pagos <= m.max_n
),
siniestros_con_region AS (
  SELECT
    p.codigo_region,
    s.siniestro_id,
    s.n_pagos
  FROM pagos_por_siniestro s
  INNER JOIN {{ ref('dim_poliza') }} p
    ON s.poliza_id = p.poliza_id
),
combinaciones AS (
  SELECT
    r.codigo_region,
    n.n_pagos
FROM {{ ref('regiones') }} r
  CROSS JOIN rango_n_pagos n
),
conteo_siniestros AS (
  SELECT
    codigo_region,
    n_pagos,
    COUNT(DISTINCT siniestro_id) AS siniestros
  FROM siniestros_con_region
  GROUP BY
    codigo_region,
    n_pagos
)
SELECT
  comb.codigo_region,
  comb.n_pagos,
  COALESCE(c.siniestros, 0) AS siniestros
FROM combinaciones comb
LEFT JOIN conteo_siniestros c
  ON comb.codigo_region = c.codigo_region
  AND comb.n_pagos = c.n_pagos
ORDER BY
  comb.codigo_region,
  comb.n_pagos  