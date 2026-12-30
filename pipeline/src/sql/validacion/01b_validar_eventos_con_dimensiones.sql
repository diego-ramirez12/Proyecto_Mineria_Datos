SELECT
    COUNT(*) AS filas,
    SUM(total_eventos) AS total_eventos
FROM
    `proyectomineria-511105.analitica_e3.eventos_con_dimensiones`;