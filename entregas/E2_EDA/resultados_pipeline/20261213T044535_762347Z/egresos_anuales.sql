-- Consulta 2. Una fila por edición. No se excluyen egresos.
WITH base AS (
  SELECT _TABLE_SUFFIX AS edicion, NULLIF(TRIM(ID),'') AS id_egreso,
    NULLIF(TRIM(DIAS_ESTA),'') AS estancia,
    SAFE_CAST(TRIM(DIAS_ESTA) AS INT64) AS dias,
    NULLIF(TRIM(MOTEGRE),'') AS motivo,
    NULLIF(UPPER(TRIM(DIAG_INI)),'') AS inicial,
    NULLIF(UPPER(TRIM(AFECPRIN)),'') AS principal
  FROM `proyectomineria-511105.staging.Egresos_*`
  WHERE _TABLE_SUFFIX IN ('2012','2013','2014','2015','2016','2017','2018','2019')
)
SELECT edicion, COUNT(*) AS egresos,
  COUNTIF(id_egreso IS NULL) AS id_vacios,
  COUNT(id_egreso)-COUNT(DISTINCT id_egreso) AS repeticiones_id,
  COUNTIF(estancia IS NULL) AS estancia_vacia,
  COUNTIF(estancia IS NOT NULL AND dias IS NULL) AS estancia_no_entera,
  COUNTIF(dias<0) AS negativos, COUNTIF(dias=0) AS ceros,
  COUNT(dias) AS estancias_enteras, MIN(dias) AS minimo, MAX(dias) AS maximo,
  ROUND(AVG(dias),3) AS media_dias,
  APPROX_QUANTILES(dias,100)[SAFE_OFFSET(50)] AS mediana_aprox,
  APPROX_QUANTILES(dias,100)[SAFE_OFFSET(99)] AS p99_aprox,
  COUNTIF(motivo IS NULL) AS motivo_vacio,
  COUNTIF(SAFE_CAST(motivo AS INT64)=5) AS motivo_5,
  COUNTIF(principal IS NULL) AS principal_vacio,
  COUNTIF(inicial IS NOT NULL AND principal IS NOT NULL) AS comparables,
  COUNTIF(inicial!=principal) AS diagnosticos_distintos,
  ROUND(100*SAFE_DIVIDE(COUNTIF(inicial!=principal),
    COUNTIF(inicial IS NOT NULL AND principal IS NOT NULL)),2) AS pct_distintos
FROM base GROUP BY edicion ORDER BY edicion;
