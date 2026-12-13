WITH eventos AS (
  SELECT
    'EGRESO' AS fuente,
    anio_analisis,
    clave_municipio
  FROM
    `proyectomineria-511105.preparado_dw.egresos_integrados`

  UNION ALL

  SELECT
    'DEFUNCION' AS fuente,
    anio_analisis,
    clave_municipio
  FROM
    `proyectomineria-511105.preparado_dw.defunciones_integradas`
),

-- Municipios existentes en CONAPO por año.
conapo_municipios AS (
  SELECT DISTINCT
    anio_analisis,
    clave_municipio
  FROM
    `proyectomineria-511105.preparado_dw.conapo_integrado`
),

totales_conapo AS (
  SELECT
    anio_analisis,
    COUNT(*) AS municipios_conapo
  FROM conapo_municipios
  GROUP BY anio_analisis
),

-- Eventos agrupados por año y municipio.
eventos_por_municipio AS (
  SELECT
    fuente,
    anio_analisis,
    clave_municipio,
    COUNT(*) AS eventos
  FROM eventos

  WHERE anio_analisis BETWEEN 2012 AND 2019
    AND clave_municipio IS NOT NULL

  GROUP BY 1, 2, 3
),

-- Comprobar cobertura de municipios.
resumen AS (
  SELECT
    e.fuente,
    e.anio_analisis,

    COUNT(*) AS municipios_con_eventos,

    COUNTIF(p.clave_municipio IS NOT NULL)
      AS municipios_en_conapo,

    COUNTIF(p.clave_municipio IS NULL)
      AS municipios_sin_conapo,

    SUM(e.eventos)
      AS eventos_con_municipio

  FROM eventos_por_municipio e

  LEFT JOIN conapo_municipios p
    ON e.anio_analisis = p.anio_analisis
   AND e.clave_municipio = p.clave_municipio

  GROUP BY 1, 2
)

SELECT
  r.fuente,
  r.anio_analisis,

  r.eventos_con_municipio,
  r.municipios_con_eventos,

  c.municipios_conapo,
  r.municipios_en_conapo,
  r.municipios_sin_conapo,

  c.municipios_conapo - r.municipios_en_conapo
    AS municipios_sin_eventos,

  ROUND(
    100 * SAFE_DIVIDE(
      r.municipios_en_conapo,
      c.municipios_conapo
    ),
    2
  ) AS porcentaje_cobertura

FROM resumen r

JOIN totales_conapo c
  ON r.anio_analisis = c.anio_analisis

ORDER BY r.fuente, r.anio_analisis;

