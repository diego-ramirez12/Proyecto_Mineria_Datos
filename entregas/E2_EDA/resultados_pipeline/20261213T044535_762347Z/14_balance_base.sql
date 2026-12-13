SELECT tipo,anio_edicion,COUNT(*) AS eventos,COUNTIF(anio IS NOT NULL) AS anio_valido,
 COUNTIF(cvegeo IS NULL) AS sin_clave,COUNTIF(sexo IS NULL OR sexo='9' OR grupo_edad IS NULL) AS perfil_incompleto,
 COUNTIF(causa IS NULL) AS sin_causa_patron,COUNTIF(dias_validos IS NOT NULL) AS estancias_validas,
 SUM(dias_validos) AS suma_dias,COUNTIF(tipo='EGRESO' AND motivo_original=5) AS motivo_5_observado,
 COUNTIF(tipo='EGRESO' AND muerte_egreso IS NULL) AS motivo_sin_confirmar
FROM `proyectomineria-511105.preparado_dw.eventos_dw_base` GROUP BY 1,2 ORDER BY 1,2;
