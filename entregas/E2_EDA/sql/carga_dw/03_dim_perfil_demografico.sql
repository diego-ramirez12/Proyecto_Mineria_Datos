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
