# Genera los íconos JB ya entonados para Arcano y Rúnico (assets/apps/arcano/, assets/apps/runico/)
# con el mismo giro de matiz que usaban las maquetas (filtroJB). Así la app no aplica un filtro de
# color por ícono en cada cuadro (rendimiento). Volver a correrlo si cambia algún ícono de assets/apps.
#   python docs/maquetas/iconos_estilo.py
import math, os, pathlib
import numpy as np
from PIL import Image

RAIZ = pathlib.Path(__file__).resolve().parents[2] / 'assets/apps'


def matriz(grados, sat):
    a = math.radians(grados); co, si = math.cos(a), math.sin(a)
    m = np.array([[.213 + co * .787 - si * .213, .715 - co * .715 - si * .715, .072 - co * .072 + si * .928],
                  [.213 - co * .213 + si * .143, .715 + co * .285 + si * .140, .072 - co * .072 - si * .283],
                  [.213 - co * .213 - si * .787, .715 - co * .715 + si * .715, .072 + co * .928 + si * .072]])
    s = np.array([[.213 + .787 * sat, .715 - .715 * sat, .072 - .072 * sat],
                  [.213 - .213 * sat, .715 + .285 * sat, .072 - .072 * sat],
                  [.213 - .213 * sat, .715 - .715 * sat, .072 + .928 * sat]])
    return s @ m


for estilo, (g, s) in {'arcano': (40, 1.1), 'runico': (-28, .95)}.items():
    (RAIZ / estilo).mkdir(exist_ok=True)
    M = matriz(g, s)
    for f in os.listdir(RAIZ):
        if not f.endswith('.png'):
            continue
        im = np.asarray(Image.open(RAIZ / f).convert('RGBA')).astype(np.float32) / 255
        rgb = im[..., :3] @ M.T
        out = np.concatenate([np.clip(rgb, 0, 1), im[..., 3:]], axis=-1)
        Image.fromarray((out * 255 + .5).astype(np.uint8)).save(RAIZ / estilo / f)
    print('ok', estilo)
