CREATE OR REPLACE VIEW
    `proyectomineria-511105.analitica_e3.base_analitica`
AS

WITH base AS (
    SELECT
        e.*,

        p.poblacion_total,
        p.jovenes,
        p.adultos,
        p.mayores,
        p.hombres,
        p.mujeres,
        p.porcentaje_mayores,
        p.indice_envejecimiento,
        p.indice_dependencia,
        p.hombres_por_100_mujeres,

        SUM(e.total_eventos) OVER (
            PARTITION BY
                e.municipio_sk,
                e.fecha_sk,
                e.tipo_evento_sk
        ) AS total_eventos_fuente

    FROM
        `proyectomineria-511105.analitica_e3.eventos_con_dimensiones` AS e

    INNER JOIN
        `proyectomineria-511105.analitica_e3.perfil_demografico_municipal` AS p

        ON e.municipio_sk = p.municipio_sk
        AND e.fecha_sk = p.fecha_sk

    WHERE e.codigo_tipo IN ('DEFUNCION', 'EGRESO')
)

SELECT
    *,
    SAFE_DIVIDE(
        total_eventos,
        total_eventos_fuente
    ) AS proporcion_eventos

FROM base;