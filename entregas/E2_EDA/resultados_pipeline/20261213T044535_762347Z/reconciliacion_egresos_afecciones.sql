WITH afecciones_por_egreso AS (
  SELECT
    anio_edicion,
    id_egreso,
    COUNT(*) AS numero_afecciones
  FROM
    `proyectomineria-511105.preparado_dw.afecciones_normalizadas`
  GROUP BY anio_edicion, id_egreso
)

SELECT
  e.anio_edicion,

  COUNT(*) AS total_egresos,

  COUNTIF(a.numero_afecciones IS NOT NULL)
    AS egresos_con_afecciones,

  COUNTIF(a.numero_afecciones IS NULL)
    AS egresos_sin_afecciones,

  SUM(COALESCE(a.numero_afecciones, 0))
    AS total_afecciones_vinculadas

FROM
  `proyectomineria-511105.preparado_dw.egresos_integrados` e

LEFT JOIN afecciones_por_egreso a
  ON e.anio_edicion = a.anio_edicion
 AND e.id_egreso = a.id_egreso

GROUP BY e.anio_edicion
ORDER BY e.anio_edicion;