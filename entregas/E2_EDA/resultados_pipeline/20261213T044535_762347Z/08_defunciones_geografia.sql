CREATE OR REPLACE VIEW
`proyectomineria-511105.preparado_dw.defunciones_geografia_normalizada`
AS

WITH base AS (
  SELECT
    CAST(CONCAT('20', _TABLE_SUFFIX) AS INT64)
      AS anio_fuente,
    t.*
  FROM
    `proyectomineria-511105.staging.Defunciones_generales_muestra_*` t

  WHERE _TABLE_SUFFIX IN (
    '12', '13', '14', '15',
    '16', '17', '18', '19'
  )
),

limpios AS (
  SELECT
    *,
    SAFE_CAST(TRIM(ENT_RESID) AS INT64) AS ent_num,
    SAFE_CAST(TRIM(MUN_RESID) AS INT64) AS mun_num
  FROM base
),

candidatos AS (
  SELECT
    *,

    CASE
      WHEN ent_num BETWEEN 1 AND 32
       AND mun_num BETWEEN 1 AND 998
      THEN FORMAT('%02d%03d', ent_num, mun_num)
      ELSE NULL
    END AS cvegeo_candidata

  FROM limpios
),

catalogo_conapo AS (
  SELECT
    SAFE_CAST(CAST(ANO AS STRING) AS INT64) AS anio,

    LPAD(
      TRIM(CAST(CLAVE AS STRING)),
      5, '0'
    ) AS cvegeo,

    MAX(TRIM(CAST(NOM_MUN AS STRING)))
      AS nombre_municipio

  FROM `proyectomineria-511105.staging.CONAPO_quinquenal`

  GROUP BY anio, cvegeo
)

SELECT
  d.* EXCEPT(
    ent_num,
    mun_num,
    cvegeo_candidata
  ),

  CASE
    WHEN d.ent_num BETWEEN 1 AND 32
    THEN FORMAT('%02d', d.ent_num)
    ELSE NULL
  END AS clave_entidad,

  c.cvegeo AS clave_municipio,

  c.nombre_municipio,

  CASE
    WHEN d.ent_num IS NULL
      OR d.ent_num NOT BETWEEN 1 AND 32
      THEN 'ENTIDAD_ESPECIAL_O_INVALIDA'

    WHEN d.mun_num = 999
      THEN 'MUNICIPIO_NO_ESPECIFICADO'

    WHEN d.mun_num IS NULL
      OR d.mun_num NOT BETWEEN 1 AND 998
      THEN 'MUNICIPIO_OTRO_CODIGO'

    WHEN c.cvegeo IS NULL
      THEN 'SIN_CORRESPONDENCIA_CONAPO'

    ELSE 'CON_CORRESPONDENCIA_CONAPO'
  END AS estado_geografico

FROM candidatos d

LEFT JOIN catalogo_conapo c
  ON d.anio_fuente = c.anio
  AND d.cvegeo_candidata = c.cvegeo;
