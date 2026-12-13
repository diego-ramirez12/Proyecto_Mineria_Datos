CREATE OR REPLACE VIEW
`proyectomineria-511105.preparado_dw.afecciones_vinculadas`
AS

-- 1. Identificadores de nuestra muestra de egresos.
WITH egresos_muestra AS (
  SELECT DISTINCT
    CAST(_TABLE_SUFFIX AS INT64) AS anio_edicion,
    NULLIF(TRIM(ID), '') AS id_egreso

  FROM `proyectomineria-511105.staging.Egresos_*`

  WHERE _TABLE_SUFFIX IN (
    '2012','2013','2014','2015',
    '2016','2017','2018','2019'
  )
),

-- 2. Normalizar campos básicos de Afecciones.
afecciones AS (
  SELECT
    CAST(_TABLE_SUFFIX AS INT64) AS anio_edicion,

    NULLIF(TRIM(ID), '') AS id_egreso,

    AFEC AS afec_original,

    UPPER(TRIM(AFEC)) AS codigo_afeccion,

    NUMAFEC AS numafec_original,

    SAFE_CAST(TRIM(NUMAFEC) AS INT64)
      AS numafec

  FROM `proyectomineria-511105.staging.Afecciones_*`

  WHERE _TABLE_SUFFIX IN (
    '2012','2013','2014','2015',
    '2016','2017','2018','2019'
  )
)

-- 3. Conservar solo las afecciones relacionadas
-- con los egresos de nuestra muestra.
SELECT
  a.*

FROM afecciones a

INNER JOIN egresos_muestra e
  ON a.anio_edicion = e.anio_edicion
 AND a.id_egreso = e.id_egreso;
