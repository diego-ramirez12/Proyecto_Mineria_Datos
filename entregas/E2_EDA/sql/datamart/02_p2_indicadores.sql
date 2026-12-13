WITH estructura AS (
 SELECT f.anio,m.cvegeo,m.nombre_municipio,SUM(h.poblacion_estimada) AS poblacion,
 SUM(IF(pe.edad_minima<15,h.poblacion_estimada,0)) AS jovenes,
 SUM(IF(pe.edad_minima BETWEEN 15 AND 64,h.poblacion_estimada,0)) AS adultos,
 SUM(IF(pe.edad_minima>=65,h.poblacion_estimada,0)) AS mayores,
 SUM(IF(pe.sexo='1',h.poblacion_estimada,0)) AS hombres,SUM(IF(pe.sexo='2',h.poblacion_estimada,0)) AS mujeres
 FROM `proyectomineria-511105.dw.fact_poblacion` h JOIN `proyectomineria-511105.dw.dim_fecha` f USING(fecha_sk) JOIN `proyectomineria-511105.dw.dim_municipio` m USING(municipio_sk)
 JOIN `proyectomineria-511105.dw.dim_perfil_demografico` pe USING(perfil_demografico_sk) GROUP BY 1,2,3
)
SELECT *,100*SAFE_DIVIDE(mayores,poblacion) AS pct_65,100*SAFE_DIVIDE(mayores,jovenes) AS envejecimiento,
 100*SAFE_DIVIDE(jovenes+mayores,adultos) AS dependencia,100*SAFE_DIVIDE(hombres,mujeres) AS hombres_por_100_mujeres
 FROM estructura ORDER BY anio,cvegeo;
