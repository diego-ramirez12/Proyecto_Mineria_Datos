ASSERT (SELECT COUNT(*)=2475
          AND COUNT(DISTINCT cvegeo)=2475 AND COUNTIF(precaucion_territorial)=44
          AND COUNTIF(cvegeo IS NULL OR NOT REGEXP_CONTAINS(cvegeo,r'^[0-9]{5}$')
            OR precaucion_territorial IS NULL OR NULLIF(TRIM(fuente),'') IS NULL
            OR NULLIF(TRIM(nombre_municipio_conapo),'') IS NULL OR NULLIF(TRIM(nombre_entidad),'') IS NULL)=0 FROM `proyectomineria-511105.preparado_dw.territorio_validado`)
          AS 'Catalogo territorial incompleto';
        ASSERT NOT EXISTS (
          SELECT DISTINCT cvegeo FROM `proyectomineria-511105.preparado_dw.poblacion_dw_base`
          EXCEPT DISTINCT SELECT cvegeo FROM `proyectomineria-511105.preparado_dw.territorio_validado`
        ) AND NOT EXISTS (
          SELECT cvegeo FROM `proyectomineria-511105.preparado_dw.territorio_validado`
          EXCEPT DISTINCT SELECT DISTINCT cvegeo FROM `proyectomineria-511105.preparado_dw.poblacion_dw_base`
        ) AS 'Claves CONAPO no coinciden con catalogo territorial';