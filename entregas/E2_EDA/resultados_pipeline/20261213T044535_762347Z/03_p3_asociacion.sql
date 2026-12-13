WITH estructura AS (
 SELECT f.anio,m.municipio_sk,m.cvegeo,m.nombre_municipio,SUM(h.poblacion_estimada) AS poblacion,
 SUM(IF(pe.edad_minima<15,h.poblacion_estimada,0)) AS jovenes,
 SUM(IF(pe.edad_minima BETWEEN 15 AND 64,h.poblacion_estimada,0)) AS adultos,
 SUM(IF(pe.edad_minima>=65,h.poblacion_estimada,0)) AS mayores,
 SUM(IF(pe.sexo='1',h.poblacion_estimada,0)) AS hombres,SUM(IF(pe.sexo='2',h.poblacion_estimada,0)) AS mujeres
 FROM `proyectomineria-511105.dw.fact_poblacion` h JOIN `proyectomineria-511105.dw.dim_fecha` f USING(fecha_sk) JOIN `proyectomineria-511105.dw.dim_municipio` m USING(municipio_sk)
 JOIN `proyectomineria-511105.dw.dim_perfil_demografico` pe USING(perfil_demografico_sk) GROUP BY 1,2,3,4
), eventos AS (
 SELECT f.anio,m.municipio_sk,m.cvegeo,t.codigo_tipo,SUM(e.conteo_eventos) AS eventos_observados,
 SUM(IF((t.codigo_tipo='DEFUNCION' AND c.categoria_cie10='I21') OR (t.codigo_tipo='EGRESO' AND c.categoria_cie10='O80'),e.conteo_eventos,0)) AS eventos_causa
 FROM `proyectomineria-511105.dw.fact_eventos_salud` e JOIN `proyectomineria-511105.dw.dim_fecha` f USING(fecha_sk) JOIN `proyectomineria-511105.dw.dim_municipio` m USING(municipio_sk)
 JOIN `proyectomineria-511105.dw.dim_tipo_evento` t USING(tipo_evento_sk) JOIN `proyectomineria-511105.dw.dim_causa_diagnostico` c USING(causa_diagnostico_sk)
 WHERE e.fecha_sk!=0 AND e.municipio_sk!=0 GROUP BY 1,2,3,4
), comparacion AS (
 SELECT e.*,SAFE_DIVIDE(p.mayores,p.poblacion) AS fraccion_65,SAFE_DIVIDE(e.eventos_causa,e.eventos_observados) AS cuota_causa
 FROM eventos e JOIN estructura p USING(anio,municipio_sk) WHERE p.poblacion>0
), escenarios AS (
 SELECT comparacion.*, umbral
 FROM comparacion
 CROSS JOIN UNNEST([1,20]) AS umbral
 WHERE eventos_observados >= umbral
), rangos AS (
 SELECT *,
 (RANK() OVER (PARTITION BY anio,codigo_tipo,umbral ORDER BY fraccion_65 ASC)
 + COUNT(*) OVER (PARTITION BY anio,codigo_tipo,umbral)
 - RANK() OVER (PARTITION BY anio,codigo_tipo,umbral ORDER BY fraccion_65 DESC) + 1)/2.0 AS rango_65,
 (RANK() OVER (PARTITION BY anio,codigo_tipo,umbral ORDER BY cuota_causa ASC)
 + COUNT(*) OVER (PARTITION BY anio,codigo_tipo,umbral)
 - RANK() OVER (PARTITION BY anio,codigo_tipo,umbral ORDER BY cuota_causa DESC) + 1)/2.0 AS rango_causa
 FROM escenarios
)
SELECT anio,codigo_tipo,IF(codigo_tipo='DEFUNCION','I21','O80') AS causa,umbral,COUNT(*) AS municipios,
 CORR(fraccion_65,cuota_causa) AS correlacion_pearson,
 CORR(rango_65,rango_causa) AS correlacion_spearman,
 SAFE_DIVIDE(SUM(eventos_causa),SUM(eventos_observados)) AS cuota_agrupada
FROM rangos GROUP BY 1,2,3,4 ORDER BY 1,2,4;
