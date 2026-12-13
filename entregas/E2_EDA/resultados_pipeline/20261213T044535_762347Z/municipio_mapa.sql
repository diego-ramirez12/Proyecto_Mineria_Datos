CREATE OR REPLACE TABLE `proyectomineria-511105.preparado_dw.municipio_mapa` AS
          SELECT q.anio,q.cvegeo,SUBSTR(q.cvegeo,1,2) AS clave_entidad,v.nombre_entidad,
            v.nombre_municipio_conapo AS nombre_municipio,
            'CONAPO_MG2022' AS version_territorial,
            CAST(NULL AS DATE) AS vigencia_desde,
            CAST(NULL AS DATE) AS vigencia_hasta,
            CAST(NULL AS BOOL) AS es_actual,v.precaucion_territorial
          FROM (SELECT DISTINCT anio,cvegeo
                FROM `proyectomineria-511105.preparado_dw.poblacion_dw_base`) q
          JOIN `proyectomineria-511105.preparado_dw.territorio_validado` v USING(cvegeo)