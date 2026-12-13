CREATE OR REPLACE VIEW
`proyectomineria-511105.preparado_dw.egresos_geografia_normalizada`
AS

-- 1. Reunir las ocho ediciones sin modificar staging.
WITH egresos_base AS (
  SELECT 2012 AS anio, ID, ENTIDAD, MUNIC, LOC
  FROM `proyectomineria-511105.staging.Egresos_2012`

  UNION ALL
  SELECT 2013, ID, ENTIDAD, MUNIC, LOC
  FROM `proyectomineria-511105.staging.Egresos_2013`

  UNION ALL
  SELECT 2014, ID, ENTIDAD, MUNIC, LOC
  FROM `proyectomineria-511105.staging.Egresos_2014`

  UNION ALL
  SELECT 2015, ID, ENTIDAD, MUNIC, LOC
  FROM `proyectomineria-511105.staging.Egresos_2015`

  UNION ALL
  SELECT 2016, ID, ENTIDAD, MUNIC, LOC
  FROM `proyectomineria-511105.staging.Egresos_2016`

  UNION ALL
  SELECT 2017, ID, ENTIDAD, MUNIC, LOC
  FROM `proyectomineria-511105.staging.Egresos_2017`

  UNION ALL
  SELECT 2018, ID, ENTIDAD, MUNIC, LOC
  FROM `proyectomineria-511105.staging.Egresos_2018`

  UNION ALL
  SELECT 2019, ID, ENTIDAD, MUNIC, LOC
  FROM `proyectomineria-511105.staging.Egresos_2019`
),

-- 2. Limpiar espacios y convertir códigos para validación.
limpios AS (
  SELECT
    anio,
    TRIM(ID) AS id_egreso,
    NULLIF(TRIM(ENTIDAD), '') AS entidad_original,
    NULLIF(TRIM(MUNIC), '') AS municipio_original,
    NULLIF(TRIM(LOC), '') AS localidad_original,

    SAFE_CAST(TRIM(ENTIDAD) AS INT64) AS ent_num,
    SAFE_CAST(TRIM(MUNIC) AS INT64) AS mun_num,
    SAFE_CAST(TRIM(LOC) AS INT64) AS loc_num
  FROM egresos_base
),

-- 3. Construir claves candidatas, incluida la regla
--    para municipios duplicados como 006006.
candidatos AS (
  SELECT
    *,

    CASE
      WHEN ent_num BETWEEN 1 AND 32
        AND mun_num BETWEEN 1 AND 998
        AND REGEXP_CONTAINS(
          municipio_original, r'^[0-9]{1,3}$'
        )
      THEN FORMAT('%02d%03d', ent_num, mun_num)

      WHEN ent_num BETWEEN 1 AND 32
        AND REGEXP_CONTAINS(
          municipio_original, r'^[0-9]{6}$'
        )
        AND SUBSTR(municipio_original, 1, 3)
          = SUBSTR(municipio_original, 4, 3)
        AND SAFE_CAST(
          SUBSTR(municipio_original, 1, 3) AS INT64
        ) BETWEEN 1 AND 998
      THEN FORMAT(
        '%02d%s',
        ent_num,
        SUBSTR(municipio_original, 1, 3)
      )

      ELSE NULL
    END AS cvegeo_candidata,

    CASE
      WHEN ent_num BETWEEN 1 AND 32
        AND mun_num BETWEEN 1 AND 998
        AND REGEXP_CONTAINS(
          municipio_original, r'^[0-9]{1,3}$'
        )
      THEN 'FORMATO_ORDINARIO'

      WHEN ent_num BETWEEN 1 AND 32
        AND REGEXP_CONTAINS(
          municipio_original, r'^[0-9]{6}$'
        )
        AND SUBSTR(municipio_original, 1, 3)
          = SUBSTR(municipio_original, 4, 3)
        AND SAFE_CAST(
          SUBSTR(municipio_original, 1, 3) AS INT64
        ) BETWEEN 1 AND 998
      THEN 'PATRON_DUPLICADO'

      ELSE 'SIN_REGLA'
    END AS metodo_clave
  FROM limpios
),

-- 4. Obtener claves únicas por año desde CONAPO.
catalogo_conapo AS (
  SELECT
    SAFE_CAST(TRIM(CAST(ANO AS STRING)) AS INT64)
      AS anio,

    LPAD(
      TRIM(CAST(CLAVE AS STRING)), 5, '0'
    ) AS cvegeo,

    MAX(TRIM(CAST(NOM_MUN AS STRING)))
      AS nombre_municipio

  FROM `proyectomineria-511105.staging.CONAPO_quinquenal`

  WHERE SAFE_CAST(
    TRIM(CAST(ANO AS STRING)) AS INT64
  ) BETWEEN 2012 AND 2019

  GROUP BY anio, cvegeo
)

-- 5. Producir una fila normalizada por egreso.
SELECT
  e.anio,
  e.id_egreso,

  -- Valores originales para trazabilidad.
  e.entidad_original,
  e.municipio_original,
  e.localidad_original,

  -- Entidad normalizada.
  CASE
    WHEN e.ent_num BETWEEN 1 AND 32
    THEN FORMAT('%02d', e.ent_num)
    ELSE NULL
  END AS clave_entidad,

  -- Municipio normalizado solamente si coincide.
  c.cvegeo AS clave_municipio,
  c.nombre_municipio,

  -- Método empleado para construir la clave.
  e.metodo_clave,

  -- Clasificación de calidad geográfica.
  CASE
    WHEN e.ent_num IS NULL
      OR e.ent_num NOT BETWEEN 1 AND 32
      THEN 'ENTIDAD_ESPECIAL_O_INVALIDA'

    WHEN e.mun_num = 999
      THEN 'MUNICIPIO_NO_ESPECIFICADO'

    WHEN e.municipio_original IS NULL
      THEN 'MUNICIPIO_SIN_DATO'

    WHEN e.cvegeo_candidata IS NULL
      THEN 'MUNICIPIO_SIN_REGLA'

    WHEN c.cvegeo IS NULL
      THEN 'SIN_CORRESPONDENCIA_CONAPO'

    WHEN e.metodo_clave = 'PATRON_DUPLICADO'
      THEN 'RECUPERADO_POR_DUPLICACION'

    ELSE 'CON_CORRESPONDENCIA_CONAPO'
  END AS estado_geografico,

  -- Alerta informativa; no normalizamos LOC.
  CASE
    WHEN e.mun_num = 999
      AND e.loc_num IS DISTINCT FROM 9999
    THEN TRUE
    ELSE FALSE
  END AS alerta_localidad

FROM candidatos e

LEFT JOIN catalogo_conapo c
  ON e.anio = c.anio
  AND e.cvegeo_candidata = c.cvegeo;
