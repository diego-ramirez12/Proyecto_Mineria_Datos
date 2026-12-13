-- E2 / Persona 1 - Consolidación de Egresos DGIS (2012-2019)
-- Una fila por (anio_edicion, id_egreso), sin mezclar comorbilidades.
-- Reutiliza las CUATRO vistas ya validadas y conserva sus reglas.
-- Afecciones se consulta aparte mediante (anio_edicion, id_egreso).
-- Nota: anio_edicion identifica el archivo; anio_analisis el año calendario del egreso.

CREATE OR REPLACE VIEW
`proyectomineria-511105.preparado_dw.egresos_integrados` AS
WITH origen AS (
  -- Extraemos solo columnas presentes en todas las ediciones.
  -- Las tablas originales tienen esquemas distintos, así que evitamos SELECT *.
  SELECT
    CAST(_TABLE_SUFFIX AS INT64) AS anio_edicion,
    TRIM(ID) AS id_egreso,
    NULLIF(TRIM(SEXO), '') AS sexo_original
  FROM `proyectomineria-511105.staging.Egresos_*`
  WHERE _TABLE_SUFFIX IN (
    '2012', '2013', '2014', '2015',
    '2016', '2017', '2018', '2019'
  )
)
SELECT
  -- Identidad del egreso (única dentro de cada edición de la muestra).
  o.anio_edicion,
  o.id_egreso,

  -- Sexo: 1 = hombres, 2 = mujeres, 9 = no especificado.
  -- Se retiene 9; no debe confundirse con la población masculina/femenina.
  o.sexo_original,
  CASE
    WHEN o.sexo_original IN ('1', '2', '9') THEN o.sexo_original
    ELSE NULL
  END AS sexo_normalizado,
  CASE
    WHEN o.sexo_original IN ('1', '2') THEN 'NORMALIZADO'
    WHEN o.sexo_original = '9' THEN 'NO_ESPECIFICADO'
    WHEN o.sexo_original IS NULL THEN 'SIN_DATO'
    ELSE 'CODIGO_INESPERADO'
  END AS estado_sexo,

  -- Geografía (reglas y correspondencia CONAPO ya validadas).
  g.entidad_original,
  g.municipio_original,
  g.localidad_original,
  g.clave_entidad,
  g.clave_municipio,
  g.nombre_municipio,
  g.metodo_clave,
  g.estado_geografico,
  g.alerta_localidad,

  -- Edad y grupos quinquenales.
  ed.edad_original,
  ed.unidad_original,
  ed.edad_anios,
  ed.grupo_edad,
  ed.estado_edad,

  -- Fecha de egreso, calendario y año de análisis.
  tm.egreso_original,
  tm.mes_estadistico_original,
  tm.fecha_egreso,
  tm.fecha_egreso_visual,
  tm.anio_egreso,
  tm.mes_egreso,
  tm.anio_analisis,
  tm.estado_temporal,
  tm.validacion_mes,

  -- Diagnóstico inicial y afección principal (no son comorbilidades).
  dg.diag_ini_original,
  dg.afecprin_original,
  dg.diag_ini_cie10,
  dg.afecprin_cie10,
  dg.estado_diag_ini,
  dg.estado_afecprin

FROM origen AS o
LEFT JOIN `proyectomineria-511105.preparado_dw.egresos_geografia_normalizada` AS g
  ON g.anio = o.anio_edicion AND g.id_egreso = o.id_egreso
LEFT JOIN `proyectomineria-511105.preparado_dw.egresos_edad_normalizada` AS ed
  ON ed.anio = o.anio_edicion AND ed.id_egreso = o.id_egreso
LEFT JOIN `proyectomineria-511105.preparado_dw.egresos_tiempo_normalizado` AS tm
  ON tm.anio = o.anio_edicion AND tm.id_egreso = o.id_egreso
LEFT JOIN `proyectomineria-511105.preparado_dw.egresos_diagnosticos_normalizados` AS dg
  ON dg.anio_edicion = o.anio_edicion AND dg.id_egreso = o.id_egreso;
