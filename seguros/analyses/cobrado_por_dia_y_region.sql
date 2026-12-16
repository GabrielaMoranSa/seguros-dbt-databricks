WITH casillas AS (
    SELECT
        f.fecha,
        r.codigo_region
    FROM {{ ref('dim_fecha') }} f
    CROSS JOIN {{ ref('regiones') }} r
    WHERE f.fecha BETWEEN DATE '2026-01-01' AND DATE '2026-02-28'
),
cobros_dia AS (
    SELECT
        c.fecha_cobro AS fecha,
        p.codigo_region,
        COUNT(*) AS n_cobros,
        SUM(c.importe) AS cobrado
    FROM {{ ref('stg_cobros') }} c
    INNER JOIN {{ ref('dim_poliza') }} p
        ON c.poliza_id = p.poliza_id
    GROUP BY
        c.fecha_cobro,
        p.codigo_region
)
SELECT
    ca.fecha,
    ca.codigo_region,
    COALESCE(cd.n_cobros, 0) AS n_cobros,
    COALESCE(cd.cobrado, 0) AS cobrado
FROM casillas ca
LEFT JOIN cobros_dia cd
    ON ca.fecha = cd.fecha
   AND ca.codigo_region = cd.codigo_region
ORDER BY
    ca.fecha,
    ca.codigo_region