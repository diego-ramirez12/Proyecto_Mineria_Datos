"""Compara dos ejecuciones exitosas completas; por defecto las dos últimas."""
import argparse
import csv
import json
import math
from pathlib import Path

BASE=Path(__file__).resolve().parent
parser=argparse.ArgumentParser()
parser.add_argument('corridas',nargs='*',help='Dos rutas opcionales a carpetas de resultados')
args=parser.parse_args()
if args.corridas:
    if len(args.corridas)!=2: raise SystemExit('Indica exactamente dos carpetas')
    a,b=map(Path,args.corridas)
else:
    runs=sorted(p for p in (BASE/'resultados_pipeline').glob('*') if (p/'EXITO.txt').is_file() and (p/'EXITO.txt').read_text()=='completo')
    if len(runs)<2: raise SystemExit('Se necesitan dos ejecuciones completas exitosas')
    a,b=runs[-2:]
if a.resolve()==b.resolve(): raise SystemExit('Las carpetas deben ser distintas')
if any(not (r/'EXITO.txt').is_file() or (r/'EXITO.txt').read_text()!='completo' for r in [a,b]): raise SystemExit('Ambas corridas deben ser completas y exitosas')
if json.loads((a/'configuracion.json').read_text())!=json.loads((b/'configuracion.json').read_text()): raise SystemExit('Las configuraciones son distintas')
for name in ['reglas_hospitalarias.csv','catalogo_cie10_dw_sha256.txt','territorio_validado_sha256.txt']:
    x,y=a/name,b/name
    if x.exists()!=y.exists() or (x.exists() and x.read_bytes()!=y.read_bytes()): raise SystemExit(f'Cambió {name}')
files=['01_conteos_dw','02_balance_eventos','03_balance_poblacion','04_integridad','05_cobertura_territorial','01_p1_ranking','02_p2_indicadores','03_p3_asociacion','04_estancia']
report=[]
for name in files:
    x,y=a/(name+'.csv'),b/(name+'.csv')
    # Redondeo numérico tolerante solamente para métricas flotantes de consultas analíticas.
    if name in ['02_p2_indicadores','03_p3_asociacion','04_estancia']:
        with x.open(newline='',encoding='utf-8') as f, y.open(newline='',encoding='utf-8') as g:
            reader1,reader2=csv.DictReader(f),csv.DictReader(g)
            xx,yy=list(reader1),list(reader2)
        floats={'pct_65','envejecimiento','dependencia','hombres_por_100_mujeres','correlacion_pearson','correlacion_spearman','cuota_agrupada','estancia_media','porcentaje_egresos_por_defuncion'}
        def same(k,u,v):
            if u==v:return True
            if k not in floats or not u or not v:return False
            return math.isclose(float(u),float(v),rel_tol=1e-9,abs_tol=1e-10)
        ok=reader1.fieldnames==reader2.fieldnames and len(xx)==len(yy) and all(all(same(k,r[k],s[k]) for k in r) for r,s in zip(xx,yy))
    else: ok=x.read_bytes()==y.read_bytes()
    report.append([name,'OK' if ok else 'DIFERENTE'])
    print(name,report[-1][1])
with (b/'comparacion_corridas.csv').open('w',newline='',encoding='utf-8') as f:
    writer=csv.writer(f);writer.writerow(['resultado','comparacion']);writer.writerows(report)
print('Primera:',a,'\nSegunda:',b)
if not all(row[1]=='OK' for row in report): raise SystemExit('Las corridas difieren; revisar evidencia')
print('Mismos conteos, huellas, balances y resultados del DataMart.')
