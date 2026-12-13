-- Cobertura anual y comparación por municipio. Se agrupa antes del cruce.
WITH q AS (
  SELECT ANO AS anio, CLAVE AS clave, COUNT(*) AS filas_q,
    COUNTIF(UPPER(TRIM(SEXO))='HOMBRES') AS hombres,
    COUNTIF(UPPER(TRIM(SEXO))='MUJERES') AS mujeres,
    SUM(POB_TOTAL) AS habitantes_q,
    COUNT(POB_TOTAL) AS totales_q,
    SUM(POB_65_69 + POB_70_74 + POB_75_79 + POB_80_84 + POB_85_MM) AS mayores_q,
    COUNT(POB_65_69 + POB_70_74 + POB_75_79 + POB_80_84 + POB_85_MM) AS grupos_q
  FROM `proyectomineria-511105.staging.CONAPO_quinquenal`
  WHERE ANO BETWEEN 2012 AND 2019
  GROUP BY 1,2
), d AS (
  SELECT `AÑO` AS anio, CLAVE AS clave, COUNT(*) AS filas_d,
    MAX(POB_MIT_MUN) AS habitantes_d, MAX(POB_65_MAS) AS mayores_d,
    MAX(IND_ENV_65) AS envejecimiento, MAX(RHM) AS rhm, MAX(RAZ_DEP) AS dependencia
  FROM `proyectomineria-511105.staging.CONAPO_diversos_municipios`
  WHERE `AÑO` BETWEEN 2012 AND 2019
  GROUP BY 1,2
), cruce AS (
  SELECT *, clave IS NOT NULL AND filas_q=2 AND hombres=1 AND mujeres=1 AND filas_d=1 AS par
  FROM q FULL OUTER JOIN d USING (anio,clave)
)
SELECT anio, COALESCE(SUM(filas_q),0) AS filas_quinquenal,
  COALESCE(SUM(filas_d),0) AS filas_diversos,
  COUNTIF(clave IS NOT NULL AND filas_q IS NOT NULL) AS claves_q,
  COUNTIF(clave IS NOT NULL AND filas_d IS NOT NULL) AS claves_d,
  COUNTIF(clave IS NULL) AS grupos_sin_clave,
  COUNTIF(filas_d IS NULL AND clave IS NOT NULL) AS solo_q,
  COUNTIF(filas_q IS NULL AND clave IS NOT NULL) AS solo_d,
  COUNTIF(filas_q!=2 OR hombres!=1 OR mujeres!=1) AS revisar_sexo_q,
  COUNTIF(filas_d>1) AS repetidas_d,
  COUNTIF(par) AS pares_validos,
  COUNTIF(par AND totales_q=2 AND habitantes_d IS NOT NULL) AS totales_comparables,
  COUNTIF(par AND totales_q=2 AND habitantes_q!=habitantes_d) AS diferencias_total,
  COUNTIF(par AND grupos_q=2 AND mayores_d IS NOT NULL) AS mayores_comparables,
  COUNTIF(par AND grupos_q=2 AND mayores_q!=mayores_d) AS diferencias_65,
  COUNTIF(par AND envejecimiento IS NOT NULL AND rhm IS NOT NULL AND dependencia IS NOT NULL) AS indicadores_completos
FROM cruce GROUP BY anio ORDER BY anio;
