CREATE OR REPLACE VIEW
`proyectomineria-511105.preparado_dw.defunciones_causa_normalizada`
AS

-- 1. Recuperar las defunciones de 2012 a 2019.
WITH base AS (
  SELECT
    CAST(CONCAT('20', _TABLE_SUFFIX) AS INT64)
      AS anio_edicion,

    t.*,

    -- Homologar espacios y mayúsculas.
    NULLIF(
      UPPER(TRIM(causa_def)),
      ''
    ) AS causa_cie10

  FROM
    `proyectomineria-511105.staging.Defunciones_generales_muestra_*` t

  WHERE _TABLE_SUFFIX IN (
    '12','13','14','15',
    '16','17','18','19'
  )
)

-- 2. Generar campos normalizados.
SELECT
  *,

  -- Primeros tres caracteres: categoría CIE-10.
  SUBSTR(causa_cie10, 1, 3)
    AS categoria_cie10,

  -- Cuarto carácter: subcategoría, si existe.
  CASE
    WHEN REGEXP_CONTAINS(
      causa_cie10,
      r'^[A-Z][0-9]{2}[A-Z0-9]$'
    )
    THEN SUBSTR(causa_cie10, 4, 1)
    ELSE NULL
  END AS subcategoria_cie10,

  CASE
    WHEN causa_cie10 IS NULL
      THEN 'CAUSA_NO_ESPECIFICADA'

    WHEN REGEXP_CONTAINS(
      causa_cie10,
      r'^[A-Z][0-9]{2}[A-Z0-9]?$'
    )
      THEN 'PATRON_VALIDO'

    ELSE 'REVISAR_CODIGO'
  END AS estado_cie10

FROM base;
