CREATE OR REPLACE VIEW
`proyectomineria-511105.preparado_dw.egresos_tiempo_normalizado`
AS

-- 1. Recuperar los campos temporales originales.
WITH base AS (
  SELECT
    CAST(_TABLE_SUFFIX AS INT64) AS anio,
    ID AS id_egreso,
    EGRESO AS egreso_original,
    MES_ESTADISTICO AS mes_estadistico_original

  FROM `proyectomineria-511105.staging.Egresos_*`

  WHERE _TABLE_SUFFIX IN (
    '2012', '2013', '2014', '2015',
    '2016', '2017', '2018', '2019'
  )
),

-- 2. Interpretar el formato según el año de edición.
fechas AS (
  SELECT
    *,

    CASE
      -- 2012 y 2013: DD/MM/AAAA
      WHEN anio IN (2012, 2013)
        AND REGEXP_CONTAINS(
          TRIM(egreso_original),
          r'^\d{2}/\d{2}/\d{4}$'
        )
      THEN SAFE.PARSE_DATE(
        '%d/%m/%Y',
        TRIM(egreso_original)
      )

      -- 2016: MM/DD/AAAA HH:MM
      WHEN anio = 2016
        AND REGEXP_CONTAINS(
          TRIM(egreso_original),
          r'^\d{2}/\d{2}/\d{4}\s+\d{2}:\d{2}$'
        )
      THEN SAFE.PARSE_DATE(
        '%m/%d/%Y',
        SUBSTR(TRIM(egreso_original), 1, 10)
      )

      -- 2014, 2015, 2017, 2018 y 2019:
      -- AAAA-MM-DD con hora opcional.
      WHEN anio IN (2014, 2015, 2017, 2018, 2019)
        AND REGEXP_CONTAINS(
          TRIM(egreso_original),
          r'^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}:\d{2}(\.\d+)?)?$'
        )
      THEN SAFE.PARSE_DATE(
        '%Y-%m-%d',
        SUBSTR(TRIM(egreso_original), 1, 10)
      )

      ELSE NULL
    END AS fecha_egreso

  FROM base
),

-- 3. Extraer año y mes normalizados.
normalizados AS (
  SELECT
    *,
    EXTRACT(YEAR FROM fecha_egreso) AS anio_egreso,
    EXTRACT(MONTH FROM fecha_egreso) AS mes_egreso

  FROM fechas
)

-- 4. Generar campos para el análisis.
SELECT
  anio,
  id_egreso,

  egreso_original,
  mes_estadistico_original,

  fecha_egreso,

  FORMAT_DATE('%d/%m/%Y', fecha_egreso)
    AS fecha_egreso_visual,

  anio_egreso,
  mes_egreso,

  CASE
    WHEN anio_egreso BETWEEN 2012 AND 2019
      THEN anio_egreso
    ELSE NULL
  END AS anio_analisis,

  CASE
    WHEN fecha_egreso IS NULL
      THEN 'FECHA_NO_INTERPRETABLE'

    WHEN anio_egreso NOT BETWEEN 2012 AND 2019
      THEN 'FUERA_DEL_PERIODO'

    WHEN anio_egreso != anio
      THEN 'ANIO_DISTINTO_EDICION'

    ELSE 'NORMALIZADA'
  END AS estado_temporal,

  CASE
    WHEN fecha_egreso IS NULL
      THEN 'SIN_FECHA_VALIDA'

    WHEN SAFE_CAST(
      mes_estadistico_original AS INT64
    ) IS NULL
      THEN 'MES_NO_INTERPRETABLE'

    WHEN mes_egreso != SAFE_CAST(
      mes_estadistico_original AS INT64
    )
      THEN 'MES_DIFERENTE'

    ELSE 'COINCIDE'
  END AS validacion_mes

FROM normalizados;
