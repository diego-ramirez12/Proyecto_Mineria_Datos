CREATE OR REPLACE VIEW
`proyectomineria-511105.preparado_dw.conapo_integrado`
AS

SELECT
  anio,

  -- Año poblacional para relacionar con los eventos.
  anio AS anio_analisis,

  -- Geografía normalizada.
  clave_entidad,
  clave_municipio,
  nombre_entidad,
  nombre_municipio,

  -- Variables demográficas.
  sexo_normalizado,
  grupo_edad,

  -- Población del grupo quinquenal.
  poblacion,

  -- Total poblacional del municipio y sexo.
  poblacion_total_sexo,

  -- Indicador de calidad.
  estado_edad

FROM
  `proyectomineria-511105.preparado_dw.conapo_edad_normalizada`;