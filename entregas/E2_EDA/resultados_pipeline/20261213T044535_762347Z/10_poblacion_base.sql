CREATE OR REPLACE TABLE `proyectomineria-511105.preparado_dw.poblacion_dw_base` AS
SELECT anio_analisis AS anio, clave_municipio AS cvegeo, clave_entidad,
 TRIM(nombre_entidad) AS nombre_entidad, TRIM(nombre_municipio) AS nombre_municipio,
 sexo_normalizado AS sexo, grupo_edad, SAFE_CAST(poblacion AS INT64) AS poblacion,
 SAFE_CAST(poblacion_total_sexo AS INT64) AS total_sexo
FROM `proyectomineria-511105.preparado_dw.conapo_integrado` WHERE anio_analisis BETWEEN 2012 AND 2019;
