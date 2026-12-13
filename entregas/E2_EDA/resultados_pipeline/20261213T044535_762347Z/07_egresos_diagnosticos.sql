CREATE OR REPLACE VIEW
`proyectomineria-511105.preparado_dw.egresos_diagnosticos_normalizados`
AS

WITH base AS (
  SELECT
    CAST(_TABLE_SUFFIX AS INT64) AS anio_edicion,
    TRIM(ID) AS id_egreso,

    DIAG_INI AS diag_ini_original,
    AFECPRIN AS afecprin_original,

    UPPER(TRIM(DIAG_INI)) AS diag_ini_limpio,
    UPPER(TRIM(AFECPRIN)) AS afecprin_limpio

  FROM `proyectomineria-511105.staging.Egresos_*`

  WHERE _TABLE_SUFFIX IN (
    '2012','2013','2014','2015',
    '2016','2017','2018','2019'
  )
),

normalizados AS (
  SELECT
    *,

    -- Eliminamos únicamente un punto final sobrante.
    REGEXP_REPLACE(
      diag_ini_limpio, r'\.$', ''
    ) AS diag_ini_cie10,

    REGEXP_REPLACE(
      afecprin_limpio, r'\.$', ''
    ) AS afecprin_cie10

  FROM base
)

SELECT
  anio_edicion,
  id_egreso,

  diag_ini_original,
  afecprin_original,

  diag_ini_cie10,
  afecprin_cie10,

  CASE
    WHEN NOT REGEXP_CONTAINS(
      diag_ini_cie10,
      r'^[A-Z][0-9]{2}[A-Z0-9]?$'
    )
      THEN 'REVISAR_CODIGO'

    WHEN diag_ini_limpio != diag_ini_cie10
      THEN 'FORMATO_AJUSTADO'

    ELSE 'PATRON_VALIDO'
  END AS estado_diag_ini,

  CASE
    WHEN NOT REGEXP_CONTAINS(
      afecprin_cie10,
      r'^[A-Z][0-9]{2}[A-Z0-9]?$'
    )
      THEN 'REVISAR_CODIGO'

    WHEN afecprin_limpio != afecprin_cie10
      THEN 'FORMATO_AJUSTADO'

    ELSE 'PATRON_VALIDO'
  END AS estado_afecprin

FROM normalizados;
