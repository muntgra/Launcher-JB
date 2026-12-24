# =====================================================================================
#  Maquetas de Launcher JB  (concepto: la app todavía NO existe)
# -------------------------------------------------------------------------------------
#  Genera todas las imágenes de la página (docs/*.png y docs/*.gif) dibujando cada
#  pantalla en HTML/CSS/SVG y fotografiándola con Chrome (Playwright). Datos inventados.
#
#  · ESTILOS: «circuito» (cibernético), «arcano» (círculos mágicos, grimorio) y «runico»
#    (runas nórdicas, aurora). Cada estilo tiene variante clara y oscura: paleta,
#    tipografías, fondo (animado), marco de íconos y tinte de los íconos JB.
#  · Los fondos son SVG con animaciones CSS. Para las fotos fijas se congelan en un
#    instante; para los GIF se recorre un ciclo de L milisegundos (todo es periódico).
#
#    python maquetas.py              → todas las imágenes
#    python maquetas.py estilos gifs → solo esas (ver TRABAJOS al final)
# =====================================================================================
import sys, pathlib, asyncio, math, random, subprocess, tempfile, shutil
from playwright.async_api import async_playwright

D = (pathlib.Path(__file__).parent / 'recursos').resolve()
SALIDA = pathlib.Path(__file__).parent.parent.resolve()  # docs/
F = lambda n: (D / n).as_uri()
L = 6000  # duración de un ciclo de animación (ms); todas las animaciones lo dividen
HORA, DIA, FECHA, FECHA_CORTA = '9:40', 'Miércoles', '23 de diciembre', 'mié, 23 de dic'
CFG = {'reloj': 'digital', 'formato': 24, 'dock': True, 'busqueda': False, 'fila': False}  # partes del inicio (valores por defecto)
VAR = {}  # variante de fondo elegida por estilo (p. ej. {'arcano': 'dos'}); vacío = la predeterminada del estilo y tema
# Runas con sentido (protogermánico reconstruido, escrito en futhark antiguo):
RUNAS_DIA = 'ᛞᚨᚷᚨᛉ᛫ᛊᛟᚹᛁᛚᛟ᛫'    # dagaz «día» · sōwilō «sol»   (modo claro)
RUNAS_NOCHE = 'ᚾᚨᚺᛏᛊ᛫ᛗᛖᚾᛟ᛫'    # nahts «noche» · mēnô «luna»  (modo oscuro)

G = {
 'tel': '<path d="M7 4h3l2 5-2.5 1.5a11 11 0 0 0 4 4L15 12l5 2v3a2 2 0 0 1-2 2A15 15 0 0 1 5 6a2 2 0 0 1 2-2z"/>',
 'msg': '<path d="M4 5h16a1 1 0 0 1 1 1v10a1 1 0 0 1-1 1H9l-5 4V6a1 1 0 0 1 1-1z"/>',
 'cam': '<path d="M4 8h3l2-3h6l2 3h3a1 1 0 0 1 1 1v9a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1V9a1 1 0 0 1 1-1z"/><circle cx="12" cy="13" r="3.6" fill="BG"/>',
 'img': '<rect x="3" y="5" width="18" height="14" rx="2"/><path d="M5 17l5-6 4 4 2-2 3 4z" fill="BG"/><circle cx="16" cy="9" r="1.6" fill="BG"/>',
 'web': '<circle cx="12" cy="12" r="9"/><path d="M3 12h18M12 3c3 3 3 15 0 18M12 3c-3 3-3 15 0 18" stroke="BG" stroke-width="1.4" fill="none"/>',
 'map': '<path d="M12 2a7 7 0 0 1 7 7c0 5-7 13-7 13S5 14 5 9a7 7 0 0 1 7-7z"/><circle cx="12" cy="9" r="2.6" fill="BG"/>',
 'bank': '<path d="M12 3l9 5H3zM5 10h2v7H5zM11 10h2v7h-2zM17 10h2v7h-2zM3 19h18v2H3z"/>',
 'gear': '<path d="M12 8a4 4 0 1 0 0 8 4 4 0 0 0 0-8zm8.5 5.4l-2 .4-.6 1.5 1.2 1.7-1.6 1.6-1.7-1.2-1.5.6-.4 2h-2.3l-.4-2-1.5-.6-1.7 1.2-1.6-1.6 1.2-1.7-.6-1.5-2-.4v-2.3l2-.4.6-1.5-1.2-1.7 1.6-1.6 1.7 1.2 1.5-.6.4-2h2.3l.4 2 1.5.6 1.7-1.2 1.6 1.6-1.2 1.7.6 1.5 2 .4z"/>',
 'mail': '<rect x="3" y="5" width="18" height="14" rx="2"/><path d="M4 7l8 6 8-6" stroke="BG" stroke-width="1.6" fill="none"/>',
 'clock': '<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2" stroke="BG" stroke-width="1.8" fill="none" stroke-linecap="round"/>',
 'calc': '<rect x="5" y="3" width="14" height="18" rx="2"/><rect x="7.5" y="5.5" width="9" height="3.5" rx="1" fill="BG"/><g fill="BG"><circle cx="9" cy="12.5" r="1.1"/><circle cx="12" cy="12.5" r="1.1"/><circle cx="15" cy="12.5" r="1.1"/><circle cx="9" cy="16.5" r="1.1"/><circle cx="12" cy="16.5" r="1.1"/><circle cx="15" cy="16.5" r="1.1"/></g>',
 'folder': '<path d="M3 6a1 1 0 0 1 1-1h5l2 2h9a1 1 0 0 1 1 1v10a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1z"/>',
 'play': '<rect x="3" y="5" width="18" height="14" rx="3"/><path d="M10 9l5 3-5 3z" fill="BG"/>',
 'note': '<rect x="5" y="3" width="14" height="18" rx="2"/><path d="M8 8h8M8 12h8M8 16h5" stroke="BG" stroke-width="1.5"/>',
 'game': '<path d="M7 8h10a5 5 0 0 1 4.8 6.3l-.6 2.2a2 2 0 0 1-3.5.7L16 15H8l-1.7 2.2a2 2 0 0 1-3.5-.7l-.6-2.2A5 5 0 0 1 7 8z"/><path d="M8 10v4M6 12h4" stroke="BG" stroke-width="1.5"/><circle cx="16" cy="11" r="1" fill="BG"/><circle cx="18" cy="13" r="1" fill="BG"/>',
 'wifi': '<path d="M12 18.5a1.6 1.6 0 1 1 0 .01zM5 11a10 10 0 0 1 14 0l-1.5 1.5a8 8 0 0 0-11 0zM8 14a6 6 0 0 1 8 0l-1.5 1.5a4 4 0 0 0-5 0z"/>',
 'bolt': '<path d="M13 2L5 13h6l-1 9 8-11h-6z"/>',
 'pin': '<path d="M12 2a7 7 0 0 1 7 7c0 5-7 13-7 13S5 14 5 9a7 7 0 0 1 7-7z"/>',
 'search': '<circle cx="11" cy="11" r="6.5" fill="none" stroke="currentColor" stroke-width="2"/><path d="M16 16l4.5 4.5" stroke="currentColor" stroke-width="2.2" stroke-linecap="round"/>',
 'plus': '<path d="M12 5v14M5 12h14" stroke="currentColor" stroke-width="2.2" stroke-linecap="round"/>',
 'next': '<path d="M6 6l8 6-8 6zM16 6h2v12h-2z"/>',
 'pause': '<rect x="6" y="5" width="4" height="14" rx="1"/><rect x="14" y="5" width="4" height="14" rx="1"/>',
 'prev': '<path d="M18 6l-8 6 8 6zM6 6h2v12H6z"/>',
 'chev': '<path d="M9 6l6 6-6 6" stroke="currentColor" stroke-width="2.2" fill="none" stroke-linecap="round" stroke-linejoin="round"/>',
 'sun': '<circle cx="12" cy="12" r="4.5"/><g stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M12 2v2M12 20v2M2 12h2M20 12h2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4"/></g>',
 'moon': '<path d="M20 14.5A8.5 8.5 0 0 1 9.5 4a8.5 8.5 0 1 0 10.5 10.5z"/>',
 'auto': '<circle cx="12" cy="12" r="8.5" fill="none" stroke="currentColor" stroke-width="2"/><path d="M12 3.5a8.5 8.5 0 0 1 0 17z"/>',
 'lock': '<rect x="5" y="10" width="14" height="11" rx="2"/><path d="M8 10V7a4 4 0 0 1 8 0v3" stroke="currentColor" stroke-width="2" fill="none"/>',
 'cal': '<rect x="3" y="5" width="18" height="16" rx="2"/><path d="M3 9h18" stroke="BG" stroke-width="1.6"/><path d="M8 3v4M16 3v4" stroke="currentColor" stroke-width="2" stroke-linecap="round"/>',
 'wrench': '<path d="M14.5 3a5 5 0 0 0-4.7 6.7L3 16.5 5.5 19l6.8-6.8A5 5 0 0 0 19 7.5l-3 3-2.5-2.5 3-3a5 5 0 0 0-2-2z"/>',
 'cash': '<rect x="2" y="6" width="20" height="12" rx="2"/><circle cx="12" cy="12" r="3" fill="BG"/>',
 'doc': '<path d="M6 2h8l5 5v14a1 1 0 0 1-1 1H6a1 1 0 0 1-1-1V3a1 1 0 0 1 1-1z"/><path d="M8 12h8M8 16h6" stroke="BG" stroke-width="1.5"/>',
 'tienda': '<path d="M5 8h14l-1 12a1 1 0 0 1-1 1H7a1 1 0 0 1-1-1z"/><path d="M9 10V7a3 3 0 0 1 6 0v3" stroke="currentColor" stroke-width="1.8" fill="none"/><path d="M10.5 13v5l4-2.5z" fill="BG"/>',
 'pago': '<path d="M3 7a2 2 0 0 1 2-2h12a2 2 0 0 1 2 2v1H5v0z" opacity=".6"/><rect x="3" y="8" width="18" height="12" rx="2"/><path d="M7 14.2l2.2-1.7 2 1.3 2-1.3 2.2 1.7" stroke="BG" stroke-width="1.6" fill="none" stroke-linecap="round"/>',
 'mic': '<rect x="9" y="3" width="6" height="11" rx="3"/><path d="M6 11a6 6 0 0 0 12 0M12 17v4" stroke="currentColor" stroke-width="1.8" fill="none" stroke-linecap="round"/>',
 'lente': '<path d="M4 9V6a2 2 0 0 1 2-2h3M15 4h3a2 2 0 0 1 2 2v3M20 15v3a2 2 0 0 1-2 2h-3M9 20H6a2 2 0 0 1-2-2v-3" stroke="currentColor" stroke-width="1.9" fill="none" stroke-linecap="round"/><circle cx="12" cy="12" r="3.4"/>',
 'alarma': '<circle cx="12" cy="13" r="7" fill="none" stroke="currentColor" stroke-width="2"/><path d="M12 9.5V13l2.3 1.5M4 5l3-2.5M20 5l-3-2.5" stroke="currentColor" stroke-width="2" fill="none" stroke-linecap="round"/>',
 'nube': '<circle cx="9" cy="9" r="3.5" opacity=".9"/><path d="M8 19a4 4 0 0 1-.4-8 5 5 0 0 1 9.6 1.4A3.3 3.3 0 0 1 17 19z" fill="currentColor" opacity=".75"/>',
 'gota': '<path d="M12 3s6 6.5 6 11a6 6 0 0 1-12 0c0-4.5 6-11 6-11z"/>',
 'viento': '<path d="M3 9h11a3 3 0 1 0-3-3M3 14h15a3 3 0 1 1-3 3" stroke="currentColor" stroke-width="1.9" fill="none" stroke-linecap="round"/>',
}


def svg(n, size=24, color='currentColor', bg='#000'):
    return f'<svg viewBox="0 0 24 24" width="{size}" height="{size}" fill="{color}" style="color:{color};flex:none">{G[n].replace("BG", bg)}</svg>'

JB = {'serie': ('Serie JB', 'logo.png'), 'trabajo': ('Trabajo', 'trabajo.png'), 'gastos': ('Gastos', 'gastos.png'),
      'presupuestos': ('Presupuestos', 'presupuestos.png'), 'calendario': ('Calendario', 'calendario.png'),
      'musica': ('Música JB', 'musica.svg'), 'resenas': ('Reseñas JB', 'resenas.png'), 'launcher': ('Launcher JB', 'launcher.svg')}

# ------------------------------------------------------------------ estilos y paletas
EST = 'circuito'   # estilo activo mientras se arma cada pantalla
NOMBRE_EST = {'circuito': 'Circuito', 'arcano': 'Arcano', 'runico': 'Rúnico'}
DESC_EST = {'circuito': 'cibernético · trazas y pulsos de luz', 'arcano': 'círculos mágicos · grimorio',
            'runico': 'runas nórdicas · aurora y nieve'}

PAL = {
 ('circuito', True): dict(bg='#09090B', card='rgba(24,24,27,.66)', cardS='#131315', borde='rgba(255,255,255,.08)', fuerte='#FAFAFA',
     suave='#D4D4D8', tenue='#A1A1AA', azul='#60A5FA', sobreAzul='#fff', azulF='rgba(59,130,246,.16)', verde='#34D399', rojo='#F87171',
     ambar='#FBBF24', ico1='#2c2c33', ico2='#0b0b0e', glifo='#E4E4E7', icoBorde='rgba(255,255,255,.09)', brillo='rgba(59,130,246,.22)',
     filtroJB='none', fReloj="Inter", pReloj=300, fTit='Inter'),
 ('circuito', False): dict(bg='#F4F4F5', card='rgba(255,255,255,.72)', cardS='#FFFFFF', borde='rgba(24,24,27,.08)', fuerte='#18181B',
     suave='#3F3F46', tenue='#71717A', azul='#2563EB', sobreAzul='#fff', azulF='#E0EAFF', verde='#047857', rojo='#B91C1C',
     ambar='#B45309', ico1='#FFFFFF', ico2='#E4E4E7', glifo='#2563EB', icoBorde='rgba(24,24,27,.07)', brillo='',
     filtroJB='none', fReloj="Inter", pReloj=300, fTit='Inter'),
 ('arcano', True): dict(bg='#0c0816', card='rgba(28,18,48,.62)', cardS='#170f28', borde='rgba(224,184,79,.20)', fuerte='#F6EDDA',
     suave='#E4D5B7', tenue='#A99CBB', azul='#E3BC57', sobreAzul='#1a1020', azulF='rgba(227,188,87,.13)', verde='#86EFAC', rojo='#FCA5A5',
     ambar='#F5A65B', ico1='#2c1b4a', ico2='#0d0818', glifo='#EBC865', icoBorde='rgba(227,188,87,.45)', brillo='rgba(139,92,246,.30)',
     filtroJB='hue-rotate(40deg) saturate(1.1)', fReloj="Cormorant", pReloj=500, fTit='Cinzel'),
 ('arcano', False): dict(bg='#F3EAD7', card='rgba(255,250,239,.74)', cardS='#FBF6EA', borde='rgba(120,80,30,.18)', fuerte='#2B1D10',
     suave='#4A3622', tenue='#8A7358', azul='#8B5A1C', sobreAzul='#FFF8EA', azulF='#F1E1BF', verde='#2F6B3F', rojo='#9B2C2C',
     ambar='#A35A12', ico1='#FFF9EC', ico2='#E9DABB', glifo='#7A4E17', icoBorde='rgba(139,90,28,.35)', brillo='',
     filtroJB='hue-rotate(40deg) saturate(1.1)', fReloj="Cormorant", pReloj=500, fTit='Cinzel'),
 ('runico', True): dict(bg='#061014', card='rgba(11,26,32,.62)', cardS='#0c1a20', borde='rgba(125,211,252,.15)', fuerte='#ECF7FA',
     suave='#CFE3EA', tenue='#8FA9B3', azul='#5EEAD4', sobreAzul='#04201c', azulF='rgba(94,234,212,.12)', verde='#86EFAC', rojo='#FCA5A5',
     ambar='#FCD34D', ico1='#1d2c33', ico2='#061014', glifo='#99F6E4', icoBorde='rgba(94,234,212,.35)', brillo='rgba(45,212,191,.20)',
     filtroJB='hue-rotate(-28deg) saturate(.95)', fReloj="Cinzel", pReloj=400, fTit='Cinzel'),
 ('runico', False): dict(bg='#EEF4F6', card='rgba(255,255,255,.72)', cardS='#F8FBFC', borde='rgba(30,64,80,.12)', fuerte='#0F2530',
     suave='#28424E', tenue='#5E7782', azul='#1F6F8B', sobreAzul='#fff', azulF='#DCEEF3', verde='#2F6B3F', rojo='#9B2C2C',
     ambar='#A16207', ico1='#FFFFFF', ico2='#D6E5EA', glifo='#1F6F8B', icoBorde='rgba(31,111,139,.25)', brillo='',
     filtroJB='hue-rotate(-28deg) saturate(.95)', fReloj="Cinzel", pReloj=400, fTit='Cinzel'),
}
def T(oscuro): return PAL[(EST, oscuro)]

FUTHARK = 'ᚠᚢᚦᚨᚱᚲᚷᚹᚺᚾᛁᛃᛇᛈᛉᛊᛏᛒᛖᛗᛚᛜᛞᛟ'   # las 24 runas del futhark antiguo, en orden
_uid = [0]
def uid(p='i'):
    _uid[0] += 1; return f'{p}{_uid[0]}'

# ------------------------------------------------------------------ fondos animados
def particulas(n, color, sube, semilla, rmin=.8, rmax=2.2, op=.8, ancho=412, alto=915):
    """Polvo dorado que sube (arcano) o nieve que cae (rúnico). Cada partícula recorre la pantalla en L o L/2."""
    rnd = random.Random(semilla); out = []
    for _ in range(n):
        x = rnd.uniform(0, ancho); r = rnd.uniform(rmin, rmax); dur = L / rnd.choice([1, 2]); delay = -rnd.uniform(0, dur)
        deriva = rnd.uniform(-30, 30)
        out.append(f'<circle cx="{x:.1f}" cy="0" r="{r:.1f}" fill="{color}" class="{"sube" if sube else "cae"}" '
                   f'style="--dx:{deriva:.0f}px;--alto:{alto}px;animation-duration:{dur:.0f}ms;animation-delay:{delay:.0f}ms;opacity:{op}"/>')
    return ''.join(out)

def circulo_magico(cx, cy, r, linea, oro, palabras='IGNIS · AQUA · TERRA · AER · LUX · UMBRA · ', k=4, grosor=1.2, op=1, puntas=7):
    """Círculo mágico europeo: anillos, texto latino que gira, heptagrama y hexagrama en sentidos opuestos.
    Las rotaciones son periódicas en L: el texto se repite k veces (gira 360/k), el heptagrama gira 360/7."""
    pid = uid('cm'); rt = r * .86
    circ = 2 * math.pi * rt
    texto = (palabras * k).strip()
    def estrella(n, salto, rr):
        pts = [(cx + rr * math.sin(2 * math.pi * i * salto / n), cy - rr * math.cos(2 * math.pi * i * salto / n)) for i in range(n + 1)]
        return 'M' + 'L'.join(f'{x:.1f} {y:.1f}' for x, y in pts) + 'Z'
    ticks = ''.join(f'<line x1="{cx}" y1="{cy - r*.62:.1f}" x2="{cx}" y2="{cy - r*.56:.1f}" transform="rotate({i*30} {cx} {cy})"/>' for i in range(12))
    salto = {5: 2, 7: 3, 8: 3, 9: 4}[puntas]
    orbes = ''.join(f'<circle cx="{cx + r*.79*math.sin(math.radians(i*360/puntas)):.1f}" cy="{cy - r*.79*math.cos(math.radians(i*360/puntas)):.1f}" r="{r*.045:.1f}"/>' for i in range(puntas))
    return f'''<g fill="none" stroke="{linea}" stroke-width="{grosor}" opacity="{op}">
      <circle cx="{cx}" cy="{cy}" r="{r}"/><circle cx="{cx}" cy="{cy}" r="{r*.93:.1f}" stroke-width="{grosor*.6}"/>
      <circle cx="{cx}" cy="{cy}" r="{r*.79:.1f}"/>
      <g class="gira" style="--giro:{360/k:.3f}deg;transform-origin:{cx}px {cy}px">
        <path id="{pid}" d="M{cx - rt:.1f} {cy} a{rt:.1f} {rt:.1f} 0 1 1 {2*rt:.1f} 0 a{rt:.1f} {rt:.1f} 0 1 1 {-2*rt:.1f} 0" stroke="none"/>
        <text fill="{oro}" stroke="none" style="font:600 {r*.085:.1f}px Cinzel;letter-spacing:.1em"><textPath href="#{pid}" textLength="{circ - 4:.1f}" lengthAdjust="spacing">{texto}</textPath></text>
      </g>
      <g class="gira" style="--giro:{-360/puntas:.3f}deg;transform-origin:{cx}px {cy}px"><path d="{estrella(puntas, salto, r*.79)}" stroke="{oro}"/>
        <g fill="{oro}" stroke="none">{orbes}</g></g>
      <g class="gira" style="--giro:30deg;transform-origin:{cx}px {cy}px">{ticks}<circle cx="{cx}" cy="{cy}" r="{r*.5:.1f}"/></g>
      <g class="gira" style="--giro:{-360/6:.3f}deg;transform-origin:{cx}px {cy}px"><path d="{estrella(6, 1, r*.47)[:-1]}Z" stroke-width="{grosor*.8}"/>
        <path d="{estrella(3, 1, r*.47)}"/><path d="{estrella(3, 1, r*.47)}" transform="rotate(60 {cx} {cy})"/></g>
      <circle cx="{cx}" cy="{cy}" r="{r*.16:.1f}" stroke="{oro}"/><circle cx="{cx}" cy="{cy}" r="{r*.06:.1f}" fill="{oro}" stroke="none" class="late"/>
    </g>'''

def anillo_runas(cx, cy, r, color, brillo, tam=22, op=1):
    """Anillo de las 24 runas talladas. Una ola de luz recorre las runas (cada una se enciende con desfase L/24)
    y el anillo gira una runa (15°) por ciclo, así el GIF empalma sin salto."""
    runas = ''.join(
        f'<text x="{cx}" y="{cy - r}" text-anchor="middle" dominant-baseline="middle" transform="rotate({i*15} {cx} {cy})" '
        f'class="runa" style="animation-delay:{-(24 - i) * L / 24:.0f}ms;font:{tam}px Runic;fill:{color}">{c}</text>' for i, c in enumerate(FUTHARK))
    return f'''<g opacity="{op}" style="filter:drop-shadow(0 0 6px {brillo})">
      <circle cx="{cx}" cy="{cy}" r="{r + tam*.9:.1f}" fill="none" stroke="{color}" stroke-width="1" opacity=".55"/>
      <circle cx="{cx}" cy="{cy}" r="{r - tam*.9:.1f}" fill="none" stroke="{color}" stroke-width="1" opacity=".55"/>
      <g class="gira" style="--giro:15deg;transform-origin:{cx}px {cy}px">{runas}</g></g>'''

def circulo_alquimico(cx, cy, r, tinta, acento, pagina=1, grosor=1.2, op=1):
    """Círculo alquímico (Arcano claro): lema SOLVE · ET · COAGULA que gira, cuadrado de la materia,
    los cuatro elementos en sus puntos cardinales (fuego △, aire △ con barra, agua ▽, tierra ▽ con barra),
    siete planetas que orbitan y, en el centro, luna, sol o estrella según la página del launcher."""
    pid = uid('ca'); rt = r * .86; circ = 2 * math.pi * rt
    def tri(x, y, s, arriba, barra):
        h = s * .87; d = -1 if arriba else 1
        p = f'M{x:.1f} {y - d*h*.6:.1f} L{x - s/2:.1f} {y + d*h*.4:.1f} L{x + s/2:.1f} {y + d*h*.4:.1f}Z'
        b = f'<line x1="{x - s*.32:.1f}" y1="{y:.1f}" x2="{x + s*.32:.1f}" y2="{y:.1f}"/>' if barra else ''
        return f'<path d="{p}"/>{b}'
    s_ = r * .16; rr = r * .6
    elementos = tri(cx, cy - rr, s_, True, False) + tri(cx + rr, cy, s_, True, True) + tri(cx, cy + rr, s_, False, False) + tri(cx - rr, cy, s_, False, True)
    planetas = ''.join(f'<circle cx="{cx + r*.4*math.sin(math.radians(i*360/7)):.1f}" cy="{cy - r*.4*math.cos(math.radians(i*360/7)):.1f}" r="{r*(.03 if i % 2 else .045):.1f}" fill="{acento}" stroke="none"/>' for i in range(7))
    if pagina == 0:   # luna creciente
        centro = f'<path d="M{cx + r*.06:.1f} {cy - r*.15:.1f} a{r*.15:.1f} {r*.15:.1f} 0 1 0 0 {r*.3:.1f} a{r*.11:.1f} {r*.13:.1f} 0 1 1 0 {-r*.3:.1f}Z" fill="{acento}" stroke="none"/>'
    elif pagina == 2: # estrella de ocho rayos
        centro = ''.join(f'<line x1="{cx}" y1="{cy}" x2="{cx + r*(.16 if i % 2 == 0 else .09)*math.sin(math.radians(i*45)):.1f}" y2="{cy - r*(.16 if i % 2 == 0 else .09)*math.cos(math.radians(i*45)):.1f}" stroke="{acento}" stroke-width="{grosor*1.6}"/>' for i in range(8))
    else:             # sol: círculo con punto
        centro = f'<circle cx="{cx}" cy="{cy}" r="{r*.13:.1f}" stroke="{acento}"/><circle cx="{cx}" cy="{cy}" r="{r*.035:.1f}" fill="{acento}" stroke="none"/>'
    return f'''<g fill="none" stroke="{tinta}" stroke-width="{grosor}" opacity="{op}">
      <circle cx="{cx}" cy="{cy}" r="{r}"/><circle cx="{cx}" cy="{cy}" r="{r*.95:.1f}" stroke-width="{grosor*.5}"/><circle cx="{cx}" cy="{cy}" r="{r*.77:.1f}"/>
      <g class="gira" style="--giro:{360/4:.3f}deg;transform-origin:{cx}px {cy}px">
        <path id="{pid}" d="M{cx - rt:.1f} {cy} a{rt:.1f} {rt:.1f} 0 1 1 {2*rt:.1f} 0 a{rt:.1f} {rt:.1f} 0 1 1 {-2*rt:.1f} 0" stroke="none"/>
        <text fill="{acento}" stroke="none" style="font:600 {r*.08:.1f}px Cinzel;letter-spacing:.14em"><textPath href="#{pid}" textLength="{circ - 4:.1f}" lengthAdjust="spacing">{('SOLVE · ET · COAGULA · ' * 4).strip()}</textPath></text></g>
      <g class="gira" style="--giro:-90deg;transform-origin:{cx}px {cy}px"><rect x="{cx - r*.545:.1f}" y="{cy - r*.545:.1f}" width="{r*1.09:.1f}" height="{r*1.09:.1f}" stroke="{acento}"/></g>
      <circle cx="{cx}" cy="{cy}" r="{r*.69:.1f}" stroke-width="{grosor*.6}" stroke-dasharray="2 5"/>
      <g stroke="{acento}" stroke-width="{grosor*1.3}" stroke-linejoin="round">{elementos}</g>
      <circle cx="{cx}" cy="{cy}" r="{r*.4:.1f}" stroke-width="{grosor*.7}"/>
      <g class="gira" style="--giro:{360/7:.3f}deg;transform-origin:{cx}px {cy}px">{planetas}</g>
      <circle cx="{cx}" cy="{cy}" r="{r*.24:.1f}"/>{centro}
    </g>'''

def anillo_palabras(cx, cy, r, color, brillo, texto, tam=22, op=1):
    """Anillo rúnico CON SENTIDO: palabras en protogermánico escritas en futhark antiguo (RUNAS_DIA o
    RUNAS_NOCHE, repetidas para llenar el círculo). Cada runa ocupa un lugar fijo; una ola de luz las
    recorre y el anillo gira un lugar por ciclo, así el GIF empalma sin salto."""
    vueltas = max(1, round(26 / len(texto)))
    glifos = texto * vueltas; n = len(glifos); paso = 360 / n
    runas = ''.join(
        f'<text x="{cx}" y="{cy - r}" text-anchor="middle" dominant-baseline="middle" transform="rotate({i*paso:.3f} {cx} {cy})" '
        f'class="runa" style="animation-delay:{-(n - i) * L / n:.0f}ms;font:{tam*(.7 if c == "᛫" else 1):.0f}px Runic;fill:{color}">{c}</text>' for i, c in enumerate(glifos))
    return f'''<g opacity="{op}" style="filter:drop-shadow(0 0 6px {brillo})">
      <circle cx="{cx}" cy="{cy}" r="{r + tam*.9:.1f}" fill="none" stroke="{color}" stroke-width="1" opacity=".55"/>
      <circle cx="{cx}" cy="{cy}" r="{r - tam*.9:.1f}" fill="none" stroke="{color}" stroke-width="1" opacity=".55"/>
      <g class="gira" style="--giro:{paso:.3f}deg;transform-origin:{cx}px {cy}px">{runas}</g></g>'''

def fondo(t, oscuro, ajuste='none', simple=False, pagina=1):
    """Fondo animado del estilo activo (ocupa todo su contenedor). simple=True: sin círculos ni anillo de runas."""
    if EST == 'arcano':
        base = ("radial-gradient(90% 55% at 80% 18%, rgba(124,58,237,.45), transparent 62%),"
                "radial-gradient(80% 50% at 10% 92%, rgba(190,24,93,.20), transparent 65%),"
                "linear-gradient(180deg,#120a22,#07040e)") if oscuro else (
                "radial-gradient(90% 55% at 80% 15%, rgba(214,170,90,.35), transparent 60%),"
                "radial-gradient(120% 90% at 50% 50%, transparent 55%, rgba(120,80,30,.22)),"
                "linear-gradient(180deg,#F7F0E0,#EADCC0)")
        linea = 'rgba(196,181,253,.55)' if oscuro else 'rgba(110,70,25,.45)'
        oro = '#E9C46A' if oscuro else '#8B5A1C'
        polvo = particulas(34, '#F5D27A' if oscuro else '#B07A2A', True, 7, op=.85 if oscuro else .55)
        lineas_libro = '' if oscuro else ''.join(f'<line x1="40" x2="372" y1="{y}" y2="{y}" stroke="rgba(110,70,25,.07)"/>' for y in range(560, 900, 22))
        var = VAR.get('arcano') or ('mayor' if oscuro else 'alquimico')
        puntas = {0: 5, 1: 7, 2: 8}[pagina]   # al deslizar entre pantallas cambia la estrella del círculo
        reloj_es_circulo = CFG['reloj'] == 'agujas' and pagina == 1   # con agujas, el reloj ES el círculo: no se dibuja otro detrás
        if simple or (reloj_es_circulo and var != 'dos'): dibujo = ''
        elif var == 'dos':   # la primera versión: dos círculos, arriba a la derecha y abajo a la izquierda
            dibujo = circulo_magico(318, 205, 170, linea, oro, op=.9) + circulo_magico(70, 790, 120, linea, oro, k=3, op=.6)
        elif var == 'alquimico':
            dibujo = circulo_alquimico(206, 492, 156, linea, oro, pagina, op=.85)
        else:                # «mayor»: un solo círculo grande en el centro
            dibujo = circulo_magico(206, 492, 160, linea, oro, op=.8, puntas=puntas)
        cuerpo = (f'{lineas_libro}<g style="filter:drop-shadow(0 0 {8 if oscuro else 0}px rgba(233,196,106,.55))">{dibujo}</g>{polvo}')
    elif EST == 'runico':
        base = "linear-gradient(180deg,#04121a 0%,#0a1d26 45%,#081419 100%)" if oscuro else "linear-gradient(180deg,#dbe9f0 0%,#eef4f6 50%,#e4edf1 100%)"
        aur = ['#2DD4BF', '#34D399', '#818CF8'] if oscuro else ['#7DD3FC', '#99F6E4', '#C7D2FE']
        aurora = ''.join(f'<ellipse cx="{x}" cy="{y}" rx="{rx}" ry="{ry}" fill="{c}" opacity="{o}" class="ola" style="animation-delay:{d}ms" filter="url(#bl)"/>'
                         for x, y, rx, ry, c, o, d in [(130, 150, 260, 60, aur[0], .45, 0), (300, 230, 230, 50, aur[1], .35, -2000), (220, 90, 200, 40, aur[2], .3, -4000)])
        montes = ('#0b1a21', '#08141a') if oscuro else ('#c9dbe3', '#b7cdd6')
        runa_c = '#7FF5E3' if oscuro else '#2F7E98'
        nieve = particulas(46, '#ffffff' if oscuro else '#ffffff', False, 11, .7, 2.0, .75 if oscuro else .95)
        cuerpo = (f'<defs><filter id="bl" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="34"/></filter></defs>{aurora}'
                  f'{"" if simple or (CFG["reloj"] == "agujas" and pagina == 1) else (anillo_runas(206, 495, 122, runa_c, "rgba(94,234,212,.8)" if oscuro else "rgba(31,111,139,.35)", 20, .75) if VAR.get("runico") == "futhark" else anillo_palabras(206, 495, 122, runa_c, "rgba(94,234,212,.8)" if oscuro else "rgba(31,111,139,.35)", RUNAS_NOCHE if oscuro else RUNAS_DIA, 21, .8))}'
                  f'<path d="M0 760 L70 690 L120 730 L190 640 L250 715 L300 670 L360 720 L412 680 V915 H0Z" fill="{montes[0]}"/>'
                  f'<path d="M0 820 L90 770 L160 805 L240 750 L320 800 L412 770 V915 H0Z" fill="{montes[1]}"/>'
                  f'{nieve}')
    else:  # circuito
        base = ("radial-gradient(120% 60% at 85% 0%, rgba(59,130,246,.34), transparent 60%),"
                "radial-gradient(90% 50% at 0% 100%, rgba(37,99,235,.22), transparent 65%),"
                "linear-gradient(180deg,#0c0d12,#050507)") if oscuro else (
                "radial-gradient(120% 60% at 85% 0%, rgba(96,165,250,.40), transparent 60%),"
                "radial-gradient(90% 50% at 0% 100%, rgba(147,197,253,.45), transparent 65%),"
                "linear-gradient(180deg,#f8fafc,#e9edf3)")
        col = '#93C5FD' if oscuro else '#2563EB'; pulso = '#BFDBFE' if oscuro else '#1D4ED8'
        caminos = ['M-10 140H120l30 30H260l40-40H430', 'M-10 420H60l40 40H230l30-30H430', 'M330 -10V60l-30 30V250', 'M80 915V780l40-40V610',
                   'M-10 690H150l30-30H300l40 40H430', 'M200 915V840l-30-30', 'M370 915V760l-40-40V560']
        trazos = ''.join(f'<path d="{c}"/>' for c in caminos)
        pulsos = ''.join(f'<path d="{c}" pathLength="100" class="pulso" style="animation-delay:{-i*L/len(caminos):.0f}ms"/>' for i, c in enumerate(caminos))
        nodos = ''.join(f'<circle cx="{x}" cy="{y}" r="3" class="late" style="animation-delay:{-i*700}ms"/>' for i, (x, y) in enumerate(
            [(150, 170), (300, 130), (100, 460), (300, 90), (120, 740), (180, 660), (330, 720), (260, 430)]))
        cuerpo = (f'<g stroke="{col}" stroke-width="1" fill="none" opacity="{.5 if oscuro else .35}">{trazos}</g>'
                  f'<g stroke="{pulso}" stroke-width="2.2" fill="none" stroke-linecap="round" style="filter:drop-shadow(0 0 5px {col})">{pulsos}</g>'
                  f'<g fill="{col}" opacity=".85">{nodos}</g>')
    return (f'<div class="fondo" style="background:{base}"></div>'
            f'<svg class="trazas" viewBox="0 0 412 915" preserveAspectRatio="{ajuste}">{cuerpo}</svg>')

# ------------------------------------------------------------------ piezas comunes
def icono_jb(k, size=56, t=None):
    n, f = JB[k]; filtro = (t or {}).get('filtroJB', 'none')
    return f'<img src="{F(f)}" style="width:{size}px;height:{size}px;border-radius:{size*0.27}px;display:block;flex:none;box-shadow:0 6px 16px rgba(0,0,0,.28);filter:{filtro}">'

def marco_icono(t, oscuro, size):
    """Marco temático para las apps de otros: cambia con el estilo (vidrio, filigrana dorada, piedra con escarcha)."""
    glow = f'radial-gradient(60% 60% at 45% 50%, {t["brillo"]}, transparent 70%),' if t['brillo'] else ''
    extra = ''
    if EST == 'arcano':
        extra = f'box-shadow:inset 0 0 0 {max(2, size*.05):.0f}px {t["bg"]},inset 0 0 0 {max(3, size*.07):.0f}px {t["icoBorde"]},0 6px 16px rgba(0,0,0,{.35 if oscuro else .1});'
    elif EST == 'runico':
        extra = f'box-shadow:inset 0 1px 0 rgba(255,255,255,{.08 if oscuro else .8}),0 0 12px {t["brillo"] or "rgba(0,0,0,0)"},0 6px 16px rgba(0,0,0,{.35 if oscuro else .08});'
    else:
        extra = f'box-shadow:0 6px 16px rgba(0,0,0,{.28 if oscuro else .08});'
    radio = size * (0.5 if EST == 'arcano' else 0.22 if EST == 'runico' else 0.27)
    return f'border-radius:{radio:.0f}px;background:{glow}linear-gradient(135deg,{t["ico1"]},{t["ico2"]});border:1px solid {t["icoBorde"]};{extra}'

def icono_gen(t, oscuro, g, size=56):
    return (f'<div style="width:{size}px;height:{size}px;flex:none;{marco_icono(t, oscuro, size)}display:flex;align-items:center;justify-content:center">'
            f'{svg(g, size*0.46, t["glifo"], t["ico2"])}</div>')

def app(t, oscuro, nombre, k=None, g=None, size=56, punto=False):
    ic = icono_jb(k, size, t) if k else icono_gen(t, oscuro, g, size)
    dot = f'<div style="position:absolute;top:-3px;right:-3px;width:16px;height:16px;border-radius:9px;background:#F59E0B;border:2px solid {t["bg"]};font:700 9px Inter;color:#000;display:flex;align-items:center;justify-content:center">2</div>' if punto else ''
    return (f'<div class="app"><div style="position:relative">{ic}{dot}</div>'
            f'<div class="nom" style="color:{t["fuerte"]}">{nombre}</div></div>')

def barra_estado(t, hora=None):
    hora = HORA if hora is None else hora
    c = t['fuerte']
    return f'''<div class="estado" style="color:{c}"><span>{hora}</span><span style="display:flex;gap:6px;align-items:center">
      {svg('wifi',15,c)}<svg width="16" height="12" viewBox="0 0 16 12"><g fill="{c}"><rect x="0" y="8" width="3" height="4" rx=".6"/><rect x="4.3" y="5.5" width="3" height="6.5" rx=".6"/><rect x="8.6" y="3" width="3" height="9" rx=".6"/><rect x="12.9" y="0" width="3" height="12" rx=".6" opacity=".4"/></g></svg>
      <span style="width:22px;height:11px;border:1.4px solid {c};border-radius:3px;padding:1px;display:inline-block"><span style="display:block;width:62%;height:100%;background:{c};border-radius:1px"></span></span>
      </span></div>'''

def puntos(t, i, n=3, abajo=122):
    return f'<div class="puntos" style="bottom:{abajo}px">' + ''.join(
        f'<span style="width:{18 if j==i else 6}px;background:{t["fuerte"] if j==i else t["tenue"]};opacity:{1 if j==i else .5}"></span>' for j in range(n)) + '</div>'

def navegacion(t, modo='gesto'):
    if modo == 'botones':  # la barra de tres botones (por ejemplo, Xiaomi con un launcher que no es el de fábrica)
        c = t['fuerte']
        return (f'<div style="position:absolute;left:0;right:0;bottom:0;height:46px;display:flex;justify-content:space-around;align-items:center;'
                f'background:{t["card"]};border-top:1px solid {t["borde"]};backdrop-filter:blur(20px)">'
                f'<svg width="18" height="18" viewBox="0 0 24 24"><path d="M17 4L7 12l10 8z" fill="none" stroke="{c}" stroke-width="2" stroke-linejoin="round"/></svg>'
                f'<svg width="18" height="18" viewBox="0 0 24 24"><circle cx="12" cy="12" r="8" fill="none" stroke="{c}" stroke-width="2"/></svg>'
                f'<svg width="18" height="18" viewBox="0 0 24 24"><rect x="5" y="5" width="14" height="14" rx="2" fill="none" stroke="{c}" stroke-width="2"/></svg></div>')
    return f'<div class="gesto" style="background:{t["fuerte"]}"></div>'

def dock(t, oscuro, abajo=30):
    """Las cinco de fácil acceso, en el orden de Javier: WhatsApp · Música JB · Play Store · navegador · Mercado Pago.
    SIN rectángulo detrás: los íconos flotan sobre el fondo. Se pueden cambiar, reordenar o apagar el dock entero.
    En las maquetas, las apps de otros van con glifos genéricos (nunca con su logo)."""
    return (f'<div style="position:absolute;left:18px;right:18px;bottom:{abajo}px;height:58px;display:flex;justify-content:space-around;align-items:center">'
            + icono_gen(t, oscuro, 'msg', 54) + icono_jb('musica', 54, t) + icono_gen(t, oscuro, 'tienda', 54) + icono_gen(t, oscuro, 'web', 54) + icono_gen(t, oscuro, 'pago', 54)
            + '</div>')

def buscador(t, oscuro, abajo=22):
    """La barra de búsqueda de abajo de todo (la de Google, con dictado y Lens). En la app puede ser el widget
    real de Google alojado en el launcher, o una barra propia con el estilo que abre búsqueda, voz y Lens."""
    return (f'<div style="position:absolute;left:16px;right:16px;bottom:{abajo}px;height:50px;border-radius:25px;background:{t["card"]};'
            f'border:1px solid {t["borde"]};backdrop-filter:blur(22px);display:flex;align-items:center;gap:12px;padding:0 8px 0 18px">'
            f'{svg("search",19,t["azul"])}<span style="flex:1;font:500 14.5px Inter;color:{t["tenue"]}">Buscar</span>'
            f'<div style="width:36px;height:36px;border-radius:18px;display:flex;align-items:center;justify-content:center">{svg("mic",19,t["fuerte"],t["card"])}</div>'
            f'<div style="width:36px;height:36px;border-radius:18px;display:flex;align-items:center;justify-content:center">{svg("lente",19,t["fuerte"])}</div></div>')

def esfera(t, oscuro=True, size=300, hora=None):
    """Reloj de agujas del estilo. Los números van SIEMPRE sobre un disco liso propio, por dentro de los
    adornos (círculo mágico, anillo de runas), así ningún efecto los tapa."""
    hora = hora or HORA; hh, mm = [int(x) for x in hora.split(':')]
    c = size / 2; R = size * .5
    ang_h = (hh % 12 + mm / 60) * 30; ang_m = mm * 6
    mano = lambda ang, lar, gro, col: (f'<line x1="{c}" y1="{c}" x2="{c + lar*math.sin(math.radians(ang)):.1f}" y2="{c - lar*math.cos(math.radians(ang)):.1f}" '
                                       f'stroke="{col}" stroke-width="{gro}" stroke-linecap="round"/>')
    disco_r = R * .62
    if EST == 'arcano':
        adorno = circulo_magico(c, c, R * .98, 'rgba(196,181,253,.45)' if oscuro else 'rgba(110,70,25,.4)', t['azul'], 'HORA · TEMPUS · NOX · DIES · ', 3, 1, .75)
        nums = ''.join(f'<text x="{c + disco_r*.8*math.sin(math.radians(i*30)):.1f}" y="{c - disco_r*.8*math.cos(math.radians(i*30)) + R*.035:.1f}" text-anchor="middle" '
                       f'style="font:600 {R*.085:.1f}px Cinzel;fill:{t["azul"]}">{r}</text>' for i, r in enumerate(['XII','I','II','III','IV','V','VI','VII','VIII','IX','X','XI']))
        fondo_disco = 'rgba(14,9,26,.94)' if oscuro else 'rgba(251,246,234,.96)'
        pie = f'<text x="{c}" y="{c + disco_r*.42:.1f}" text-anchor="middle" style="font:italic 500 {R*.085:.1f}px Cormorant;fill:{t["suave"]}">{DIA.lower()} 23</text>'
        col_h, col_m = t['fuerte'], t['azul']
    elif EST == 'runico':
        adorno = anillo_palabras(c, c, R * .86, t['azul'], t['brillo'] or 'rgba(31,111,139,.3)', RUNAS_NOCHE if oscuro else RUNAS_DIA, R * .11)
        nums = ''.join(f'<line x1="{c}" y1="{c - disco_r*.92:.1f}" x2="{c}" y2="{c - disco_r*(.78 if i % 3 == 0 else .85):.1f}" stroke="{t["azul"] if i % 3 == 0 else t["tenue"]}" '
                       f'stroke-width="{3 if i % 3 == 0 else 1.5}" transform="rotate({i*30} {c} {c})"/>' for i in range(12))
        nums += ''.join(f'<text x="{c + disco_r*.6*math.sin(math.radians(i*90)):.1f}" y="{c - disco_r*.6*math.cos(math.radians(i*90)) + R*.04:.1f}" text-anchor="middle" '
                        f'style="font:400 {R*.11:.1f}px Cinzel;fill:{t["fuerte"]}">{n}</text>' for i, n in enumerate(['XII', 'III', 'VI', 'IX']))
        fondo_disco = 'rgba(6,16,20,.92)' if oscuro else 'rgba(248,251,252,.95)'
        pie = ''
        col_h, col_m = t['fuerte'], t['azul']
    else:
        adorno = ''.join(f'<line x1="{c}" y1="{c - R*.97:.1f}" x2="{c}" y2="{c - R*(.86 if i % 5 == 0 else .92):.1f}" stroke="{t["fuerte"] if i % 5 == 0 else t["tenue"]}" '
                         f'stroke-width="{2.4 if i % 5 == 0 else 1}" opacity="{1 if i % 5 == 0 else .6}" transform="rotate({i*6} {c} {c})"/>' for i in range(60))
        nums = ''.join(f'<text x="{c + disco_r*.82*math.sin(math.radians(i*90)):.1f}" y="{c - disco_r*.82*math.cos(math.radians(i*90)) + R*.05:.1f}" text-anchor="middle" '
                       f'style="font:300 {R*.15:.1f}px Inter;fill:{t["fuerte"]}">{n}</text>' for i, n in enumerate(['12', '3', '6', '9']))
        fondo_disco = 'transparent'; pie = ''
        col_h, col_m = t['fuerte'], t['fuerte']
    segundero = mano(204, R * .62, 1.6, t['azul']) if EST == 'circuito' else ''
    return (f'<svg width="{size}" height="{size}" viewBox="0 0 {size} {size}" style="overflow:visible">{adorno}'
            f'<circle cx="{c}" cy="{c}" r="{disco_r:.1f}" fill="{fondo_disco}" stroke="{t["azul"] if EST != "circuito" else "none"}" stroke-width="1.2"/>{nums}{pie}'
            f'{mano(ang_h, disco_r*.5, R*.035, col_h)}{mano(ang_m, disco_r*.78, R*.022, col_m)}{segundero}'
            f'<circle cx="{c}" cy="{c}" r="{R*.03:.1f}" fill="{t["azul"]}"/></svg>')

def texto_hora(hora=None):
    """La hora según el formato elegido: 24 h («21:40») o 12 h («9:40» + «p. m.»)."""
    hora = hora or HORA; hh, mm = [int(x) for x in hora.split(':')]
    if CFG['formato'] == 12:
        return f'{(hh - 1) % 12 + 1}', f'{mm:02d}', ('a. m.' if hh < 12 else 'p. m.')
    return f'{hh}', f'{mm:02d}', ''

def reloj_inicio(t, oscuro=True, centrado=True, hora=None, chico=False):
    """El reloj del inicio (centrado y grande por defecto). CFG['reloj']: 'digital' o 'agujas' (o None: sin reloj).
    Debajo, a elección: clima de CABA, próxima alarma, próximo evento. Tipografía y adorno según el estilo."""
    h, m, ampm = texto_hora(hora)
    al = 'center' if centrado else 'left'
    sufijo = lambda tam, col: f'<span style="font:600 {tam}px Inter;letter-spacing:.02em;color:{col};margin-left:6px">{ampm}</span>' if ampm else ''
    if EST == 'arcano':
        num = f'<div style="font:500 112px/0.9 Cormorant;color:{t["fuerte"]}">{h}<span style="color:{t["azul"]}">:</span>{m}{sufijo(22, t["azul"])}</div>'
        cab = f'<div style="font:600 14px Cinzel;letter-spacing:.32em;color:{t["azul"]}">{DIA.upper()}</div>'
        pie = f'<div style="font:italic 500 22px Cormorant;color:{t["suave"]};margin-top:2px">{FECHA} de 2026</div>'
    elif EST == 'runico':
        runa = RUNAS_NOCHE.split('᛫')[0] if oscuro else RUNAS_DIA.split('᛫')[0]
        num = f'<div style="font:400 100px/1 Cinzel;letter-spacing:.02em;color:{t["fuerte"]};margin-top:4px;text-shadow:0 0 22px {t["brillo"] or "transparent"}">{h}<span style="color:{t["azul"]}">·</span>{m}{sufijo(20, t["azul"])}</div>'
        cab = f'<div style="font:600 14px Cinzel;letter-spacing:.3em;color:{t["azul"]}">{DIA.upper()} <span style="font:16px Runic;letter-spacing:.16em;opacity:.85">{runa}</span></div>'
        pie = f'<div style="font:500 16px Inter;letter-spacing:.04em;color:{t["suave"]};margin-top:8px">{FECHA} de 2026</div>'
    else:
        num = f'<div style="font:300 112px/0.95 Inter;letter-spacing:-.05em;color:{t["fuerte"]}">{h}<span style="color:{t["azul"]}">:</span>{m}{sufijo(22, t["azul"])}</div>'
        cab = f'<div style="font:600 14px Inter;letter-spacing:.16em;color:{t["azul"]}">{DIA.upper()}</div>'
        pie = f'<div style="font:500 18px Inter;color:{t["suave"]};margin-top:8px">{FECHA} de 2026</div>'
    if CFG['reloj'] == 'agujas' and not chico:
        num = f'<div style="display:flex;justify-content:{"center" if centrado else "flex-start"};margin:14px 0 6px">{esfera(t, oscuro, 236, hora)}</div>'
    if chico:
        return f'<div style="text-align:{al}">{cab}{num}{pie}</div>'
    dato = lambda ic, txt, col: (f'<span style="display:inline-flex;align-items:center;gap:6px;font:600 13px Inter;color:{t["suave"]}">{svg(ic,15,col,"transparent")}{txt}</span>')
    clima = (f'<div style="display:inline-flex;align-items:center;gap:10px;margin-top:16px;padding:8px 14px;border-radius:999px;background:{t["card"]};border:1px solid {t["borde"]};backdrop-filter:blur(14px)">'
             f'{svg("nube",22,t["ambar"])}<b style="font:700 17px Inter;color:{t["fuerte"]}">27°</b>'
             f'<span style="font:500 13px Inter;color:{t["suave"]}">Parcialmente nublado · CABA</span>'
             f'<span style="font:600 12px Inter;color:{t["tenue"]}">↑31° ↓21°</span></div>')
    alarma = '22:00' if CFG['formato'] == 24 else '10:00 p. m.'
    extras = (f'<div style="display:flex;gap:18px;justify-content:{"center" if centrado else "flex-start"};margin-top:12px">'
              f'{dato("alarma",alarma,t["suave"])}{dato("cal","10:00 · Cambio de tablero",t["azul"])}</div>')
    return f'<div style="text-align:{al}">{cab}{num}{pie}{clima}{extras}</div>'

def titgrupo(t, txt, extra=''):
    f = "600 11.5px Cinzel;letter-spacing:.2em" if EST != 'circuito' else "700 11px Inter;letter-spacing:.14em"
    return f'<div class="titgrupo" style="font:{f};color:{t["tenue"]};{extra}">{txt}</div>'

# ------------------------------------------------------------------ pantallas
def inicio(oscuro, con_fondo=True, nav='gesto', con_sistema=True):
    """Inicio LIBRE: por defecto solo el reloj (con clima, alarma y evento) y el dock de cinco, sin rectángulo
    detrás. La barra de búsqueda y las apps en el inicio están APAGADAS por defecto (CFG); se prenden en
    Ajustes → Inicio y pantallas, o se ponen a mano. Las alturas se calculan desde abajo según la navegación
    (gestos o tres botones) para que nada se pise."""
    t = T(oscuro)
    base = 46 if nav == 'botones' else 0      # espacio que ocupa la barra de tres botones
    y = base + 22
    busca = ''
    if CFG['busqueda']:
        busca = buscador(t, oscuro, y); y += 50 + 16
    doc = ''
    if CFG['dock']:
        doc = dock(t, oscuro, y); y += 58 + 22
    ptos = puntos(t, 1, abajo=y); y += 18
    fila = ''
    if CFG['fila']:
        fila = ('<div style="position:absolute;left:8px;right:8px;bottom:{}px;display:grid;grid-template-columns:repeat(5,1fr)">{}</div>').format(y, ''.join(
            app(t, oscuro, n, k=k) for k, n in [('trabajo', 'Trabajo'), ('gastos', 'Gastos'), ('presupuestos', 'Presupuestos'), ('calendario', 'Calendario'), ('resenas', 'Reseñas')]))
    reloj = f'<div style="position:relative;padding:44px 20px 0">{reloj_inicio(t, oscuro)}</div>' if CFG['reloj'] else ''
    return (f"{fondo(t, oscuro, pagina=1) if con_fondo else ''}{barra_estado(t) if con_sistema else '<div style=\"height:40px\"></div>'}"
            f"{reloj}{fila}{ptos}{doc}{busca}{navegacion(t, nav) if con_sistema else ''}")

def calendario(oscuro):
    t = T(oscuro)
    eventos = {2:'t',4:'t',8:'f',9:'c',10:'t',14:'r',19:'t',23:'t',25:'f',26:'t',28:'c',30:'t'}
    cel = ['<div></div>']
    for d in range(1, 32):
        hoy = d == 23; e = eventos.get(d)
        colp = {'t': t['azul'], 'c': '#F472B6', 'r': t['ambar'], 'f': t['verde']}.get(e, '')
        st = (f'background:{t["azul"]};color:{t["sobreAzul"]};' if hoy else f'color:{t["fuerte"] if d>=23 else t["tenue"]};')
        dot = f'<span style="width:5px;height:5px;border-radius:3px;background:{t["sobreAzul"] if hoy else colp};display:block;margin:3px auto 0"></span>' if e else '<span style="height:8px;display:block"></span>'
        cel.append(f'<div style="text-align:center"><div style="width:36px;height:36px;margin:0 auto;border-radius:{18 if EST=="arcano" else 12}px;{st}font:{"700" if hoy else "500"} 15px/36px Inter">{d}</div>{dot}</div>')
    while len(cel) % 7: cel.append('<div></div>')
    sem = ''.join(f'<div style="text-align:center;font:600 11px Inter;color:{t["tenue"]}">{x}</div>' for x in 'LMMJVSD')
    def ev(h, tit, sub, col, tag):
        return (f'<div style="display:flex;gap:12px;align-items:stretch;padding:11px 12px;border-radius:14px;background:{t["cardS"]};border:1px solid {t["borde"]}">'
                f'<div style="width:4px;border-radius:2px;background:{col}"></div>'
                f'<div style="flex:1;min-width:0"><div style="font:600 14px Inter;color:{t["fuerte"]}">{tit}</div>'
                f'<div style="font:500 12px Inter;color:{t["tenue"]};margin-top:3px">{sub}</div></div>'
                f'<div style="text-align:right"><div style="font:700 13px Inter;color:{t["fuerte"]}">{h}</div>'
                f'<div style="font:600 10px Inter;color:{col};margin-top:4px;letter-spacing:.06em">{tag}</div></div></div>')
    return f'''{fondo(t, oscuro, pagina=2)}<div style="position:absolute;inset:0;background:{t['bg']};opacity:.78"></div>{barra_estado(t)}
    <div style="position:relative;padding:18px 20px 0">
      <div style="display:flex;align-items:center;justify-content:space-between">
        <div style="display:flex;align-items:center;gap:10px">{icono_jb('calendario',34,t)}
          <div><div style="font:700 20px {t['fTit']};color:{t['fuerte']}">Diciembre</div><div style="font:500 12px Inter;color:{t['tenue']}">2026 · Calendario JB</div></div></div>
        <div style="display:flex;gap:8px">
          <div class="boton" style="background:{t['cardS']};border:1px solid {t['borde']};color:{t['fuerte']}">Hoy</div>
          <div class="boton" style="background:{t['azul']};color:{t['sobreAzul']};border:1px solid transparent">{svg('plus',14,t['sobreAzul'])} Evento</div></div>
      </div>
      <div style="margin-top:16px;padding:14px 8px 10px;border-radius:20px;background:{t['cardS']};border:1px solid {t['borde']}">
        <div style="display:grid;grid-template-columns:repeat(7,1fr);gap:6px 0">{sem}{''.join(cel)}</div>
      </div>
      <div style="display:flex;gap:12px;margin:12px 4px 0;font:500 11px Inter;color:{t['tenue']}">
        <span><b style="color:{t['azul']}">●</b> Trabajos</span><span><b style="color:#F472B6">●</b> Cumpleaños</span><span><b style="color:{t['ambar']}">●</b> Recordatorios</span><span><b style="color:{t['verde']}">●</b> Feriados</span></div>
      {titgrupo(t, 'HOY Y LO PRÓXIMO', 'padding:18px 4px 10px')}
      <div style="display:flex;flex-direction:column;gap:8px">
        {ev('10:00','Cambio de tablero seccional','Calle Falsa 123 · Clienta Inventada',t['azul'],'TRABAJO')}
        {ev('18:30','Comprar térmicas y disyuntor','Recordatorio',t['ambar'],'AVISO')}
        {ev('Vie 25','Navidad','Feriado nacional',t['verde'],'FERIADO')}
        {ev('Lun 28','Cumpleaños de Primo Inventado','Cumple 30','#F472B6','CUMPLE')}
      </div>
    </div>{puntos(t,2,abajo=26)}{navegacion(t)}'''

def tarjeta(t, tit, cuerpo, ic=None, extra=''):
    ft = "600 11px Cinzel;letter-spacing:.18em" if EST != 'circuito' else "700 11px Inter;letter-spacing:.12em"
    cab = f'<div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:10px"><div style="display:flex;align-items:center;gap:8px">{ic or ""}<span style="font:{ft};color:{t["tenue"]}">{tit}</span></div>{extra}</div>'
    return f'<div style="padding:14px;border-radius:20px;background:{t["card"]};border:1px solid {t["borde"]};backdrop-filter:blur(18px)">{cab}{cuerpo}</div>'

def panel(oscuro):
    t = T(oscuro)
    def fila(k, tit, sub, cuando):
        return (f'<div style="display:flex;align-items:center;gap:11px;padding:7px 0">{icono_jb(k,34,t)}'
                f'<div style="flex:1;min-width:0"><div style="font:600 13.5px Inter;color:{t["fuerte"]};white-space:nowrap;overflow:hidden;text-overflow:ellipsis">{tit}</div>'
                f'<div style="font:500 11.5px Inter;color:{t["tenue"]};margin-top:2px">{sub}</div></div>'
                f'<div style="font:500 11px Inter;color:{t["tenue"]}">{cuando}</div></div>')
    rapido = lambda k, n: (f'<div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:7px;padding:12px 4px;border-radius:16px;background:{t["cardS"]};border:1px solid {t["borde"]}">'
                           f'{icono_jb(k,32,t)}<span style="font:600 11px Inter;color:{t["fuerte"]};text-align:center;line-height:1.2">{n}</span></div>')
    tapa = {'circuito': 'linear-gradient(135deg,#1e3a8a,#3B82F6 60%,#93C5FD)', 'arcano': 'linear-gradient(135deg,#3b0764,#7c3aed 55%,#E3BC57)',
            'runico': 'linear-gradient(135deg,#064e3b,#14b8a6 60%,#a5f3fc)'}[EST]
    musica = tarjeta(t, 'AHORA SUENA', f'''<div style="display:flex;align-items:center;gap:12px">
        <div style="width:52px;height:52px;border-radius:12px;background:{tapa};box-shadow:0 6px 16px rgba(0,0,0,.3)"></div>
        <div style="flex:1;min-width:0"><div style="font:700 15px Inter;color:{t['fuerte']}">Tema Inventado</div><div style="font:500 12px Inter;color:{t['tenue']};margin-top:3px">Banda de Ejemplo · Álbum Demo</div>
          <div style="height:4px;border-radius:2px;background:{t['borde']};margin-top:9px"><div style="width:38%;height:100%;border-radius:2px;background:{t['azul']}"></div></div></div></div>
        <div style="display:flex;justify-content:center;gap:34px;margin-top:12px">{svg('prev',22,t['fuerte'])}<div style="width:40px;height:40px;margin-top:-9px;border-radius:20px;background:{t['azul']};display:flex;align-items:center;justify-content:center">{svg('pause',18,t['sobreAzul'])}</div>{svg('next',22,t['fuerte'])}</div>''',
        icono_jb('musica',20,t))
    ultimo = tarjeta(t, 'LO ÚLTIMO QUE TOCASTE',
        fila('trabajo','Jornada del 22/12 · Trabajos Propios','Editada · $61.000','12 min') +
        fila('presupuestos','Presupuesto «Tablero seccional»','Enviado · $159.972','1 h') +
        fila('gastos','Materiales eléctricos','Gasto · $18.500','ayer'))
    agenda = tarjeta(t, 'HOY EN LA AGENDA', f'''
        <div style="display:flex;gap:10px;align-items:center;padding:4px 0"><b style="font:700 13px Inter;color:{t['azul']};width:44px">10:00</b><span style="font:600 13.5px Inter;color:{t['fuerte']}">Cambio de tablero seccional</span></div>
        <div style="display:flex;gap:10px;align-items:center;padding:4px 0"><b style="font:700 13px Inter;color:{t['ambar']};width:44px">18:30</b><span style="font:600 13.5px Inter;color:{t['fuerte']}">Comprar térmicas y disyuntor</span></div>''',
        icono_jb('calendario',20,t), f'<span style="font:600 12px Inter;color:{t["azul"]}">2 de 5</span>')
    revisar = tarjeta(t, 'PARA REVISAR', f'''<div style="display:flex;gap:10px">
        <div style="flex:1;padding:10px 12px;border-radius:14px;background:{'rgba(245,158,11,.12)' if oscuro else '#FFFBEB'};border:1px solid {'rgba(245,158,11,.25)' if oscuro else '#FDE68A'}"><div style="font:800 22px Inter;color:{t['ambar']}">2</div><div style="font:500 11.5px Inter;color:{t['suave']};margin-top:2px">cobros sin anotar en Gastos</div></div>
        <div style="flex:1;padding:10px 12px;border-radius:14px;background:{t['azulF']};border:1px solid {t['borde']}"><div style="font:800 22px Inter;color:{t['azul']}">$412.000</div><div style="font:500 11.5px Inter;color:{t['suave']};margin-top:2px">cobrado este mes</div></div></div>''',
        icono_jb('serie',20,t))
    return f'''{fondo(t, oscuro, pagina=0)}{barra_estado(t)}
    <div style="position:relative;padding:16px 16px 0">
      <div style="display:flex;align-items:center;justify-content:space-between;padding:0 6px 14px">
        <div><div style="font:800 24px {t['fTit']};color:{t['fuerte']};letter-spacing:-.01em">Panel JB</div><div style="font:500 12.5px Inter;color:{t['tenue']};margin-top:2px">Buen día · {DIA.lower()} 23 · <b style="color:{t['azul']}">Hoy</b> · Para vos</div></div>
        <div style="width:40px;height:40px;border-radius:20px;background:{t['card']};border:1px solid {t['borde']};display:flex;align-items:center;justify-content:center;color:{t['fuerte']}">{svg('search',18)}</div></div>
      <div style="display:flex;flex-direction:column;gap:10px">{apps_jb_panel(t, oscuro)}{musica}{agenda}{ultimo}</div>
    </div>{puntos(t,0,abajo=26)}{navegacion(t)}'''

def chip(t, txt, on=False):
    return (f'<div class="chip" style="{"background:"+t["azul"]+";color:"+t["sobreAzul"]+";border:1px solid transparent" if on else "background:"+t["cardS"]+";color:"+t["suave"]+";border:1px solid "+t["borde"]}">{txt}</div>')

def cajon(oscuro):
    t = T(oscuro)
    chips = ''.join(chip(t, c, i == 0) for i, c in enumerate(['Todas','JB','Trabajo','Comunicación','Dinero','Ocio','Herramientas']))
    lista = [('Ajustes','gear'),('Banco','bank'),('Calculadora','calc'),('Calendario',None,'calendario'),('Cámara','cam'),('Correo','mail'),
             ('Galería','img'),('Gastos',None,'gastos'),('Juegos','game'),('Mapas','map'),('Mensajes','msg'),('Música JB',None,'musica'),
             ('Navegador','web'),('Notas','note'),('Presupuestos',None,'presupuestos'),('Reloj','clock'),('Reseñas JB',None,'resenas'),
             ('Serie JB',None,'serie'),('Teléfono','tel'),('Trabajo',None,'trabajo'),('Videos','play'),('Archivos','folder'),
             ('Linterna','bolt'),('Herramientas','wrench')]
    g = ''.join(app(t, oscuro, x[0], k=(x[2] if len(x)>2 else None), g=x[1], size=52) for x in lista)
    return f'''{fondo(t, oscuro)}<div style="position:absolute;inset:0;background:{t['bg']};opacity:.86"></div>{barra_estado(t)}
    <div style="position:relative;padding:14px 18px 0">
      <div style="width:40px;height:4px;border-radius:2px;background:{t['tenue']};opacity:.5;margin:0 auto 14px"></div>
      <div style="display:flex;align-items:center;gap:10px;padding:13px 16px;border-radius:16px;background:{t['cardS']};border:1px solid {t['borde']};color:{t['tenue']}">
        {svg('search',18)}<span style="font:500 14.5px Inter;flex:1">Buscar apps, contactos, trabajos…</span><span style="font:600 10px Inter;padding:3px 6px;border-radius:6px;border:1px solid {t['borde']}">24</span></div>
      <div style="display:flex;gap:7px;margin:14px -18px 0;padding:0 18px;overflow:hidden">{chips}</div>
      <div class="grid" style="padding:18px 0 0;row-gap:16px">{g}</div>
    </div>{navegacion(t)}'''

def bloqueo(oscuro, hora, fecha, aviso):
    t = T(oscuro)
    fh = {'arcano': f'500 108px/1 Cormorant', 'runico': '400 92px/1 Cinzel'}.get(EST, '300 104px/1 Inter')
    return f'''{fondo(t, oscuro)}{barra_estado(t, '')}
    <div style="position:relative;text-align:center;padding-top:90px">
      <div>{svg('lock',20,t['fuerte'])}</div>
      <div style="font:600 15px Inter;color:{t['suave']};margin-top:18px">{fecha}</div>
      <div style="font:{fh};letter-spacing:-.03em;color:{t['fuerte']};margin-top:6px">{hora}</div>
    </div>
    <div style="position:absolute;left:20px;right:20px;bottom:120px;padding:14px;border-radius:20px;background:{t['card']};border:1px solid {t['borde']};backdrop-filter:blur(18px);display:flex;gap:12px;align-items:center">
      {icono_jb('calendario',38,t)}<div><div style="font:700 13.5px Inter;color:{t['fuerte']}">Calendario JB</div><div style="font:500 12.5px Inter;color:{t['tenue']};margin-top:2px">{aviso}</div></div></div>
    <div style="position:absolute;bottom:54px;left:0;right:0;display:flex;justify-content:space-between;padding:0 44px">
      <div class="redondo" style="background:{t['card']};border:1px solid {t['borde']}">{svg('bolt',20,t['fuerte'])}</div>
      <div class="redondo" style="background:{t['card']};border:1px solid {t['borde']}">{svg('cam',20,t['fuerte'],'transparent')}</div></div>
    {navegacion(t)}'''

def interruptor(t, on):
    return (f'<div style="width:44px;height:26px;flex:none;border-radius:13px;background:{t["azul"] if on else t["borde"]};position:relative">'
            f'<div style="position:absolute;top:3px;{"right" if on else "left"}:3px;width:20px;height:20px;border-radius:10px;background:#fff"></div></div>')

def fila_ajuste(t, tit, sub, derecha):
    return (f'<div style="display:flex;align-items:center;justify-content:space-between;gap:12px;padding:12px 0;border-top:1px solid {t["borde"]}">'
            f'<div><div style="font:600 14px Inter;color:{t["fuerte"]}">{tit}</div><div style="font:500 11.5px Inter;color:{t["tenue"]};margin-top:2px">{sub}</div></div>{derecha}</div>')

def ajustes_tema(oscuro):
    t = T(oscuro)
    def opcion(ic, n, sub, on):
        return (f'<div style="flex:1;padding:14px 10px;border-radius:16px;text-align:center;background:{t["azulF"] if on else t["cardS"]};border:{"2px solid "+t["azul"] if on else "1px solid "+t["borde"]}">'
                f'<div style="color:{t["azul"] if on else t["suave"]};display:flex;justify-content:center">{svg(ic,22)}</div>'
                f'<div style="font:700 13.5px Inter;color:{t["fuerte"]};margin-top:8px">{n}</div><div style="font:500 10.5px Inter;color:{t["tenue"]};margin-top:3px">{sub}</div></div>')
    def mini(o):
        tt = PAL[(EST, o)]
        return (f'<div style="flex:1;height:150px;border-radius:16px;overflow:hidden;position:relative;border:1px solid {t["borde"]}">{fondo(tt,o,"xMidYMid slice")}'
                f'<div style="position:absolute;left:14px;top:18px;font:300 38px Inter;letter-spacing:-.04em;color:{tt["fuerte"]}">{"22:30" if o else "14:00"}</div>'
                f'<div style="position:absolute;left:14px;bottom:12px;font:600 11px Inter;color:{tt["suave"]}">{"De noche" if o else "De día"}</div></div>')
    eleg = f'<span style="font:600 13px Inter;color:{t["azul"]};display:flex;align-items:center;gap:2px">Elegir{svg("chev",14)}</span>'
    return f'''<div style="position:absolute;inset:0;background:{t['bg']}"></div>{barra_estado(t)}
    <div style="position:relative;padding:16px 20px 0">
      <div style="display:flex;align-items:center;gap:12px">{icono_jb('launcher',40,t)}<div><div style="font:800 22px {t['fTit']};color:{t['fuerte']}">Tema</div><div style="font:500 12px Inter;color:{t['tenue']}">Launcher JB · inicio, panel, calendario y fondos</div></div></div>
      <div style="display:flex;gap:8px;margin-top:20px">{opcion('sun','Claro','Siempre',False)}{opcion('moon','Oscuro','Siempre',False)}{opcion('auto','Automático','Según el horario',True)}</div>
      <div style="margin-top:16px;padding:6px 16px 2px;border-radius:18px;background:{t['cardS']};border:1px solid {t['borde']}">
        <div style="padding:10px 0 12px"><div style="font:600 14px Inter;color:{t['fuerte']}">Horario</div>
          <div style="position:relative;height:30px;margin-top:12px;border-radius:15px;background:linear-gradient(90deg,#1e293b 0 29%,#dbeafe 29% 83%,#1e293b 83%)">
            <div style="position:absolute;left:29%;top:-6px;bottom:-6px;width:3px;border-radius:2px;background:{t['azul']}"></div><div style="position:absolute;left:83%;top:-6px;bottom:-6px;width:3px;border-radius:2px;background:{t['azul']}"></div></div>
          <div style="display:flex;justify-content:space-between;font:600 11.5px Inter;color:{t['tenue']};margin-top:8px"><span>00:00</span><span style="color:{t['fuerte']}">☀ 07:00</span><span style="color:{t['fuerte']}">☾ 20:00</span><span>24:00</span></div></div>
        {fila_ajuste(t,'Seguir al sistema','Usar el modo oscuro programado de Android',interruptor(t,False))}
        {fila_ajuste(t,'Estilo',NOMBRE_EST[EST] + ' · ' + DESC_EST[EST].split(' · ')[0],eleg)}
        {fila_ajuste(t,'Fondo de bloqueo','Cambia solo con el tema',interruptor(t,True))}
        {fila_ajuste(t,'Íconos de otras apps','Con el marco del estilo',interruptor(t,True))}
      </div>
      {titgrupo(t, 'VISTA PREVIA DEL BLOQUEO', 'padding:18px 2px 10px')}
      <div style="display:flex;gap:10px">{mini(False)}{mini(True)}</div>
    </div>{navegacion(t)}'''

def selector_estilo(oscuro):
    """Ajustes → Estilo: elegir estética (Circuito, Arcano, Rúnico…) y de dónde sale el fondo."""
    global EST
    actual = EST; t = T(oscuro)
    tarjetas = ''
    for e in ['circuito', 'arcano', 'runico']:
        EST = e; tt = PAL[(e, oscuro)]
        sel = e == actual
        tarjetas += (f'<div style="flex:1;border-radius:18px;overflow:hidden;background:{t["cardS"]};border:{"2px solid "+t["azul"] if sel else "1px solid "+t["borde"]}">'
                     f'<div style="height:168px;position:relative;overflow:hidden">{fondo(tt, oscuro, "xMidYMid slice")}'
                     f'<div style="position:absolute;left:10px;top:12px;transform:scale(.4);transform-origin:top left;width:320px">{reloj_inicio(tt, oscuro, centrado=False, chico=True)}</div>'
                     f'<div style="position:absolute;left:10px;bottom:10px;display:flex;gap:5px">{icono_jb("serie",22,tt)}{icono_gen(tt,oscuro,"tel",22)}{icono_gen(tt,oscuro,"cam",22)}</div>'
                     + (f'<div style="position:absolute;right:8px;top:8px;width:22px;height:22px;border-radius:11px;background:{t["azul"]};display:flex;align-items:center;justify-content:center;color:{t["sobreAzul"]};font:800 13px Inter">✓</div>' if sel else '') +
                     f'</div><div style="padding:9px 10px 11px"><div style="font:700 13.5px {tt["fTit"]};color:{t["fuerte"]}">{NOMBRE_EST[e]}</div>'
                     f'<div style="font:500 10px/1.3 Inter;color:{t["tenue"]};margin-top:3px">{DESC_EST[e]}</div></div></div>')
    EST = actual
    def radio(tit, sub, on):
        return (f'<div style="display:flex;gap:12px;align-items:center;padding:11px 0;border-top:1px solid {t["borde"]}">'
                f'<div style="width:20px;height:20px;flex:none;border-radius:10px;border:2px solid {t["azul"] if on else t["tenue"]};display:flex;align-items:center;justify-content:center">'
                f'{"<div style=\'width:10px;height:10px;border-radius:5px;background:"+t["azul"]+"\'></div>" if on else ""}</div>'
                f'<div><div style="font:600 14px Inter;color:{t["fuerte"]}">{tit}</div><div style="font:500 11.5px Inter;color:{t["tenue"]};margin-top:2px">{sub}</div></div></div>')
    seg = ''.join(f'<div style="flex:1;text-align:center;padding:8px 0;border-radius:10px;font:600 12.5px Inter;{"background:"+t["azul"]+";color:"+t["sobreAzul"] if i==1 else "color:"+t["suave"]}">{x}</div>'
                  for i, x in enumerate(['Quieto', 'Suave', 'Vivo']))
    return f'''<div style="position:absolute;inset:0;background:{t['bg']}"></div>{barra_estado(t)}
    <div style="position:relative;padding:16px 18px 0">
      <div style="font:800 22px {t['fTit']};color:{t['fuerte']}">Estilo</div><div style="font:500 12px Inter;color:{t['tenue']};margin-top:2px">Cambia fondo, íconos, reloj y tipografías. El tema claro / oscuro va aparte.</div>
      <div style="display:flex;gap:8px;margin-top:16px">{tarjetas}</div>
      {titgrupo(t, 'FONDO DE PANTALLA', 'padding:18px 2px 6px')}
      <div style="padding:0 14px;border-radius:18px;background:{t['cardS']};border:1px solid {t['borde']}">
        <div style="margin-top:-1px"></div>
        {radio('Animado del estilo','Se mueve suave; claro de día y oscuro de noche',True)}
        {radio('Fijo del estilo','La misma imagen, sin animación (gasta menos batería)',False)}
        {radio('Una foto mía','Con un velo del tema para que se lea todo',False)}
        {radio('El fondo del sistema','Wallpaper Engine u otro fondo animado de Android',False)}
      </div>
      <div style="margin-top:10px;padding:12px 14px 4px;border-radius:18px;background:{t['cardS']};border:1px solid {t['borde']}">
        <div style="font:600 14px Inter;color:{t['fuerte']}">Movimiento</div>
        <div style="display:flex;gap:4px;margin:10px 0 10px;padding:3px;border-radius:12px;background:{t['bg']}">{seg}</div>
        {fila_ajuste(t,'Pausar con ahorro de batería','Y cuando hay una app abierta encima',interruptor(t,True))}
      </div>
    </div>{navegacion(t)}'''

def busqueda(oscuro):
    t = T(oscuro)
    def grupo(tit, filas):
        return (f'<div style="font:700 11px Inter;letter-spacing:.12em;color:{t["tenue"]};padding:14px 4px 8px">{tit}</div>'
                f'<div style="border-radius:16px;background:{t["cardS"]};border:1px solid {t["borde"]};padding:2px 12px">{filas}</div>')
    def fila(ic, tit, sub, accion=None, primero=False):
        return (f'<div style="display:flex;align-items:center;gap:11px;padding:10px 0;{"" if primero else "border-top:1px solid "+t["borde"]}">{ic}'
                f'<div style="flex:1;min-width:0"><div style="font:600 13.5px Inter;color:{t["fuerte"]}">{tit[0]}{f'<b style="background:{t["azulF"]};color:{t["azul"]};border-radius:4px;padding:0 2px">{tit[1]}</b>' if tit[1] else ''}{tit[2]}</div>'
                f'<div style="font:500 11.5px Inter;color:{t["tenue"]};margin-top:2px">{sub}</div></div>{accion or ""}</div>')
    boton = lambda g: f'<div style="width:34px;height:34px;border-radius:17px;background:{t["azulF"]};display:flex;align-items:center;justify-content:center">{svg(g,16,t["azul"],t["azulF"])}</div>'
    inic = f'<div style="width:34px;height:34px;flex:none;border-radius:17px;background:linear-gradient(135deg,#f472b6,#a855f7);display:flex;align-items:center;justify-content:center;font:700 13px Inter;color:#fff">CI</div>'
    return f'''{fondo(t, oscuro)}<div style="position:absolute;inset:0;background:{t['bg']};opacity:.9"></div>{barra_estado(t)}
    <div style="position:relative;padding:14px 18px 0">
      <div style="display:flex;align-items:center;gap:10px;padding:13px 16px;border-radius:16px;background:{t['cardS']};border:2px solid {t['azul']}">
        {svg('search',18,t['azul'])}<span style="font:600 15px Inter;color:{t['fuerte']};flex:1">inventada<span style="display:inline-block;width:2px;height:17px;background:{t['azul']};vertical-align:-3px;margin-left:1px"></span></span><span style="font:600 12px Inter;color:{t['tenue']}">✕</span></div>
      <div style="display:flex;gap:7px;margin-top:12px">{chip(t,'Todo',True)}{chip(t,'Contactos')}{chip(t,'Trabajos')}{chip(t,'Presupuestos')}</div>
      {grupo('CONTACTOS', fila(inic, ('Clienta ','Inventada',''), '11 2222-3333 · Calle Falsa 123', f'<div style="display:flex;gap:6px">{boton("tel")}{boton("msg")}</div>', True))}
      {grupo('EN SERIE JB',
        fila(icono_jb('trabajo',34,t), ('Clienta ','Inventada',' · Jornada del 04/12'), 'Trabajos Propios · $61.000', None, True) +
        fila(icono_jb('presupuestos',34,t), ('Clienta ','Inventada',' · Instalación de tira LED'), 'Presupuesto enviado · $159.972') +
        fila(icono_jb('calendario',34,t), ('Clienta ','Inventada',' · Cambio de tablero'), 'Hoy 10:00 · Calendario') +
        fila(icono_jb('gastos',34,t), ('Clienta ','Inventada',' · Cobro'), 'Ingreso · 04/12 · $61.000'))}
      {grupo('ACCIONES', fila(icono_gen(t,oscuro,'map',34), ('Cómo llegar a Calle Falsa 123','',''), 'Abre el mapa', None, True) +
        fila(icono_jb('presupuestos',34,t), ('Nuevo presupuesto para Clienta ','Inventada',''), 'Con el cliente y la dirección ya puestos'))}
    </div>{navegacion(t)}'''

def modo_obra(oscuro):
    t = T(oscuro)
    check = lambda txt, ok: (f'<div style="display:flex;gap:10px;align-items:center;padding:6px 0"><div style="width:20px;height:20px;flex:none;border-radius:6px;'
                             f'{"background:"+t["verde"]+";" if ok else "border:2px solid "+t["tenue"]+";"}display:flex;align-items:center;justify-content:center;color:#fff;font:800 12px Inter">{"✓" if ok else ""}</div>'
                             f'<span style="font:500 13.5px Inter;color:{t["fuerte"] if not ok else t["tenue"]};{"text-decoration:line-through" if ok else ""}">{txt}</span></div>')
    acc = lambda g, n, prim=False: (f'<div style="flex:1;display:flex;align-items:center;justify-content:center;gap:6px;padding:11px 0;border-radius:12px;font:600 12.5px Inter;'
                                    f'{"background:"+t["azul"]+";color:"+t["sobreAzul"] if prim else "background:"+t["azulF"]+";color:"+t["azul"]}">{svg(g,15,t["sobreAzul"] if prim else t["azul"],"transparent")}{n}</div>')
    apps = ''.join(app(t, oscuro, n, k=k, g=g) for n, k, g in [('Trabajo','trabajo',None),('Gastos','gastos',None),('Presupuestos','presupuestos',None),('Calendario','calendario',None),
                                                               ('Calculadora',None,'calc'),('Linterna',None,'bolt'),('Cámara',None,'cam'),('Mapas',None,'map')])
    return f'''{fondo(t, oscuro)}{barra_estado(t, '10:12')}
    <div style="position:relative;padding:18px 20px 0">
      <div style="display:flex;align-items:center;justify-content:space-between">
        <div style="font:300 54px/1 {t['fReloj']};letter-spacing:-.03em;color:{t['fuerte']}">10:12</div>
        <div class="chip" style="background:{'rgba(245,158,11,.15)' if oscuro else '#FEF3C7'};color:{t['ambar']};border:1px solid {'rgba(245,158,11,.35)' if oscuro else '#FCD34D'}">{svg('wrench',13,t['ambar'])} Modo Obra · hasta 18:00</div></div>
      <div style="margin-top:16px">{tarjeta(t, 'TRABAJO DE AHORA', f"""
        <div style="font:700 17px Inter;color:{t['fuerte']}">Cambio de tablero seccional</div>
        <div style="font:500 12.5px Inter;color:{t['tenue']};margin-top:4px">10:00 – 14:00 · Calle Falsa 123 · Clienta Inventada</div>
        <div style="display:flex;gap:8px;margin-top:12px">{acc('map','Cómo llegar')}{acc('tel','Llamar')}{acc('bolt','Empezar jornada',True)}</div>""", icono_jb('calendario',20,t))}</div>
      <div style="margin-top:10px">{tarjeta(t, 'MATERIALES', check('Térmica bipolar 2 × 20 A', True) + check('Disyuntor diferencial 2 × 40 A', False) + check('Cable 2,5 mm² · 2 rollos', False) + check('Riel DIN y borneras', True), icono_jb('presupuestos',20,t), f'<span style="font:600 12px Inter;color:{t["azul"]}">2 de 4</span>')}</div>
      {titgrupo(t, 'PARA LA OBRA', 'padding:18px 6px 12px')}
      <div class="grid" style="padding:0">{apps}</div>
      <div style="text-align:center;font:500 11.5px Inter;color:{t['tenue']};margin-top:14px">Juegos y redes, ocultos hasta las 18:00 · <b style="color:{t['azul']}">Mostrar igual</b></div>
    </div>{navegacion(t)}'''

def panel_sugerencias(oscuro):
    """Panel JB, pestaña «Para vos»: como las noticias de otros launchers, pero sin publicidad: avisos y
    sugerencias que salen de las propias apps JB."""
    t = T(oscuro)
    def item(k, app_n, cuando, tit, txt, accion):
        return (f'<div style="padding:13px 14px;border-radius:18px;background:{t["card"]};border:1px solid {t["borde"]};backdrop-filter:blur(18px)">'
                f'<div style="display:flex;align-items:center;gap:8px">{icono_jb(k,22,t)}<span style="font:600 11.5px Inter;color:{t["tenue"]}">{app_n} · {cuando}</span></div>'
                f'<div style="font:700 14.5px Inter;color:{t["fuerte"]};margin-top:8px">{tit}</div>'
                f'<div style="font:500 12.5px/1.4 Inter;color:{t["suave"]};margin-top:4px">{txt}</div>'
                f'<div style="display:flex;justify-content:flex-end;margin-top:8px"><span style="font:600 12.5px Inter;color:{t["azul"]};padding:6px 12px;border-radius:10px;background:{t["azulF"]}">{accion}</span></div></div>')
    return f'''{fondo(t, oscuro, pagina=0)}{barra_estado(t)}
    <div style="position:relative;padding:16px 16px 0">
      <div style="padding:0 6px 12px"><div style="font:800 24px {t['fTit']};color:{t['fuerte']}">Panel JB</div>
        <div style="font:500 12.5px Inter;color:{t['tenue']};margin-top:2px">Hoy · <b style="color:{t['azul']}">Para vos</b> · sin publicidad, solo tus apps</div></div>
      <div style="display:flex;flex-direction:column;gap:9px">
        {item('trabajo','Trabajo','mañana','Mañana tenés 2 trabajos','Cambio de tablero (10:00) e instalación de tira LED (15:00). Revisá los materiales esta noche.','Ver materiales')}
        {item('presupuestos','Presupuestos','hace 7 días','«Tablero seccional» sigue sin respuesta','Lo enviaste el 16/12 a Clienta Inventada. ¿Querés mandarle un recordatorio?','Hacer seguimiento')}
        {item('calendario','Calendario','el lunes','Cumpleaños de Primo Inventado','Cumple 30 el lunes 28. Todavía no tiene recordatorio.','Recordarme')}
        {item('gastos','Gastos','diciembre','Gastaste 12 % menos que en noviembre','La categoría que más bajó fue «Comida afuera».','Ver resumen')}
        {item('resenas','Reseñas JB','hace 5 días','Una reseña quedó en borrador','Te falta la sección de puntos negativos.','Terminarla')}
      </div>
    </div>{puntos(t,0,abajo=26)}{navegacion(t)}'''

def ajustes_reloj(oscuro):
    """Ajustes → Reloj y clima: formato del reloj y qué datos muestra debajo."""
    t = T(oscuro)
    def opcion(n, sub, on):
        return (f'<div style="flex:1;padding:12px 8px;border-radius:14px;text-align:center;background:{t["azulF"] if on else t["cardS"]};border:{"2px solid "+t["azul"] if on else "1px solid "+t["borde"]}">'
                f'<div style="font:700 13px Inter;color:{t["fuerte"]}">{n}</div><div style="font:500 10.5px Inter;color:{t["tenue"]};margin-top:3px">{sub}</div></div>')
    eleg = lambda txt: f'<span style="font:600 13px Inter;color:{t["azul"]};display:flex;align-items:center;gap:2px;white-space:nowrap">{txt}{svg("chev",14)}</span>'
    return f'''<div style="position:absolute;inset:0;background:{t['bg']}"></div>{barra_estado(t)}
    <div style="position:relative;padding:16px 20px 0">
      <div style="font:800 22px {t['fTit']};color:{t['fuerte']}">Reloj y clima</div><div style="font:500 12px Inter;color:{t['tenue']};margin-top:2px">Lo que se ve arriba del inicio</div>
      <div style="position:relative;margin-top:14px;height:236px;border-radius:20px;overflow:hidden;border:1px solid {t['borde']}">{fondo(t, oscuro, 'xMidYMid slice', simple=True)}
        <div style="position:absolute;left:0;right:0;top:22px;transform:scale(.72);transform-origin:top center">{reloj_inicio(t, oscuro)}</div></div>
      <div style="display:flex;gap:8px;margin-top:12px">{opcion('Digital','grande y centrado',True)}{opcion('Agujas','esfera del estilo',False)}{opcion('Sin reloj','inicio vacío',False)}</div>
      <div style="display:flex;gap:4px;margin-top:8px;padding:3px;border-radius:12px;background:{t['cardS']};border:1px solid {t['borde']}">{''.join(f'<div style="flex:1;text-align:center;padding:8px 0;border-radius:9px;font:600 12.5px Inter;{"background:"+t["azul"]+";color:"+t["sobreAzul"] if i==0 else "color:"+t["suave"]}">{x}</div>' for i, x in enumerate(['24 horas · 21:40', '12 horas · 9:40 p. m.']))}</div>
      <div style="margin-top:12px;padding:2px 16px;border-radius:18px;background:{t['cardS']};border:1px solid {t['borde']}">
        <div style="margin-top:-1px"></div>
        {fila_ajuste(t,'Clima','CABA, Argentina · °C · se actualiza cada hora',eleg('Ciudad'))}
        {fila_ajuste(t,'Próxima alarma','La del reloj de Android',interruptor(t,True))}
        {fila_ajuste(t,'Próximo evento','Del Calendario JB',interruptor(t,True))}
        {fila_ajuste(t,'Al tocar el reloj','Abre las alarmas',eleg('Reloj'))}
      </div>
    </div>{navegacion(t)}'''

def pronostico(oscuro):
    """Tocar el clima del inicio: pronóstico de CABA en una hoja que sube (datos de ejemplo)."""
    t = T(oscuro)
    horas = ''.join(f'<div style="display:flex;flex-direction:column;align-items:center;gap:6px;font:600 12px Inter;color:{t["suave"]}"><span>{h}</span>{svg(ic,22,t["ambar"] if ic=="sun" else t["tenue"])}<b style="font:700 14px Inter;color:{t["fuerte"]}">{g}°</b></div>'
                    for h, ic, g in [('10', 'nube', 26), ('12', 'sun', 29), ('14', 'sun', 31), ('16', 'nube', 30), ('18', 'nube', 27), ('20', 'nube', 24)])
    dias = ''.join(f'<div style="display:flex;align-items:center;gap:12px;padding:9px 0;border-top:1px solid {t["borde"]}"><span style="width:64px;font:600 13.5px Inter;color:{t["fuerte"]}">{d}</span>'
                   f'{svg(ic,20,t["ambar"] if ic=="sun" else t["tenue"])}<span style="flex:1;font:500 12.5px Inter;color:{t["tenue"]}">{txt}</span>'
                   f'<span style="font:600 13px Inter;color:{t["tenue"]}">{mn}°</span><div style="width:60px;height:5px;border-radius:3px;background:linear-gradient(90deg,{t["azul"]},{t["ambar"]})"></div><span style="font:700 13px Inter;color:{t["fuerte"]}">{mx}°</span></div>'
                   for d, ic, txt, mn, mx in [('Jueves', 'sun', 'Soleado', 22, 32), ('Viernes', 'nube', 'Nublado', 21, 28), ('Sábado', 'gota', 'Lluvias aisladas', 19, 25), ('Domingo', 'sun', 'Soleado', 20, 30)])
    dato = lambda ic, n, v: (f'<div style="flex:1;padding:10px;border-radius:14px;background:{t["cardS"]};border:1px solid {t["borde"]}">{svg(ic,16,t["azul"])}'
                             f'<div style="font:500 11px Inter;color:{t["tenue"]};margin-top:6px">{n}</div><div style="font:700 15px Inter;color:{t["fuerte"]};margin-top:2px">{v}</div></div>')
    return f'''{inicio(oscuro)}<div style="position:absolute;inset:0;background:rgba(0,0,0,{.45 if oscuro else .25})"></div>
    <div style="position:absolute;left:0;right:0;bottom:0;height:640px;border-radius:30px 30px 0 0;background:{t['bg']};border-top:1px solid {t['borde']};padding:12px 20px 0">
      <div style="width:40px;height:4px;border-radius:2px;background:{t['tenue']};opacity:.5;margin:0 auto 14px"></div>
      <div style="display:flex;align-items:center;justify-content:space-between">
        <div><div style="font:700 13px Inter;color:{t['tenue']}">CABA · Argentina</div><div style="display:flex;align-items:baseline;gap:10px;margin-top:4px"><span style="font:300 56px/1 {t['fReloj']};color:{t['fuerte']}">27°</span><span style="font:600 15px Inter;color:{t['suave']}">Parcialmente nublado</span></div>
          <div style="font:500 12.5px Inter;color:{t['tenue']};margin-top:4px">Máx. 31° · Mín. 21° · Sensación 29°</div></div>{svg('nube',62,t['ambar'])}</div>
      <div style="display:flex;justify-content:space-between;margin-top:16px;padding:14px 12px;border-radius:18px;background:{t['cardS']};border:1px solid {t['borde']}">{horas}</div>
      <div style="display:flex;gap:8px;margin-top:10px">{dato('gota','Humedad','62 %')}{dato('viento','Viento','14 km/h SE')}{dato('sun','Índice UV','8 · alto')}</div>
      <div style="margin-top:10px;padding:0 14px;border-radius:18px;background:{t['cardS']};border:1px solid {t['borde']}"><div style="margin-top:-1px"></div>{dias}</div>
      <div style="text-align:center;font:500 11px Inter;color:{t['tenue']};margin-top:10px">Datos de ejemplo · en la app, de un servicio de clima gratuito</div>
    </div>{navegacion(t)}'''

def solo_fondo(oscuro, pagina=1, rotulo_pag=''):
    """Solo el fondo de pantalla (para mostrar cómo cambia el círculo al deslizar)."""
    t = T(oscuro)
    return (f'{fondo(t, oscuro, pagina=pagina)}{barra_estado(t)}'
            f'<div style="position:absolute;left:0;right:0;bottom:60px;text-align:center;font:600 13px Cinzel;letter-spacing:.3em;color:{t["azul"]}">{rotulo_pag}</div>{navegacion(t)}')

def runas_explicadas():
    """Las palabras del anillo rúnico, runa por runa, con su sentido."""
    global EST
    EST = 'runico'
    def bloque(oscuro, texto, palabras, tit):
        t = T(oscuro)
        filas = ''
        for runas, latin, sig, nota in palabras:
            letras = ''.join(f'<div style="display:flex;flex-direction:column;align-items:center;gap:2px"><span style="font:30px Runic;color:{t["azul"]}">{r}</span><span style="font:600 11px Inter;color:{t["tenue"]}">{l}</span></div>' for r, l in zip(runas, latin))
            filas += (f'<div style="display:flex;align-items:center;gap:16px;padding:12px 0;border-top:1px solid {t["borde"]}"><div style="display:flex;gap:9px">{letras}</div>'
                      f'<div><div style="font:700 17px Cinzel;color:{t["fuerte"]}">{"".join(latin)} <span style="font:500 14px Inter;color:{t["suave"]}">· «{sig}»</span></div>'
                      f'<div style="font:500 12px Inter;color:{t["tenue"]};margin-top:3px">{nota}</div></div></div>')
        return (f'<div style="flex:1;position:relative;border-radius:28px;overflow:hidden;border:1px solid {t["borde"]}">{fondo(t, oscuro, "xMidYMid slice", simple=True)}'
                f'<div style="position:relative;padding:22px 26px 18px"><div style="font:700 21px Cinzel;color:{t["fuerte"]}">{tit}</div>'
                f'<div style="display:flex;justify-content:center;margin:6px 0 4px"><svg width="300" height="300" viewBox="0 0 300 300">{anillo_palabras(150, 150, 112, t["azul"], t["brillo"] or "rgba(31,111,139,.3)", texto, 21)}'
                f'<text x="150" y="158" text-anchor="middle" style="font:400 34px Cinzel;fill:{t["fuerte"]}">{"9·40" if not oscuro else "22·30"}</text></svg></div>'
                f'<div style="border-radius:18px;background:{t["card"]};padding:0 16px;backdrop-filter:blur(14px)">{filas}</div></div></div>')
    dia = bloque(False, RUNAS_DIA, [('ᛞᚨᚷᚨᛉ', 'dagaz', 'día', 'También es el nombre de la runa ᛞ'), ('ᛊᛟᚹᛁᛚᛟ', 'sowilo', 'sol', 'El nombre de la runa ᛊ (sōwilō)')], 'De día · modo claro')
    noche = bloque(True, RUNAS_NOCHE, [('ᚾᚨᚺᛏᛊ', 'nahts', 'noche', 'Los germanos contaban el tiempo por noches'), ('ᛗᛖᚾᛟ', 'meno', 'luna', 'De mēnô viene «mes»: el mes era una luna')], 'De noche · modo oscuro')
    EST = 'circuito'
    cuerpo = (f'<div id="c" style="padding:50px 60px 60px;background:{FONDOS_PAG[("runico", True)]}"><div style="font:800 40px Inter;color:#FAFAFA;letter-spacing:-.02em;text-align:center">Runas que dicen algo</div>'
              f'<div style="font:500 18px/1.5 Inter;color:#A1A1AA;margin-top:10px;text-align:center">El anillo no es decoración al azar: escribe en futhark antiguo palabras protogermánicas<br>que cambian con el tema — «día · sol» en claro y «noche · luna» en oscuro.</div>'
              f'<div style="display:flex;gap:26px;margin-top:34px">{dia}{noche}</div>'
              f'<div style="font:500 13px Inter;color:#71717A;margin-top:18px;text-align:center">Formas reconstruidas del protogermánico (ō → ᛟ, ē → ᛖ, h → ᚺ, z → ᛉ). Variante opcional: la fila completa del futhark, como en la piedra de Kylver.</div></div>')
    return pagina(cuerpo, '#05100f', 1560), 1560

def conv(var, fn):
    """Arma fn() con una variante de fondo puntual (p. ej. {'arcano': 'dos'})."""
    def f():
        global VAR
        prev = dict(VAR); VAR.update(var)
        try: return fn()
        finally: VAR.clear(); VAR.update(prev)
    return f

def apps_jb_panel(t, oscuro):
    """Panel JB: TODAS las apps JB a mano (acá viven, no en el inicio). Mantener apretada una → «Poner en el inicio»."""
    lista = [('trabajo', 'Trabajo'), ('gastos', 'Gastos'), ('presupuestos', 'Presupuestos'), ('calendario', 'Calendario'), ('musica', 'Música'), ('resenas', 'Reseñas')]
    ics = ''.join(f'<div style="display:flex;flex-direction:column;align-items:center;gap:6px">{icono_jb(k,48,t)}<span style="font:600 11.5px Inter;color:{t["fuerte"]}">{n}</span></div>' for k, n in lista)
    return tarjeta(t, 'TUS APPS JB', f'<div style="display:grid;grid-template-columns:repeat(3,1fr);row-gap:14px">{ics}</div>'
                   f'<div style="font:500 11px Inter;color:{t["tenue"]};margin-top:10px;text-align:center">Mantené apretada una para ponerla en el inicio o ver sus atajos</div>',
                   None, f'<span style="font:600 12px Inter;color:{t["azul"]}">6</span>')

def ajustes_inicio(oscuro):
    """Ajustes → Inicio y pantallas: cada parte del launcher se prende o se apaga (no son widgets)."""
    t = T(oscuro)
    seg = lambda opciones, i: ''.join(f'<div style="flex:1;text-align:center;padding:7px 0;border-radius:9px;font:600 11.5px Inter;{"background:"+t["azul"]+";color:"+t["sobreAzul"] if j==i else "color:"+t["suave"]}">{x}</div>' for j, x in enumerate(opciones))
    caja = lambda contenido: f'<div style="margin-top:8px;padding:2px 16px;border-radius:18px;background:{t["cardS"]};border:1px solid {t["borde"]}"><div style="margin-top:-1px"></div>{contenido}</div>'
    eleg = lambda txt: f'<span style="font:600 12.5px Inter;color:{t["azul"]};display:flex;align-items:center;gap:2px;white-space:nowrap">{txt}{svg("chev",14)}</span>'
    mini_dock = ''.join([icono_gen(t, oscuro, 'msg', 22), icono_jb('musica', 22, t), icono_gen(t, oscuro, 'tienda', 22), icono_gen(t, oscuro, 'web', 22), icono_gen(t, oscuro, 'pago', 22)])
    return f'''<div style="position:absolute;inset:0;background:{t['bg']}"></div>{barra_estado(t)}
    <div style="position:relative;padding:14px 20px 0">
      <div style="font:800 22px {t['fTit']};color:{t['fuerte']}">Inicio y pantallas</div>
      <div style="font:500 12px Inter;color:{t['tenue']};margin-top:2px">Son partes del launcher, no widgets: se prenden y apagan acá.</div>
      {titgrupo(t, 'PANTALLAS', 'padding:16px 2px 2px')}
      {caja(fila_ajuste(t,'Panel JB · izquierda','Tus apps JB, Hoy y Para vos',interruptor(t,True))
           + f'<div style="padding:12px 0;border-top:1px solid {t["borde"]}"><div style="font:600 14px Inter;color:{t["fuerte"]}">Calendario · derecha</div>'
             f'<div style="display:flex;gap:4px;margin-top:9px;padding:3px;border-radius:11px;background:{t["bg"]}">{seg(["Completo","Widget en una página","Apagado"],0)}</div></div>'
           + fila_ajuste(t,'Agregar una página','Vacía, para poner apps o widgets a mano',eleg('Agregar')))}
      {titgrupo(t, 'EN EL INICIO', 'padding:16px 2px 2px')}
      {caja(fila_ajuste(t,'Reloj','Digital · 24 h · con clima, alarma y evento',interruptor(t,True))
           + fila_ajuste(t,'Dock',f'<span style="display:inline-flex;gap:4px;margin-top:5px">{mini_dock}</span>',interruptor(t,True))
           + fila_ajuste(t,'Barra de búsqueda','Google: búsqueda, voz y Lens · apagada',interruptor(t,False))
           + fila_ajuste(t,'Apps en el inicio','Ninguna: las ponés vos desde el Panel JB',eleg('Ninguna')))}
      <div style="font:500 11px/1.45 Inter;color:{t['tenue']};margin:12px 4px 0">Prender o apagar estas partes no cambia ningún ajuste de Android ni de la marca del celular.</div>
    </div>{navegacion(t)}'''

def inicio_cfg(oscuro, **cfg):
    """inicio() con una configuración puntual (reloj, formato, dock, búsqueda, fila)."""
    prev = dict(CFG); CFG.update(cfg)
    try: return inicio(oscuro, nav=cfg.get('_nav', 'gesto'))
    finally: CFG.clear(); CFG.update(prev)

# ------------------------------------------------------------------ CSS, página y composiciones
CSS = f'''
@font-face{{font-family:Inter;font-weight:300;src:url({F('Inter-400.ttf')})}}
@font-face{{font-family:Inter;font-weight:400;src:url({F('Inter-400.ttf')})}}
@font-face{{font-family:Inter;font-weight:500;src:url({F('Inter-500.ttf')})}}
@font-face{{font-family:Inter;font-weight:600;src:url({F('Inter-600.ttf')})}}
@font-face{{font-family:Inter;font-weight:700;src:url({F('Inter-700.ttf')})}}
@font-face{{font-family:Inter;font-weight:800;src:url({F('Inter-800.ttf')})}}
@font-face{{font-family:Cinzel;font-weight:400;src:url({F('cinzel-latin-400-normal.woff2')})}}
@font-face{{font-family:Cinzel;font-weight:600;src:url({F('cinzel-latin-600-normal.woff2')})}}
@font-face{{font-family:Cinzel;font-weight:700 800;src:url({F('cinzel-latin-700-normal.woff2')})}}
@font-face{{font-family:Cormorant;font-weight:500;src:url({F('cormorant-garamond-latin-500-normal.woff2')})}}
@font-face{{font-family:Cormorant;font-weight:600;src:url({F('cormorant-garamond-latin-600-normal.woff2')})}}
@font-face{{font-family:Cormorant;font-weight:500;font-style:italic;src:url({F('cormorant-garamond-latin-500-italic.woff2')})}}
@font-face{{font-family:Runic;src:url({F('noto-sans-runic-runic-400-normal.woff2')})}}
*{{box-sizing:border-box;margin:0;font-feature-settings:"lnum" 1 !important}} body{{font-family:Inter;-webkit-font-smoothing:antialiased;font-variant-numeric:lining-nums}} text{{font-variant-numeric:lining-nums}}
.tel{{width:412px;height:915px;position:relative;overflow:hidden;border-radius:44px;flex:none}}
.marco{{padding:10px;border-radius:54px;background:linear-gradient(160deg,#3f3f46,#18181b 40%,#09090b);box-shadow:0 30px 60px rgba(0,0,0,.45),inset 0 0 0 1.5px rgba(255,255,255,.12);flex:none;position:relative}}
.marco::after{{content:"";position:absolute;top:24px;left:50%;width:12px;height:12px;margin-left:-6px;border-radius:6px;background:#000;box-shadow:inset 0 0 0 2px #1f1f23}}
.fondo{{position:absolute;inset:0}} .trazas{{position:absolute;inset:0;width:100%;height:100%;overflow:hidden}}
.estado{{position:relative;height:40px;padding:12px 26px 0;display:flex;justify-content:space-between;font:600 14px Inter}}
.titgrupo{{position:relative;padding:0 26px 12px}}
.grid{{position:relative;display:grid;grid-template-columns:repeat(4,1fr);row-gap:18px;padding:0 14px 14px}}
.app{{display:flex;flex-direction:column;align-items:center;gap:7px}}
.nom{{font:500 11.5px Inter;white-space:nowrap}}
.chip{{display:inline-flex;align-items:center;gap:6px;padding:7px 11px;border-radius:999px;font:600 12px Inter;white-space:nowrap;backdrop-filter:blur(14px)}}
.boton{{display:inline-flex;align-items:center;gap:5px;padding:8px 13px;border-radius:12px;font:600 13px Inter}}
.puntos{{position:absolute;left:0;right:0;display:flex;justify-content:center;gap:6px}} .puntos span{{height:6px;border-radius:3px;display:block}}
.dock{{position:absolute;left:14px;right:14px;height:78px;border-radius:28px;display:flex;justify-content:space-around;align-items:center;backdrop-filter:blur(22px)}}
.gesto{{position:absolute;bottom:9px;left:50%;width:120px;margin-left:-60px;height:4.5px;border-radius:3px;opacity:.75}}
.redondo{{width:52px;height:52px;border-radius:26px;display:flex;align-items:center;justify-content:center;backdrop-filter:blur(14px)}}
/* animaciones de los fondos: todas con período L (o divisor) para que el GIF empalme */
@keyframes gira{{to{{transform:rotate(var(--giro))}}}}
.gira{{animation:gira {L}ms linear infinite}}
@keyframes late{{0%,100%{{opacity:.35}}50%{{opacity:1}}}}
.late{{animation:late {L//2}ms ease-in-out infinite}}
@keyframes pulso{{from{{stroke-dashoffset:0}}to{{stroke-dashoffset:-100}}}}
.pulso{{stroke-dasharray:7 93;animation:pulso {L}ms linear infinite}}
@keyframes sube{{0%{{transform:translate(0,var(--alto));opacity:0}}15%{{opacity:1}}85%{{opacity:1}}100%{{transform:translate(var(--dx),0);opacity:0}}}}
.sube{{animation:sube linear infinite}}
@keyframes cae{{0%{{transform:translate(0,-10px)}}100%{{transform:translate(var(--dx),var(--alto))}}}}
.cae{{animation:cae linear infinite}}
@keyframes runa{{0%,100%{{opacity:.35}}8%{{opacity:1}}22%{{opacity:.35}}}}
.runa{{animation:runa {L}ms linear infinite}}
@keyframes ola{{0%,100%{{transform:translate(-30px,0) scale(1,1)}}50%{{transform:translate(40px,14px) scale(1.15,.85)}}}}
.ola{{animation:ola {L}ms ease-in-out infinite;transform-box:fill-box;transform-origin:center}}
'''
JS = "<script>window.fijar=ms=>document.getAnimations().forEach(a=>{a.pause();a.currentTime=ms;});</script>"

def tel(html, marco=True):
    t = f'<div class="tel">{html}</div>'
    return f'<div class="marco">{t}</div>' if marco else t

def pagina(cuerpo, fondo_pag, ancho):
    return f'<!doctype html><html><head><meta charset="utf-8"><style>{CSS}</style>{JS}</head><body style="background:{fondo_pag};width:{ancho}px">{cuerpo}</body></html>'

def rotulo(txt, sub, oscuro=True):
    c = '#FAFAFA' if oscuro else '#18181B'; s = '#A1A1AA' if oscuro else '#71717A'
    return f'<div style="text-align:center;margin-top:22px"><div style="font:700 20px Inter;color:{c}">{txt}</div><div style="font:500 14px Inter;color:{s};margin-top:4px">{sub}</div></div>'

FONDO_OSC = 'radial-gradient(80% 60% at 50% 0%, #172554 0%, #09090B 60%)'
FONDO_CLA = 'radial-gradient(80% 60% at 50% 0%, #dbeafe 0%, #F4F4F5 60%)'
FONDOS_PAG = {('arcano', True): 'radial-gradient(80% 60% at 50% 0%, #3b1d6e 0%, #0b0714 62%)', ('arcano', False): 'radial-gradient(80% 60% at 50% 0%, #f5e3bd 0%, #efe6d3 60%)',
              ('runico', True): 'radial-gradient(80% 60% at 50% 0%, #0f3b3f 0%, #05100f 62%)', ('runico', False): 'radial-gradient(80% 60% at 50% 0%, #cfe8ef 0%, #eef4f6 60%)'}

def composicion(items, oscuro=True, titulo=None, flechas=False, fondo_pag=None):
    """items = [(estilo, función de pantalla, rótulo, subrótulo)]; la función recibe oscuro."""
    global EST
    cols = []
    for i, (e, fn, r, s) in enumerate(items):
        EST = e
        cols.append(f'<div style="display:flex;flex-direction:column;align-items:center">{tel(fn())}{rotulo(r, s, oscuro)}</div>')
        if flechas and i < len(items) - 1:
            c = '#60A5FA' if oscuro else '#2563EB'
            cols.append(f'<div style="align-self:center;margin-top:-60px;display:flex;flex-direction:column;align-items:center;gap:6px;font:600 13px Inter;color:{c}"><span style="font-size:30px">⇆</span>deslizá</div>')
    EST = 'circuito'
    tit = ''
    if titulo:
        c = '#FAFAFA' if oscuro else '#18181B'; s = '#A1A1AA' if oscuro else '#52525B'
        tit = f'<div style="text-align:center;padding:56px 0 8px"><div style="font:800 40px Inter;letter-spacing:-.02em;color:{c}">{titulo[0]}</div><div style="font:500 18px Inter;color:{s};margin-top:10px">{titulo[1]}</div></div>'
    n = len(items)
    ancho = n * 432 + (n - 1) * (110 if flechas else 48) + 140
    fp = fondo_pag or (FONDO_OSC if oscuro else FONDO_CLA)
    cuerpo = f'<div id="c" style="padding:30px 70px 60px;background:{fp}">{tit}<div style="display:flex;justify-content:center;gap:{"24px" if flechas else "48px"};margin-top:30px">{"".join(cols)}</div></div>'
    return pagina(cuerpo, '#09090B' if oscuro else '#F4F4F5', ancho), ancho

def con(e, fn, *a):
    """Arma la pantalla fn(*a) con el estilo e (las funciones leen el estilo global al construirse)."""
    def f():
        global EST
        prev = EST; EST = e
        try: return fn(*a)
        finally: EST = prev
    return f

def banner():
    global EST
    EST = 'circuito'; t = T(True)
    peq = lambda h: f'<div style="transform:scale(.62);transform-origin:top left;width:{432*.62}px;height:{935*.62}px">{tel(h)}</div>'
    EST = 'arcano'; ph_a = peq(inicio(True)); EST = 'runico'; ph_r = peq(inicio(True)); EST = 'circuito'; ph_c = peq(inicio(True))
    cuerpo = f'''<div id="c" style="width:1600px;height:640px;position:relative;overflow:hidden;background:#07070a">
      <div style="position:absolute;inset:0">{fondo(t, True, 'xMidYMid slice')}</div>
      <div style="position:absolute;left:96px;top:140px;width:600px">
        <div style="display:flex;align-items:center;gap:18px"><img src="{F('launcher.svg')}" style="width:84px;height:84px;border-radius:22px;box-shadow:0 12px 30px rgba(0,0,0,.5)">
          <div style="font:800 64px Inter;letter-spacing:-.03em;color:#FAFAFA">Launcher <span style="color:#60A5FA">JB</span></div></div>
        <div style="font:500 24px/1.45 Inter;color:#D4D4D8;margin-top:28px">La pantalla de inicio de mi celular, hecha a medida:
          todas las apps JB juntas, el calendario a un deslizamiento y estilos que cambian todo.</div>
        <div style="display:flex;gap:10px;margin-top:26px;font:600 15px Inter">
          <span style="padding:8px 14px;border-radius:999px;background:rgba(59,130,246,.18);color:#BFDBFE;border:1px solid rgba(96,165,250,.4)">Circuito</span>
          <span style="padding:8px 14px;border-radius:999px;background:rgba(124,58,237,.2);color:#E9C46A;border:1px solid rgba(233,196,106,.4);font-family:Cinzel">Arcano</span>
          <span style="padding:8px 14px;border-radius:999px;background:rgba(20,184,166,.16);color:#99F6E4;border:1px solid rgba(94,234,212,.4);font-family:Cinzel">Rúnico</span>
          <span style="padding:8px 14px;border-radius:999px;background:rgba(255,255,255,.06);color:#D4D4D8;border:1px solid rgba(255,255,255,.14)">Claro · Oscuro · Auto</span></div>
      </div>
      <div style="position:absolute;right:40px;top:40px;display:flex;gap:22px;transform:rotate(-4deg) scale(.92);transform-origin:right top">
        <div style="margin-top:70px">{ph_a}</div><div>{ph_c}</div><div style="margin-top:70px">{ph_r}</div></div>
    </div>'''
    return pagina(cuerpo, '#07070a', 1600), 1600

def capas():
    """Diagrama en capas: fondo (propio o Wallpaper Engine) · Launcher JB transparente · sistema."""
    global EST
    EST = 'runico'; t = T(True)
    capa = lambda contenido, z, borde: (f'<div style="position:absolute;left:0;top:0;width:412px;height:915px;border-radius:44px;overflow:hidden;'
                                        f'transform:translateZ({z}px);border:2px solid {borde};box-shadow:0 30px 60px rgba(0,0,0,.35)">{contenido}</div>')
    fondo_c = fondo(t, True)
    launcher_c = f'<div style="position:absolute;inset:0;background:rgba(255,255,255,.03)"></div>{inicio(True, con_fondo=False, con_sistema=False)}'
    sistema_c = f'<div style="position:absolute;inset:0;background:rgba(255,255,255,.02)"></div>{barra_estado(t)}{navegacion(t)}'
    EST = 'circuito'
    etiqueta = lambda top, n, tit, sub, col: (f'<div style="position:absolute;left:1000px;top:{top}px;width:470px">'
        f'<div style="display:flex;align-items:center;gap:12px"><div style="width:36px;height:36px;border-radius:18px;background:{col};color:#09090B;font:800 17px Inter;display:flex;align-items:center;justify-content:center">{n}</div>'
        f'<div style="font:800 24px Inter;color:#FAFAFA">{tit}</div></div><div style="font:500 16px/1.5 Inter;color:#A1A1AA;margin:8px 0 0 48px">{sub}</div></div>')
    cuerpo = f'''<div id="c" style="width:1560px;height:1100px;position:relative;overflow:hidden;background:{FONDO_OSC}">
      <div style="position:absolute;left:70px;top:50px;font:800 40px Inter;color:#FAFAFA;letter-spacing:-.02em">Cómo se apila la pantalla</div>
      <div style="position:absolute;left:70px;top:106px;font:500 18px Inter;color:#A1A1AA">El launcher es transparente: debajo puede ir su propio fondo animado o el de cualquier app de fondos.</div>
      <div style="position:absolute;left:290px;top:300px;perspective:2400px">
        <div style="position:relative;width:412px;height:915px;transform:rotateX(58deg) rotateZ(-38deg) scale(.74);transform-style:preserve-3d;transform-origin:center 50%">
          {capa(fondo_c, 0, 'rgba(94,234,212,.5)')}{capa(launcher_c, 190, 'rgba(96,165,250,.6)')}{capa(sistema_c, 380, 'rgba(255,255,255,.35)')}
        </div></div>
      {etiqueta(300, 3, 'Sistema (Android)', 'Barra de arriba, notificaciones y navegación. No las toca el launcher.', '#E4E4E7')}
      {etiqueta(540, 2, 'Launcher JB', 'Reloj, colección JB, apps, dock y paneles. Fondo transparente, con el estilo elegido.', '#60A5FA')}
      {etiqueta(790, 1, 'Fondo de pantalla', 'El animado del estilo (Circuito, Arcano, Rúnico), una foto propia, o el fondo del sistema: Wallpaper Engine u otro fondo animado de Android.', '#5EEAD4')}
    </div>'''
    return pagina(cuerpo, '#09090B', 1560), 1560

def muestrario_iconos():
    """La misma colección con el marco y el tinte de cada estilo, en oscuro y en claro."""
    global EST
    tarjetas = ''
    for o in (True, False):
        fila = ''
        for e in ['circuito', 'arcano', 'runico']:
            EST = e; t = T(o)
            ics = ''.join(f'<div style="display:flex;flex-direction:column;align-items:center;gap:6px">{icono_jb(k,52,t)}<span style="font:500 11px Inter;color:{t["fuerte"]}">{JB[k][0].replace(" JB","")}</span></div>' for k in ['serie','trabajo','calendario','musica'])
            ics += ''.join(f'<div style="display:flex;flex-direction:column;align-items:center;gap:6px">{icono_gen(t,o,g,52)}<span style="font:500 11px Inter;color:{t["fuerte"]}">{n}</span></div>' for g, n in [('tel','Teléfono'),('msg','Mensajes'),('cam','Cámara'),('bank','Banco')])
            fila += (f'<div style="flex:1;position:relative;border-radius:26px;overflow:hidden;border:1px solid {t["borde"]};height:330px">{fondo(t, o, "xMidYMid slice")}'
                     f'<div style="position:relative;padding:22px 22px 0"><div style="font:700 20px {t["fTit"]};color:{t["fuerte"]}">{NOMBRE_EST[e]} <span style="font:500 13px Inter;color:{t["tenue"]}">· {"oscuro" if o else "claro"}</span></div>'
                     f'<div style="display:grid;grid-template-columns:repeat(4,1fr);row-gap:18px;margin-top:22px;padding:18px 6px;border-radius:20px;background:{t["card"]};backdrop-filter:blur(16px);border:1px solid {t["borde"]}">{ics}</div></div></div>')
        tarjetas += f'<div style="display:flex;gap:24px;margin-top:24px">{fila}</div>'
    EST = 'circuito'
    cuerpo = (f'<div id="c" style="padding:50px 60px 60px;background:{FONDO_OSC}"><div style="font:800 40px Inter;color:#FAFAFA;letter-spacing:-.02em;text-align:center">Íconos que cambian con el estilo</div>'
              f'<div style="font:500 18px Inter;color:#A1A1AA;margin-top:10px;text-align:center">Las apps JB se tiñen con el color del estilo; las demás toman su marco: vidrio, filigrana dorada o piedra con escarcha.</div>{tarjetas}</div>')
    return pagina(cuerpo, '#09090B', 1560), 1560

def relojes():
    """El reloj del inicio: DIGITAL (24 h o 12 h) o DE AGUJAS, en cada estilo. Las agujas van sobre un disco
    liso propio, para que ningún adorno tape los números."""
    global EST
    def caja(e, contenido, tit, sub):
        global EST
        EST = e; t = T(True)
        return (f'<div style="flex:1;position:relative;height:470px;border-radius:30px;overflow:hidden;border:1px solid {t["borde"]}">{fondo(t, True, "xMidYMid slice", simple=True)}'
                f'<div style="position:absolute;inset:0 0 70px;display:flex;align-items:center;justify-content:center">{contenido(t)}</div>'
                f'<div style="position:absolute;left:24px;bottom:20px"><div style="font:700 19px {t["fTit"]};color:{t["fuerte"]}">{tit}</div><div style="font:500 13px Inter;color:{t["tenue"]};margin-top:4px">{sub}</div></div></div>')
    def dig(formato):
        def f(t):
            prev = CFG['formato']; CFG['formato'] = formato
            h, m, ampm = texto_hora('21:40'); CFG['formato'] = prev
            fh = {'arcano': '500 118px/1 Cormorant', 'runico': '400 104px/1 Cinzel'}.get(EST, '300 118px/1 Inter')
            sep = '·' if EST == 'runico' else ':'
            suf = f'<span style="font:600 24px Inter;color:{t["azul"]};margin-left:8px">{ampm}</span>' if ampm else ''
            return (f'<div style="text-align:center"><div style="font:600 13px Inter;letter-spacing:.3em;color:{t["azul"]}">MIÉRCOLES 23 · DIC</div>'
                    f'<div style="font:{fh};letter-spacing:-.03em;color:{t["fuerte"]};margin-top:8px">{h}<span style="color:{t["azul"]}">{sep}</span>{m}{suf}</div>'
                    f'<div style="font:600 14px Inter;color:{t["suave"]};margin-top:14px">{"Formato 24 horas" if formato == 24 else "Formato 12 horas"}</div></div>')
        return f
    ag = lambda t: esfera(t, True, 330, '21:40')
    fila1 = (caja('circuito', dig(24), 'Digital · 24 h', 'Circuito') + caja('arcano', dig(12), 'Digital · 12 h', 'Arcano · con «p. m.»')
             + caja('runico', dig(24), 'Digital · 24 h', 'Rúnico'))
    fila2 = (caja('circuito', ag, 'Agujas', 'Circuito · minutero de 60 marcas y segundero azul') + caja('arcano', ag, 'Agujas · esfera de grimorio', 'Arcano · romanos sobre disco propio')
             + caja('runico', ag, 'Agujas · anillo de runas', 'Rúnico · «noche · luna» girando alrededor'))
    EST = 'circuito'
    cuerpo = (f'<div id="c" style="padding:50px 60px 60px;background:{FONDO_OSC}"><div style="font:800 40px Inter;color:#FAFAFA;letter-spacing:-.02em;text-align:center">El reloj: digital o de agujas, en cada estilo</div>'
              f'<div style="font:500 18px Inter;color:#A1A1AA;margin-top:10px;text-align:center">El digital, en 24 o 12 horas. El de agujas lleva los números sobre un disco propio: ningún adorno los tapa. También se puede apagar.</div>'
              f'<div style="display:flex;gap:24px;margin-top:34px">{fila1}</div><div style="display:flex;gap:24px;margin-top:24px">{fila2}</div></div>')
    return pagina(cuerpo, '#09090B', 1560), 1560

def comp(*a, **k): return lambda: composicion(*a, **k)

TRABAJOS = {
  'banner': banner,
  'pantallas': comp([('circuito', lambda: panel(True), 'Panel JB', 'a la izquierda'), ('circuito', lambda: inicio(True), 'Inicio', 'la primera que ves'),
                     ('circuito', lambda: calendario(True), 'Calendario', 'a la derecha')], True, ('Tres pantallas, un deslizamiento', 'Panel ← Inicio → Calendario'), flechas=True),
  'claro-oscuro': comp([('circuito', lambda: inicio(False), 'Claro', 'de día'), ('circuito', lambda: inicio(True), 'Oscuro', 'de noche')], True),
  'claro-oscuro-panel': comp([('circuito', lambda: panel(False), 'Panel JB · claro', ''), ('circuito', lambda: calendario(False), 'Calendario · claro', '')], False),
  'cajon': comp([('circuito', lambda: cajon(True), 'Todas las apps', 'deslizando hacia arriba'), ('circuito', lambda: ajustes_tema(True), 'Tema', 'claro · oscuro · automático')], True),
  'bloqueo': comp([('circuito', lambda: bloqueo(False, '14:00', 'Miércoles 23 de diciembre', 'En 30 min · Comprar térmicas'), 'Bloqueo de día', 'fondo claro'),
                   ('circuito', lambda: bloqueo(True, '22:30', 'Miércoles 23 de diciembre', 'Mañana 10:00 · Cambio de tablero'), 'Bloqueo de noche', 'fondo oscuro')], True),
  'estilos': comp([('circuito', lambda: inicio(True), 'Circuito', DESC_EST['circuito']), ('arcano', lambda: inicio(True), 'Arcano', DESC_EST['arcano']),
                   ('runico', lambda: inicio(True), 'Rúnico', DESC_EST['runico'])], True, ('Un launcher, tres estilos', 'Cada estilo cambia fondo, íconos, reloj y tipografías — en oscuro…')),
  'estilos-claro': comp([('circuito', lambda: inicio(False), 'Circuito', 'claro'), ('arcano', lambda: inicio(False), 'Arcano', 'claro · pergamino'),
                         ('runico', lambda: inicio(False), 'Rúnico', 'claro · escarcha')], False, ('…y en claro', 'El modo automático pasa de uno al otro según la hora')),
  'arcano': comp([('arcano', lambda: panel(True), 'Panel JB', 'Arcano · oscuro'), ('arcano', lambda: calendario(True), 'Calendario', 'Arcano · oscuro'),
                  ('arcano', lambda: bloqueo(False, '14:00', 'Miércoles 23 de diciembre', 'En 30 min · Comprar térmicas'), 'Bloqueo', 'Arcano · claro, de día')],
                 True, ('Arcano', 'Círculos de transmutación que giran, polvo dorado y tipografía de grimorio'), fondo_pag=FONDOS_PAG[('arcano', True)]),
  'runico': comp([('runico', lambda: panel(False), 'Panel JB', 'Rúnico · claro'), ('runico', lambda: calendario(True), 'Calendario', 'Rúnico · oscuro'),
                  ('runico', lambda: bloqueo(True, '22:30', 'Miércoles 23 de diciembre', 'Mañana 10:00 · Cambio de tablero'), 'Bloqueo', 'Rúnico · oscuro, de noche')],
                 True, ('Rúnico', 'Aurora boreal, nieve que cae y las 24 runas del futhark encendiéndose en ola'), fondo_pag=FONDOS_PAG[('runico', True)]),
  'estilo-y-fondo': comp([('arcano', lambda: selector_estilo(True), 'Elegir estilo y fondo', 'incluye «el fondo del sistema»'),
                          ('runico', lambda: ajustes_tema(False), 'Tema claro / oscuro', 'va aparte del estilo')], True),
  'ideas': comp([('circuito', lambda: busqueda(True), 'Buscar en todo', 'contactos, trabajos, presupuestos y acciones'),
                 ('circuito', lambda: modo_obra(False), 'Modo Obra', 'opcional, por horario')], True),
  'android': comp([('circuito', lambda: inicio_cfg(True, busqueda=True, fila=True), 'Samsung, Motorola, Pixel…', 'con gestos'),
                   ('circuito', lambda: inicio_cfg(True, busqueda=True, fila=True, _nav='botones'), 'Xiaomi (HyperOS)', 'con la barra de tres botones')], True,
                  ('Cualquier Android, sin pisar nada', 'Peor caso: búsqueda y una fila de apps prendidas (vienen apagadas). Todo se acomoda arriba de la navegación')),
  'inicio-libre': comp([('circuito', lambda: inicio(True), 'Por defecto', 'reloj y dock, nada más'),
                        ('arcano', lambda: inicio_cfg(True, reloj='agujas'), 'Reloj de agujas', 'Arcano · esfera de grimorio'),
                        ('runico', lambda: inicio_cfg(False, formato=12), 'Digital 12 h', 'Rúnico claro'),
                        ('circuito', lambda: inicio_cfg(True, reloj=None, dock=False), 'Todo apagado', 'solo el fondo')],
                       True, ('El inicio, libre', 'Viene casi vacío. Cada parte se prende o se apaga en Ajustes, y las apps las ponés vos')),
  'ajustes-inicio': comp([('circuito', lambda: ajustes_inicio(True), 'Inicio y pantallas', 'cada parte se prende o se apaga'),
                          ('circuito', lambda: panel(True), 'Panel JB', 'todas las apps JB a mano')], True),
  'capas': capas, 'iconos-estilos': muestrario_iconos, 'relojes': relojes, 'runas': runas_explicadas,
  'panel-para-vos': comp([('circuito', lambda: panel(True), 'Panel JB · Hoy', 'lo del día, de todas las apps JB'),
                          ('circuito', lambda: panel_sugerencias(True), 'Panel JB · Para vos', 'avisos y sugerencias, sin publicidad')], True),
  'reloj-y-clima': comp([('circuito', lambda: ajustes_reloj(True), 'Reloj y clima', 'formato y datos debajo del reloj'),
                         ('circuito', lambda: pronostico(True), 'Pronóstico', 'tocando el clima del inicio')], True),
  'arcano-variantes': comp([('arcano', conv({'arcano': 'mayor'}, lambda: inicio(True)), 'Círculo mayor', 'oscuro · predeterminado'),
                            ('arcano', conv({'arcano': 'alquimico'}, lambda: inicio(False)), 'Círculo alquímico', 'claro · predeterminado'),
                            ('arcano', conv({'arcano': 'alquimico'}, lambda: inicio(True)), 'Alquímico', 'también en oscuro'),
                            ('arcano', conv({'arcano': 'dos'}, lambda: inicio(True)), 'Dos círculos', 'la primera versión')],
                           True, ('Arcano: variantes del fondo', 'Un solo círculo grande en el centro, y otro estilo de círculo para el modo claro'), fondo_pag=FONDOS_PAG[('arcano', True)]),
  'arcano-deslizar': comp([('arcano', lambda: solo_fondo(True, 0, 'PANEL · ★5'), '← Panel', 'pentagrama'),
                           ('arcano', lambda: solo_fondo(True, 1, 'INICIO · ★7'), 'Inicio', 'heptagrama'),
                           ('arcano', lambda: solo_fondo(True, 2, 'CALENDARIO · ★8'), 'Calendario →', 'octagrama')],
                          True, ('El círculo cambia al deslizar', 'Gira con el dedo y su estrella se transforma de pantalla en pantalla'), flechas=True, fondo_pag=FONDOS_PAG[('arcano', True)]),
}
GIFS = {'fondo-circuito': ('circuito', True), 'fondo-arcano': ('arcano', True), 'fondo-arcano-claro': ('arcano', False), 'fondo-runico': ('runico', True)}

async def hacer_gif(b, nombre, estilo, oscuro=True, cuadros=60, ancho_salida=300):
    """Recorre un ciclo completo (L ms) del inicio con el fondo animado y arma un GIF con paleta propia."""
    global EST
    EST = estilo; html = pagina(f'<div id="c" style="width:412px">{tel(inicio(oscuro), marco=False)}</div>', '#000', 412); EST = 'circuito'
    f = pathlib.Path(tempfile.gettempdir()) / f'_{nombre}.html'; f.write_text(html, encoding='utf-8')
    pg = await b.new_page(viewport={'width': 412, 'height': 915}, device_scale_factor=1)
    await pg.goto(f.as_uri()); await pg.wait_for_timeout(500)
    tmp = pathlib.Path(tempfile.mkdtemp())
    for i in range(cuadros):
        await pg.evaluate(f'fijar({i * L / cuadros})')
        await pg.locator('.tel').screenshot(path=str(tmp / f'{i:03d}.png'), omit_background=True)
    await pg.close()
    fps = cuadros * 1000 / L
    vf = f'fps={fps:.3f},scale={ancho_salida}:-1:flags=lanczos'
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-framerate', f'{fps:.3f}', '-i', str(tmp / '%03d.png'), '-vf', f'{vf},palettegen=max_colors=160:stats_mode=full', str(tmp / 'pal.png')], check=True)
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-framerate', f'{fps:.3f}', '-i', str(tmp / '%03d.png'), '-i', str(tmp / 'pal.png'),
                    '-lavfi', f'{vf}[x];[x][1:v]paletteuse=dither=bayer:bayer_scale=4', '-loop', '0', str(SALIDA / f'{nombre}.gif')], check=True)
    shutil.rmtree(tmp)

async def main():
    solo = sys.argv[1:]
    async with async_playwright() as p:
        chrome = '/usr/bin/google-chrome'  # si no está, usa el Chromium de Playwright
        b = await p.chromium.launch(args=['--allow-file-access-from-files'], **({'executable_path': chrome} if pathlib.Path(chrome).exists() else {}))
        for nombre, fn in TRABAJOS.items():
            if solo and nombre not in solo: continue
            html, ancho = fn()
            f = pathlib.Path(tempfile.gettempdir()) / f'_{nombre}.html'; f.write_text(html, encoding='utf-8')
            pg = await b.new_page(viewport={'width': ancho, 'height': 800}, device_scale_factor=1.5 if nombre == 'banner' else 1.25)
            await pg.goto(f.as_uri()); await pg.wait_for_timeout(500)
            await pg.evaluate('fijar(1800)')   # instante «lindo» de las animaciones para la foto fija
            await pg.locator('#c').screenshot(path=str(SALIDA / f'{nombre}.png'))
            await pg.close(); print('·', nombre)
        for nombre, (e, o) in GIFS.items():
            if solo and nombre not in solo and 'gifs' not in solo: continue
            await hacer_gif(b, nombre, e, o); print('·', nombre, '(gif)')
        await b.close()

if __name__ == '__main__':
    asyncio.run(main())
