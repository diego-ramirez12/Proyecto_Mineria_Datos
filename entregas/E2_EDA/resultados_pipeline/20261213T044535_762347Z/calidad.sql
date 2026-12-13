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
)
SELECT fuente,edicion,COUNT(*) AS filas, COUNTIF(anio IS NULL) AS sin_anio,
 COUNTIF(anio NOT BETWEEN 2012 AND 2019) AS fuera_periodo, COUNTIF(anio!=edicion) AS otro_anio,
 COUNTIF(edad_desde IS NULL) AS sin_grupo,COUNTIF(NULLIF(causa,'') IS NULL) AS sin_causa,
 IF(fuente='Egresos',COUNT(*)-COUNT(DISTINCT NULLIF(TRIM(id_egreso),'')),NULL) AS ids_faltantes_o_repetidos,
 IF(fuente='Egresos',COUNTIF(dias IS NULL),NULL) AS sin_dias,
 COUNTIF(dias<0) AS negativos, MAX(dias) AS max_dias,
 IF(fuente='Egresos',COUNTIF(motivo IS NULL),NULL) AS sin_motivo
FROM registros GROUP BY fuente,edicion ORDER BY fuente,edicion
