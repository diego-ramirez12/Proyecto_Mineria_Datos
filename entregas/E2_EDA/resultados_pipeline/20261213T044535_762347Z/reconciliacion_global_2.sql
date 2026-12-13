WITH eventos AS (
  SELECT
    'EGRESO' AS tipo_evento,
    anio_analisis,
    clave_municipio,
    sexo_normalizado,
    grupo_edad
  FROM `proyectomineria-511105.preparado_dw.egresos_integrados`

  UNION ALL

  SELECT
    'DEFUNCION' AS tipo_evento,
    anio_analisis,
    clave_municipio,
    sexo_normalizado,
    grupo_edad
  FROM `proyectomineria-511105.preparado_dw.defunciones_integradas`
)

SELECT
  e.tipo_evento,

  COUNTIF(p.clave_municipio IS NOT NULL)
    AS registros_con_correspondencia,

  COUNTIF(
    p.clave_municipio IS NOT NULL
    AND p.poblacion > 0
  ) AS con_poblacion_positiva,

  COUNTIF(
    p.clave_municipio IS NOT NULL
    AND p.poblacion = 0
  ) AS con_poblacion_cero

FROM eventos e

LEFT JOIN
  `proyectomineria-511105.preparado_dw.conapo_integrado` p

  ON e.anio_analisis = p.anio_analisis
 AND e.clave_municipio = p.clave_municipio
 AND e.sexo_normalizado = p.sexo_normalizado
 AND e.grupo_edad = p.grupo_edad

GROUP BY e.tipo_evento
ORDER BY e.tipo_evento;

