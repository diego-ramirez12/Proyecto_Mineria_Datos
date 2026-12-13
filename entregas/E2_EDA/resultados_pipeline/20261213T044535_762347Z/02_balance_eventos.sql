WITH origen AS (
 SELECT tipo,COALESCE(anio,0) anio,COUNT(*) AS eventos_preparado,SUM(dias_validos) AS dias_preparado,
 IF(tipo='EGRESO',COUNT(dias_validos),NULL) AS estancias_preparado
 FROM `proyectomineria-511105.preparado_dw.eventos_dw_base` GROUP BY 1,2
), hechos AS (
 SELECT t.codigo_tipo AS tipo,f.anio,COUNT(*) AS filas_agregadas,SUM(e.conteo_eventos) AS eventos_dw,
 SUM(e.dias_estancia_total) AS dias_dw,SUM(e.egresos_estancia_valida) AS estancias_dw,
 SUM(e.egresos_por_defuncion) AS egresos_por_defuncion,
 SUM(IF(e.municipio_sk=0,e.conteo_eventos,0)) AS municipio_desconocido,
 SUM(IF(e.causa_diagnostico_sk=0,e.conteo_eventos,0)) AS causa_desconocida
 FROM `proyectomineria-511105.dw.fact_eventos_salud` e JOIN `proyectomineria-511105.dw.dim_tipo_evento` t USING(tipo_evento_sk) JOIN `proyectomineria-511105.dw.dim_fecha` f USING(fecha_sk) GROUP BY 1,2
)
SELECT *,eventos_dw-eventos_preparado AS diferencia FROM origen FULL JOIN hechos USING(tipo,anio) ORDER BY tipo,anio;
