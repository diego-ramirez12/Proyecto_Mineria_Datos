CREATE OR REPLACE VIEW
`proyectomineria-511105.preparado_dw.afecciones_normalizadas`
AS

WITH numeradas AS (
  SELECT
    *,

    ROW_NUMBER() OVER (
      PARTITION BY
        anio_edicion,
        id_egreso,
        numafec,
        codigo_afeccion

      ORDER BY
        afec_original,
        numafec_original
    ) AS numero_fila

  FROM
    `proyectomineria-511105.preparado_dw.afecciones_vinculadas`
)

SELECT
  anio_edicion,
  id_egreso,

  numafec,
  numafec_original,

  afec_original,
  codigo_afeccion AS codigo_cie10,

  CASE
    WHEN REGEXP_CONTAINS(
      codigo_afeccion,
      r'^[A-Z][0-9]{2}[A-Z0-9]?$'
    )
      THEN 'PATRON_VALIDO'

    ELSE 'REVISAR_CODIGO'
  END AS estado_codigo

FROM numeradas

WHERE numero_fila = 1;
