CREATE OR REPLACE VIEW
`proyectomineria-511105.preparado_dw.defunciones_edad_normalizada`
AS

WITH base AS (
  SELECT
    CAST(CONCAT('20', _TABLE_SUFFIX) AS INT64)
      AS anio_fuente,
    t.*
  FROM
    `proyectomineria-511105.staging.Defunciones_generales_muestra_*` t
  WHERE _TABLE_SUFFIX IN (
    '12','13','14','15',
    '16','17','18','19'
  )
),

limpios AS (
  SELECT
    *,
    SAFE_CAST(
      TRIM(CAST(EDAD AS STRING)) AS INT64
    ) AS edad_codigo
  FROM base
),

interpretados AS (
  SELECT
    *,

    CASE
      -- Edades inferiores a un año.
      WHEN edad_codigo BETWEEN 1001 AND 1023
        OR edad_codigo BETWEEN 2001 AND 2029
        OR edad_codigo BETWEEN 3001 AND 3011
        OR edad_codigo IN (1097, 1098, 2098, 3098)
      THEN 0

      -- Edades expresadas en años.
      WHEN edad_codigo BETWEEN 4001 AND 4120
      THEN edad_codigo - 4000

      -- Edad no especificada u otros valores.
      ELSE NULL
    END AS edad_anios

  FROM limpios
)

SELECT
  * EXCEPT (edad_codigo),

  CASE
    WHEN edad_anios BETWEEN 0 AND 84
    THEN FORMAT(
      '%d-%d',
      DIV(edad_anios, 5) * 5,
      DIV(edad_anios, 5) * 5 + 4
    )

    WHEN edad_anios >= 85
    THEN '85+'

    ELSE NULL
  END AS grupo_edad,

  CASE
    WHEN edad_codigo = 4998
    THEN 'NO_ESPECIFICADA'

    WHEN edad_anios IS NOT NULL
    THEN 'NORMALIZADA'

    ELSE 'FUERA_DE_DICCIONARIO'
  END AS estado_edad

FROM interpretados;
