CREATE OR REPLACE VIEW
`proyectomineria-511105.preparado_dw.conapo_edad_normalizada`
AS

WITH base AS (
  SELECT
    anio,
    clave_entidad,
    clave_municipio,
    NOM_ENT AS nombre_entidad,
    NOM_MUN AS nombre_municipio,
    sexo_normalizado,
    POB_TOTAL AS poblacion_total_sexo,

    POB_00_04,
    POB_05_09,
    POB_010_014,
    POB_015_019,
    POB_20_24,
    POB_25_29,
    POB_30_34,
    POB_35_39,
    POB_40_44,
    POB_45_49,
    POB_50_54,
    POB_55_59,
    POB_60_64,
    POB_65_69,
    POB_70_74,
    POB_75_79,
    POB_80_84,
    POB_85_MM

  FROM
    `proyectomineria-511105.preparado_dw.conapo_sexo_normalizado`
),

grupos AS (
  SELECT
    *
  FROM base
  UNPIVOT INCLUDE NULLS (
    poblacion FOR columna_edad IN (
      POB_00_04,
      POB_05_09,
      POB_010_014,
      POB_015_019,
      POB_20_24,
      POB_25_29,
      POB_30_34,
      POB_35_39,
      POB_40_44,
      POB_45_49,
      POB_50_54,
      POB_55_59,
      POB_60_64,
      POB_65_69,
      POB_70_74,
      POB_75_79,
      POB_80_84,
      POB_85_MM
    )
  )
)

SELECT
  anio,
  clave_entidad,
  clave_municipio,
  nombre_entidad,
  nombre_municipio,
  sexo_normalizado,

  CASE columna_edad
    WHEN 'POB_00_04'   THEN '0-4'
    WHEN 'POB_05_09'   THEN '5-9'
    WHEN 'POB_010_014' THEN '10-14'
    WHEN 'POB_015_019' THEN '15-19'
    WHEN 'POB_20_24'   THEN '20-24'
    WHEN 'POB_25_29'   THEN '25-29'
    WHEN 'POB_30_34'   THEN '30-34'
    WHEN 'POB_35_39'   THEN '35-39'
    WHEN 'POB_40_44'   THEN '40-44'
    WHEN 'POB_45_49'   THEN '45-49'
    WHEN 'POB_50_54'   THEN '50-54'
    WHEN 'POB_55_59'   THEN '55-59'
    WHEN 'POB_60_64'   THEN '60-64'
    WHEN 'POB_65_69'   THEN '65-69'
    WHEN 'POB_70_74'   THEN '70-74'
    WHEN 'POB_75_79'   THEN '75-79'
    WHEN 'POB_80_84'   THEN '80-84'
    WHEN 'POB_85_MM'   THEN '85+'
  END AS grupo_edad,

  poblacion,
  poblacion_total_sexo,

  CASE
    WHEN poblacion IS NULL THEN 'POBLACION_NULA'
    WHEN poblacion < 0 THEN 'POBLACION_NEGATIVA'
    ELSE 'NORMALIZADA'
  END AS estado_edad

FROM grupos;
