CREATE TEMP TABLE eventos_llaves AS
SELECT COALESCE(f.fecha_sk,0) AS fecha_sk,COALESCE(m.municipio_sk,0) AS municipio_sk,
 COALESCE(c.causa_diagnostico_sk,0) AS causa_diagnostico_sk,COALESCE(pe.perfil_demografico_sk,0) AS perfil_demografico_sk,
 t.tipo_evento_sk,b.tipo,b.dias_validos,b.muerte_egreso
FROM `proyectomineria-511105.preparado.eventos_dw_base` b
LEFT JOIN `proyectomineria-511105.dw.dim_fecha` f ON f.anio=b.anio
-- Para fechas no analizables se conserva la clave identificable de la edición, sin asignar un año al hecho.
LEFT JOIN `proyectomineria-511105.preparado.municipio_mapa` mapa ON mapa.anio=COALESCE(b.anio,b.anio_edicion) AND mapa.cvegeo=b.cvegeo
LEFT JOIN `proyectomineria-511105.dw.dim_municipio` m ON m.cvegeo=mapa.cvegeo AND m.version_territorial=IF(mapa.precaucion_territorial,'EVENTOS_HIST_NO_HOMOLOGADO',mapa.version_territorial)
LEFT JOIN `proyectomineria-511105.dw.dim_causa_diagnostico` c ON c.categoria_cie10=b.causa
LEFT JOIN `proyectomineria-511105.dw.dim_perfil_demografico` pe ON pe.sexo=COALESCE(b.sexo,'9') AND pe.grupo_edad=COALESCE(b.grupo_edad,'DESCONOCIDO')
JOIN `proyectomineria-511105.dw.dim_tipo_evento` t ON t.codigo_tipo=b.tipo;
ASSERT (SELECT COUNT(*)=1120000 FROM eventos_llaves) AS 'Cruce de dimensiones multiplica o pierde eventos';
CREATE TEMP TABLE eventos_esperados AS
SELECT fecha_sk,municipio_sk,causa_diagnostico_sk,perfil_demografico_sk,tipo_evento_sk,
 COUNT(*) AS conteo_eventos,SUM(dias_validos) AS dias_estancia_total,
 IF(tipo_evento_sk=2,COUNT(dias_validos),NULL) AS egresos_estancia_valida,
 IF(tipo_evento_sk=2 AND COUNT(muerte_egreso)=COUNT(*),SUM(muerte_egreso),NULL) AS egresos_por_defuncion
FROM eventos_llaves GROUP BY 1,2,3,4,5;
INSERT INTO `proyectomineria-511105.dw.fact_eventos_salud`
SELECT ROW_NUMBER() OVER(ORDER BY fecha_sk,municipio_sk,causa_diagnostico_sk,perfil_demografico_sk,tipo_evento_sk),*
FROM eventos_esperados;
