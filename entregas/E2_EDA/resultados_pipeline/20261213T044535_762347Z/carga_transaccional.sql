BEGIN TRANSACTION;
TRUNCATE TABLE `proyectomineria-511105.dw.fact_eventos_salud`;
TRUNCATE TABLE `proyectomineria-511105.dw.fact_poblacion`;
TRUNCATE TABLE `proyectomineria-511105.dw.dim_fecha`;
TRUNCATE TABLE `proyectomineria-511105.dw.dim_municipio`;
TRUNCATE TABLE `proyectomineria-511105.dw.dim_causa_diagnostico`;
TRUNCATE TABLE `proyectomineria-511105.dw.dim_perfil_demografico`;
TRUNCATE TABLE `proyectomineria-511105.dw.dim_tipo_evento`;

INSERT INTO `proyectomineria-511105.dw.dim_fecha` (fecha_sk,anio,inicio_periodo,fin_periodo)
SELECT 0,0,CAST(NULL AS DATE),CAST(NULL AS DATE)
UNION ALL SELECT anio-2011,anio,DATE(anio,1,1),DATE(anio,12,31) FROM UNNEST(GENERATE_ARRAY(2012,2019)) anio;

INSERT INTO `proyectomineria-511105.dw.dim_tipo_evento` VALUES
 (0,'DESCONOCIDO','Desconocido',NULL,NULL),
 (1,'DEFUNCION','Defuncion','INEGI','Causa basica de muerte'),
 (2,'EGRESO','Egreso hospitalario','DGIS','Afeccion principal');

INSERT INTO `proyectomineria-511105.dw.dim_perfil_demografico`
WITH edades AS (
 SELECT e AS minima, IF(e=85,'85+',FORMAT('%d-%d',e,e+4)) AS grupo FROM UNNEST(GENERATE_ARRAY(0,85,5)) e
 UNION ALL SELECT NULL,'DESCONOCIDO'
), perfiles AS (
 SELECT sexo,grupo,minima,IF(minima=85,NULL,minima+4) AS maxima
 FROM UNNEST(['1','2','9']) sexo CROSS JOIN edades
)
SELECT IF(sexo='9' AND minima IS NULL,0,FARM_FINGERPRINT(CONCAT('perfil:',sexo,':',grupo))),
 sexo,grupo,grupo,minima,maxima FROM perfiles;

-- Version de referencia poblacional, no una vigencia juridica retrospectiva.
-- Los eventos de claves con cambios detectados conservan una version nominal separada.
INSERT INTO `proyectomineria-511105.dw.dim_municipio`
SELECT 0,NULL,NULL,NULL,NULL,'Desconocido',NULL,NULL,NULL,NULL
UNION ALL
SELECT DISTINCT FARM_FINGERPRINT(CONCAT('municipio:',cvegeo,':',version_territorial)),cvegeo,
 clave_entidad,nombre_entidad,SUBSTR(cvegeo,3,3),nombre_municipio,version_territorial,
 vigencia_desde,vigencia_hasta,es_actual
FROM `proyectomineria-511105.preparado_dw.municipio_mapa`
UNION ALL
SELECT DISTINCT FARM_FINGERPRINT(CONCAT('municipio:',cvegeo,':EVENTOS_HIST_NO_HOMOLOGADO')),cvegeo,
 clave_entidad,nombre_entidad,SUBSTR(cvegeo,3,3),nombre_municipio,'EVENTOS_HIST_NO_HOMOLOGADO',
 CAST(NULL AS DATE),CAST(NULL AS DATE),CAST(NULL AS BOOL)
FROM `proyectomineria-511105.preparado_dw.municipio_mapa`
WHERE precaucion_territorial;
SELECT IF(((SELECT COUNT(*)=2520 FROM `proyectomineria-511105.dw.dim_municipio`)), 'OK', ERROR('Dimension municipal incompleta')) AS validacion;

INSERT INTO `proyectomineria-511105.dw.dim_causa_diagnostico`
SELECT 0,'DESCONOCIDO','Desconocido',NULL,NULL,NULL
UNION ALL
SELECT FARM_FINGERPRINT(CONCAT('cie10:',categoria_cie10)),categoria_cie10,
 descripcion_categoria,capitulo_cie10,descripcion_capitulo,version_catalogo
FROM `proyectomineria-511105.preparado_dw.catalogo_cie10_dw`;

SELECT IF(((SELECT COUNT(*)=COUNT(DISTINCT fecha_sk) AND COUNTIF(fecha_sk=0)=1 FROM `proyectomineria-511105.dw.dim_fecha`)), 'OK', ERROR('Llave invalida en dim_fecha')) AS validacion;
SELECT IF(((SELECT COUNT(*)=COUNT(DISTINCT municipio_sk) AND COUNTIF(municipio_sk=0)=1 FROM `proyectomineria-511105.dw.dim_municipio`)), 'OK', ERROR('Llave invalida en dim_municipio')) AS validacion;
SELECT IF(((SELECT COUNT(*)=COUNT(DISTINCT causa_diagnostico_sk) AND COUNTIF(causa_diagnostico_sk=0)=1 FROM `proyectomineria-511105.dw.dim_causa_diagnostico`)), 'OK', ERROR('Llave invalida en dim_causa_diagnostico')) AS validacion;
SELECT IF(((SELECT COUNT(*)=COUNT(DISTINCT perfil_demografico_sk) AND COUNTIF(perfil_demografico_sk=0)=1 FROM `proyectomineria-511105.dw.dim_perfil_demografico`)), 'OK', ERROR('Llave invalida en dim_perfil_demografico')) AS validacion;
SELECT IF(((SELECT COUNT(*)=COUNT(DISTINCT tipo_evento_sk) AND COUNTIF(tipo_evento_sk=0)=1 FROM `proyectomineria-511105.dw.dim_tipo_evento`)), 'OK', ERROR('Llave invalida en dim_tipo_evento')) AS validacion;
SELECT IF((NOT EXISTS (SELECT 1 FROM `proyectomineria-511105.dw.dim_fecha` GROUP BY anio HAVING COUNT(*)>1)), 'OK', ERROR('Clave de negocio duplicada en dim_fecha')) AS validacion;
SELECT IF((NOT EXISTS (SELECT 1 FROM `proyectomineria-511105.dw.dim_causa_diagnostico` GROUP BY categoria_cie10 HAVING COUNT(*)>1)), 'OK', ERROR('Clave de negocio duplicada en dim_causa_diagnostico')) AS validacion;
SELECT IF((NOT EXISTS (SELECT 1 FROM `proyectomineria-511105.dw.dim_perfil_demografico` GROUP BY sexo,grupo_edad HAVING COUNT(*)>1)), 'OK', ERROR('Clave de negocio duplicada en dim_perfil_demografico')) AS validacion;
SELECT IF((NOT EXISTS (SELECT 1 FROM `proyectomineria-511105.dw.dim_municipio` GROUP BY cvegeo,version_territorial HAVING COUNT(*)>1)), 'OK', ERROR('Clave de negocio duplicada en dim_municipio')) AS validacion;
SELECT IF((NOT EXISTS (SELECT 1 FROM `proyectomineria-511105.dw.dim_tipo_evento` GROUP BY codigo_tipo HAVING COUNT(*)>1)), 'OK', ERROR('Clave de negocio duplicada en dim_tipo_evento')) AS validacion;
SELECT IF((NOT EXISTS (SELECT 1 FROM `proyectomineria-511105.preparado_dw.municipio_mapa` GROUP BY anio,cvegeo HAVING COUNT(*)!=1)), 'OK', ERROR('Mapa municipal duplicado')) AS validacion;

CREATE TEMP TABLE poblacion_esperada AS
SELECT f.fecha_sk,m.municipio_sk,pe.perfil_demografico_sk,b.poblacion AS poblacion_estimada
FROM `proyectomineria-511105.preparado_dw.poblacion_dw_base` b
JOIN `proyectomineria-511105.dw.dim_fecha` f ON f.anio=b.anio
JOIN `proyectomineria-511105.preparado_dw.municipio_mapa` mapa ON b.anio=mapa.anio AND b.cvegeo=mapa.cvegeo
JOIN `proyectomineria-511105.dw.dim_municipio` m ON m.cvegeo=mapa.cvegeo AND m.version_territorial=mapa.version_territorial
JOIN `proyectomineria-511105.dw.dim_perfil_demografico` pe ON pe.sexo=b.sexo AND pe.grupo_edad=b.grupo_edad;
SELECT IF(((SELECT COUNT(*)=712800 FROM poblacion_esperada)), 'OK', ERROR('Perdida o multiplicacion de perfiles de poblacion')) AS validacion;
INSERT INTO `proyectomineria-511105.dw.fact_poblacion`
SELECT ROW_NUMBER() OVER(ORDER BY fecha_sk,municipio_sk,perfil_demografico_sk),* FROM poblacion_esperada;

CREATE TEMP TABLE eventos_llaves AS
SELECT COALESCE(f.fecha_sk,0) AS fecha_sk,COALESCE(m.municipio_sk,0) AS municipio_sk,
 COALESCE(c.causa_diagnostico_sk,0) AS causa_diagnostico_sk,COALESCE(pe.perfil_demografico_sk,0) AS perfil_demografico_sk,
 t.tipo_evento_sk,b.tipo,b.dias_validos,b.muerte_egreso
FROM `proyectomineria-511105.preparado_dw.eventos_dw_base` b
LEFT JOIN `proyectomineria-511105.dw.dim_fecha` f ON f.anio=b.anio
-- Para fechas no analizables se conserva la clave identificable de la edición, sin asignar un año al hecho.
LEFT JOIN `proyectomineria-511105.preparado_dw.municipio_mapa` mapa ON mapa.anio=COALESCE(b.anio,b.anio_edicion) AND mapa.cvegeo=b.cvegeo
LEFT JOIN `proyectomineria-511105.dw.dim_municipio` m ON m.cvegeo=mapa.cvegeo AND m.version_territorial=IF(mapa.precaucion_territorial,'EVENTOS_HIST_NO_HOMOLOGADO',mapa.version_territorial)
LEFT JOIN `proyectomineria-511105.dw.dim_causa_diagnostico` c ON c.categoria_cie10=b.causa
LEFT JOIN `proyectomineria-511105.dw.dim_perfil_demografico` pe ON pe.sexo=COALESCE(b.sexo,'9') AND pe.grupo_edad=COALESCE(b.grupo_edad,'DESCONOCIDO')
JOIN `proyectomineria-511105.dw.dim_tipo_evento` t ON t.codigo_tipo=b.tipo;
SELECT IF(((SELECT COUNT(*)=1120000 FROM eventos_llaves)), 'OK', ERROR('Cruce de dimensiones multiplica o pierde eventos')) AS validacion;
CREATE TEMP TABLE eventos_esperados AS
SELECT fecha_sk,municipio_sk,causa_diagnostico_sk,perfil_demografico_sk,tipo_evento_sk,
 COUNT(*) AS conteo_eventos,SUM(dias_validos) AS dias_estancia_total,
 IF(tipo_evento_sk=2,COUNT(dias_validos),NULL) AS egresos_estancia_valida,
 IF(tipo_evento_sk=2 AND COUNT(muerte_egreso)=COUNT(*),SUM(muerte_egreso),NULL) AS egresos_por_defuncion
FROM eventos_llaves GROUP BY 1,2,3,4,5;
INSERT INTO `proyectomineria-511105.dw.fact_eventos_salud`
SELECT ROW_NUMBER() OVER(ORDER BY fecha_sk,municipio_sk,causa_diagnostico_sk,perfil_demografico_sk,tipo_evento_sk),*
FROM eventos_esperados;

SELECT IF(((SELECT COUNT(*)=COUNT(DISTINCT poblacion_sk) AND COUNT(*)>0 FROM `proyectomineria-511105.dw.fact_poblacion`)), 'OK', ERROR('PK invalida fact_poblacion')) AS validacion;
SELECT IF((NOT EXISTS (SELECT 1 FROM `proyectomineria-511105.dw.fact_poblacion` GROUP BY fecha_sk,municipio_sk,perfil_demografico_sk HAVING COUNT(*)>1)), 'OK', ERROR('Grano duplicado fact_poblacion')) AS validacion;
SELECT IF((NOT EXISTS (SELECT 1 FROM `proyectomineria-511105.dw.fact_poblacion` f LEFT JOIN `proyectomineria-511105.dw.dim_fecha` k USING(fecha_sk) WHERE f.fecha_sk IS NULL OR k.fecha_sk IS NULL)), 'OK', ERROR('FK invalida fact_poblacion.fecha_sk')) AS validacion;
SELECT IF((NOT EXISTS (SELECT 1 FROM `proyectomineria-511105.dw.fact_poblacion` f LEFT JOIN `proyectomineria-511105.dw.dim_municipio` k USING(municipio_sk) WHERE f.municipio_sk IS NULL OR k.municipio_sk IS NULL)), 'OK', ERROR('FK invalida fact_poblacion.municipio_sk')) AS validacion;
SELECT IF((NOT EXISTS (SELECT 1 FROM `proyectomineria-511105.dw.fact_poblacion` f LEFT JOIN `proyectomineria-511105.dw.dim_perfil_demografico` k USING(perfil_demografico_sk) WHERE f.perfil_demografico_sk IS NULL OR k.perfil_demografico_sk IS NULL)), 'OK', ERROR('FK invalida fact_poblacion.perfil_demografico_sk')) AS validacion;
SELECT IF(((SELECT COUNT(*)=COUNT(DISTINCT evento_salud_sk) AND COUNT(*)>0 FROM `proyectomineria-511105.dw.fact_eventos_salud`)), 'OK', ERROR('PK invalida fact_eventos_salud')) AS validacion;
SELECT IF((NOT EXISTS (SELECT 1 FROM `proyectomineria-511105.dw.fact_eventos_salud` GROUP BY fecha_sk,municipio_sk,causa_diagnostico_sk,perfil_demografico_sk,tipo_evento_sk HAVING COUNT(*)>1)), 'OK', ERROR('Grano duplicado fact_eventos_salud')) AS validacion;
SELECT IF((NOT EXISTS (SELECT 1 FROM `proyectomineria-511105.dw.fact_eventos_salud` f LEFT JOIN `proyectomineria-511105.dw.dim_fecha` k USING(fecha_sk) WHERE f.fecha_sk IS NULL OR k.fecha_sk IS NULL)), 'OK', ERROR('FK invalida fact_eventos_salud.fecha_sk')) AS validacion;
SELECT IF((NOT EXISTS (SELECT 1 FROM `proyectomineria-511105.dw.fact_eventos_salud` f LEFT JOIN `proyectomineria-511105.dw.dim_municipio` k USING(municipio_sk) WHERE f.municipio_sk IS NULL OR k.municipio_sk IS NULL)), 'OK', ERROR('FK invalida fact_eventos_salud.municipio_sk')) AS validacion;
SELECT IF((NOT EXISTS (SELECT 1 FROM `proyectomineria-511105.dw.fact_eventos_salud` f LEFT JOIN `proyectomineria-511105.dw.dim_causa_diagnostico` k USING(causa_diagnostico_sk) WHERE f.causa_diagnostico_sk IS NULL OR k.causa_diagnostico_sk IS NULL)), 'OK', ERROR('FK invalida fact_eventos_salud.causa_diagnostico_sk')) AS validacion;
SELECT IF((NOT EXISTS (SELECT 1 FROM `proyectomineria-511105.dw.fact_eventos_salud` f LEFT JOIN `proyectomineria-511105.dw.dim_perfil_demografico` k USING(perfil_demografico_sk) WHERE f.perfil_demografico_sk IS NULL OR k.perfil_demografico_sk IS NULL)), 'OK', ERROR('FK invalida fact_eventos_salud.perfil_demografico_sk')) AS validacion;
SELECT IF((NOT EXISTS (SELECT 1 FROM `proyectomineria-511105.dw.fact_eventos_salud` f LEFT JOIN `proyectomineria-511105.dw.dim_tipo_evento` k USING(tipo_evento_sk) WHERE f.tipo_evento_sk IS NULL OR k.tipo_evento_sk IS NULL)), 'OK', ERROR('FK invalida fact_eventos_salud.tipo_evento_sk')) AS validacion;
SELECT IF(((SELECT SUM(conteo_eventos)=560000 FROM `proyectomineria-511105.dw.fact_eventos_salud` WHERE tipo_evento_sk=1)), 'OK', ERROR('Defunciones no concilian')) AS validacion;
SELECT IF(((SELECT SUM(conteo_eventos)=560000 FROM `proyectomineria-511105.dw.fact_eventos_salud` WHERE tipo_evento_sk=2)), 'OK', ERROR('Egresos no concilian')) AS validacion;
SELECT IF(((SELECT SUM(poblacion_estimada) FROM `proyectomineria-511105.dw.fact_poblacion`)=(SELECT SUM(poblacion) FROM `proyectomineria-511105.preparado_dw.poblacion_dw_base`)), 'OK', ERROR('Poblacion no concilia')) AS validacion;
SELECT IF((NOT EXISTS (SELECT 1 FROM `proyectomineria-511105.dw.fact_eventos_salud` WHERE conteo_eventos<=0 OR (tipo_evento_sk=1 AND (dias_estancia_total IS NOT NULL OR egresos_estancia_valida IS NOT NULL OR egresos_por_defuncion IS NOT NULL)) OR egresos_estancia_valida>conteo_eventos OR egresos_por_defuncion>conteo_eventos OR dias_estancia_total<0)), 'OK', ERROR('Medidas hospitalarias invalidas')) AS validacion;
SELECT IF((NOT EXISTS (SELECT * EXCEPT(poblacion_sk) FROM `proyectomineria-511105.dw.fact_poblacion` EXCEPT DISTINCT SELECT * FROM poblacion_esperada) AND NOT EXISTS (SELECT * FROM poblacion_esperada EXCEPT DISTINCT SELECT * EXCEPT(poblacion_sk) FROM `proyectomineria-511105.dw.fact_poblacion`)), 'OK', ERROR('Diferencias de contenido fact_poblacion')) AS validacion;
SELECT IF((NOT EXISTS (SELECT * EXCEPT(evento_salud_sk) FROM `proyectomineria-511105.dw.fact_eventos_salud` EXCEPT DISTINCT SELECT * FROM eventos_esperados) AND NOT EXISTS (SELECT * FROM eventos_esperados EXCEPT DISTINCT SELECT * EXCEPT(evento_salud_sk) FROM `proyectomineria-511105.dw.fact_eventos_salud`)), 'OK', ERROR('Diferencias de contenido fact_eventos_salud')) AS validacion;
SELECT IF(((SELECT SUM(dias_estancia_total) FROM `proyectomineria-511105.dw.fact_eventos_salud`) IS NOT DISTINCT FROM (SELECT SUM(dias_validos) FROM `proyectomineria-511105.preparado_dw.eventos_dw_base`)), 'OK', ERROR('Dias de estancia no concilian')) AS validacion;
SELECT IF(((SELECT SUM(egresos_estancia_valida) FROM `proyectomineria-511105.dw.fact_eventos_salud`)=(SELECT COUNT(dias_validos) FROM `proyectomineria-511105.preparado_dw.eventos_dw_base`)), 'OK', ERROR('Egresos estancia no concilian')) AS validacion;
SELECT IF(((SELECT COUNTIF(muerte_egreso IS NULL)=0 FROM `proyectomineria-511105.preparado_dw.eventos_dw_base` WHERE tipo='EGRESO') IS NOT TRUE OR (SELECT SUM(egresos_por_defuncion) FROM `proyectomineria-511105.dw.fact_eventos_salud` WHERE tipo_evento_sk=2)=(SELECT SUM(muerte_egreso) FROM `proyectomineria-511105.preparado_dw.eventos_dw_base` WHERE tipo='EGRESO')), 'OK', ERROR('Motivos confirmados no concilian')) AS validacion;

SELECT IF((NOT EXISTS (SELECT 1 FROM `proyectomineria-511105.dw.fact_poblacion` h JOIN `proyectomineria-511105.dw.dim_municipio` m USING(municipio_sk) WHERE m.version_territorial IS DISTINCT FROM 'CONAPO_MG2022')), 'OK', ERROR('Poblacion asignada fuera de referencia')) AS validacion;
SELECT IF((NOT EXISTS (SELECT 1 FROM `proyectomineria-511105.dw.fact_eventos_salud` e JOIN `proyectomineria-511105.dw.dim_municipio` m USING(municipio_sk) JOIN `proyectomineria-511105.preparado_dw.territorio_validado` v USING(cvegeo) WHERE v.precaucion_territorial AND m.version_territorial IS DISTINCT FROM 'EVENTOS_HIST_NO_HOMOLOGADO')), 'OK', ERROR('Evento de territorio no homologado asignado a referencia')) AS validacion;
SELECT IF(((SELECT COALESCE(SUM(e.conteo_eventos),0) FROM `proyectomineria-511105.dw.fact_eventos_salud` e JOIN `proyectomineria-511105.dw.dim_municipio` m USING(municipio_sk) WHERE m.version_territorial='EVENTOS_HIST_NO_HOMOLOGADO')=(SELECT COUNT(*) FROM `proyectomineria-511105.preparado_dw.eventos_dw_base` e JOIN `proyectomineria-511105.preparado_dw.territorio_validado` v USING(cvegeo) WHERE v.precaucion_territorial)), 'OK', ERROR('Eventos de precaucion territorial no concilian')) AS validacion;

COMMIT TRANSACTION;