WITH causas AS (
 SELECT f.anio,m.cvegeo,m.nombre_municipio,m.version_territorial,t.codigo_tipo,c.categoria_cie10,
 SUM(e.conteo_eventos) AS eventos_observados
 FROM `proyectomineria-511105.dw.fact_eventos_salud` e JOIN `proyectomineria-511105.dw.dim_fecha` f USING(fecha_sk)
 JOIN `proyectomineria-511105.dw.dim_municipio` m USING(municipio_sk) JOIN `proyectomineria-511105.dw.dim_tipo_evento` t USING(tipo_evento_sk)
 JOIN `proyectomineria-511105.dw.dim_causa_diagnostico` c USING(causa_diagnostico_sk)
 WHERE e.fecha_sk!=0 AND e.municipio_sk!=0 AND e.causa_diagnostico_sk!=0 GROUP BY 1,2,3,4,5,6
), ranking AS (SELECT *,DENSE_RANK() OVER(PARTITION BY anio,cvegeo,version_territorial,codigo_tipo ORDER BY eventos_observados DESC) AS posicion FROM causas)
SELECT * FROM ranking WHERE posicion<=5 ORDER BY anio,cvegeo,version_territorial,codigo_tipo,posicion,categoria_cie10;
