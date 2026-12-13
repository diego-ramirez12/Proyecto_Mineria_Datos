ASSERT (SELECT COUNT(*)=19800
          AND COUNT(DISTINCT TO_JSON_STRING(STRUCT(anio,cvegeo)))=19800
          AND COUNTIF(precaucion_territorial)=352
          FROM `proyectomineria-511105.preparado_dw.municipio_mapa`) AS 'Mapa municipal no cubre los cortes';