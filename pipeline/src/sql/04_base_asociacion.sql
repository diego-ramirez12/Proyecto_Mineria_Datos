CREATE OR REPLACE VIEW
    `proyectomineria-511105.analitica_e3.base_asociacion`
AS

SELECT
    *,

    DENSE_RANK() OVER (
        PARTITION BY
            municipio_sk,
            fecha_sk,
            tipo_evento_sk
        ORDER BY total_eventos DESC
    ) AS ranking_causa,

    COUNT(*) OVER (
        PARTITION BY
            municipio_sk,
            fecha_sk,
            tipo_evento_sk
    ) AS causas_distintas,

    SUM(total_eventos) OVER (
        PARTITION BY
            municipio_sk,
            fecha_sk,
            tipo_evento_sk
    ) AS eventos_causas_identificadas

FROM
    `proyectomineria-511105.analitica_e3.base_analitica`

WHERE causa_diagnostico_sk != 0;