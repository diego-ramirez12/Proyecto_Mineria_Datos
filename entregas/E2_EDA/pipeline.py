"""E2 / Pipeline de datos. Reconstrucción desde staging existente, nunca desde CSV originales.
Por defecto modifica exclusivamente preparado_pruebas y dw_pruebas.
"""
import argparse
import csv
import hashlib
import json
import logging
import re
import time
from datetime import datetime, timezone
from pathlib import Path
from google.cloud import bigquery

BASE = Path(__file__).resolve().parent
SQL = BASE / 'sql'
ORIG = 'proyectomineria-511105'
ANIOS = range(2012, 2020)
TABLAS = ['dim_fecha','dim_municipio','dim_causa_diagnostico','dim_perfil_demografico','dim_tipo_evento','fact_eventos_salud','fact_poblacion']

class Pipeline:
    def __init__(self, args):
        self.args = args
        self.cfg = json.loads((BASE / 'config_pipeline.json').read_text(encoding='utf-8'))
        self.proyecto = self.cfg['project_id']
        if not re.fullmatch(r'[a-z][a-z0-9-]+', self.proyecto):
            raise ValueError('ID de proyecto inválido')
        for k in ['staging','preparado','dw']:
            if not re.fullmatch(r'[A-Za-z_][A-Za-z0-9_]*',self.cfg[k]):
                raise ValueError(f'Dataset inválido: {k}')
        if len({self.cfg[k] for k in ['staging','preparado','dw']})!=3:
            raise ValueError('Los tres datasets deben ser distintos')
        if args.fase != 'inventario' and (self.cfg['preparado']=='preparado' or self.cfg['dw']=='dw'):
            if not args.publicar:
                raise ValueError('Datasets compartidos: se requiere --publicar y aprobación del equipo')
        if args.publicar:
            for key in ['catalogo_cie10_csv','territorio_csv','reglas_hospitalarias_csv']:
                if not self.cfg[key] or not (BASE/self.cfg[key]).is_file():
                    raise ValueError(f'Publicación bloqueada antes de escribir: falta {key}')
            with (BASE/self.cfg['reglas_hospitalarias_csv']).open(encoding='utf-8-sig',newline='') as f:
                rules=list(csv.DictReader(f))
            if sorted(int(r['anio']) for r in rules)!=list(ANIOS) or not all(r['motivo_defuncion'].strip() and r['estancia_verificada'].strip().lower()=='true' and r['fuente'].strip() for r in rules):
                raise ValueError('Publicación bloqueada antes de escribir: reglas hospitalarias sin verificar')
            if self.cfg['preparado']=='preparado':
                raise ValueError('No sobrescribas preparado compartido: utiliza preparado_dw u otro dataset exclusivo')
        if args.fase != 'inventario' and not self.cfg['territorio_csv']:
            raise ValueError('Configura territorio_csv antes de preparar o cargar')
        self.client = bigquery.Client(project=self.proyecto)
        self.location = self.client.get_dataset(f"{self.proyecto}.{self.cfg['staging']}").location
        if self.cfg['location'] and self.cfg['location'].lower()!=self.location.lower():
            raise ValueError('La ubicación configurada no coincide con staging')
        self.out = BASE/'resultados_pipeline'/datetime.now(timezone.utc).strftime('%Y%m%dT%H%M%S_%fZ')
        self.out.mkdir(parents=True)
        logging.basicConfig(level=logging.INFO,format='%(asctime)s %(levelname)s %(message)s',handlers=[logging.StreamHandler(),logging.FileHandler(self.out/'pipeline.log',encoding='utf-8')])
        self.log = logging.getLogger('pipeline')
        self.log.info('Proyecto %s | ubicación %s | destinos %s, %s',self.proyecto,self.location,self.cfg['preparado'],self.cfg['dw'])
        (self.out/'configuracion.json').write_text(json.dumps(self.cfg,indent=2),encoding='utf-8')
        self.audit = []

    def render(self, text):
        # Un único reemplazo sobre referencias completas; no modifica nombres de columnas.
        return re.sub(r'`'+re.escape(ORIG)+r'\.(staging|preparado|dw)\.',lambda m: '`'+self.proyecto+'.'+self.cfg[m.group(1)]+'.',text)

    def ref(self, dataset, table):
        return f'`{self.proyecto}.{self.cfg[dataset]}.{table}`'

    def query(self, name, text, export=False, rendered=False):
        text = text if rendered else self.render(text)
        (self.out/(name+'.sql')).write_text(text,encoding='utf-8')
        start = time.monotonic()
        self.log.info('Ejecutando %s',name)
        job = self.client.query(text,location=self.location,job_config=bigquery.QueryJobConfig(maximum_bytes_billed=self.cfg['maximum_bytes_billed'],use_query_cache=False))
        try:
            result = job.result()
        except Exception:
            self.log.exception('Falló %s. Job %s',name,job.job_id)
            raise
        rows = []
        if export:
            fields = [f.name for f in result.schema]
            with (self.out/(name+'.csv')).open('w',encoding='utf-8',newline='') as f:
                writer=csv.DictWriter(f,fieldnames=fields); writer.writeheader()
                for row in result:
                    data=dict(row); writer.writerow(data); rows.append(data)
        info = {'paso':name,'job_id':job.job_id,'segundos':round(time.monotonic()-start,3),'bytes_procesados':job.total_bytes_processed,'bytes_facturados':job.total_bytes_billed,'filas_resultado':len(rows) if export else None,'filas_dml':job.num_dml_affected_rows}
        self.audit.append(info); self.log.info('%s',info)
        return rows

    def archivo(self, path, export=False):
        return self.query(path.stem,path.read_text(encoding='utf-8'),export)

    def inventario(self):
        dataset=f"{self.proyecto}.{self.cfg['staging']}"
        tables={t.table_id:t.table_type for t in self.client.list_tables(dataset)}
        expected={f'Egresos_{y}' for y in ANIOS}|{f'Defunciones_generales_muestra_{y%100}' for y in ANIOS}|{f'Afecciones_{y}' for y in ANIOS}|{'CONAPO_quinquenal','CONAPO_diversos_municipios'}
        if expected-set(tables):
            raise RuntimeError('Faltan tablas staging: '+str(sorted(expected-set(tables))))
        if any(tables[t]!='TABLE' for t in expected):
            raise RuntimeError('Un objeto esperado en staging no es una tabla física')
        self.query('inventario_staging',f'SELECT table_name,table_type FROM `{dataset}.INFORMATION_SCHEMA.TABLES` ORDER BY table_name',True,True)
        metadata=self.archivo(SQL/'preparacion/inventario.sql',True)
        campos={}
        for r in metadata: campos.setdefault(r['table_name'],set()).add(r['campo'])
        for y in ANIOS:
            missing={'ID','DIAS_ESTA','MOTEGRE'}-campos.get(f'Egresos_{y}',set())
            if missing: raise RuntimeError(f'Egresos_{y}: columnas faltantes {missing}')
        # Solo lectura de vistas originales y conteos aproximados de DW, si existen.
        for ds in ['preparado','dw']:
            from google.api_core.exceptions import NotFound
            try:
                self.client.get_dataset(f'{self.proyecto}.{ds}')
            except NotFound:
                self.log.warning('No existe dataset original %s',ds); continue
            if ds=='preparado':
                self.query('vistas_originales',f'SELECT table_name,view_definition FROM `{self.proyecto}.{ds}.INFORMATION_SCHEMA.VIEWS` ORDER BY table_name',True,True)
            else:
                self.query('dw_original',f'SELECT table_id,row_count FROM `{self.proyecto}.{ds}.__TABLES__` ORDER BY table_id',True,True)

    def datasets(self):
        for key in ['preparado','dw']:
            ds=bigquery.Dataset(f'{self.proyecto}.{self.cfg[key]}'); ds.location=self.location
            ds=self.client.create_dataset(ds,exists_ok=True)
            if ds.location.lower()!=self.location.lower(): raise RuntimeError(f'{ds.dataset_id}: ubicación incompatible')

    def validar_preparacion(self):
        # SQL recuperado del notebook 03: auditoría paralela de staging, no sustituye preparado.
        for name in ['calidad','egresos_anuales','defunciones_anuales','control_conapo','conapo_anual','balance','05_validacion_integracion']:
            data=self.archivo(SQL/'preparacion'/f'{name}.sql',True)
            if name=='calidad':
                assert len(data)==16 and all(r['filas']==70000 for r in data),'Muestras distintas de las documentadas'
                assert all(r['ids_faltantes_o_repetidos']==0 for r in data if r['fuente']=='Egresos'),'IDs de egreso inválidos'
            elif name=='control_conapo':
                assert len(data)==8 and all(r['filas']==4950 and r['municipios']==2475 and all(r[k]==0 for k in ['claves_o_totales_invalidos','diferencias','repeticiones']) for r in data),'CONAPO no concilia'
            elif name=='conapo_anual':
                assert len(data)==8 and all(r['pares_validos']==2475 and r['totales_comparables']==2475 and r['mayores_comparables']==2475 and r['diferencias_total']==0 and r['diferencias_65']==0 for r in data),'Tablas CONAPO no coinciden'
            elif name=='balance':
                assert len(data)==2 and all(r['agregados']==560000 and r['agregados']==r['sin_periodo']+r['sin_municipio']+r['vinculados'] for r in data),'Balance de eventos inválido'
            elif name=='05_validacion_integracion':
                for tipo in ['Egresos','Defunciones']:
                    assert sum(r['total_eventos'] for r in data if r['fuente']==tipo)==560000,'Consulta 05 no conserva eventos'
        # Las otras dos consultas nuevas alimentan notebook 04; quedan CSV por separado.
        self.archivo(SQL/'eda/frecuencias.sql',True)
        self.archivo(SQL/'eda/municipios.sql',True)
        # Nombres esperados por notebook 04; no se sobrescriben sus archivos locales.
        (self.out/'06_frecuencias.csv').write_bytes((self.out/'frecuencias.csv').read_bytes())
        (self.out/'07_municipios.csv').write_bytes((self.out/'municipios.csv').read_bytes())

    def validacion_existente(self):
        for path in sorted((SQL/'validacion').glob('*.sql')):
            if path.stem=='reconciliacion_global':
                # Seis bloques del archivo existente; corte por encabezados, no por ';' en comentarios.
                text=path.read_text(encoding='utf-8')
                blocks=re.split(r'(?m)^-- [1-6]\. ',text)[1:]
                if len(blocks)!=6: raise RuntimeError('Cambió la estructura de reconciliacion_global.sql')
                for i,b in enumerate(blocks,1):
                    self.query(f'reconciliacion_global_{i}',b.split('\n',1)[1],True)
                continue
            rows=self.archivo(path,True)
            if path.stem in ['validacion_egresos_integrados','validacion_defunciones_integradas']:
                assert len(rows)==8 and all(r['registros_integrados']==70000 and not any(v=='REVISAR' for v in r.values()) for r in rows),f'Fallo {path.name}'
            elif path.stem=='validacion_conapo_integrado':
                assert len(rows)==8 and all(r['registros_integrados']==89100 and all(r[k]==0 for k in ['poblaciones_invalidas','combinaciones_repetidas','grupos_incompletos','diferencias_poblacion']) for r in rows),'CONAPO preparado inválido'
            elif path.stem=='reconciliacion_egresos_afecciones':
                assert len(rows)==8 and all(r['total_egresos']==70000 and r['total_egresos']==r['egresos_con_afecciones']+r['egresos_sin_afecciones'] for r in rows),'Afecciones multiplican egresos'

    def ruta_cfg(self,key):
        return BASE/self.cfg[key] if self.cfg[key] else None

    def cargar_csv(self,key,table,schema):
        path=self.ruta_cfg(key)
        if not path or not path.is_file(): raise FileNotFoundError(path)
        dest=f"{self.proyecto}.{self.cfg['preparado']}.{table}"
        config=bigquery.LoadJobConfig(schema=[bigquery.SchemaField(n,t) for n,t in schema],skip_leading_rows=1,source_format=bigquery.SourceFormat.CSV,write_disposition='WRITE_TRUNCATE',encoding='UTF-8')
        with path.open('rb') as f: job=self.client.load_table_from_file(f,dest,job_config=config,location=self.location); job.result()
        self.log.info('Catálogo %s: %s filas, job %s',path,job.output_rows,job.job_id)
        (self.out/(table+'_sha256.txt')).write_text(hashlib.sha256(path.read_bytes()).hexdigest(),encoding='utf-8')

    def reglas(self):
        path=self.ruta_cfg('reglas_hospitalarias_csv')
        with path.open(encoding='utf-8-sig',newline='') as f: rows=list(csv.DictReader(f))
        if sorted(int(r['anio']) for r in rows)!=list(ANIOS): raise ValueError('Una regla por edición 2012–2019')
        values=[]; aprobadas=True
        for r in rows:
            anio=int(r['anio']); motivo=int(r['motivo_defuncion']) if r['motivo_defuncion'].strip() else None
            ver=r['estancia_verificada'].strip().lower()=='true'
            invalidos=[int(x) for x in r['dias_invalidos'].split('|') if x.strip()]
            maximo=int(r['max_dias']) if r['max_dias'].strip() else None
            fuente=r['fuente'].strip()
            if (motivo is not None or ver) and not fuente: raise ValueError(f'{anio}: falta fuente del catálogo')
            aprobadas &= motivo is not None and ver and bool(fuente)
            vals=','.join(str(x) for x in invalidos)
            values.append(f"SELECT {anio} AS anio, CAST({motivo if motivo is not None else 'NULL'} AS INT64) AS motivo_defuncion, {str(ver).upper()} AS estancia_verificada, ARRAY<INT64>[{vals}] AS dias_invalidos, CAST({maximo if maximo is not None else 'NULL'} AS INT64) AS max_dias")
        self.query('reglas_hospitalarias','CREATE OR REPLACE TABLE '+self.ref('preparado','reglas_hospitalarias')+' AS\n'+'\nUNION ALL\n'.join(values),rendered=True)
        (self.out/'reglas_hospitalarias.csv').write_bytes(path.read_bytes())
        return aprobadas

    def catalogos(self):
        p=lambda name:self.ref('preparado',name)
        if self.cfg['catalogo_cie10_csv']:
            self.cargar_csv('catalogo_cie10_csv','catalogo_cie10_dw',[(x,'STRING') for x in ['categoria_cie10','descripcion_categoria','capitulo_cie10','descripcion_capitulo','version_catalogo']])
            self.query('control_catalogo_cie10',f"ASSERT (SELECT COUNT(*)>0 AND COUNT(*)=COUNT(DISTINCT categoria_cie10) AND COUNTIF(categoria_cie10 IS NULL OR NOT REGEXP_CONTAINS(categoria_cie10,r'^[A-Z][0-9]{{2}}$') OR NULLIF(TRIM(descripcion_categoria),'') IS NULL OR NULLIF(TRIM(capitulo_cie10),'') IS NULL OR NULLIF(TRIM(descripcion_capitulo),'') IS NULL OR NULLIF(TRIM(version_catalogo),'') IS NULL)=0 FROM {p('catalogo_cie10_dw')}) AS 'Catalogo CIE10 invalido';",rendered=True)
            self.query('control_categorias_datamart',f"ASSERT (SELECT COUNT(DISTINCT categoria_cie10)=2 FROM {p('catalogo_cie10_dw')} WHERE categoria_cie10 IN ('I21','O80')) AS 'Faltan categorias del DataMart';",rendered=True)
        else:
            self.query('catalogo_cie10_provisional',f"CREATE OR REPLACE TABLE {p('catalogo_cie10_dw')} AS SELECT DISTINCT causa AS categoria_cie10,CAST(NULL AS STRING) AS descripcion_categoria,CAST(NULL AS STRING) AS capitulo_cie10,CAST(NULL AS STRING) AS descripcion_capitulo,'PATRON_NO_VALIDADO' AS version_catalogo FROM {p('eventos_dw_base')} WHERE causa IS NOT NULL",rendered=True)
        # Geografia de referencia CONAPO 2022; no son vigencias historicas SCD2.
        if not self.cfg['territorio_csv']:
            raise ValueError('Configura territorio_csv con el catalogo de referencia y precauciones')
        self.cargar_csv('territorio_csv','territorio_validado', [
            ('cvegeo','STRING'),('nombre_municipio_conapo','STRING'),('nombre_entidad','STRING'),
            ('estatus_conapo','STRING'),('anio_cambio_conapo','INTEGER'),
            ('precaucion_territorial','BOOLEAN'),('actualizaciones_inegi','STRING'),
            ('fuente','STRING')])
        t=p('territorio_validado')
        self.query('control_mapa_territorio',f"""ASSERT (SELECT COUNT(*)=2475
          AND COUNT(DISTINCT cvegeo)=2475 AND COUNTIF(precaucion_territorial)=44
          AND COUNTIF(cvegeo IS NULL OR NOT REGEXP_CONTAINS(cvegeo,r'^[0-9]{{5}}$')
            OR precaucion_territorial IS NULL OR NULLIF(TRIM(fuente),'') IS NULL
            OR NULLIF(TRIM(nombre_municipio_conapo),'') IS NULL OR NULLIF(TRIM(nombre_entidad),'') IS NULL)=0 FROM {t})
          AS 'Catalogo territorial incompleto';
        ASSERT NOT EXISTS (
          SELECT DISTINCT cvegeo FROM {p('poblacion_dw_base')}
          EXCEPT DISTINCT SELECT cvegeo FROM {t}
        ) AND NOT EXISTS (
          SELECT cvegeo FROM {t}
          EXCEPT DISTINCT SELECT DISTINCT cvegeo FROM {p('poblacion_dw_base')}
        ) AS 'Claves CONAPO no coinciden con catalogo territorial';""",rendered=True)
        self.query('municipio_mapa',f"""CREATE OR REPLACE TABLE {p('municipio_mapa')} AS
          SELECT q.anio,q.cvegeo,SUBSTR(q.cvegeo,1,2) AS clave_entidad,v.nombre_entidad,
            v.nombre_municipio_conapo AS nombre_municipio,
            'CONAPO_MG2022' AS version_territorial,
            CAST(NULL AS DATE) AS vigencia_desde,
            CAST(NULL AS DATE) AS vigencia_hasta,
            CAST(NULL AS BOOL) AS es_actual,v.precaucion_territorial
          FROM (SELECT DISTINCT anio,cvegeo
                FROM {p('poblacion_dw_base')}) q
          JOIN {t} v USING(cvegeo)""",rendered=True)
        self.query('control_municipio_mapa',f"""ASSERT (SELECT COUNT(*)=19800
          AND COUNT(DISTINCT TO_JSON_STRING(STRUCT(anio,cvegeo)))=19800
          AND COUNTIF(precaucion_territorial)=352
          FROM {p('municipio_mapa')}) AS 'Mapa municipal no cubre los cortes';""",rendered=True)

    def preparado(self):
        self.datasets()
        for path in sorted((SQL/'normalizacion').glob('*.sql')): self.archivo(path)
        for path in sorted((SQL/'integracion').glob('*.sql')): self.archivo(path)
        self.validacion_existente()
        self.validar_preparacion()
        reglas_confirmadas=self.reglas()
        for name in ['10_poblacion_base','11_egresos_medidas','12_eventos_base','13_controles_base','14_balance_base']:
            self.archivo(SQL/'preparacion'/f'{name}.sql',name=='14_balance_base')
        self.catalogos()
        self.archivo(SQL/'preparacion/15_conteos_preparado.sql',True)
        # Conciliación explícita de las dos metodologías temporales, sin ocultar las diferencias.
        with (self.out/'05_validacion_integracion.csv').open(encoding='utf-8',newline='') as f:
            raw=list(csv.DictReader(f))
        with (self.out/'14_balance_base.csv').open(encoding='utf-8',newline='') as f:
            prep=list(csv.DictReader(f))
        with (self.out/'diferencias_metodologia.csv').open('w',encoding='utf-8',newline='') as f:
            writer=csv.writer(f); writer.writerow(['fuente','anio_valido_notebook03','anio_valido_preparado','diferencia_preparado_menos_notebook03'])
            for label,tipo in [('Egresos','EGRESO'),('Defunciones','DEFUNCION')]:
                a=sum(int(r['total_eventos']) for r in raw if r['fuente']==label and r['periodo'].isdigit())
                b=sum(int(r['anio_valido']) for r in prep if r['tipo']==tipo)
                writer.writerow([label,a,b,b-a]); self.log.info('Diferencia metodológica %s: %s',label,b-a)
        verificado=bool(self.cfg['catalogo_cie10_csv'] and self.cfg['territorio_csv'] and reglas_confirmadas)
        self.log.info('Catálogos y reglas confirmados según archivos de configuración: %s. No implica validación externa de sus fuentes.',verificado)
        if self.args.publicar and not verificado:
            raise RuntimeError('Publicación bloqueada: faltan catálogo CIE10, territorio o reglas hospitalarias verificadas. Usa destinos de prueba.')
        return verificado

    def carga(self):
        self.archivo(BASE.parent/'E1_arquitectura_dw/sql/ddl_dw.sql')
        # Todos los TRUNCATE, INSERT y ASSERT críticos deben estar EN EL MISMO JOB.
        bloques=[p.read_text(encoding='utf-8') for p in sorted((SQL/'carga_dw').glob('*.sql'))]
        script='\n'.join(bloques)
        # SELECT está documentado como permitido en una transacción. ERROR detiene
        # el job si un ASSERT resulta falso o NULL; así se revierte toda la carga.
        script=re.sub(r"(?m)^ASSERT (.+?) AS ('[^']*');$",r"SELECT IF((\1), 'OK', ERROR(\2)) AS validacion;",script)
        if re.search(r'(?m)^ASSERT ',script): raise RuntimeError('Control transaccional no convertido')
        self.query('carga_transaccional','BEGIN TRANSACTION;\n'+script+'\nCOMMIT TRANSACTION;')
        for path in sorted((SQL/'validacion_dw').glob('*.sql')):
            rows=self.archivo(path,True)
            if path.stem=='01_conteos_dw':
                for r in rows: self.log.info('DW %s: %s filas',r['tabla'],r['filas'])
            if path.stem=='04_integridad': assert rows and all(r['errores']==0 for r in rows),'Integridad DW incorrecta'
            if path.stem in ['02_balance_eventos','03_balance_poblacion']:
                assert rows and all(r['diferencia']==0 for r in rows),'Reconciliación DW incorrecta'
        for path in sorted((SQL/'datamart').glob('*.sql')): self.archivo(path,True)

    def main(self):
        start=time.monotonic()
        try:
            self.inventario()
            if self.args.fase!='inventario':
                self.preparado()
                if self.args.fase=='completo': self.carga()
            self.log.info('ÉXITO fase %s',self.args.fase)
            (self.out/'EXITO.txt').write_text(self.args.fase,encoding='utf-8')
        finally:
            self.log.info('Duración total %.2f segundos. Evidencias: %s',time.monotonic()-start,self.out)
            (self.out/'pasos.json').write_text(json.dumps(self.audit,indent=2,default=str),encoding='utf-8')

if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('--fase',choices=['inventario','preparado','completo'],default='completo')
    parser.add_argument('--publicar',action='store_true',help='Autorización explícita para usar destinos compartidos; requiere catálogos confirmados')
    args=parser.parse_args()
    Pipeline(args).main()
