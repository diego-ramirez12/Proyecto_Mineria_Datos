WITH origen AS (SELECT 'Egresos' AS fuente, 2012 AS edicion, CAST(ID AS STRING) AS id_egreso, CAST(EGRESO AS STRING) AS fecha_original, CAST(ENTIDAD AS STRING) AS entidad_original, CAST(MUNIC AS STRING) AS municipio_original, CAST(SEXO AS STRING) AS sexo_original, CAST(EDAD AS STRING) AS edad_original, CAST(CVEEDAD AS STRING) AS unidad_original, CAST(AFECPRIN AS STRING) AS causa_original, CAST(DIAS_ESTA AS STRING) AS dias_original, CAST(MOTEGRE AS STRING) AS motivo_original FROM `proyectomineria-511105.staging.Egresos_2012`
UNION ALL
SELECT 'Defunciones' AS fuente, 2012 AS edicion, CAST(NULL AS STRING) AS id_egreso, CAST(ANIO_OCUR AS STRING) AS fecha_original, CAST(ENT_RESID AS STRING) AS entidad_original, CAST(MUN_RESID AS STRING) AS municipio_original, CAST(SEXO AS STRING) AS sexo_original, CAST(EDAD AS STRING) AS edad_original, CAST(NULL AS STRING) AS unidad_original, CAST(CAUSA_DEF AS STRING) AS causa_original, CAST(NULL AS STRING) AS dias_original, CAST(NULL AS STRING) AS motivo_original FROM `proyectomineria-511105.staging.Defunciones_generales_muestra_12`
UNION ALL
SELECT 'Egresos' AS fuente, 2013 AS edicion, CAST(ID AS STRING) AS id_egreso, CAST(EGRESO AS STRING) AS fecha_original, CAST(ENTIDAD AS STRING) AS entidad_original, CAST(MUNIC AS STRING) AS municipio_original, CAST(SEXO AS STRING) AS sexo_original, CAST(EDAD AS STRING) AS edad_original, CAST(CVEEDAD AS STRING) AS unidad_original, CAST(AFECPRIN AS STRING) AS causa_original, CAST(DIAS_ESTA AS STRING) AS dias_original, CAST(MOTEGRE AS STRING) AS motivo_original FROM `proyectomineria-511105.staging.Egresos_2013`
UNION ALL
SELECT 'Defunciones' AS fuente, 2013 AS edicion, CAST(NULL AS STRING) AS id_egreso, CAST(ANIO_OCUR AS STRING) AS fecha_original, CAST(ENT_RESID AS STRING) AS entidad_original, CAST(MUN_RESID AS STRING) AS municipio_original, CAST(SEXO AS STRING) AS sexo_original, CAST(EDAD AS STRING) AS edad_original, CAST(NULL AS STRING) AS unidad_original, CAST(CAUSA_DEF AS STRING) AS causa_original, CAST(NULL AS STRING) AS dias_original, CAST(NULL AS STRING) AS motivo_original FROM `proyectomineria-511105.staging.Defunciones_generales_muestra_13`
UNION ALL
SELECT 'Egresos' AS fuente, 2014 AS edicion, CAST(ID AS STRING) AS id_egreso, CAST(EGRESO AS STRING) AS fecha_original, CAST(ENTIDAD AS STRING) AS entidad_original, CAST(MUNIC AS STRING) AS municipio_original, CAST(SEXO AS STRING) AS sexo_original, CAST(EDAD AS STRING) AS edad_original, CAST(CVEEDAD AS STRING) AS unidad_original, CAST(AFECPRIN AS STRING) AS causa_original, CAST(DIAS_ESTA AS STRING) AS dias_original, CAST(MOTEGRE AS STRING) AS motivo_original FROM `proyectomineria-511105.staging.Egresos_2014`
UNION ALL
SELECT 'Defunciones' AS fuente, 2014 AS edicion, CAST(NULL AS STRING) AS id_egreso, CAST(ANIO_OCUR AS STRING) AS fecha_original, CAST(ENT_RESID AS STRING) AS entidad_original, CAST(MUN_RESID AS STRING) AS municipio_original, CAST(SEXO AS STRING) AS sexo_original, CAST(EDAD AS STRING) AS edad_original, CAST(NULL AS STRING) AS unidad_original, CAST(CAUSA_DEF AS STRING) AS causa_original, CAST(NULL AS STRING) AS dias_original, CAST(NULL AS STRING) AS motivo_original FROM `proyectomineria-511105.staging.Defunciones_generales_muestra_14`
UNION ALL
SELECT 'Egresos' AS fuente, 2015 AS edicion, CAST(ID AS STRING) AS id_egreso, CAST(EGRESO AS STRING) AS fecha_original, CAST(ENTIDAD AS STRING) AS entidad_original, CAST(MUNIC AS STRING) AS municipio_original, CAST(SEXO AS STRING) AS sexo_original, CAST(EDAD AS STRING) AS edad_original, CAST(CVEEDAD AS STRING) AS unidad_original, CAST(AFECPRIN AS STRING) AS causa_original, CAST(DIAS_ESTA AS STRING) AS dias_original, CAST(MOTEGRE AS STRING) AS motivo_original FROM `proyectomineria-511105.staging.Egresos_2015`
UNION ALL
SELECT 'Defunciones' AS fuente, 2015 AS edicion, CAST(NULL AS STRING) AS id_egreso, CAST(ANIO_OCUR AS STRING) AS fecha_original, CAST(ENT_RESID AS STRING) AS entidad_original, CAST(MUN_RESID AS STRING) AS municipio_original, CAST(SEXO AS STRING) AS sexo_original, CAST(EDAD AS STRING) AS edad_original, CAST(NULL AS STRING) AS unidad_original, CAST(CAUSA_DEF AS STRING) AS causa_original, CAST(NULL AS STRING) AS dias_original, CAST(NULL AS STRING) AS motivo_original FROM `proyectomineria-511105.staging.Defunciones_generales_muestra_15`
UNION ALL
SELECT 'Egresos' AS fuente, 2016 AS edicion, CAST(ID AS STRING) AS id_egreso, CAST(EGRESO AS STRING) AS fecha_original, CAST(ENTIDAD AS STRING) AS entidad_original, CAST(MUNIC AS STRING) AS municipio_original, CAST(SEXO AS STRING) AS sexo_original, CAST(EDAD AS STRING) AS edad_original, CAST(CVEEDAD AS STRING) AS unidad_original, CAST(AFECPRIN AS STRING) AS causa_original, CAST(DIAS_ESTA AS STRING) AS dias_original, CAST(MOTEGRE AS STRING) AS motivo_original FROM `proyectomineria-511105.staging.Egresos_2016`
UNION ALL
SELECT 'Defunciones' AS fuente, 2016 AS edicion, CAST(NULL AS STRING) AS id_egreso, CAST(ANIO_OCUR AS STRING) AS fecha_original, CAST(ENT_RESID AS STRING) AS entidad_original, CAST(MUN_RESID AS STRING) AS municipio_original, CAST(SEXO AS STRING) AS sexo_original, CAST(EDAD AS STRING) AS edad_original, CAST(NULL AS STRING) AS unidad_original, CAST(CAUSA_DEF AS STRING) AS causa_original, CAST(NULL AS STRING) AS dias_original, CAST(NULL AS STRING) AS motivo_original FROM `proyectomineria-511105.staging.Defunciones_generales_muestra_16`
UNION ALL
SELECT 'Egresos' AS fuente, 2017 AS edicion, CAST(ID AS STRING) AS id_egreso, CAST(EGRESO AS STRING) AS fecha_original, CAST(ENTIDAD AS STRING) AS entidad_original, CAST(MUNIC AS STRING) AS municipio_original, CAST(SEXO AS STRING) AS sexo_original, CAST(EDAD AS STRING) AS edad_original, CAST(CVEEDAD AS STRING) AS unidad_original, CAST(AFECPRIN AS STRING) AS causa_original, CAST(DIAS_ESTA AS STRING) AS dias_original, CAST(MOTEGRE AS STRING) AS motivo_original FROM `proyectomineria-511105.staging.Egresos_2017`
UNION ALL
SELECT 'Defunciones' AS fuente, 2017 AS edicion, CAST(NULL AS STRING) AS id_egreso, CAST(ANIO_OCUR AS STRING) AS fecha_original, CAST(ENT_RESID AS STRING) AS entidad_original, CAST(MUN_RESID AS STRING) AS municipio_original, CAST(SEXO AS STRING) AS sexo_original, CAST(EDAD AS STRING) AS edad_original, CAST(NULL AS STRING) AS unidad_original, CAST(CAUSA_DEF AS STRING) AS causa_original, CAST(NULL AS STRING) AS dias_original, CAST(NULL AS STRING) AS motivo_original FROM `proyectomineria-511105.staging.Defunciones_generales_muestra_17`
UNION ALL
SELECT 'Egresos' AS fuente, 2018 AS edicion, CAST(ID AS STRING) AS id_egreso, CAST(EGRESO AS STRING) AS fecha_original, CAST(ENTIDAD AS STRING) AS entidad_original, CAST(MUNIC AS STRING) AS municipio_original, CAST(SEXO AS STRING) AS sexo_original, CAST(EDAD AS STRING) AS edad_original, CAST(CVEEDAD AS STRING) AS unidad_original, CAST(AFECPRIN AS STRING) AS causa_original, CAST(DIAS_ESTA AS STRING) AS dias_original, CAST(MOTEGRE AS STRING) AS motivo_original FROM `proyectomineria-511105.staging.Egresos_2018`
UNION ALL
SELECT 'Defunciones' AS fuente, 2018 AS edicion, CAST(NULL AS STRING) AS id_egreso, CAST(ANIO_OCUR AS STRING) AS fecha_original, CAST(ENT_RESID AS STRING) AS entidad_original, CAST(MUN_RESID AS STRING) AS municipio_original, CAST(SEXO AS STRING) AS sexo_original, CAST(EDAD AS STRING) AS edad_original, CAST(NULL AS STRING) AS unidad_original, CAST(CAUSA_DEF AS STRING) AS causa_original, CAST(NULL AS STRING) AS dias_original, CAST(NULL AS STRING) AS motivo_original FROM `proyectomineria-511105.staging.Defunciones_generales_muestra_18`
UNION ALL
SELECT 'Egresos' AS fuente, 2019 AS edicion, CAST(ID AS STRING) AS id_egreso, CAST(EGRESO AS STRING) AS fecha_original, CAST(ENTIDAD AS STRING) AS entidad_original, CAST(MUNIC AS STRING) AS municipio_original, CAST(SEXO AS STRING) AS sexo_original, CAST(EDAD AS STRING) AS edad_original, CAST(CVEEDAD AS STRING) AS unidad_original, CAST(AFECPRIN AS STRING) AS causa_original, CAST(DIAS_ESTA AS STRING) AS dias_original, CAST(MOTEGRE AS STRING) AS motivo_original FROM `proyectomineria-511105.staging.Egresos_2019`
UNION ALL
SELECT 'Defunciones' AS fuente, 2019 AS edicion, CAST(NULL AS STRING) AS id_egreso, CAST(ANIO_OCUR AS STRING) AS fecha_original, CAST(ENT_RESID AS STRING) AS entidad_original, CAST(MUN_RESID AS STRING) AS municipio_original, CAST(SEXO AS STRING) AS sexo_original, CAST(EDAD AS STRING) AS edad_original, CAST(NULL AS STRING) AS unidad_original, CAST(CAUSA_DEF AS STRING) AS causa_original, CAST(NULL AS STRING) AS dias_original, CAST(NULL AS STRING) AS motivo_original FROM `proyectomineria-511105.staging.Defunciones_generales_muestra_19`),
tipos AS (
 SELECT *, SAFE_CAST(edad_original AS INT64) AS e, SAFE_CAST(unidad_original AS INT64) AS u,
 SAFE_CAST(dias_original AS INT64) AS dias, SAFE_CAST(motivo_original AS INT64) AS motivo,
 FORMAT('%02d%03d',SAFE_CAST(entidad_original AS INT64),SAFE_CAST(municipio_original AS INT64)) AS clave,
 TRIM(sexo_original) AS sexo, SUBSTR(UPPER(TRIM(causa_original)),1,3) AS causa,
 CASE WHEN fuente='Defunciones' THEN SAFE_CAST(fecha_original AS INT64)
 ELSE EXTRACT(YEAR FROM SAFE.PARSE_DATE(
 CASE WHEN edicion IN (2012,2013) THEN '%d/%m/%Y' WHEN edicion=2016 THEN '%m/%d/%Y' ELSE '%Y-%m-%d' END,
 LEFT(TRIM(fecha_original),10))) END AS anio
 FROM origen
), registros AS (
 SELECT *, LEAST(85,5*DIV(CASE WHEN fuente='Egresos' THEN
   CASE WHEN u IN (0,1,2) AND e BETWEEN 1 AND (CASE u WHEN 0 THEN 23 WHEN 1 THEN 29 ELSE 11 END) THEN 0
        WHEN u=3 AND e BETWEEN 1 AND 130 THEN e END
   WHEN e BETWEEN 4001 AND 4120 THEN e-4000
   WHEN e BETWEEN 1001 AND 1023 OR e BETWEEN 2001 AND 2029 OR e BETWEEN 3001 AND 3011
        OR e IN (1097,1098,2098,3098) THEN 0 END,5)) AS edad_desde
 FROM tipos
), eventos AS (
 SELECT anio,clave,fuente,sexo,edad_desde,causa,COUNT(*) AS conteo_eventos,
 SUM(IF(dias>=0,dias,NULL)) AS dias_estancia_total,
 IF(fuente='Egresos' AND COUNT(dias)>0,COUNTIF(dias>=0),NULL) AS egresos_estancia_valida,
 IF(COUNT(motivo)>0,COUNTIF(motivo=5),NULL) AS egresos_por_defuncion
 FROM registros GROUP BY anio,clave,fuente,sexo,edad_desde,causa
), conapo AS (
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
),
perfiles AS (
 SELECT anio,clave,sexo,edad_desde,
 IF(COUNT(*)=1, MAX(poblacion_estimada), ERROR('Perfil CONAPO duplicado')) AS habitantes
 FROM poblacion GROUP BY anio,clave,sexo,edad_desde
), revision AS (
 SELECT e.*, m.clave AS municipio_conapo,
 CASE WHEN e.anio IS NULL OR e.anio NOT BETWEEN 2012 AND 2019 THEN 1
      WHEN m.clave IS NULL THEN 2
      WHEN p.habitantes IS NULL OR p.habitantes<0 THEN 3
      WHEN p.habitantes=0 THEN 4 ELSE 5 END AS estado
 FROM eventos e
 LEFT JOIN municipios m ON e.anio=m.anio AND e.clave=m.clave
 LEFT JOIN perfiles p ON e.anio=p.anio AND e.clave=p.clave
    AND e.sexo=p.sexo AND e.edad_desde=p.edad_desde
)
SELECT fuente, CASE WHEN anio IS NULL THEN 'Sin año'
 WHEN anio BETWEEN 2012 AND 2019 THEN CAST(anio AS STRING)
 ELSE 'Fuera de periodo' END AS periodo,
 COUNT(*) AS filas_grano,SUM(conteo_eventos) AS total_eventos,
 COUNT(DISTINCT municipio_conapo) AS municipios_con_eventos,
 SUM(IF(estado=1,conteo_eventos,0)) AS fuera_o_sin_anio,
 SUM(IF(estado=2,conteo_eventos,0)) AS sin_municipio,
 SUM(IF(estado=3,conteo_eventos,0)) AS sin_perfil_o_poblacion_invalida,
 SUM(IF(estado=4,conteo_eventos,0)) AS poblacion_cero,
 SUM(IF(estado=5,conteo_eventos,0)) AS poblacion_positiva
FROM revision GROUP BY fuente,periodo ORDER BY fuente,periodo
