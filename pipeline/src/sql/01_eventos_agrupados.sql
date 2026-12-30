CREATE OR REPLACE VIEW
    `proyectomineria-511105.analitica_e3.eventos_agrupados`
AS
SELECT
    municipio_sk,
    fecha_sk,
    causa_diagnostico_sk,
    tipo_evento_sk,
    SUM(conteo_eventos) AS total_eventos
FROM `proyectomineria-511105.dw.fact_eventos_salud`
GROUP BY
    municipio_sk,
    fecha_sk,
    causa_diagnostico_sk,
    tipo_evento_sk;