INSERT INTO `proyectomineria-511105.dw.dim_causa_diagnostico`
SELECT 0,'DESCONOCIDO','Desconocido',NULL,NULL,NULL
UNION ALL
SELECT FARM_FINGERPRINT(CONCAT('cie10:',categoria_cie10)),categoria_cie10,
 descripcion_categoria,capitulo_cie10,descripcion_capitulo,version_catalogo
FROM `proyectomineria-511105.preparado.catalogo_cie10_dw`;
