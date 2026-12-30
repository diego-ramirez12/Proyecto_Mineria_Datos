SELECT
    COUNT(*) AS filas_agrupadas,
    SUM(total_eventos) AS eventos_agrupados,
    (
        SELECT SUM(conteo_eventos)
        FROM `proyectomineria-511105.dw.fact_eventos_salud`
    ) AS eventos_originales
FROM `proyectomineria-511105.analitica_e3.eventos_agrupados`;