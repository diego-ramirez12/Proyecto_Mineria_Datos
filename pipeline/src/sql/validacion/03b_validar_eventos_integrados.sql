SELECT
    codigo_tipo,
    COUNT(*) AS filas,
    SUM(total_eventos) AS eventos,
    COUNTIF(
        proporcion_eventos IS NULL
        OR proporcion_eventos < 0
        OR proporcion_eventos > 1
    ) AS errores_proporcion
FROM `proyectomineria-511105.analitica_e3.base_analitica`
GROUP BY codigo_tipo;