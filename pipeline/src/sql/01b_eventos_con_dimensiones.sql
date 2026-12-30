CREATE OR REPLACE VIEW
    `proyectomineria-511105.analitica_e3.eventos_con_dimensiones`
AS
SELECT
    e.municipio_sk,
    m.cvegeo,
    m.nombre_municipio,
    m.nombre_entidad,
    m.version_territorial,

    e.fecha_sk,
    f.anio,

    e.causa_diagnostico_sk,
    c.categoria_cie10,
    c.descripcion_categoria,
    c.capitulo_cie10,

    e.tipo_evento_sk,
    t.codigo_tipo,
    t.nombre_tipo,
    t.fuente,

    e.total_eventos

FROM `proyectomineria-511105.analitica_e3.eventos_agrupados` AS e

INNER JOIN `proyectomineria-511105.dw.dim_municipio` AS m
    ON e.municipio_sk = m.municipio_sk

INNER JOIN `proyectomineria-511105.dw.dim_fecha` AS f
    ON e.fecha_sk = f.fecha_sk

INNER JOIN `proyectomineria-511105.dw.dim_causa_diagnostico` AS c
    ON e.causa_diagnostico_sk = c.causa_diagnostico_sk

INNER JOIN `proyectomineria-511105.dw.dim_tipo_evento` AS t
    ON e.tipo_evento_sk = t.tipo_evento_sk;