SELECT 'egresos_integrados' AS tabla,COUNT(*) AS filas FROM `proyectomineria-511105.preparado.egresos_integrados`
UNION ALL SELECT 'defunciones_integradas',COUNT(*) FROM `proyectomineria-511105.preparado.defunciones_integradas`
UNION ALL SELECT 'conapo_integrado',COUNT(*) FROM `proyectomineria-511105.preparado.conapo_integrado`
UNION ALL SELECT 'afecciones_normalizadas',COUNT(*) FROM `proyectomineria-511105.preparado.afecciones_normalizadas`
UNION ALL SELECT 'egresos_medidas',COUNT(*) FROM `proyectomineria-511105.preparado.egresos_medidas`
UNION ALL SELECT 'poblacion_dw_base',COUNT(*) FROM `proyectomineria-511105.preparado.poblacion_dw_base`
UNION ALL SELECT 'eventos_dw_base',COUNT(*) FROM `proyectomineria-511105.preparado.eventos_dw_base`
UNION ALL SELECT 'municipio_mapa',COUNT(*) FROM `proyectomineria-511105.preparado.municipio_mapa`
UNION ALL SELECT 'catalogo_cie10_dw',COUNT(*) FROM `proyectomineria-511105.preparado.catalogo_cie10_dw`
ORDER BY tabla;
