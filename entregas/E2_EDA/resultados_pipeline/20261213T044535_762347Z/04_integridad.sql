SELECT 'dim_fecha: PK' AS prueba,COUNT(*)-COUNT(DISTINCT fecha_sk) AS errores FROM `proyectomineria-511105.dw.dim_fecha`
UNION ALL
SELECT 'dim_municipio: PK' AS prueba,COUNT(*)-COUNT(DISTINCT municipio_sk) AS errores FROM `proyectomineria-511105.dw.dim_municipio`
UNION ALL
SELECT 'dim_causa_diagnostico: PK' AS prueba,COUNT(*)-COUNT(DISTINCT causa_diagnostico_sk) AS errores FROM `proyectomineria-511105.dw.dim_causa_diagnostico`
UNION ALL
SELECT 'dim_perfil_demografico: PK' AS prueba,COUNT(*)-COUNT(DISTINCT perfil_demografico_sk) AS errores FROM `proyectomineria-511105.dw.dim_perfil_demografico`
UNION ALL
SELECT 'dim_tipo_evento: PK' AS prueba,COUNT(*)-COUNT(DISTINCT tipo_evento_sk) AS errores FROM `proyectomineria-511105.dw.dim_tipo_evento`
UNION ALL
SELECT 'fact_poblacion: PK' AS prueba,COUNT(*)-COUNT(DISTINCT poblacion_sk) AS errores FROM `proyectomineria-511105.dw.fact_poblacion`
UNION ALL
SELECT 'fact_eventos_salud: PK' AS prueba,COUNT(*)-COUNT(DISTINCT evento_salud_sk) AS errores FROM `proyectomineria-511105.dw.fact_eventos_salud`
UNION ALL
SELECT 'fact_poblacion: grano',COUNT(*) FROM (SELECT fecha_sk,municipio_sk,perfil_demografico_sk FROM `proyectomineria-511105.dw.fact_poblacion` GROUP BY fecha_sk,municipio_sk,perfil_demografico_sk HAVING COUNT(*)>1)
UNION ALL
SELECT 'fact_poblacion: fecha_sk',COUNT(*) FROM `proyectomineria-511105.dw.fact_poblacion` f LEFT JOIN `proyectomineria-511105.dw.dim_fecha` k USING(fecha_sk) WHERE f.fecha_sk IS NULL OR k.fecha_sk IS NULL
UNION ALL
SELECT 'fact_poblacion: municipio_sk',COUNT(*) FROM `proyectomineria-511105.dw.fact_poblacion` f LEFT JOIN `proyectomineria-511105.dw.dim_municipio` k USING(municipio_sk) WHERE f.municipio_sk IS NULL OR k.municipio_sk IS NULL
UNION ALL
SELECT 'fact_poblacion: perfil_demografico_sk',COUNT(*) FROM `proyectomineria-511105.dw.fact_poblacion` f LEFT JOIN `proyectomineria-511105.dw.dim_perfil_demografico` k USING(perfil_demografico_sk) WHERE f.perfil_demografico_sk IS NULL OR k.perfil_demografico_sk IS NULL
UNION ALL
SELECT 'fact_eventos_salud: grano',COUNT(*) FROM (SELECT fecha_sk,municipio_sk,causa_diagnostico_sk,perfil_demografico_sk,tipo_evento_sk FROM `proyectomineria-511105.dw.fact_eventos_salud` GROUP BY fecha_sk,municipio_sk,causa_diagnostico_sk,perfil_demografico_sk,tipo_evento_sk HAVING COUNT(*)>1)
UNION ALL
SELECT 'fact_eventos_salud: fecha_sk',COUNT(*) FROM `proyectomineria-511105.dw.fact_eventos_salud` f LEFT JOIN `proyectomineria-511105.dw.dim_fecha` k USING(fecha_sk) WHERE f.fecha_sk IS NULL OR k.fecha_sk IS NULL
UNION ALL
SELECT 'fact_eventos_salud: municipio_sk',COUNT(*) FROM `proyectomineria-511105.dw.fact_eventos_salud` f LEFT JOIN `proyectomineria-511105.dw.dim_municipio` k USING(municipio_sk) WHERE f.municipio_sk IS NULL OR k.municipio_sk IS NULL
UNION ALL
SELECT 'fact_eventos_salud: causa_diagnostico_sk',COUNT(*) FROM `proyectomineria-511105.dw.fact_eventos_salud` f LEFT JOIN `proyectomineria-511105.dw.dim_causa_diagnostico` k USING(causa_diagnostico_sk) WHERE f.causa_diagnostico_sk IS NULL OR k.causa_diagnostico_sk IS NULL
UNION ALL
SELECT 'fact_eventos_salud: perfil_demografico_sk',COUNT(*) FROM `proyectomineria-511105.dw.fact_eventos_salud` f LEFT JOIN `proyectomineria-511105.dw.dim_perfil_demografico` k USING(perfil_demografico_sk) WHERE f.perfil_demografico_sk IS NULL OR k.perfil_demografico_sk IS NULL
UNION ALL
SELECT 'fact_eventos_salud: tipo_evento_sk',COUNT(*) FROM `proyectomineria-511105.dw.fact_eventos_salud` f LEFT JOIN `proyectomineria-511105.dw.dim_tipo_evento` k USING(tipo_evento_sk) WHERE f.tipo_evento_sk IS NULL OR k.tipo_evento_sk IS NULL
ORDER BY prueba;
