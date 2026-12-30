SELECT
    anio,
    COUNT(*) AS municipios,
    SUM(poblacion_total) AS poblacion_total,

    COUNTIF(
        poblacion_total != jovenes + adultos + mayores
    ) AS errores_edad,

    COUNTIF(
        poblacion_total != hombres + mujeres
    ) AS errores_sexo

FROM
    `proyectomineria-511105.analitica_e3.perfil_demografico_municipal`

GROUP BY anio
ORDER BY anio;