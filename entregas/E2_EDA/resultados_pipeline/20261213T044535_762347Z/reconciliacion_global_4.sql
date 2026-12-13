WITH casos AS (
  SELECT 2015 AS anio, '20288' AS municipio,
         '1' AS sexo, '85+' AS edad
  UNION ALL
  SELECT 2016, '20267', '2', '85+'
  UNION ALL
  SELECT 2012, '20047', '1', '15-19'
  UNION ALL
  SELECT 2013, '20488', '2', '15-19'
)

SELECT
  c.anio AS anio_evento,
  p.anio AS anio_poblacion,
  p.nombre_municipio,
  p.sexo_normalizado,
  p.grupo_edad,
  p.poblacion,
  p.poblacion_total_sexo

FROM casos c

JOIN
  `proyectomineria-511105.preparado_dw.conapo_integrado` p
  ON c.municipio = p.clave_municipio
 AND c.edad = p.grupo_edad
 AND p.anio BETWEEN c.anio - 1 AND c.anio + 1

ORDER BY
  c.anio,
  p.anio,
  p.sexo_normalizado;

