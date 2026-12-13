-- Conteos por tipo y anio: no elimina eventos de la tabla de hechos.
SELECT f.anio,t.codigo_tipo,
 SUM(e.conteo_eventos) AS eventos_total,
 SUM(IF(m.version_territorial='EVENTOS_HIST_NO_HOMOLOGADO',e.conteo_eventos,0)) AS eventos_no_homologados,
 SUM(IF(e.municipio_sk=0,e.conteo_eventos,0)) AS eventos_municipio_desconocido,
 SUM(IF(m.version_territorial='CONAPO_MG2022',e.conteo_eventos,0)) AS eventos_referencia_nominal
FROM `proyectomineria-511105.dw.fact_eventos_salud` e
JOIN `proyectomineria-511105.dw.dim_fecha` f USING(fecha_sk)
JOIN `proyectomineria-511105.dw.dim_tipo_evento` t USING(tipo_evento_sk)
JOIN `proyectomineria-511105.dw.dim_municipio` m USING(municipio_sk)
GROUP BY 1,2 ORDER BY 1,2;
