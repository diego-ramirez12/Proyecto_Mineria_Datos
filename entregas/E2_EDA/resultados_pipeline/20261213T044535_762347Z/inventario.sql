SELECT table_name, UPPER(column_name) AS campo, data_type
FROM `proyectomineria-511105.staging.INFORMATION_SCHEMA.COLUMNS`
WHERE STARTS_WITH(table_name,'Egresos_') OR STARTS_WITH(table_name,'Defunciones_generales_muestra_')
   OR table_name='CONAPO_quinquenal'
ORDER BY table_name, ordinal_position
