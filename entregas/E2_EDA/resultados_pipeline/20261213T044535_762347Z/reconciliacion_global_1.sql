WITH eventos AS (

  -- Egresos hospitalarios.
  SELECT
    'EGRESO' AS tipo_evento,
    anio_edicion,
    anio_analisis,
    clave_municipio,
    sexo_normalizado,
    grupo_edad

  FROM
    `proyectomineria-511105.preparado_dw.egresos_integrados`

  UNION ALL

  -- Defunciones.
  SELECT
    'DEFUNCION' AS tipo_evento,
    anio_edicion,
    anio_analisis,
    clave_municipio,
    sexo_normalizado,
    grupo_edad

  FROM
    `proyectomineria-511105.preparado_dw.defunciones_integradas`
),

revision AS (
  SELECT
    e.*,

    CASE
      WHEN e.anio_analisis IS NULL
        THEN 'SIN_ANIO_ANALISIS'

      WHEN e.clave_municipio IS NULL
        THEN 'SIN_MUNICIPIO'

      WHEN e.sexo_normalizado IS NULL
        OR e.sexo_normalizado NOT IN ('1', '2')
        THEN 'SEXO_NO_CONCILIABLE'

      WHEN e.grupo_edad IS NULL
        THEN 'SIN_GRUPO_EDAD'

      WHEN p.clave_municipio IS NULL
        THEN 'SIN_CORRESPONDENCIA_CONAPO'

      ELSE 'CON_CORRESPONDENCIA'

    END AS estado_correspondencia

  FROM eventos e

  LEFT JOIN
    `proyectomineria-511105.preparado_dw.conapo_integrado` p

    ON e.anio_analisis = p.anio_analisis
   AND e.clave_municipio = p.clave_municipio
   AND e.sexo_normalizado = p.sexo_normalizado
   AND e.grupo_edad = p.grupo_edad
)

SELECT
  tipo_evento,
  anio_edicion,

  COUNT(*) AS registros,

  COUNTIF(
    estado_correspondencia = 'CON_CORRESPONDENCIA'
  ) AS con_correspondencia,

  COUNTIF(
    estado_correspondencia = 'SIN_ANIO_ANALISIS'
  ) AS sin_anio,

  COUNTIF(
    estado_correspondencia = 'SIN_MUNICIPIO'
  ) AS sin_municipio,

  COUNTIF(
    estado_correspondencia = 'SEXO_NO_CONCILIABLE'
  ) AS sexo_no_conciliable,

  COUNTIF(
    estado_correspondencia = 'SIN_GRUPO_EDAD'
  ) AS sin_grupo_edad,

  COUNTIF(
    estado_correspondencia = 'SIN_CORRESPONDENCIA_CONAPO'
  ) AS sin_correspondencia_conapo

FROM revision

GROUP BY
  tipo_evento,
  anio_edicion

ORDER BY
  tipo_evento,
  anio_edicion;

