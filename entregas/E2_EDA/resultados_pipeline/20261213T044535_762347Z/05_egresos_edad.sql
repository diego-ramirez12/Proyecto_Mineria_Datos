CREATE OR REPLACE VIEW
`proyectomineria-511105.preparado_dw.egresos_edad_normalizada`
AS

WITH base AS (
  SELECT 2012 AS anio, ID, EDAD, CVEEDAD
  FROM `proyectomineria-511105.staging.Egresos_2012`
  UNION ALL
  SELECT 2013, ID, EDAD, CVEEDAD
  FROM `proyectomineria-511105.staging.Egresos_2013`
  UNION ALL
  SELECT 2014, ID, EDAD, CVEEDAD
  FROM `proyectomineria-511105.staging.Egresos_2014`
  UNION ALL
  SELECT 2015, ID, EDAD, CVEEDAD
  FROM `proyectomineria-511105.staging.Egresos_2015`
  UNION ALL
  SELECT 2016, ID, EDAD, CVEEDAD
  FROM `proyectomineria-511105.staging.Egresos_2016`
  UNION ALL
  SELECT 2017, ID, EDAD, CVEEDAD
  FROM `proyectomineria-511105.staging.Egresos_2017`
  UNION ALL
  SELECT 2018, ID, EDAD, CVEEDAD
  FROM `proyectomineria-511105.staging.Egresos_2018`
  UNION ALL
  SELECT 2019, ID, EDAD, CVEEDAD
  FROM `proyectomineria-511105.staging.Egresos_2019`
),

limpios AS (
  SELECT
    anio,
    TRIM(CAST(ID AS STRING)) AS id_egreso,
    TRIM(CAST(EDAD AS STRING)) AS edad_original,
    TRIM(CAST(CVEEDAD AS STRING)) AS unidad_original,
    SAFE_CAST(EDAD AS INT64) AS edad,
    SAFE_CAST(CVEEDAD AS INT64) AS unidad
  FROM base
),

interpretados AS (
  SELECT
    *,
    CASE
      WHEN unidad = 0 AND edad BETWEEN 1 AND 23 THEN 0
      WHEN unidad = 1 AND edad BETWEEN 1 AND 29 THEN 0
      WHEN unidad = 2 AND edad BETWEEN 1 AND 11 THEN 0
      WHEN unidad = 3 AND edad BETWEEN 1 AND 130 THEN edad
      ELSE NULL
    END AS edad_anios,

    CASE
      WHEN unidad = 9 AND edad = 999
        THEN 'NO_ESPECIFICADA'
      WHEN unidad IN (0, 1, 2) AND edad = 99
        THEN 'NO_ESPECIFICADA'
      WHEN unidad = 3 AND edad = 999
        THEN 'NO_ESPECIFICADA'
      WHEN (unidad = 0 AND edad BETWEEN 1 AND 23)
        OR (unidad = 1 AND edad BETWEEN 1 AND 29)
        OR (unidad = 2 AND edad BETWEEN 1 AND 11)
        OR (unidad = 3 AND edad BETWEEN 1 AND 130)
        THEN 'NORMALIZADA'
      ELSE 'FUERA_DE_DICCIONARIO'
    END AS estado_edad
  FROM limpios
)

SELECT
  anio,
  id_egreso,
  edad_original,
  unidad_original,
  edad_anios,

  CASE
    WHEN edad_anios BETWEEN 0 AND 84
      THEN FORMAT(
        '%d-%d',
        DIV(edad_anios, 5) * 5,
        DIV(edad_anios, 5) * 5 + 4
      )
    WHEN edad_anios BETWEEN 85 AND 130 THEN '85+'
    ELSE NULL
  END AS grupo_edad,

  estado_edad
FROM interpretados;
