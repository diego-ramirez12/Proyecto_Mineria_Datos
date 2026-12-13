CREATE TEMP TABLE poblacion_esperada AS
SELECT f.fecha_sk,m.municipio_sk,pe.perfil_demografico_sk,b.poblacion AS poblacion_estimada
FROM `proyectomineria-511105.preparado.poblacion_dw_base` b
JOIN `proyectomineria-511105.dw.dim_fecha` f ON f.anio=b.anio
JOIN `proyectomineria-511105.preparado.municipio_mapa` mapa ON b.anio=mapa.anio AND b.cvegeo=mapa.cvegeo
JOIN `proyectomineria-511105.dw.dim_municipio` m ON m.cvegeo=mapa.cvegeo AND m.version_territorial=mapa.version_territorial
JOIN `proyectomineria-511105.dw.dim_perfil_demografico` pe ON pe.sexo=b.sexo AND pe.grupo_edad=b.grupo_edad;
ASSERT (SELECT COUNT(*)=712800 FROM poblacion_esperada) AS 'Perdida o multiplicacion de perfiles de poblacion';
INSERT INTO `proyectomineria-511105.dw.fact_poblacion`
SELECT ROW_NUMBER() OVER(ORDER BY fecha_sk,municipio_sk,perfil_demografico_sk),* FROM poblacion_esperada;
