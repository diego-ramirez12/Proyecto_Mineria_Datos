-- Version de referencia poblacional, no una vigencia juridica retrospectiva.
-- Los eventos de claves con cambios detectados conservan una version nominal separada.
INSERT INTO `proyectomineria-511105.dw.dim_municipio`
SELECT 0,NULL,NULL,NULL,NULL,'Desconocido',NULL,NULL,NULL,NULL
UNION ALL
SELECT DISTINCT FARM_FINGERPRINT(CONCAT('municipio:',cvegeo,':',version_territorial)),cvegeo,
 clave_entidad,nombre_entidad,SUBSTR(cvegeo,3,3),nombre_municipio,version_territorial,
 vigencia_desde,vigencia_hasta,es_actual
FROM `proyectomineria-511105.preparado.municipio_mapa`
UNION ALL
SELECT DISTINCT FARM_FINGERPRINT(CONCAT('municipio:',cvegeo,':EVENTOS_HIST_NO_HOMOLOGADO')),cvegeo,
 clave_entidad,nombre_entidad,SUBSTR(cvegeo,3,3),nombre_municipio,'EVENTOS_HIST_NO_HOMOLOGADO',
 CAST(NULL AS DATE),CAST(NULL AS DATE),CAST(NULL AS BOOL)
FROM `proyectomineria-511105.preparado.municipio_mapa`
WHERE precaucion_territorial;
ASSERT (SELECT COUNT(*)=2520 FROM `proyectomineria-511105.dw.dim_municipio`) AS 'Dimension municipal incompleta';
