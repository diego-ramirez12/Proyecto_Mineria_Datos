CREATE OR REPLACE VIEW
`proyectomineria-511105.preparado_dw.conapo_sexo_normalizado`
AS

SELECT
  g.*,

  CASE UPPER(TRIM(CAST(SEXO AS STRING)))
    WHEN 'HOMBRES' THEN '1'
    WHEN 'MUJERES' THEN '2'
    ELSE NULL
  END AS sexo_normalizado,

  CASE
    WHEN UPPER(TRIM(CAST(SEXO AS STRING)))
      IN ('HOMBRES', 'MUJERES')
    THEN 'NORMALIZADO'
    ELSE 'SEXO_NO_RECONOCIDO'
  END AS estado_sexo

FROM
  `proyectomineria-511105.preparado_dw.conapo_geografia_normalizada` g;
