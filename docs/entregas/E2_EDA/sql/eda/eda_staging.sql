CREATE TEMP TABLE registros AS
WITH egresos AS (
  SELECT _TABLE_SUFFIX AS edicion, TRIM(EGRESO) AS fecha,
    SAFE_CAST(ENTIDAD AS INT64) AS entidad, SAFE_CAST(MUNIC AS INT64) AS municipio,
    SEXO AS sexo, SAFE_CAST(CVEEDAD AS INT64) AS unidad, SAFE_CAST(EDAD AS INT64) AS edad,
    SUBSTR(UPPER(TRIM(AFECPRIN)), 1, 3) AS causa, SAFE_CAST(DIAS_ESTA AS INT64) AS dias
  FROM `proyectomineria-511105.staging.Egresos_*`
  WHERE _TABLE_SUFFIX BETWEEN '2012' AND '2019'
), defunciones AS (
  SELECT SAFE_CAST(ANIO_OCUR AS INT64) AS anio, SAFE_CAST(ENT_RESID AS INT64) AS entidad,
    SAFE_CAST(MUN_RESID AS INT64) AS municipio, SEXO AS sexo, SAFE_CAST(EDAD AS INT64) AS codigo,
    SUBSTR(UPPER(TRIM(CAUSA_DEF)), 1, 3) AS causa
  FROM `proyectomineria-511105.staging.Defunciones_generales_muestra_*`
  WHERE _TABLE_SUFFIX BETWEEN '12' AND '19'
)
SELECT 'Egresos' AS fuente,
  SAFE_CAST(IF(edicion IN ('2012','2013','2016'), SUBSTR(fecha,7,4), SUBSTR(fecha,1,4)) AS INT64) AS anio,
  entidad, municipio, sexo,
  CASE WHEN unidad IN (0,1,2) AND edad BETWEEN 1 AND CASE unidad WHEN 0 THEN 23 WHEN 1 THEN 29 ELSE 11 END THEN 0
       WHEN unidad=3 AND edad BETWEEN 1 AND 130 THEN edad END AS edad,
  causa, dias FROM egresos
UNION ALL
SELECT 'Defunciones', anio, entidad, municipio, sexo,
  CASE WHEN codigo BETWEEN 4001 AND 4120 THEN codigo-4000
       WHEN codigo BETWEEN 1001 AND 1023 OR codigo BETWEEN 2001 AND 2029
         OR codigo BETWEEN 3001 AND 3011 OR codigo IN (1097,1098,2098,3098) THEN 0 END,
  causa, NULL FROM defunciones;

CREATE TEMP TABLE grano AS
SELECT fuente, anio, FORMAT('%02d%03d',entidad,municipio) AS clave, sexo,
  LEAST(85,DIV(edad,5)*5) AS edad_desde, causa, COUNT(*) AS eventos
FROM registros GROUP BY fuente, anio, clave, sexo, edad_desde, causa;

CREATE TEMP TABLE poblacion AS
SELECT CAST(ANO AS INT64) AS anio, FORMAT('%05d',CAST(CLAVE AS INT64)) AS clave,
  SUM(CAST(POB_TOTAL AS INT64)) AS habitantes,
  SAFE_DIVIDE(SUM(POB_65_69+POB_70_74+POB_75_79+POB_80_84+POB_85_MM),SUM(POB_TOTAL)) AS fraccion_65
FROM `proyectomineria-511105.staging.CONAPO_quinquenal`
WHERE CAST(ANO AS INT64) BETWEEN 2012 AND 2019 GROUP BY anio, clave;

CREATE TEMP TABLE municipal AS
SELECT p.anio,p.clave,p.habitantes,f AS fuente,COALESCE(SUM(g.eventos),0) AS n
FROM poblacion p CROSS JOIN UNNEST(['Egresos','Defunciones']) f
LEFT JOIN grano g ON g.anio=p.anio AND g.clave=p.clave AND g.fuente=f
GROUP BY p.anio,p.clave,p.habitantes,f;

-- frecuencias.csv: tabla sufciente para las medidas y las curvas exactas
SELECT fuente,n AS valor,COUNT(*) AS frecuencia FROM municipal GROUP BY fuente,valor
UNION ALL
SELECT 'Estancia',dias,COUNT(*) FROM registros WHERE fuente='Egresos' GROUP BY dias
ORDER BY fuente,valor;

-- Distribucion completa de categorias. El denominador incluye todos los eventos
CREATE TEMP TABLE categorias AS
SELECT fuente, causa, SUM(eventos) AS n FROM grano GROUP BY fuente, causa;

-- diversidad.csv
WITH proporciones AS (SELECT *,n/SUM(n) OVER(PARTITION BY fuente) AS p FROM categorias),
resumen AS (SELECT fuente,SUM(n) AS total,COUNT(*) AS k,ROUND(-SUM(p*LOG(p,2)),5) AS bits,
 ROUND(-SUM(p*LOG(p,2))/LOG(COUNT(*),2),5) AS entropia FROM proporciones GROUP BY fuente)
SELECT * FROM resumen JOIN (SELECT fuente,COUNT(*) AS filas_grano FROM grano GROUP BY fuente) USING(fuente) ORDER BY fuente;

-- causas.csv (nacional y ejemplo municipal; denominador propio de cada ambito)
WITH ambitos AS (
 SELECT 'Ediciones' AS ambito,fuente,causa,n FROM categorias
 UNION ALL SELECT '15121',fuente,causa,SUM(eventos) FROM grano
 WHERE clave='15121' AND anio BETWEEN 2012 AND 2019 GROUP BY fuente,causa
), orden AS (
 SELECT *,SUM(n) OVER(PARTITION BY ambito,fuente) AS total,
 ROW_NUMBER() OVER(PARTITION BY ambito,fuente ORDER BY n DESC,causa) AS posicion FROM ambitos
)
SELECT ambito,fuente,causa,n,total FROM orden WHERE posicion<=IF(ambito='15121',3,5) ORDER BY ambito,fuente,posicion;

-- anual.csv. Gini por rangos; un municipio por observacion dentro de cada año
WITH posiciones AS (
 SELECT *, ROW_NUMBER() OVER(PARTITION BY fuente,anio ORDER BY n,clave) AS posicion,
 COUNT(*) OVER(PARTITION BY fuente,anio) AS k FROM municipal
), concentracion AS (
 SELECT fuente,anio,COUNT(*) AS unidades,SUM(n) AS eventos,COUNTIF(n=0) AS ceros,
 ROUND(CORR(habitantes,n),4) AS r, ROUND(SUM((2*posicion-k-1)*n)/SUM(k*n),5) AS gini
 FROM posiciones GROUP BY fuente,anio
), conteos AS (
 SELECT fuente,anio,causa,SUM(eventos) AS n FROM grano WHERE anio BETWEEN 2012 AND 2019 GROUP BY fuente,anio,causa
), proporciones AS (SELECT *,n/SUM(n) OVER(PARTITION BY fuente,anio) AS p FROM conteos)
SELECT * FROM concentracion JOIN (SELECT fuente,anio,ROUND(-SUM(p*LOG(p,2))/LOG(COUNT(*),2),5) AS h
 FROM proporciones GROUP BY fuente,anio) USING(fuente,anio) ORDER BY fuente,anio;

-- estructura.csv. Se asignan cuartiles antes de unir los eventos
WITH grupos AS (
 SELECT anio,clave,NTILE(4) OVER(PARTITION BY anio ORDER BY fraccion_65,clave) AS cuartil
 FROM poblacion WHERE fraccion_65 IS NOT NULL
)
SELECT fuente,cuartil,SUM(eventos) AS total,
 SUM(IF(causa=IF(fuente='Defunciones','I21','O80'),eventos,0)) AS principal
FROM grano JOIN grupos USING(anio,clave) GROUP BY fuente,cuartil ORDER BY fuente,cuartil;
