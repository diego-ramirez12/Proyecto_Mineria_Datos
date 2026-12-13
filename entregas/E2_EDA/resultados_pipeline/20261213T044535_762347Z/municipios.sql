-- GoogleSQL. Guardar como 07_municipios.csv. Año del evento como en consulta 05.
WITH eg AS (
  SELECT CAST(_TABLE_SUFFIX AS INT64) AS edicion, LEFT(TRIM(EGRESO),10) AS fecha,
    FORMAT('%02d%03d',SAFE_CAST(ENTIDAD AS INT64),SAFE_CAST(MUNIC AS INT64)) AS clave,
    LEFT(UPPER(TRIM(AFECPRIN)),3) AS categoria
  FROM `proyectomineria-511105.staging.Egresos_*`
  WHERE _TABLE_SUFFIX IN ('2012','2013','2014','2015','2016','2017','2018','2019')
), eventos AS (
  SELECT EXTRACT(YEAR FROM SAFE.PARSE_DATE(
    CASE WHEN edicion IN (2012,2013) THEN '%d/%m/%Y'
         WHEN edicion=2016 THEN '%m/%d/%Y' ELSE '%Y-%m-%d' END,fecha)) AS anio,
    clave, 'E' AS tipo, categoria FROM eg
  UNION ALL
  SELECT SAFE_CAST(anio_ocur AS INT64),
    FORMAT('%02d%03d',SAFE_CAST(ent_resid AS INT64),SAFE_CAST(mun_resid AS INT64)),
    'D', LEFT(UPPER(TRIM(causa_def)),3)
  FROM `proyectomineria-511105.staging.Defunciones_generales_muestra_*`
  WHERE _TABLE_SUFFIX IN ('12','13','14','15','16','17','18','19')
), totales AS (
  SELECT anio,clave,COUNTIF(tipo='E') AS egresos,COUNTIF(tipo='D') AS defunciones,
    COUNTIF(tipo='E' AND categoria='O80') AS egresos_o80,
    COUNTIF(tipo='D' AND categoria='I21') AS defunciones_i21
  FROM eventos WHERE anio BETWEEN 2012 AND 2019 GROUP BY 1,2
), demografia AS (
  SELECT `AÑO` AS anio, FORMAT('%05d',CLAVE) AS clave, POB_MIT_MUN AS poblacion,
    POB_65_MAS AS mayores, IND_ENV_65 AS envejecimiento, RHM AS rhm, RAZ_DEP AS dependencia
  FROM `proyectomineria-511105.staging.CONAPO_diversos_municipios`
  WHERE `AÑO` BETWEEN 2012 AND 2019
)
SELECT d.*, COALESCE(t.egresos,0) AS egresos, COALESCE(t.defunciones,0) AS defunciones,
  COALESCE(t.egresos_o80,0) AS egresos_o80, COALESCE(t.defunciones_i21,0) AS defunciones_i21
FROM demografia d LEFT JOIN totales t USING(anio,clave)
ORDER BY anio,clave;
