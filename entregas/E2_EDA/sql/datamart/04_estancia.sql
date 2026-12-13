SELECT f.anio,SUM(e.conteo_eventos) AS egresos_observados,SUM(e.dias_estancia_total) AS dias,
 SUM(e.egresos_estancia_valida) AS estancias_validas, SAFE_DIVIDE(SUM(e.dias_estancia_total),SUM(e.egresos_estancia_valida)) AS estancia_media,
 IF(COUNTIF(e.egresos_por_defuncion IS NULL)=0,SUM(e.egresos_por_defuncion),NULL) AS egresos_por_defuncion,
 IF(COUNTIF(e.egresos_por_defuncion IS NULL)=0,100*SAFE_DIVIDE(SUM(e.egresos_por_defuncion),SUM(e.conteo_eventos)),NULL) AS porcentaje_egresos_por_defuncion
FROM `proyectomineria-511105.dw.fact_eventos_salud` e JOIN `proyectomineria-511105.dw.dim_fecha` f USING(fecha_sk) WHERE e.tipo_evento_sk=2 GROUP BY 1 ORDER BY 1;
