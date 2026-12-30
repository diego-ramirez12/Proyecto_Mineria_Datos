CREATE OR REPLACE VIEW
    `proyectomineria-511105.analitica_e3.perfil_demografico_municipal`
AS

WITH estructura AS (
    SELECT
        h.municipio_sk,
        h.fecha_sk,
        f.anio,
        m.cvegeo,
        m.nombre_municipio,
        m.nombre_entidad,
        m.version_territorial,

        SUM(h.poblacion_estimada) AS poblacion_total,

        SUM(IF(pe.edad_minima < 15,
            h.poblacion_estimada, 0)) AS jovenes,

        SUM(IF(pe.edad_minima BETWEEN 15 AND 64,
            h.poblacion_estimada, 0)) AS adultos,

        SUM(IF(pe.edad_minima >= 65,
            h.poblacion_estimada, 0)) AS mayores,

        SUM(IF(pe.sexo = '1',
            h.poblacion_estimada, 0)) AS hombres,

        SUM(IF(pe.sexo = '2',
            h.poblacion_estimada, 0)) AS mujeres

    FROM `proyectomineria-511105.dw.fact_poblacion` AS h

    INNER JOIN `proyectomineria-511105.dw.dim_fecha` AS f
        ON h.fecha_sk = f.fecha_sk

    INNER JOIN `proyectomineria-511105.dw.dim_municipio` AS m
        ON h.municipio_sk = m.municipio_sk

    INNER JOIN `proyectomineria-511105.dw.dim_perfil_demografico` AS pe
        ON h.perfil_demografico_sk = pe.perfil_demografico_sk

    GROUP BY
        h.municipio_sk,
        h.fecha_sk,
        f.anio,
        m.cvegeo,
        m.nombre_municipio,
        m.nombre_entidad,
        m.version_territorial
)

SELECT
    *,
    100 * SAFE_DIVIDE(mayores, poblacion_total)
        AS porcentaje_mayores,

    100 * SAFE_DIVIDE(mayores, jovenes)
        AS indice_envejecimiento,

    100 * SAFE_DIVIDE(jovenes + mayores, adultos)
        AS indice_dependencia,

    100 * SAFE_DIVIDE(hombres, mujeres)
        AS hombres_por_100_mujeres

FROM estructura;