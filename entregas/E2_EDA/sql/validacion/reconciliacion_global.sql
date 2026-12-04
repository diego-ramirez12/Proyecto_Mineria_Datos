-- Recopilacion de seis consultas SELECT originales de BigQuery.
-- Cada bloque conserva literalmente su SQL historico; el archivo combinado no fue un job original.
-- Para ver los seis resultados por separado, ejecutar los archivos individuales del ZIP.

-- 1. Correspondencia demografica con CONAPO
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
    `proyectomineria-511105.preparado.egresos_integrados`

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
    `proyectomineria-511105.preparado.defunciones_integradas`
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
    `proyectomineria-511105.preparado.conapo_integrado` p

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

-- 2. Poblacion positiva y denominadores cero
WITH eventos AS (
  SELECT
    'EGRESO' AS tipo_evento,
    anio_analisis,
    clave_municipio,
    sexo_normalizado,
    grupo_edad
  FROM `proyectomineria-511105.preparado.egresos_integrados`

  UNION ALL

  SELECT
    'DEFUNCION' AS tipo_evento,
    anio_analisis,
    clave_municipio,
    sexo_normalizado,
    grupo_edad
  FROM `proyectomineria-511105.preparado.defunciones_integradas`
)

SELECT
  e.tipo_evento,

  COUNTIF(p.clave_municipio IS NOT NULL)
    AS registros_con_correspondencia,

  COUNTIF(
    p.clave_municipio IS NOT NULL
    AND p.poblacion > 0
  ) AS con_poblacion_positiva,

  COUNTIF(
    p.clave_municipio IS NOT NULL
    AND p.poblacion = 0
  ) AS con_poblacion_cero

FROM eventos e

LEFT JOIN
  `proyectomineria-511105.preparado.conapo_integrado` p

  ON e.anio_analisis = p.anio_analisis
 AND e.clave_municipio = p.clave_municipio
 AND e.sexo_normalizado = p.sexo_normalizado
 AND e.grupo_edad = p.grupo_edad

GROUP BY e.tipo_evento
ORDER BY e.tipo_evento;

-- 3. Detalle de los cuatro eventos con denominador cero
WITH eventos AS (
  SELECT
    'EGRESO' AS tipo_evento,
    anio_edicion,
    anio_analisis,
    clave_municipio,
    sexo_normalizado,
    grupo_edad
  FROM
    `proyectomineria-511105.preparado.egresos_integrados`

  UNION ALL

  SELECT
    'DEFUNCION' AS tipo_evento,
    anio_edicion,
    anio_analisis,
    clave_municipio,
    sexo_normalizado,
    grupo_edad
  FROM
    `proyectomineria-511105.preparado.defunciones_integradas`
)

SELECT
  e.tipo_evento,
  e.anio_edicion,
  e.anio_analisis,
  e.clave_municipio,
  p.nombre_municipio,
  e.sexo_normalizado,
  e.grupo_edad,
  p.poblacion,
  COUNT(*) AS registros_afectados

FROM eventos e

INNER JOIN
  `proyectomineria-511105.preparado.conapo_integrado` p

  ON e.anio_analisis = p.anio_analisis
 AND e.clave_municipio = p.clave_municipio
 AND e.sexo_normalizado = p.sexo_normalizado
 AND e.grupo_edad = p.grupo_edad

WHERE p.poblacion = 0

GROUP BY
  e.tipo_evento,
  e.anio_edicion,
  e.anio_analisis,
  e.clave_municipio,
  p.nombre_municipio,
  e.sexo_normalizado,
  e.grupo_edad,
  p.poblacion

ORDER BY e.tipo_evento, e.anio_analisis;

-- 4. Revision de los anios adyacentes para esos municipios
WITH casos AS (
  SELECT 2015 AS anio, '20288' AS municipio,
         '1' AS sexo, '85+' AS edad
  UNION ALL
  SELECT 2016, '20267', '2', '85+'
  UNION ALL
  SELECT 2012, '20047', '1', '15-19'
  UNION ALL
  SELECT 2013, '20488', '2', '15-19'
)

SELECT
  c.anio AS anio_evento,
  p.anio AS anio_poblacion,
  p.nombre_municipio,
  p.sexo_normalizado,
  p.grupo_edad,
  p.poblacion,
  p.poblacion_total_sexo

FROM casos c

JOIN
  `proyectomineria-511105.preparado.conapo_integrado` p
  ON c.municipio = p.clave_municipio
 AND c.edad = p.grupo_edad
 AND p.anio BETWEEN c.anio - 1 AND c.anio + 1

ORDER BY
  c.anio,
  p.anio,
  p.sexo_normalizado;

-- 5. Cobertura geografia municipal por anio
WITH eventos AS (
  SELECT
    'EGRESO' AS fuente,
    anio_analisis,
    clave_municipio
  FROM
    `proyectomineria-511105.preparado.egresos_integrados`

  UNION ALL

  SELECT
    'DEFUNCION' AS fuente,
    anio_analisis,
    clave_municipio
  FROM
    `proyectomineria-511105.preparado.defunciones_integradas`
),

-- Municipios existentes en CONAPO por año.
conapo_municipios AS (
  SELECT DISTINCT
    anio_analisis,
    clave_municipio
  FROM
    `proyectomineria-511105.preparado.conapo_integrado`
),

totales_conapo AS (
  SELECT
    anio_analisis,
    COUNT(*) AS municipios_conapo
  FROM conapo_municipios
  GROUP BY anio_analisis
),

-- Eventos agrupados por año y municipio.
eventos_por_municipio AS (
  SELECT
    fuente,
    anio_analisis,
    clave_municipio,
    COUNT(*) AS eventos
  FROM eventos

  WHERE anio_analisis BETWEEN 2012 AND 2019
    AND clave_municipio IS NOT NULL

  GROUP BY 1, 2, 3
),

-- Comprobar cobertura de municipios.
resumen AS (
  SELECT
    e.fuente,
    e.anio_analisis,

    COUNT(*) AS municipios_con_eventos,

    COUNTIF(p.clave_municipio IS NOT NULL)
      AS municipios_en_conapo,

    COUNTIF(p.clave_municipio IS NULL)
      AS municipios_sin_conapo,

    SUM(e.eventos)
      AS eventos_con_municipio

  FROM eventos_por_municipio e

  LEFT JOIN conapo_municipios p
    ON e.anio_analisis = p.anio_analisis
   AND e.clave_municipio = p.clave_municipio

  GROUP BY 1, 2
)

SELECT
  r.fuente,
  r.anio_analisis,

  r.eventos_con_municipio,
  r.municipios_con_eventos,

  c.municipios_conapo,
  r.municipios_en_conapo,
  r.municipios_sin_conapo,

  c.municipios_conapo - r.municipios_en_conapo
    AS municipios_sin_eventos,

  ROUND(
    100 * SAFE_DIVIDE(
      r.municipios_en_conapo,
      c.municipios_conapo
    ),
    2
  ) AS porcentaje_cobertura

FROM resumen r

JOIN totales_conapo c
  ON r.anio_analisis = c.anio_analisis

ORDER BY r.fuente, r.anio_analisis;

-- 6. Consistencia temporal por fuente y edicion
WITH eventos AS (
  SELECT
    'DEFUNCION' AS fuente,
    anio_edicion,
    anio_analisis
  FROM
    `proyectomineria-511105.preparado.defunciones_integradas`

  UNION ALL

  SELECT
    'EGRESO' AS fuente,
    anio_edicion,
    anio_analisis
  FROM
    `proyectomineria-511105.preparado.egresos_integrados`
)

SELECT
  fuente,
  anio_edicion,

  COUNT(*) AS total_registros,

  COUNTIF(
    anio_analisis BETWEEN 2012 AND 2019
  ) AS registros_en_periodo,

  COUNTIF(
    anio_analisis IS NULL
  ) AS sin_anio_analisis,

  COUNTIF(
    anio_analisis < 2012
    OR anio_analisis > 2019
  ) AS fuera_del_periodo,

  COUNTIF(
    anio_analisis BETWEEN 2012 AND 2019
    AND anio_analisis != anio_edicion
  ) AS anio_distinto_edicion

FROM eventos
GROUP BY fuente, anio_edicion
ORDER BY fuente, anio_edicion;

