WITH poliza as (
    SELECT
    poliza_id,
    sum((dias_en_vigor/365)) as anios_exposicion
    FROM {{ ref('fct_prima_devengada') }}
    GROUP by poliza_id
), 
expo_anios as (
    SELECT
    d.codigo_region,
    sum(p.anios_exposicion)as anios_exposicion
    FROM poliza as p
    JOIN {{ ref('dim_poliza') }} as d
    on d.poliza_id = p.poliza_id
    GROUP by d.codigo_region),
siniestro as (
    SELECT
    poliza_id,
    count(distinct siniestro_id) as siniestros,
    sum(pago) as pagado,
    sum(cambio_reserva) as reserva,
    sum(pago + cambio_reserva) as incurrido
    FROM {{ ref('stg_mov_siniestros') }}
    GROUP BY poliza_id),
siniestro_region as (
    SELECT
    d.codigo_region,
    sum(siniestros) as siniestros,
    sum(incurrido) as incurrido
    FROM siniestro as s
    JOIN {{ ref('dim_poliza') }} as d
    on s.poliza_id = d.poliza_id
    GROUP BY d.codigo_region)
    SELECT
    e.codigo_region,
    round(e.anios_exposicion, 2) as anios_exposicion,
    coalesce(s.siniestros, 0) as siniestros,
    coalesce(s.incurrido, 0) as incurrido,
    round(coalesce(s.siniestros, 0) / e.anios_exposicion, 4) as frecuencia,
    round(coalesce(s.incurrido, 0)/nullif(coalesce(s.siniestros,0),0),2) as severidad
    from expo_anios as e
    LEFT JOIN siniestro_region as s
    on e.codigo_region = s.codigo_region