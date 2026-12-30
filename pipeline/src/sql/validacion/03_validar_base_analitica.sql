WITH auditoria AS (
    SELECT
        e.codigo_tipo,
        e.total_eventos,

        CASE
            WHEN e.fecha_sk = 0
                THEN 'FECHA_DESCONOCIDA'

            WHEN e.municipio_sk = 0
                THEN 'MUNICIPIO_DESCONOCIDO'

            WHEN e.codigo_tipo NOT IN ('DEFUNCION', 'EGRESO')
                THEN 'FUENTE_DESCONOCIDA'

            WHEN p.municipio_sk IS NULL
                THEN 'SIN_POBLACION_COMPATIBLE'

            ELSE 'INTEGRADO'
        END AS estado

    FROM
        `proyectomineria-511105.analitica_e3.eventos_con_dimensiones` AS e

    LEFT JOIN
        `proyectomineria-511105.analitica_e3.perfil_demografico_municipal` AS p

        ON e.municipio_sk = p.municipio_sk
        AND e.fecha_sk = p.fecha_sk
)

SELECT
    codigo_tipo,
    estado,
    COUNT(*) AS filas,
    SUM(total_eventos) AS eventos
FROM auditoria
GROUP BY codigo_tipo, estado
ORDER BY codigo_tipo, estado;