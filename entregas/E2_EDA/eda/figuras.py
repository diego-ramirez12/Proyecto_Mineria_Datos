from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from scipy.stats import kurtosis, skew, trim_mean

BASE = Path(__file__).resolve().parent
IMAGENES = BASE.parent / "img"
IMAGENES.mkdir(exist_ok=True)
colores = {"Defunciones": "#324d72", "Egresos": "#be5929"}
estilos = {"Defunciones": "-", "Egresos": "--"}


def guardar(figura, nombre):
    figura.tight_layout()
    figura.savefig(IMAGENES / nombre, dpi=175, bbox_inches="tight")
    plt.close(figura)


def describir(x):
    media = x.mean()
    mediana = np.median(x)
    q1, q3, p90, p99 = np.percentile(x, [25, 75, 90, 99])
    valores, frecuencias = np.unique(x, return_counts=True)
    return dict(n=len(x), suma=x.sum(), minimo=x.min(), maximo=x.max(),
                rango=np.ptp(x), media=media, mediana=mediana,
                moda=valores[frecuencias.argmax()], media_recortada=trim_mean(x, 0.1),
                q1=q1, q3=q3, p90=p90, p99=p99, iqr=q3-q1,
                varianza=x.var(), de=x.std(), mad=np.median(abs(x-mediana)),
                cv=x.std()/media, asimetria=skew(x), exceso_curtosis=kurtosis(x))


frecuencias = pd.read_csv(BASE / "frecuencias.csv")
anual = pd.read_csv(BASE / "anual.csv")
estructura = pd.read_csv(BASE / "estructura.csv")
diversidad = pd.read_csv(BASE / "diversidad.csv").set_index("fuente")
assert not frecuencias.duplicated(["fuente", "valor"]).any()
assert (frecuencias.frecuencia > 0).all() and (frecuencias.valor >= 0).all()
fig, ax = plt.subplots(figsize=(7, 4.6))
resumen = []
for fuente, datos in frecuencias.groupby("fuente"):
    datos = datos.sort_values("valor")
    x = np.repeat(datos.valor.to_numpy(), datos.frecuencia.to_numpy())
    medidas = describir(x)
    medidas["fuente"] = fuente
    resumen.append(medidas)
    if fuente == "Estancia":
        assert len(x) == diversidad.loc["Egresos", "total"]
        cortes = [-1, 0, 1, 2, 3, 7, 30, 365, np.inf]
        etiquetas = ["0", "1", "2", "3", "4–7", "8–30", "31–365", ">365"]
        porcentajes = np.histogram(x, bins=np.array(cortes)+0.5)[0] / len(x) * 100
        f, a = plt.subplots(figsize=(7.4, 3.8))
        a.bar(etiquetas, porcentajes, color="#32656c")
        a.set(xlabel="Días registrados por egreso (intervalos)", ylabel="Egresos (%)",
              title="Uno y dos días concentran la mayoría de los egresos")
        for i, valor in enumerate(porcentajes):
            a.text(i, valor+0.5, f"{valor:.2f}", ha="center", fontsize=9)
        a.set_ylim(0, max(porcentajes)*1.15)
        guardar(f, "eda_estancia.png")
        print("Estancias superiores a 365 días:", (x > 365).sum())
        continue
    serie = anual[anual.fuente == fuente]
    grupo = estructura[estructura.fuente == fuente]
    assert len(x) == serie.unidades.sum()
    assert x.sum() == serie.eventos.sum() == grupo.total.sum()
    assert (x == 0).sum() == serie.ceros.sum()
    assert np.isclose(diversidad.loc[fuente, "bits"]/np.log2(diversidad.loc[fuente, "k"]),
                      diversidad.loc[fuente, "entropia"], atol=1e-5)
    u = np.arange(len(x)+1)/len(x)
    y = np.r_[0, x.cumsum()/x.sum()]
    medidas["gini"] = 1-np.sum((y[1:]+y[:-1])*np.diff(u))
    medidas["cuota_top10"] = 1-np.interp(0.9, u, y)
    ax.plot(100*u, 100*y, estilos[fuente], color=colores[fuente], lw=2,
            label=f"{fuente} (Gini {medidas['gini']:.3f})")
ax.plot([0,100], [0,100], ":", color="0.4", label="Igualdad")
ax.set(xlabel="Municipios-año acumulados (%)", ylabel="Eventos de la muestra acumulados (%)",
       title="Los egresos se concentran más que las defunciones", xlim=(0,100), ylim=(0,100))
ax.legend(frameon=False)
guardar(fig, "eda_lorenz.png")
tabla = pd.DataFrame(resumen).set_index("fuente")
tabla.to_csv(BASE / "descriptivos.csv", float_format="%.6f")
print(tabla.round(3).T.to_string())

fig, ax = plt.subplots(figsize=(7,4))
for fuente, grupo in estructura.groupby("fuente"):
    ax.plot(grupo.cuartil, 100*grupo.principal/grupo.total, estilos[fuente],
            marker="o", color=colores[fuente],
            label="I21 · defunciones" if fuente=="Defunciones" else "O80 · egresos")
ax.set(xticks=[1,2,3,4], xlabel="Cuartil municipal de población de 65 años o más (1 = menor)",
       ylabel="Categoría principal en su fuente (%)", ylim=(0,25),
       title="I21 aumenta y O80 disminuye entre cuartiles")
ax.legend(frameon=False)
guardar(fig,"eda_estructura.png")
