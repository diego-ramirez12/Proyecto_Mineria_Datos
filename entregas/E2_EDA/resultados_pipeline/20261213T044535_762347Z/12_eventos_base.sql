-- Mantiene las reglas de preparado, incorpora medidas del notebook 03.
-- No se cruza con afecciones adicionales.
CREATE OR REPLACE TABLE `proyectomineria-511105.preparado_dw.eventos_dw_base` AS
SELECT e.anio_edicion,e.id_egreso,e.anio_analisis AS anio,e.clave_municipio AS cvegeo,
 e.sexo_normalizado AS sexo,e.grupo_edad,
 CASE WHEN e.estado_afecprin IN ('PATRON_VALIDO','FORMATO_AJUSTADO')
 AND REGEXP_CONTAINS(e.afecprin_cie10,r'^[A-Z][0-9]{2}[A-Z0-9]?$') THEN SUBSTR(e.afecprin_cie10,1,3) END AS causa,
 'EGRESO' AS tipo, m.dias AS dias_original, m.motivo AS motivo_original,
 IF(m.dias>=0 AND m.dias NOT IN UNNEST(r.dias_invalidos) AND (r.max_dias IS NULL OR m.dias<=r.max_dias),m.dias,NULL) AS dias_validos,
 IF(r.motivo_defuncion IS NULL OR m.motivo IS NULL,NULL,IF(m.motivo=r.motivo_defuncion,1,0)) AS muerte_egreso
FROM `proyectomineria-511105.preparado_dw.egresos_integrados` e
LEFT JOIN `proyectomineria-511105.preparado_dw.egresos_medidas` m ON e.anio_edicion=m.anio_edicion AND e.id_egreso=m.id_egreso
JOIN `proyectomineria-511105.preparado_dw.reglas_hospitalarias` r ON r.anio=e.anio_edicion
UNION ALL
SELECT anio_edicion,CAST(NULL AS STRING),anio_analisis,clave_municipio,sexo_normalizado,grupo_edad,
 IF(estado_cie10='PATRON_VALIDO',categoria_cie10,NULL), 'DEFUNCION',NULL,NULL,NULL,NULL
FROM `proyectomineria-511105.preparado_dw.defunciones_integradas`;
