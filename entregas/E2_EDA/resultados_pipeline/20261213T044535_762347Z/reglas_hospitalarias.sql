CREATE OR REPLACE TABLE `proyectomineria-511105.preparado_dw.reglas_hospitalarias` AS
SELECT 2012 AS anio, CAST(5 AS INT64) AS motivo_defuncion, TRUE AS estancia_verificada, ARRAY<INT64>[] AS dias_invalidos, CAST(NULL AS INT64) AS max_dias
UNION ALL
SELECT 2013 AS anio, CAST(5 AS INT64) AS motivo_defuncion, TRUE AS estancia_verificada, ARRAY<INT64>[] AS dias_invalidos, CAST(NULL AS INT64) AS max_dias
UNION ALL
SELECT 2014 AS anio, CAST(5 AS INT64) AS motivo_defuncion, TRUE AS estancia_verificada, ARRAY<INT64>[] AS dias_invalidos, CAST(NULL AS INT64) AS max_dias
UNION ALL
SELECT 2015 AS anio, CAST(5 AS INT64) AS motivo_defuncion, TRUE AS estancia_verificada, ARRAY<INT64>[] AS dias_invalidos, CAST(NULL AS INT64) AS max_dias
UNION ALL
SELECT 2016 AS anio, CAST(5 AS INT64) AS motivo_defuncion, TRUE AS estancia_verificada, ARRAY<INT64>[] AS dias_invalidos, CAST(NULL AS INT64) AS max_dias
UNION ALL
SELECT 2017 AS anio, CAST(5 AS INT64) AS motivo_defuncion, TRUE AS estancia_verificada, ARRAY<INT64>[] AS dias_invalidos, CAST(NULL AS INT64) AS max_dias
UNION ALL
SELECT 2018 AS anio, CAST(5 AS INT64) AS motivo_defuncion, TRUE AS estancia_verificada, ARRAY<INT64>[] AS dias_invalidos, CAST(NULL AS INT64) AS max_dias
UNION ALL
SELECT 2019 AS anio, CAST(5 AS INT64) AS motivo_defuncion, TRUE AS estancia_verificada, ARRAY<INT64>[] AS dias_invalidos, CAST(NULL AS INT64) AS max_dias