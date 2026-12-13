-- BigQuery (GoogleSQL)
-- Compara los conteos y los principales indicadores de la vista consolidada
-- contra las cuatro vistas originales validadas previamente.
WITH integrada AS (
  SELECT
    anio_edicion,
    COUNT(*) AS filas,
    COUNTIF(clave_municipio IS NOT NULL) AS geo_asignada,
    COUNTIF(grupo_edad IS NULL) AS edad_sin_grupo,
    COUNTIF(anio_analisis IS NOT NULL) AS tiempo_analizable,
    COUNTIF(estado_cie10 != 'PATRON_VALIDO') AS causa_con_alerta
  FROM `proyectomineria-511105.preparado_dw.defunciones_integradas`
  GROUP BY anio_edicion
),
geografia AS (
  SELECT anio_fuente AS anio_edicion,
    COUNT(*) AS filas,
    COUNTIF(clave_municipio IS NOT NULL) AS geo_asignada
  FROM `proyectomineria-511105.preparado_dw.defunciones_geografia_normalizada`
  GROUP BY anio_fuente
),
edad AS (
  SELECT anio_fuente AS anio_edicion,
    COUNT(*) AS filas,
    COUNTIF(grupo_edad IS NULL) AS edad_sin_grupo
  FROM `proyectomineria-511105.preparado_dw.defunciones_edad_normalizada`
  GROUP BY anio_fuente
),
tiempo AS (
  SELECT anio_edicion,
    COUNT(*) AS filas,
    COUNTIF(anio_analisis IS NOT NULL) AS tiempo_analizable
  FROM `proyectomineria-511105.preparado_dw.defunciones_tiempo_normalizado`
  GROUP BY anio_edicion
),
causa AS (
  SELECT anio_edicion,
    COUNT(*) AS filas,
    COUNTIF(estado_cie10 != 'PATRON_VALIDO') AS causa_con_alerta
  FROM `proyectomineria-511105.preparado_dw.defunciones_causa_normalizada`
  GROUP BY anio_edicion
)
SELECT
  i.anio_edicion,
  i.filas AS registros_integrados,
  IF(i.filas = 70000 AND i.filas = g.filas AND i.filas = e.filas
     AND i.filas = t.filas AND i.filas = c.filas,
     'OK', 'REVISAR') AS conservacion_filas,
  IF(i.geo_asignada = g.geo_asignada,
     'OK', 'REVISAR') AS geografia,
  IF(i.edad_sin_grupo = e.edad_sin_grupo,
     'OK', 'REVISAR') AS edad,
  IF(i.tiempo_analizable = t.tiempo_analizable,
     'OK', 'REVISAR') AS tiempo,
  IF(i.causa_con_alerta = c.causa_con_alerta,
     'OK', 'REVISAR') AS causa
FROM integrada i
JOIN geografia g USING (anio_edicion)
JOIN edad e USING (anio_edicion)
JOIN tiempo t USING (anio_edicion)
JOIN causa c USING (anio_edicion)
ORDER BY i.anio_edicion;
