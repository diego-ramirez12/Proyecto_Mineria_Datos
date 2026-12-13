WITH eventos AS (
  SELECT
    'DEFUNCION' AS fuente,
    anio_edicion,
    anio_analisis
  FROM
    `proyectomineria-511105.preparado_dw.defunciones_integradas`

  UNION ALL

  SELECT
    'EGRESO' AS fuente,
    anio_edicion,
    anio_analisis
  FROM
    `proyectomineria-511105.preparado_dw.egresos_integrados`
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

