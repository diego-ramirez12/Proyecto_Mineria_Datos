-- BigQuery (GoogleSQL)
-- Consolidación de las 4 vistas normalizadas a partir de una sola lectura
-- de staging. No utiliza JOIN entre registros de defunciones (sin ID único).
-- Reproduce las reglas registradas en las definiciones exportadas por el equipo.
CREATE OR REPLACE VIEW
  `proyectomineria-511105.preparado_dw.defunciones_integradas` AS

WITH catalogo_conapo AS (
  -- Mismo catálogo y misma regla de concordancia geográfica que
  -- preparado.defunciones_geografia_normalizada.
  SELECT
    SAFE_CAST(CAST(ANO AS STRING) AS INT64) AS anio,
    LPAD(TRIM(CAST(CLAVE AS STRING)), 5, '0') AS cvegeo,
    MAX(TRIM(CAST(NOM_MUN AS STRING))) AS nombre_municipio
  FROM `proyectomineria-511105.staging.CONAPO_quinquenal`
  GROUP BY anio, cvegeo
),

base AS (
  SELECT
    CAST(CONCAT('20', _TABLE_SUFFIX) AS INT64) AS anio_edicion,
    t.*,

    -- Geografía (residencia, no registro).
    SAFE_CAST(TRIM(ENT_RESID) AS INT64) AS ent_num,
    SAFE_CAST(TRIM(MUN_RESID) AS INT64) AS mun_num,

    -- Edad: INEGI codifica la unidad en el primer dígito.
    SAFE_CAST(TRIM(CAST(EDAD AS STRING)) AS INT64) AS edad_codigo,

    -- Tiempo: 9999 significa año no especificado.
    SAFE_CAST(NULLIF(TRIM(ANIO_OCUR), '9999') AS INT64)
      AS anio_ocurrencia,
    SAFE_CAST(NULLIF(TRIM(ANIO_REGIS), '9999') AS INT64)
      AS anio_registro,
    SAFE_CAST(NULLIF(TRIM(ANIO_NACIM), '9999') AS INT64)
      AS anio_nacimiento,

    -- Causa: conservar causa_def original.
    NULLIF(UPPER(TRIM(causa_def)), '') AS causa_cie10
  FROM `proyectomineria-511105.staging.Defunciones_generales_muestra_*` t
  WHERE _TABLE_SUFFIX IN ('12','13','14','15','16','17','18','19')
),

transformaciones AS (
  SELECT
    *,
    CASE
      WHEN ent_num BETWEEN 1 AND 32
       AND mun_num BETWEEN 1 AND 998
      THEN FORMAT('%02d%03d', ent_num, mun_num)
      ELSE NULL
    END AS cvegeo_candidata,

    CASE
      WHEN edad_codigo BETWEEN 1001 AND 1023
        OR edad_codigo BETWEEN 2001 AND 2029
        OR edad_codigo BETWEEN 3001 AND 3011
        OR edad_codigo IN (1097, 1098, 2098, 3098)
      THEN 0
      WHEN edad_codigo BETWEEN 4001 AND 4120
      THEN edad_codigo - 4000
      ELSE NULL
    END AS edad_anios,

    CASE
      WHEN anio_nacimiento IS NOT NULL
       AND anio_ocurrencia IS NOT NULL
       AND (
         anio_nacimiento > anio_ocurrencia
         OR (
           edad_codigo BETWEEN 4001 AND 4120
           AND anio_ocurrencia - anio_nacimiento
               NOT IN (edad_codigo - 4000, edad_codigo - 3999)
         )
       )
      THEN TRUE
      ELSE FALSE
    END AS alerta_coherencia
  FROM base
),

clasificados AS (
  SELECT
    d.* EXCEPT (ent_num, mun_num, cvegeo_candidata, edad_codigo),

    -- Geografía (reglas ya validadas por el equipo).
    CASE
      WHEN d.ent_num BETWEEN 1 AND 32
      THEN FORMAT('%02d', d.ent_num)
      ELSE NULL
    END AS clave_entidad,
    c.cvegeo AS clave_municipio,
    c.nombre_municipio,
    CASE
      WHEN d.ent_num IS NULL OR d.ent_num NOT BETWEEN 1 AND 32
      THEN 'ENTIDAD_ESPECIAL_O_INVALIDA'
      WHEN d.mun_num = 999
      THEN 'MUNICIPIO_NO_ESPECIFICADO'
      WHEN d.mun_num IS NULL OR d.mun_num NOT BETWEEN 1 AND 998
      THEN 'MUNICIPIO_OTRO_CODIGO'
      WHEN c.cvegeo IS NULL
      THEN 'SIN_CORRESPONDENCIA_CONAPO'
      ELSE 'CON_CORRESPONDENCIA_CONAPO'
    END AS estado_geografico,

    -- Sexo: códigos INEGI ya contrastados con DGIS y CONAPO.
    -- 9 se conserva como no especificado (nunca se imputa a 1 ni a 2).
    CASE
      WHEN TRIM(d.SEXO) IN ('1', '2', '9') THEN TRIM(d.SEXO)
      ELSE NULL
    END AS sexo_normalizado,
    CASE
      WHEN TRIM(d.SEXO) IN ('1', '2') THEN 'CONOCIDO'
      WHEN TRIM(d.SEXO) = '9' THEN 'NO_ESPECIFICADO'
      ELSE 'FUERA_DICCIONARIO'
    END AS estado_sexo,

    -- Edad (mismos intervalos de 5 años y 85+).
    CASE
      WHEN d.edad_anios BETWEEN 0 AND 84
      THEN FORMAT(
        '%d-%d',
        DIV(d.edad_anios, 5) * 5,
        DIV(d.edad_anios, 5) * 5 + 4
      )
      WHEN d.edad_anios >= 85 THEN '85+'
      ELSE NULL
    END AS grupo_edad,
    CASE
      WHEN d.edad_codigo = 4998 THEN 'NO_ESPECIFICADA'
      WHEN d.edad_anios IS NOT NULL THEN 'NORMALIZADA'
      ELSE 'FUERA_DE_DICCIONARIO'
    END AS estado_edad,

    -- Tiempo (misma clasificación y priorización ya validadas).
    CASE
      WHEN d.anio_ocurrencia IS NULL
        THEN 'OCURRENCIA_NO_ESPECIFICADA'
      WHEN d.anio_registro IS NULL
        THEN 'REGISTRO_NO_ESPECIFICADO'
      WHEN d.anio_ocurrencia > d.anio_registro
        THEN 'OCURRENCIA_POSTERIOR_REGISTRO'
      WHEN d.alerta_coherencia
        THEN 'INCONSISTENCIA_TEMPORAL'
      WHEN d.anio_ocurrencia NOT BETWEEN 2012 AND 2019
        THEN 'FUERA_DEL_PERIODO'
      WHEN d.anio_ocurrencia < d.anio_registro
        THEN 'REGISTRO_TARDIO_EN_PERIODO'
      ELSE 'MISMO_ANIO_EN_PERIODO'
    END AS estado_temporal,

    -- Causa básica CIE-10.
    SUBSTR(d.causa_cie10, 1, 3) AS categoria_cie10,
    CASE
      WHEN REGEXP_CONTAINS(
        d.causa_cie10, r'^[A-Z][0-9]{2}[A-Z0-9]$'
      )
      THEN SUBSTR(d.causa_cie10, 4, 1)
      ELSE NULL
    END AS subcategoria_cie10,
    CASE
      WHEN d.causa_cie10 IS NULL THEN 'CAUSA_NO_ESPECIFICADA'
      WHEN REGEXP_CONTAINS(
        d.causa_cie10, r'^[A-Z][0-9]{2}[A-Z0-9]?$'
      ) THEN 'PATRON_VALIDO'
      ELSE 'REVISAR_CODIGO'
    END AS estado_cie10
  FROM transformaciones d
  LEFT JOIN catalogo_conapo c
    ON d.anio_edicion = c.anio
   AND d.cvegeo_candidata = c.cvegeo
)

SELECT
  *,
  CASE
    WHEN estado_temporal IN (
      'MISMO_ANIO_EN_PERIODO',
      'REGISTRO_TARDIO_EN_PERIODO'
    ) THEN anio_ocurrencia
    ELSE NULL
  END AS anio_analisis
FROM clasificados;
