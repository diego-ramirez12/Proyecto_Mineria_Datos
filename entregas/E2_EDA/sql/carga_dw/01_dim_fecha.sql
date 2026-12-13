INSERT INTO `proyectomineria-511105.dw.dim_fecha` (fecha_sk,anio,inicio_periodo,fin_periodo)
SELECT 0,0,CAST(NULL AS DATE),CAST(NULL AS DATE)
UNION ALL SELECT anio-2011,anio,DATE(anio,1,1),DATE(anio,12,31) FROM UNNEST(GENERATE_ARRAY(2012,2019)) anio;
