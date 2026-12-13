-- E2 / Persona 1 - Reconciliación de egresos_integrados con staging y 4 vistas.
-- Ejecutar DESPUÉS de egresos_integrados.sql.
-- Esperado: 8 filas, 70,000 registros por edición y todos los estados = OK.
-- Los nulos legítimos de edad, geografía y año de análisis no son fallos de unión.

WITH origen AS (
  SELECT
    CAST(_TABLE_SUFFIX AS INT64) AS anio_edicion,
    TRIM(ID) AS id_egreso,
    NULLIF(TRIM(SEXO), '') AS sexo_original
  FROM `proyectomineria-511105.staging.Egresos_*`
  WHERE _TABLE_SUFFIX IN (
    '2012','2013','2014','2015',
    '2016','2017','2018','2019'
  )
),
conteos_origen AS (
  SELECT anio_edicion,
         COUNT(*) AS filas_staging,
         COUNT(DISTINCT id_egreso) AS ids_staging
  FROM origen
  GROUP BY anio_edicion
),
comparaciones AS (
  SELECT
    i.anio_edicion,
    i.id_egreso,
    IF(o.id_egreso IS NULL, 1, 0) AS sin_origen,
    IF(g.id_egreso IS NULL, 1, 0) AS sin_geografia,
    IF(ed.id_egreso IS NULL, 1, 0) AS sin_edad,
    IF(tm.id_egreso IS NULL, 1, 0) AS sin_tiempo,
    IF(dg.id_egreso IS NULL, 1, 0) AS sin_diagnosticos,

    IF(
      i.sexo_original IS DISTINCT FROM o.sexo_original
      OR i.sexo_normalizado IS DISTINCT FROM
        IF(o.sexo_original IN ('1','2','9'), o.sexo_original, NULL)
      OR i.estado_sexo IS DISTINCT FROM CASE
        WHEN o.sexo_original IN ('1','2') THEN 'NORMALIZADO'
        WHEN o.sexo_original = '9' THEN 'NO_ESPECIFICADO'
        WHEN o.sexo_original IS NULL THEN 'SIN_DATO'
        ELSE 'CODIGO_INESPERADO'
      END,
      1, 0
    ) AS diferencia_sexo,

    IF(
      i.entidad_original IS DISTINCT FROM g.entidad_original
      OR i.municipio_original IS DISTINCT FROM g.municipio_original
      OR i.localidad_original IS DISTINCT FROM g.localidad_original
      OR i.clave_entidad IS DISTINCT FROM g.clave_entidad
      OR i.clave_municipio IS DISTINCT FROM g.clave_municipio
      OR i.nombre_municipio IS DISTINCT FROM g.nombre_municipio
      OR i.metodo_clave IS DISTINCT FROM g.metodo_clave
      OR i.estado_geografico IS DISTINCT FROM g.estado_geografico
      OR i.alerta_localidad IS DISTINCT FROM g.alerta_localidad,
      1, 0
    ) AS diferencia_geografia,

    IF(
      i.edad_original IS DISTINCT FROM ed.edad_original
      OR i.unidad_original IS DISTINCT FROM ed.unidad_original
      OR i.edad_anios IS DISTINCT FROM ed.edad_anios
      OR i.grupo_edad IS DISTINCT FROM ed.grupo_edad
      OR i.estado_edad IS DISTINCT FROM ed.estado_edad,
      1, 0
    ) AS diferencia_edad,

    IF(
      i.egreso_original IS DISTINCT FROM tm.egreso_original
      OR i.mes_estadistico_original IS DISTINCT FROM tm.mes_estadistico_original
      OR i.fecha_egreso IS DISTINCT FROM tm.fecha_egreso
      OR i.fecha_egreso_visual IS DISTINCT FROM tm.fecha_egreso_visual
      OR i.anio_egreso IS DISTINCT FROM tm.anio_egreso
      OR i.mes_egreso IS DISTINCT FROM tm.mes_egreso
      OR i.anio_analisis IS DISTINCT FROM tm.anio_analisis
      OR i.estado_temporal IS DISTINCT FROM tm.estado_temporal
      OR i.validacion_mes IS DISTINCT FROM tm.validacion_mes,
      1, 0
    ) AS diferencia_tiempo,

    IF(
      i.diag_ini_original IS DISTINCT FROM dg.diag_ini_original
      OR i.afecprin_original IS DISTINCT FROM dg.afecprin_original
      OR i.diag_ini_cie10 IS DISTINCT FROM dg.diag_ini_cie10
      OR i.afecprin_cie10 IS DISTINCT FROM dg.afecprin_cie10
      OR i.estado_diag_ini IS DISTINCT FROM dg.estado_diag_ini
      OR i.estado_afecprin IS DISTINCT FROM dg.estado_afecprin,
      1, 0
    ) AS diferencia_diagnosticos

  FROM `proyectomineria-511105.preparado_dw.egresos_integrados` AS i
  LEFT JOIN origen AS o
    ON o.anio_edicion = i.anio_edicion AND o.id_egreso = i.id_egreso
  LEFT JOIN `proyectomineria-511105.preparado_dw.egresos_geografia_normalizada` AS g
    ON g.anio = i.anio_edicion AND g.id_egreso = i.id_egreso
  LEFT JOIN `proyectomineria-511105.preparado_dw.egresos_edad_normalizada` AS ed
    ON ed.anio = i.anio_edicion AND ed.id_egreso = i.id_egreso
  LEFT JOIN `proyectomineria-511105.preparado_dw.egresos_tiempo_normalizado` AS tm
    ON tm.anio = i.anio_edicion AND tm.id_egreso = i.id_egreso
  LEFT JOIN `proyectomineria-511105.preparado_dw.egresos_diagnosticos_normalizados` AS dg
    ON dg.anio_edicion = i.anio_edicion AND dg.id_egreso = i.id_egreso
),
resumen AS (
  SELECT
    anio_edicion,
    COUNT(*) AS registros_integrados,
    COUNT(DISTINCT id_egreso) AS ids_integrados,
    SUM(sin_origen) AS sin_origen,
    SUM(sin_geografia) AS sin_geografia,
    SUM(sin_edad) AS sin_edad,
    SUM(sin_tiempo) AS sin_tiempo,
    SUM(sin_diagnosticos) AS sin_diagnosticos,
    SUM(diferencia_sexo) AS diferencias_sexo,
    SUM(diferencia_geografia) AS diferencias_geografia,
    SUM(diferencia_edad) AS diferencias_edad,
    SUM(diferencia_tiempo) AS diferencias_tiempo,
    SUM(diferencia_diagnosticos) AS diferencias_diagnosticos
  FROM comparaciones
  GROUP BY anio_edicion
)
SELECT
  r.anio_edicion,
  o.filas_staging,
  r.registros_integrados,
  IF(r.registros_integrados = o.filas_staging
     AND r.ids_integrados = o.ids_staging
     AND r.ids_integrados = r.registros_integrados
     AND r.sin_origen = 0, 'OK', 'REVISAR') AS conservacion_filas,
  IF(r.sin_geografia = 0 AND r.diferencias_geografia = 0,
     'OK', 'REVISAR') AS geografia,
  IF(r.sin_edad = 0 AND r.diferencias_edad = 0,
     'OK', 'REVISAR') AS edad,
  IF(r.sin_tiempo = 0 AND r.diferencias_tiempo = 0,
     'OK', 'REVISAR') AS tiempo,
  IF(r.sin_diagnosticos = 0 AND r.diferencias_diagnosticos = 0,
     'OK', 'REVISAR') AS diagnosticos,
  IF(r.diferencias_sexo = 0, 'OK', 'REVISAR') AS sexo,
  r.sin_geografia, r.sin_edad, r.sin_tiempo,
  r.sin_diagnosticos, r.diferencias_sexo,
  r.diferencias_geografia, r.diferencias_edad,
  r.diferencias_tiempo, r.diferencias_diagnosticos
FROM resumen AS r
JOIN conteos_origen AS o USING (anio_edicion)
ORDER BY r.anio_edicion;
