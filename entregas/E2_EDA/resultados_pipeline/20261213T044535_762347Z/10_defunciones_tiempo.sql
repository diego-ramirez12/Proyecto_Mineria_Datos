CREATE OR REPLACE VIEW
`proyectomineria-511105.preparado_dw.defunciones_tiempo_normalizado`
AS

-- 1. Recuperar las muestras y normalizar los años.
WITH base AS (
  SELECT
    CAST(CONCAT('20', _TABLE_SUFFIX) AS INT64)
      AS anio_edicion,

    t.*,

    SAFE_CAST(
      NULLIF(TRIM(ANIO_OCUR), '9999') AS INT64
    ) AS anio_ocurrencia,

    SAFE_CAST(
      NULLIF(TRIM(ANIO_REGIS), '9999') AS INT64
    ) AS anio_registro,

    SAFE_CAST(
      NULLIF(TRIM(ANIO_NACIM), '9999') AS INT64
    ) AS anio_nacimiento,

    SAFE_CAST(TRIM(EDAD) AS INT64)
      AS edad_codigo

  FROM
    `proyectomineria-511105.staging.Defunciones_generales_muestra_*` t

  WHERE _TABLE_SUFFIX IN (
    '12', '13', '14', '15',
    '16', '17', '18', '19'
  )
),

-- 2. Comprobar la coherencia cronológica.
revision AS (
  SELECT
    *,

    CASE
      WHEN anio_nacimiento IS NOT NULL
       AND anio_ocurrencia IS NOT NULL
       AND (
         -- Nacimiento posterior a la muerte.
         anio_nacimiento > anio_ocurrencia

         OR (
           -- Comprobar edad expresada en años.
           edad_codigo BETWEEN 4001 AND 4120

           AND anio_ocurrencia - anio_nacimiento
             NOT IN (
               edad_codigo - 4000,
               edad_codigo - 3999
             )
         )
       )
      THEN TRUE
      ELSE FALSE
    END AS alerta_coherencia

  FROM base
),

-- 3. Clasificar las defunciones.
clasificados AS (
  SELECT
    *,

    CASE
      WHEN anio_ocurrencia IS NULL
        THEN 'OCURRENCIA_NO_ESPECIFICADA'

      WHEN anio_registro IS NULL
        THEN 'REGISTRO_NO_ESPECIFICADO'

      WHEN anio_ocurrencia > anio_registro
        THEN 'OCURRENCIA_POSTERIOR_REGISTRO'

      WHEN alerta_coherencia
        THEN 'INCONSISTENCIA_TEMPORAL'

      WHEN anio_ocurrencia NOT BETWEEN 2012 AND 2019
        THEN 'FUERA_DEL_PERIODO'

      WHEN anio_ocurrencia < anio_registro
        THEN 'REGISTRO_TARDIO_EN_PERIODO'

      ELSE 'MISMO_ANIO_EN_PERIODO'
    END AS estado_temporal

  FROM revision
)

-- 4. Generar el año de análisis.
SELECT
  * EXCEPT (edad_codigo),

  CASE
    WHEN estado_temporal IN (
      'MISMO_ANIO_EN_PERIODO',
      'REGISTRO_TARDIO_EN_PERIODO'
    )
    THEN anio_ocurrencia
    ELSE NULL
  END AS anio_analisis

FROM clasificados;
