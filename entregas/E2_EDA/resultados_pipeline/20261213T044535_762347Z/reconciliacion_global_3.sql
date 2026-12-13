WITH eventos AS (
  SELECT
    'EGRESO' AS tipo_evento,
    anio_edicion,
    anio_analisis,
    clave_municipio,
    sexo_normalizado,
    grupo_edad
  FROM
    `proyectomineria-511105.preparado_dw.egresos_integrados`

  UNION ALL

  SELECT
    'DEFUNCION' AS tipo_evento,
    anio_edicion,
    anio_analisis,
    clave_municipio,
    sexo_normalizado,
    grupo_edad
  FROM
    `proyectomineria-511105.preparado_dw.defunciones_integradas`
)

SELECT
  e.tipo_evento,
  e.anio_edicion,
  e.anio_analisis,
  e.clave_municipio,
  p.nombre_municipio,
  e.sexo_normalizado,
  e.grupo_edad,
  p.poblacion,
  COUNT(*) AS registros_afectados

FROM eventos e

INNER JOIN
  `proyectomineria-511105.preparado_dw.conapo_integrado` p

  ON e.anio_analisis = p.anio_analisis
 AND e.clave_municipio = p.clave_municipio
 AND e.sexo_normalizado = p.sexo_normalizado
 AND e.grupo_edad = p.grupo_edad

WHERE p.poblacion = 0

GROUP BY
  e.tipo_evento,
  e.anio_edicion,
  e.anio_analisis,
  e.clave_municipio,
  p.nombre_municipio,
  e.sexo_normalizado,
  e.grupo_edad,
  p.poblacion

ORDER BY e.tipo_evento, e.anio_analisis;

