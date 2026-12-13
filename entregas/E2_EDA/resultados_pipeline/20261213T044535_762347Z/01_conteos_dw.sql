SELECT 'dim_fecha' AS tabla,COUNT(*) AS filas, CAST(BIT_XOR(FARM_FINGERPRINT(TO_JSON_STRING(x))) AS STRING) AS huella_xor, CAST(SUM(CAST(FARM_FINGERPRINT(TO_JSON_STRING(x)) AS BIGNUMERIC)) AS STRING) AS huella_suma FROM `proyectomineria-511105.dw.dim_fecha` x
UNION ALL
SELECT 'dim_municipio' AS tabla,COUNT(*) AS filas, CAST(BIT_XOR(FARM_FINGERPRINT(TO_JSON_STRING(x))) AS STRING) AS huella_xor, CAST(SUM(CAST(FARM_FINGERPRINT(TO_JSON_STRING(x)) AS BIGNUMERIC)) AS STRING) AS huella_suma FROM `proyectomineria-511105.dw.dim_municipio` x
UNION ALL
SELECT 'dim_causa_diagnostico' AS tabla,COUNT(*) AS filas, CAST(BIT_XOR(FARM_FINGERPRINT(TO_JSON_STRING(x))) AS STRING) AS huella_xor, CAST(SUM(CAST(FARM_FINGERPRINT(TO_JSON_STRING(x)) AS BIGNUMERIC)) AS STRING) AS huella_suma FROM `proyectomineria-511105.dw.dim_causa_diagnostico` x
UNION ALL
SELECT 'dim_perfil_demografico' AS tabla,COUNT(*) AS filas, CAST(BIT_XOR(FARM_FINGERPRINT(TO_JSON_STRING(x))) AS STRING) AS huella_xor, CAST(SUM(CAST(FARM_FINGERPRINT(TO_JSON_STRING(x)) AS BIGNUMERIC)) AS STRING) AS huella_suma FROM `proyectomineria-511105.dw.dim_perfil_demografico` x
UNION ALL
SELECT 'dim_tipo_evento' AS tabla,COUNT(*) AS filas, CAST(BIT_XOR(FARM_FINGERPRINT(TO_JSON_STRING(x))) AS STRING) AS huella_xor, CAST(SUM(CAST(FARM_FINGERPRINT(TO_JSON_STRING(x)) AS BIGNUMERIC)) AS STRING) AS huella_suma FROM `proyectomineria-511105.dw.dim_tipo_evento` x
UNION ALL
SELECT 'fact_eventos_salud' AS tabla,COUNT(*) AS filas, CAST(BIT_XOR(FARM_FINGERPRINT(TO_JSON_STRING(x))) AS STRING) AS huella_xor, CAST(SUM(CAST(FARM_FINGERPRINT(TO_JSON_STRING(x)) AS BIGNUMERIC)) AS STRING) AS huella_suma FROM `proyectomineria-511105.dw.fact_eventos_salud` x
UNION ALL
SELECT 'fact_poblacion' AS tabla,COUNT(*) AS filas, CAST(BIT_XOR(FARM_FINGERPRINT(TO_JSON_STRING(x))) AS STRING) AS huella_xor, CAST(SUM(CAST(FARM_FINGERPRINT(TO_JSON_STRING(x)) AS BIGNUMERIC)) AS STRING) AS huella_suma FROM `proyectomineria-511105.dw.fact_poblacion` x
ORDER BY tabla;
