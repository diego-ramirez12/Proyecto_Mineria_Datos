SELECT
    codigo_tipo,
    COUNT(*) AS filas,
    SUM(total_eventos) AS eventos,

    COUNTIF(ranking_causa < 1) AS errores_ranking,

    COUNTIF(causa_diagnostico_sk = 0)
        AS causas_desconocidas

FROM
    `proyectomineria-511105.analitica_e3.base_asociacion`

GROUP BY codigo_tipo;