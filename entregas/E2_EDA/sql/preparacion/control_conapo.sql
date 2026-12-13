WITH conapo AS (
 SELECT SAFE_CAST(ANO AS INT64) AS anio, FORMAT('%05d',SAFE_CAST(CLAVE AS INT64)) AS clave,
 CASE UPPER(TRIM(CAST(SEXO AS STRING))) WHEN 'HOMBRES' THEN '1' WHEN 'MUJERES' THEN '2'
 ELSE CAST(SEXO AS STRING) END AS sexo, SAFE_CAST(POB_TOTAL AS INT64) AS total, [STRUCT(0 AS edad_desde, SAFE_CAST(POB_00_04 AS INT64) AS poblacion_estimada), STRUCT(5 AS edad_desde, SAFE_CAST(POB_05_09 AS INT64) AS poblacion_estimada), STRUCT(10 AS edad_desde, SAFE_CAST(POB_010_014 AS INT64) AS poblacion_estimada), STRUCT(15 AS edad_desde, SAFE_CAST(POB_015_019 AS INT64) AS poblacion_estimada), STRUCT(20 AS edad_desde, SAFE_CAST(POB_20_24 AS INT64) AS poblacion_estimada), STRUCT(25 AS edad_desde, SAFE_CAST(POB_25_29 AS INT64) AS poblacion_estimada), STRUCT(30 AS edad_desde, SAFE_CAST(POB_30_34 AS INT64) AS poblacion_estimada), STRUCT(35 AS edad_desde, SAFE_CAST(POB_35_39 AS INT64) AS poblacion_estimada), STRUCT(40 AS edad_desde, SAFE_CAST(POB_40_44 AS INT64) AS poblacion_estimada), STRUCT(45 AS edad_desde, SAFE_CAST(POB_45_49 AS INT64) AS poblacion_estimada), STRUCT(50 AS edad_desde, SAFE_CAST(POB_50_54 AS INT64) AS poblacion_estimada), STRUCT(55 AS edad_desde, SAFE_CAST(POB_55_59 AS INT64) AS poblacion_estimada), STRUCT(60 AS edad_desde, SAFE_CAST(POB_60_64 AS INT64) AS poblacion_estimada), STRUCT(65 AS edad_desde, SAFE_CAST(POB_65_69 AS INT64) AS poblacion_estimada), STRUCT(70 AS edad_desde, SAFE_CAST(POB_70_74 AS INT64) AS poblacion_estimada), STRUCT(75 AS edad_desde, SAFE_CAST(POB_75_79 AS INT64) AS poblacion_estimada), STRUCT(80 AS edad_desde, SAFE_CAST(POB_80_84 AS INT64) AS poblacion_estimada), STRUCT(85 AS edad_desde, SAFE_CAST(POB_85_MM AS INT64) AS poblacion_estimada)] AS grupos
 FROM `proyectomineria-511105.staging.CONAPO_quinquenal` WHERE SAFE_CAST(ANO AS INT64) BETWEEN 2012 AND 2019
), poblacion AS (
 SELECT anio,clave,sexo,g.* FROM conapo CROSS JOIN UNNEST(grupos) AS g
), municipios AS (
 SELECT anio,clave,SUM(poblacion_estimada) AS habitantes,
 IF(COUNTIF(poblacion_estimada IS NULL)>0,NULL,SAFE_DIVIDE(SUM(IF(edad_desde>=65,poblacion_estimada,0)),SUM(poblacion_estimada))) AS fraccion_65
 FROM poblacion GROUP BY anio,clave
)
SELECT anio,COUNT(*) AS filas, COUNT(DISTINCT clave) AS municipios,
 COUNTIF(clave IS NULL OR sexo IS NULL OR sexo NOT IN ('1','2') OR total IS NULL) AS claves_o_totales_invalidos,
 COUNTIF(EXISTS(SELECT 1 FROM UNNEST(grupos) g WHERE g.poblacion_estimada IS NULL OR g.poblacion_estimada<0)
 OR total!=(SELECT SUM(poblacion_estimada) FROM UNNEST(grupos))) AS diferencias,
 COUNT(*)-COUNT(DISTINCT TO_JSON_STRING(STRUCT(clave,sexo))) AS repeticiones
FROM conapo GROUP BY anio ORDER BY anio
