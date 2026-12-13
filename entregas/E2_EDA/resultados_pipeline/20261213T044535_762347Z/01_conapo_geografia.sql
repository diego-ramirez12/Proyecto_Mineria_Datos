CREATE OR REPLACE VIEW
`proyectomineria-511105.preparado_dw.conapo_geografia_normalizada`
AS

WITH base AS (
  SELECT
    t.*,

    SAFE_CAST(
      TRIM(CAST(ANO AS STRING)) AS INT64
    ) AS anio_num,

    SAFE_CAST(
      TRIM(CAST(CLAVE_ENT AS STRING)) AS INT64
    ) AS entidad_num,

    SAFE_CAST(
      TRIM(CAST(CLAVE AS STRING)) AS INT64
    ) AS municipio_clave_num

  FROM `proyectomineria-511105.staging.CONAPO_quinquenal` t
),

formato AS (
  SELECT
    *,

    CASE
      WHEN municipio_clave_num BETWEEN 0 AND 99999
      THEN FORMAT('%05d', municipio_clave_num)
      ELSE NULL
    END AS cvegeo_candidata

  FROM base
),

normalizados AS (
  SELECT
    *,

    CASE
      WHEN entidad_num BETWEEN 1 AND 32
      THEN FORMAT('%02d', entidad_num)
      ELSE NULL
    END AS entidad_normalizada,

    CASE
      WHEN entidad_num BETWEEN 1 AND 32
        AND SUBSTR(cvegeo_candidata, 1, 2)
            = FORMAT('%02d', entidad_num)

        AND SAFE_CAST(
          SUBSTR(cvegeo_candidata, 3, 3)
          AS INT64
        ) BETWEEN 1 AND 998

      THEN cvegeo_candidata
      ELSE NULL
    END AS municipio_normalizado

  FROM formato
)

SELECT
  * EXCEPT (
    anio_num,
    entidad_num,
    municipio_clave_num,
    cvegeo_candidata,
    entidad_normalizada,
    municipio_normalizado
  ),

  anio_num AS anio,

  entidad_normalizada AS clave_entidad,

  municipio_normalizado AS clave_municipio,

  CASE
    WHEN anio_num NOT BETWEEN 2012 AND 2019
      OR anio_num IS NULL
      THEN 'ANIO_FUERA_PERIODO'

    WHEN entidad_normalizada IS NULL
      THEN 'ENTIDAD_INVALIDA'

    WHEN cvegeo_candidata IS NULL
      THEN 'CLAVE_MUNICIPAL_INVALIDA'

    WHEN SUBSTR(cvegeo_candidata, 1, 2)
         != entidad_normalizada
      THEN 'ENTIDAD_NO_COINCIDE'

    WHEN municipio_normalizado IS NULL
      THEN 'MUNICIPIO_INVALIDO'

    ELSE 'NORMALIZADO'
  END AS estado_geografico

FROM normalizados;
