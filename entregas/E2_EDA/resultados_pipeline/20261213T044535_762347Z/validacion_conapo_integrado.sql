WITH base AS (
  SELECT *
  FROM
    `proyectomineria-511105.preparado_dw.conapo_integrado`
),

-- Verificar que no existan combinaciones repetidas.
unicidad AS (
  SELECT
    anio,
    clave_municipio,
    sexo_normalizado,
    grupo_edad,
    COUNT(*) AS repeticiones
  FROM base
  GROUP BY 1, 2, 3, 4
),

-- Reconciliar los 18 grupos de cada municipio y sexo.
totales AS (
  SELECT
    anio,
    clave_municipio,
    sexo_normalizado,

    COUNT(*) AS grupos,
    COUNT(DISTINCT grupo_edad) AS grupos_distintos,

    SUM(poblacion) AS poblacion_calculada,
    MAX(poblacion_total_sexo) AS poblacion_original

  FROM base
  GROUP BY 1, 2, 3
),

resumen_unicidad AS (
  SELECT
    anio,
    COUNTIF(repeticiones > 1)
      AS combinaciones_repetidas
  FROM unicidad
  GROUP BY anio
),

resumen_totales AS (
  SELECT
    anio,

    COUNTIF(
      grupos != 18 OR grupos_distintos != 18
    ) AS grupos_incompletos,

    COUNTIF(
      poblacion_calculada
        IS DISTINCT FROM poblacion_original
    ) AS diferencias_poblacion

  FROM totales
  GROUP BY anio
)

SELECT
  b.anio,

  COUNT(*) AS registros_integrados,

  COUNT(DISTINCT b.clave_municipio)
    AS municipios,

  COUNT(DISTINCT b.sexo_normalizado)
    AS sexos,

  COUNT(DISTINCT b.grupo_edad)
    AS grupos_edad,

  COUNTIF(
    b.poblacion IS NULL OR b.poblacion < 0
  ) AS poblaciones_invalidas,

  ANY_VALUE(u.combinaciones_repetidas)
    AS combinaciones_repetidas,

  ANY_VALUE(t.grupos_incompletos)
    AS grupos_incompletos,

  ANY_VALUE(t.diferencias_poblacion)
    AS diferencias_poblacion

FROM base b

JOIN resumen_unicidad u
  ON b.anio = u.anio

JOIN resumen_totales t
  ON b.anio = t.anio

GROUP BY b.anio
ORDER BY b.anio;