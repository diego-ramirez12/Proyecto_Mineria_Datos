WITH base AS (
  SELECT
    CAST(CONCAT('20', _TABLE_SUFFIX) AS INT64) AS edicion,
    SAFE_CAST(anio_ocur AS INT64) AS ocurrencia,
    SAFE_CAST(anio_regis AS INT64) AS registro,
    NULLIF(UPPER(TRIM(causa_def)), '') AS causa,
    SAFE_CAST(ent_resid AS INT64) AS entidad,
    SAFE_CAST(mun_resid AS INT64) AS municipio,
    TRIM(sexo) AS sexo_original,
    SAFE_CAST(edad AS INT64) AS edad_codigo
  FROM `proyectomineria-511105.staging.Defunciones_generales_muestra_*`
  WHERE _TABLE_SUFFIX IN ('12','13','14','15','16','17','18','19')
)
SELECT edicion, COUNT(*) AS defunciones,
  COUNTIF(registro IS NULL) AS registro_no_numerico_o_nulo,
  COUNTIF(registro != edicion) AS registro_distinto_edicion,
  COUNTIF(ocurrencia IS NULL) AS ocurrencia_no_numerica_o_nula,
  COUNTIF(ocurrencia NOT BETWEEN 2012 AND 2019) AS fuera_periodo,
  COUNTIF(ocurrencia = edicion) AS mismo_anio,
  COUNTIF(ocurrencia BETWEEN 2012 AND 2019 AND ocurrencia != edicion) AS otro_anio_en_periodo,
  COUNTIF(ocurrencia > registro) AS ocurrencia_posterior_registro,
  COUNTIF(causa IS NULL) AS causa_vacia,
  COUNT(DISTINCT LEFT(causa,3)) AS categorias_observadas,
  COUNTIF(entidad IS NULL OR entidad NOT BETWEEN 1 AND 32
       OR municipio IS NULL OR municipio NOT BETWEEN 1 AND 998) AS revisar_residencia,
  COUNTIF(sexo_original IS NULL OR sexo_original NOT IN ('1','2')) AS sexo_fuera_1_2,
  COUNTIF(edad_codigo IS NULL) AS edad_no_numerica_o_nula
FROM base
GROUP BY edicion
ORDER BY edicion;
