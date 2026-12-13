-- GoogleSQL. Guardar como 06_frecuencias.csv. Una distribución por variable y edición.
WITH egresos AS (
  SELECT CAST(_TABLE_SUFFIX AS INT64) AS anio,
    SAFE_CAST(DIAS_ESTA AS INT64) AS dias,
    SUBSTR(UPPER(TRIM(AFECPRIN)),1,3) AS categoria
  FROM `proyectomineria-511105.staging.Egresos_*`
  WHERE _TABLE_SUFFIX IN ('2012','2013','2014','2015','2016','2017','2018','2019')
), datos AS (
  SELECT anio, variable,
    IF(variable='estancia',CAST(dias AS STRING),categoria) AS valor
  FROM egresos CROSS JOIN UNNEST(['estancia','diagnostico']) AS variable
  UNION ALL
  SELECT CAST(CONCAT('20',_TABLE_SUFFIX) AS INT64),'causa',
    SUBSTR(UPPER(TRIM(causa_def)),1,3)
  FROM `proyectomineria-511105.staging.Defunciones_generales_muestra_*`
  WHERE _TABLE_SUFFIX IN ('12','13','14','15','16','17','18','19')
)
SELECT anio, variable, COALESCE(NULLIF(valor,''),'SIN_DATO') AS categoria,
  COUNT(*) AS frecuencia
FROM datos GROUP BY 1,2,3 ORDER BY 1,2,3;
