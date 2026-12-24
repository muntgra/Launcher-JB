# Genera las imágenes conceptuales de Launcher JB (maquetas en HTML → PNG con Chrome).
# Todos los datos son inventados.
import sys, pathlib, asyncio
from playwright.async_api import async_playwright

D = (pathlib.Path(__file__).parent / 'recursos').resolve()
SALIDA = pathlib.Path(__file__).parent.parent.resolve()  # docs/
F = lambda n: (D / n).as_uri()

# ---------- íconos genéricos (glifos propios, sin marcas) ----------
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
}

def svg(n, size=24, color='currentColor', bg='#000'):
    return f'<svg viewBox="0 0 24 24" width="{size}" height="{size}" fill="{color}" style="color:{color}">{G[n].replace("BG", bg)}</svg>'

JB = {  # colección JB: nombre, archivo, subtítulo
 'serie': ('Serie JB', 'logo.png'), 'trabajo': ('Trabajo', 'trabajo.png'), 'gastos': ('Gastos', 'gastos.png'),
 'presupuestos': ('Presupuestos', 'presupuestos.png'), 'calendario': ('Calendario', 'calendario.png'),
 'musica': ('Música JB', 'musica.svg'), 'resenas': ('Reseñas JB', 'resenas.png'), 'launcher': ('Launcher JB', 'launcher.svg'),
}

def T(oscuro):
    if oscuro:
        return dict(bg='#09090B', card='rgba(24,24,27,.66)', cardS='#131315', borde='rgba(255,255,255,.08)', fuerte='#FAFAFA',
                    suave='#D4D4D8', tenue='#A1A1AA', azul='#60A5FA', azulF='rgba(59,130,246,.16)', verde='#34D399', rojo='#F87171',
                    ambar='#FBBF24', ico1='#2c2c33', ico2='#0b0b0e', glifo='#E4E4E7', glifoBg='#141417')
    return dict(bg='#F4F4F5', card='rgba(255,255,255,.72)', cardS='#FFFFFF', borde='rgba(24,24,27,.08)', fuerte='#18181B',
                suave='#3F3F46', tenue='#71717A', azul='#2563EB', azulF='#E0EAFF', verde='#047857', rojo='#B91C1C',
                ambar='#B45309', ico1='#FFFFFF', ico2='#E4E4E7', glifo='#2563EB', glifoBg='#F1F1F3')

def fondo(t, oscuro, variante=0):
    """Fondo «Circuito JB»: degradé con brillo azul y trazas finas tipo plano eléctrico."""
    a = .10 if oscuro else .09
    base = ("radial-gradient(120% 60% at 85% 0%, rgba(59,130,246,.34), transparent 60%),"
            "radial-gradient(90% 50% at 0% 100%, rgba(37,99,235,.22), transparent 65%),"
            "linear-gradient(180deg,#0c0d12,#050507)") if oscuro else (
            "radial-gradient(120% 60% at 85% 0%, rgba(96,165,250,.40), transparent 60%),"
            "radial-gradient(90% 50% at 0% 100%, rgba(147,197,253,.45), transparent 65%),"
            "linear-gradient(180deg,#f8fafc,#e9edf3)")
    col = '#93C5FD' if oscuro else '#2563EB'
    trazas = f'''<svg class="trazas" viewBox="0 0 412 915" preserveAspectRatio="none" style="opacity:{a*4}">
      <g stroke="{col}" stroke-width="1" fill="none" opacity=".55">
        <path d="M-10 140H120l30 30H260l40-40H430"/><path d="M-10 420H60l40 40H230l30-30H430"/>
        <path d="M330 -10V60l-30 30V250"/><path d="M80 915V780l40-40V610"/><path d="M-10 690H150l30-30H300l40 40H430"/>
        <path d="M200 915V840l-30-30"/><path d="M370 915V760l-40-40V560"/>
      </g>
      <g fill="{col}" opacity=".8"><circle cx="150" cy="170" r="3"/><circle cx="300" cy="130" r="3"/><circle cx="100" cy="460" r="3"/>
        <circle cx="300" cy="90" r="3"/><circle cx="120" cy="740" r="3"/><circle cx="180" cy="660" r="3"/><circle cx="330" cy="720" r="3"/><circle cx="260" cy="430" r="3"/></g>
    </svg>'''
    return f'<div class="fondo" style="background:{base}"></div>{trazas}'

def icono_jb(k, size=56):
    n, f = JB[k]
    return f'<img src="{F(f)}" style="width:{size}px;height:{size}px;border-radius:{size*0.27}px;display:block;box-shadow:0 6px 16px rgba(0,0,0,.28)">'

def icono_gen(t, oscuro, g, size=56):
    """Ícono temático para apps de otros: mismo marco que la colección JB, glifo monocromo."""
    bgc = f'linear-gradient(135deg,{t["ico1"]},{t["ico2"]})'
    borde = 'rgba(255,255,255,.09)' if oscuro else 'rgba(24,24,27,.07)'
    glow = 'radial-gradient(60% 60% at 45% 50%, rgba(59,130,246,.22), transparent 70%),' if oscuro else ''
    return (f'<div style="width:{size}px;height:{size}px;border-radius:{size*0.27}px;background:{glow}{bgc};border:1px solid {borde};'
            f'display:flex;align-items:center;justify-content:center;box-shadow:0 6px 16px rgba(0,0,0,{.28 if oscuro else .08})">'
            f'{svg(g, size*0.46, t["glifo"], t["ico2"] if not oscuro else "#111114")}</div>')

def app(t, oscuro, nombre, k=None, g=None, size=56, punto=False):
    ic = icono_jb(k, size) if k else icono_gen(t, oscuro, g, size)
    dot = f'<div style="position:absolute;top:-3px;right:-3px;width:16px;height:16px;border-radius:9px;background:#F59E0B;border:2px solid {t["bg"]};font:700 9px Inter;color:#000;display:flex;align-items:center;justify-content:center">2</div>' if punto else ''
    return (f'<div class="app"><div style="position:relative">{ic}{dot}</div>'
            f'<div class="nom" style="color:{t["fuerte"]}">{nombre}</div></div>')

def barra_estado(t, hora='08:50'):
    c = t['fuerte']
    return f'''<div class="estado" style="color:{c}"><span>{hora}</span><span style="display:flex;gap:6px;align-items:center">
      {svg('wifi',15,c)}<svg width="16" height="12" viewBox="0 0 16 12"><g fill="{c}"><rect x="0" y="8" width="3" height="4" rx=".6"/><rect x="4.3" y="5.5" width="3" height="6.5" rx=".6"/><rect x="8.6" y="3" width="3" height="9" rx=".6"/><rect x="12.9" y="0" width="3" height="12" rx=".6" opacity=".4"/></g></svg>
      <span style="display:inline-flex;align-items:center;gap:2px"><span style="width:22px;height:11px;border:1.4px solid {c};border-radius:3px;padding:1px;box-sizing:border-box;display:inline-block"><span style="display:block;width:62%;height:100%;background:{c};border-radius:1px"></span></span></span>
      </span></div>'''

def puntos(t, i, n=3, abajo=122):
    return f'<div class="puntos" style="bottom:{abajo}px">' + ''.join(
        f'<span style="width:{18 if j==i else 6}px;background:{t["fuerte"] if j==i else t["tenue"]};opacity:{1 if j==i else .5}"></span>' for j in range(n)) + '</div>'

def gesto(t):
    return f'<div class="gesto" style="background:{t["fuerte"]}"></div>'

def dock(t, oscuro):
    return (f'<div class="dock" style="background:{t["card"]};border:1px solid {t["borde"]}">'
            + icono_gen(t, oscuro, 'tel', 50) + icono_gen(t, oscuro, 'msg', 50) + icono_jb('serie', 50) + icono_jb('musica', 50) + icono_gen(t, oscuro, 'cam', 50)
            + '</div>')

# ---------------- PANTALLAS ----------------
def inicio(oscuro):
    t = T(oscuro)
    jb = ''.join(app(t, oscuro, n, k=k, punto=(k=='serie')) for k, n in
                 [('serie','Serie JB'),('trabajo','Trabajo'),('gastos','Gastos'),('presupuestos','Presupuestos'),
                  ('calendario','Calendario'),('musica','Música JB'),('resenas','Reseñas JB')])
    jb += (f'<div class="app"><div style="width:56px;height:56px;border-radius:15px;border:1.5px dashed {t["tenue"]};opacity:.55;display:flex;align-items:center;justify-content:center;color:{t["tenue"]}">{svg("plus",22)}</div>'
           f'<div class="nom" style="color:{t["tenue"]}">Próxima</div></div>')
    otras = ''.join(app(t, oscuro, n, g=g) for n, g in [('Navegador','web'),('Mapas','map'),('Banco','bank'),('Galería','img'),
                                                        ('Correo','mail'),('Reloj','clock'),('Calculadora','calc'),('Ajustes','gear')])
    return f'''{fondo(t, oscuro)}{barra_estado(t)}
    <div style="position:relative;padding:26px 26px 0">
      <div style="font:600 13px Inter;letter-spacing:.14em;text-transform:uppercase;color:{t['azul']}">Sábado</div>
      <div style="font:200 92px/0.95 Inter;letter-spacing:-.045em;color:{t['fuerte']};margin-top:6px;font-weight:300">08<span style="color:{t['azul']}">:</span>50</div>
      <div style="font:500 17px Inter;color:{t['suave']};margin-top:10px">19 de diciembre de 2026</div>
      <div style="display:flex;gap:8px;margin-top:14px">
        <div class="chip" style="background:{t['card']};border:1px solid {t['borde']};color:{t['suave']}">{svg('cal',13,t['azul'],'transparent')} 10:00 · Cambio de tablero</div>
        <div class="chip" style="background:{t['card']};border:1px solid {t['borde']};color:{t['suave']}">{svg('sun',13,t['ambar'])} 27°</div>
      </div>
    </div>
    <div class="titgrupo" style="color:{t['tenue']};margin-top:30px">COLECCIÓN JB</div>
    <div class="grid">{jb}</div>
    <div class="titgrupo" style="color:{t['tenue']};margin-top:8px">APPS</div>
    <div class="grid">{otras}</div>
    {puntos(t,1)}{dock(t, oscuro)}{gesto(t)}'''

def calendario(oscuro):
    t = T(oscuro)
    dias = []
    # diciembre 2026 empieza martes; semana lun-dom
    eventos = {2:'t',4:'t',9:'c',10:'t',14:'r',19:'t',21:'c',23:'t',24:'f',25:'f',28:'t',31:'f'}
    cel = ['<div></div>']  # lunes 30 nov vacío
    for d in range(1, 32):
        hoy = d == 19
        e = eventos.get(d)
        colp = {'t': t['azul'], 'c': '#F472B6', 'r': t['ambar'], 'f': t['verde']}.get(e, '')
        st = (f'background:{t["azul"]};color:#fff;' if hoy else f'color:{t["fuerte"] if d>=19 else t["tenue"]};')
        dot = f'<span style="width:5px;height:5px;border-radius:3px;background:{"#fff" if hoy else colp};display:block;margin:3px auto 0"></span>' if e else '<span style="height:8px;display:block"></span>'
        cel.append(f'<div style="text-align:center"><div style="width:36px;height:36px;margin:0 auto;border-radius:12px;{st}font:{"700" if hoy else "500"} 15px/36px Inter">{d}</div>{dot}</div>')
    while len(cel) % 7: cel.append('<div></div>')
    sem = ''.join(f'<div style="text-align:center;font:600 11px Inter;color:{t["tenue"]}">{x}</div>' for x in 'LMMJVSD')
    def ev(h, tit, sub, col, tag):
        return (f'<div style="display:flex;gap:12px;align-items:stretch;padding:11px 12px;border-radius:14px;background:{t["cardS"]};border:1px solid {t["borde"]}">'
                f'<div style="width:4px;border-radius:2px;background:{col}"></div>'
                f'<div style="flex:1;min-width:0"><div style="font:600 14px Inter;color:{t["fuerte"]}">{tit}</div>'
                f'<div style="font:500 12px Inter;color:{t["tenue"]};margin-top:3px">{sub}</div></div>'
                f'<div style="text-align:right"><div style="font:700 13px Inter;color:{t["fuerte"]}">{h}</div>'
                f'<div style="font:600 10px Inter;color:{col};margin-top:4px;letter-spacing:.06em">{tag}</div></div></div>')
    return f'''{fondo(t, oscuro)}<div style="position:absolute;inset:0;background:{t['bg']};opacity:.78"></div>{barra_estado(t)}
    <div style="position:relative;padding:18px 20px 0">
      <div style="display:flex;align-items:center;justify-content:space-between">
        <div style="display:flex;align-items:center;gap:10px">{icono_jb('calendario',34)}
          <div><div style="font:700 20px Inter;color:{t['fuerte']}">Diciembre</div><div style="font:500 12px Inter;color:{t['tenue']}">2026 · Calendario JB</div></div></div>
        <div style="display:flex;gap:8px">
          <div class="boton" style="background:{t['cardS']};border:1px solid {t['borde']};color:{t['fuerte']}">Hoy</div>
          <div class="boton" style="background:{t['azul']};color:#fff;border:1px solid transparent">{svg('plus',14,'#fff')} Evento</div></div>
      </div>
      <div style="margin-top:16px;padding:14px 8px 10px;border-radius:20px;background:{t['cardS']};border:1px solid {t['borde']}">
        <div style="display:grid;grid-template-columns:repeat(7,1fr);gap:6px 0">{sem}{''.join(cel)}</div>
      </div>
      <div style="display:flex;gap:12px;margin:12px 4px 0;font:500 11px Inter;color:{t['tenue']}">
        <span><b style="color:{t['azul']}">●</b> Trabajos</span><span><b style="color:#F472B6">●</b> Cumpleaños</span><span><b style="color:{t['ambar']}">●</b> Recordatorios</span><span><b style="color:{t['verde']}">●</b> Feriados</span></div>
      <div class="titgrupo" style="color:{t['tenue']};padding:18px 4px 10px">HOY Y LO PRÓXIMO</div>
      <div style="display:flex;flex-direction:column;gap:8px">
        {ev('10:00','Cambio de tablero seccional','Calle Falsa 123 · Clienta Inventada',t['azul'],'TRABAJO')}
        {ev('18:30','Comprar térmicas y disyuntor','Recordatorio',t['ambar'],'AVISO')}
        {ev('Lun 21','Cumpleaños de Primo Inventado','Cumple 30',  '#F472B6','CUMPLE')}
        {ev('Mié 23','Instalación de tira LED','Pasaje Imaginario 55',t['azul'],'TRABAJO')}
      </div>
    </div>{puntos(t,2,abajo=26)}{gesto(t)}'''

def panel(oscuro):
    t = T(oscuro)
    def card(tit, cuerpo, ic=None, extra=''):
        cab = f'<div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:10px"><div style="display:flex;align-items:center;gap:8px">{ic or ""}<span style="font:700 11px Inter;letter-spacing:.12em;color:{t["tenue"]}">{tit}</span></div>{extra}</div>'
        return f'<div style="padding:14px;border-radius:20px;background:{t["card"]};border:1px solid {t["borde"]};backdrop-filter:blur(18px)">{cab}{cuerpo}</div>'
    def fila(k, tit, sub, cuando):
        return (f'<div style="display:flex;align-items:center;gap:11px;padding:7px 0">{icono_jb(k,34)}'
                f'<div style="flex:1;min-width:0"><div style="font:600 13.5px Inter;color:{t["fuerte"]};white-space:nowrap;overflow:hidden;text-overflow:ellipsis">{tit}</div>'
                f'<div style="font:500 11.5px Inter;color:{t["tenue"]};margin-top:2px">{sub}</div></div>'
                f'<div style="font:500 11px Inter;color:{t["tenue"]}">{cuando}</div></div>')
    rapido = lambda k, n: (f'<div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:7px;padding:12px 4px;border-radius:16px;background:{t["cardS"]};border:1px solid {t["borde"]}">'
                           f'{icono_jb(k,32)}<span style="font:600 11px Inter;color:{t["fuerte"]};text-align:center;line-height:1.2">{n}</span></div>')
    musica = card('AHORA SUENA', f'''<div style="display:flex;align-items:center;gap:12px">
        <div style="width:52px;height:52px;border-radius:12px;background:linear-gradient(135deg,#1e3a8a,#3B82F6 60%,#93C5FD);box-shadow:0 6px 16px rgba(37,99,235,.35)"></div>
        <div style="flex:1;min-width:0"><div style="font:700 15px Inter;color:{t['fuerte']}">Tema Inventado</div><div style="font:500 12px Inter;color:{t['tenue']};margin-top:3px">Banda de Ejemplo · Álbum Demo</div>
          <div style="height:4px;border-radius:2px;background:{t['borde']};margin-top:9px"><div style="width:38%;height:100%;border-radius:2px;background:{t['azul']}"></div></div></div></div>
        <div style="display:flex;justify-content:center;gap:34px;margin-top:12px;color:{t['fuerte']}">{svg('prev',22,t['fuerte'])}<div style="width:40px;height:40px;margin-top:-9px;border-radius:20px;background:{t['azul']};display:flex;align-items:center;justify-content:center">{svg('pause',18,'#fff')}</div>{svg('next',22,t['fuerte'])}</div>''',
        icono_jb('musica',20))
    ultimo = card('LO ÚLTIMO QUE TOCASTE',
        fila('trabajo','Jornada del 18/12 · Trabajos Propios','Editada · $61.000','12 min') +
        fila('presupuestos','Presupuesto «Tablero seccional»','Enviado · $159.972','1 h') +
        fila('gastos','Materiales eléctricos','Gasto · $18.500','ayer') +
        '')
    agenda = card('HOY EN LA AGENDA', f'''
        <div style="display:flex;gap:10px;align-items:center;padding:4px 0"><b style="font:700 13px Inter;color:{t['azul']};width:44px">10:00</b><span style="font:600 13.5px Inter;color:{t['fuerte']}">Cambio de tablero seccional</span></div>
        <div style="display:flex;gap:10px;align-items:center;padding:4px 0"><b style="font:700 13px Inter;color:{t['ambar']};width:44px">18:30</b><span style="font:600 13.5px Inter;color:{t['fuerte']}">Comprar térmicas y disyuntor</span></div>''',
        icono_jb('calendario',20), f'<span style="font:600 12px Inter;color:{t["azul"]}">2 de 5</span>')
    revisar = card('PARA REVISAR', f'''<div style="display:flex;gap:10px">
        <div style="flex:1;padding:10px 12px;border-radius:14px;background:{'rgba(245,158,11,.12)' if oscuro else '#FFFBEB'};border:1px solid {'rgba(245,158,11,.25)' if oscuro else '#FDE68A'}"><div style="font:800 22px Inter;color:{t['ambar']}">2</div><div style="font:500 11.5px Inter;color:{t['suave']};margin-top:2px">cobros sin anotar en Gastos</div></div>
        <div style="flex:1;padding:10px 12px;border-radius:14px;background:{t['azulF']};border:1px solid {t['borde']}"><div style="font:800 22px Inter;color:{t['azul']}">$412.000</div><div style="font:500 11.5px Inter;color:{t['suave']};margin-top:2px">cobrado este mes</div></div></div>''',
        icono_jb('serie',20))
    return f'''{fondo(t, oscuro)}{barra_estado(t)}
    <div style="position:relative;padding:16px 16px 0">
      <div style="display:flex;align-items:center;justify-content:space-between;padding:0 6px 14px">
        <div><div style="font:800 24px Inter;color:{t['fuerte']};letter-spacing:-.02em">Panel JB</div><div style="font:500 12.5px Inter;color:{t['tenue']};margin-top:2px">Buen día, Javier · sábado 19</div></div>
        <div style="width:40px;height:40px;border-radius:20px;background:{t['card']};border:1px solid {t['borde']};display:flex;align-items:center;justify-content:center;color:{t['fuerte']}">{svg('search',18)}</div></div>
      <div style="display:flex;gap:8px;margin-bottom:10px">{rapido('trabajo','Nueva<br>jornada')}{rapido('gastos','Anotar<br>gasto')}{rapido('presupuestos','Nuevo<br>presupuesto')}{rapido('calendario','Nuevo<br>evento')}</div>
      <div style="display:flex;flex-direction:column;gap:10px">{musica}{agenda}{ultimo}{revisar}</div>
    </div>{puntos(t,0,abajo=26)}{gesto(t)}'''

def cajon(oscuro):
    t = T(oscuro)
    chips = ''.join(f'<div class="chip" style="{"background:"+t["azul"]+";color:#fff;border:1px solid transparent" if i==0 else "background:"+t["cardS"]+";color:"+t["suave"]+";border:1px solid "+t["borde"]}">{c}</div>'
                    for i, c in enumerate(['Todas','JB','Trabajo','Comunicación','Dinero','Ocio','Herramientas']))
    lista = [('Ajustes','gear'),('Banco','bank'),('Calculadora','calc'),('Calendario',None,'calendario'),('Cámara','cam'),('Correo','mail'),
             ('Galería','img'),('Gastos',None,'gastos'),('Juegos','game'),('Mapas','map'),('Mensajes','msg'),('Música JB',None,'musica'),
             ('Navegador','web'),('Notas','note'),('Presupuestos',None,'presupuestos'),('Reloj','clock'),('Reseñas JB',None,'resenas'),
             ('Serie JB',None,'serie'),('Teléfono','tel'),('Trabajo',None,'trabajo'),('Videos','play'),('Archivos','folder'),
             ('Linterna','bolt'),('Herramientas','wrench')]
    g = ''.join(app(t, oscuro, x[0], k=(x[2] if len(x)>2 else None), g=x[1], size=52) for x in lista)
    return f'''{fondo(t, oscuro)}<div style="position:absolute;inset:0;background:{t['bg']};opacity:.86;backdrop-filter:blur(30px)"></div>{barra_estado(t)}
    <div style="position:relative;padding:14px 18px 0">
      <div style="width:40px;height:4px;border-radius:2px;background:{t['tenue']};opacity:.5;margin:0 auto 14px"></div>
      <div style="display:flex;align-items:center;gap:10px;padding:13px 16px;border-radius:16px;background:{t['cardS']};border:1px solid {t['borde']};color:{t['tenue']}">
        {svg('search',18)}<span style="font:500 14.5px Inter;flex:1">Buscar apps, contactos, trabajos…</span><span style="font:600 10px Inter;padding:3px 6px;border-radius:6px;border:1px solid {t['borde']}">24</span></div>
      <div style="display:flex;gap:7px;margin:14px -18px 0;padding:0 18px;overflow:hidden">{chips}</div>
      <div class="grid" style="padding:18px 0 0;row-gap:16px">{g}</div>
    </div>{gesto(t)}'''

def bloqueo(oscuro, hora, fecha):
    t = T(oscuro)
    return f'''{fondo(t, oscuro)}{barra_estado(t, '')}
    <div style="position:relative;text-align:center;padding-top:90px">
      <div style="color:{t['fuerte']};opacity:.9">{svg('lock',20,t['fuerte'])}</div>
      <div style="font:600 15px Inter;color:{t['suave']};margin-top:18px">{fecha}</div>
      <div style="font:300 104px/1 Inter;letter-spacing:-.05em;color:{t['fuerte']};margin-top:6px">{hora}</div>
    </div>
    <div style="position:absolute;left:20px;right:20px;bottom:120px;padding:14px;border-radius:20px;background:{t['card']};border:1px solid {t['borde']};backdrop-filter:blur(18px);display:flex;gap:12px;align-items:center">
      {icono_jb('calendario',38)}<div><div style="font:700 13.5px Inter;color:{t['fuerte']}">Calendario JB</div><div style="font:500 12.5px Inter;color:{t['tenue']};margin-top:2px">{'Mañana 10:00 · Cambio de tablero' if oscuro else 'En 30 min · Comprar térmicas'}</div></div></div>
    <div style="position:absolute;bottom:54px;left:0;right:0;display:flex;justify-content:space-between;padding:0 44px">
      <div class="redondo" style="background:{t['card']};border:1px solid {t['borde']}">{svg('bolt',20,t['fuerte'])}</div>
      <div class="redondo" style="background:{t['card']};border:1px solid {t['borde']}">{svg('cam',20,t['fuerte'],'transparent')}</div></div>
    {gesto(t)}'''

def ajustes(oscuro):
    t = T(oscuro)
    def opcion(ic, n, sub, on):
        return (f'<div style="flex:1;padding:14px 10px;border-radius:16px;text-align:center;background:{t["azulF"] if on else t["cardS"]};border:{"2px solid "+t["azul"] if on else "1px solid "+t["borde"]}">'
                f'<div style="color:{t["azul"] if on else t["suave"]};display:flex;justify-content:center">{svg(ic,22)}</div>'
                f'<div style="font:700 13.5px Inter;color:{t["fuerte"]};margin-top:8px">{n}</div><div style="font:500 10.5px Inter;color:{t["tenue"]};margin-top:3px">{sub}</div></div>')
    def mini(o):
        tt = T(o)
        return (f'<div style="flex:1;height:150px;border-radius:16px;overflow:hidden;position:relative;border:1px solid {t["borde"]}">{fondo(tt,o)}'
                f'<div style="position:absolute;left:14px;top:18px;font:300 38px Inter;letter-spacing:-.04em;color:{tt["fuerte"]}">{"22:30" if o else "14:00"}</div>'
                f'<div style="position:absolute;left:14px;bottom:12px;font:600 11px Inter;color:{tt["suave"]}">{"De noche" if o else "De día"}</div></div>')
    def fila(tit, sub, val, sw=None):
        right = (f'<div style="width:44px;height:26px;border-radius:13px;background:{t["azul"] if sw else t["borde"]};position:relative"><div style="position:absolute;top:3px;{"right" if sw else "left"}:3px;width:20px;height:20px;border-radius:10px;background:#fff"></div></div>'
                 if sw is not None else f'<span style="font:600 13px Inter;color:{t["azul"]};display:flex;align-items:center;gap:2px">{val}{svg("chev",14)}</span>')
        return (f'<div style="display:flex;align-items:center;justify-content:space-between;padding:13px 0;border-top:1px solid {t["borde"]}">'
                f'<div><div style="font:600 14px Inter;color:{t["fuerte"]}">{tit}</div><div style="font:500 11.5px Inter;color:{t["tenue"]};margin-top:2px">{sub}</div></div>{right}</div>')
    return f'''<div style="position:absolute;inset:0;background:{t['bg']}"></div>{barra_estado(t)}
    <div style="position:relative;padding:16px 20px 0">
      <div style="display:flex;align-items:center;gap:12px">{icono_jb('launcher',40)}<div><div style="font:800 22px Inter;color:{t['fuerte']}">Tema</div><div style="font:500 12px Inter;color:{t['tenue']}">Launcher JB · inicio, panel, calendario y fondos</div></div></div>
      <div style="display:flex;gap:8px;margin-top:20px">{opcion('sun','Claro','Siempre',False)}{opcion('moon','Oscuro','Siempre',False)}{opcion('auto','Automático','Según el horario',True)}</div>
      <div style="margin-top:16px;padding:6px 16px 2px;border-radius:18px;background:{t['cardS']};border:1px solid {t['borde']}">
        <div style="padding:10px 0 12px"><div style="font:600 14px Inter;color:{t['fuerte']}">Horario</div>
          <div style="position:relative;height:30px;margin-top:12px;border-radius:15px;background:linear-gradient(90deg,#1e293b 0 29%,#dbeafe 29% 83%,#1e293b 83%)">
            <div style="position:absolute;left:29%;top:-6px;bottom:-6px;width:3px;border-radius:2px;background:{t['azul']}"></div><div style="position:absolute;left:83%;top:-6px;bottom:-6px;width:3px;border-radius:2px;background:{t['azul']}"></div></div>
          <div style="display:flex;justify-content:space-between;font:600 11.5px Inter;color:{t['tenue']};margin-top:8px"><span>00:00</span><span style="color:{t['fuerte']}">☀ 07:00</span><span style="color:{t['fuerte']}">☾ 20:00</span><span>24:00</span></div></div>
        {fila('Seguir al sistema','Usar el modo oscuro programado de Android',None,False)}
        {fila('Fondo de inicio','Circuito JB · claro y oscuro','Elegir')}
        {fila('Fondo de bloqueo','Cambia solo con el tema',None,True)}
        {fila('Íconos de otras apps','Con el marco de la colección JB',None,True)}
      </div>
      <div class="titgrupo" style="color:{t['tenue']};padding:18px 2px 10px">VISTA PREVIA DEL BLOQUEO</div>
      <div style="display:flex;gap:10px">{mini(False)}{mini(True)}</div>
    </div>{gesto(t)}'''

PANT = {'inicio': inicio, 'calendario': calendario, 'panel': panel, 'cajon': cajon, 'ajustes': ajustes}

CSS = f'''
@font-face{{font-family:Inter;font-weight:300;src:url({F('Inter-400.ttf')})}}
@font-face{{font-family:Inter;font-weight:200;src:url({F('Inter-400.ttf')})}}
@font-face{{font-family:Inter;font-weight:400;src:url({F('Inter-400.ttf')})}}
@font-face{{font-family:Inter;font-weight:500;src:url({F('Inter-500.ttf')})}}
@font-face{{font-family:Inter;font-weight:600;src:url({F('Inter-600.ttf')})}}
@font-face{{font-family:Inter;font-weight:700;src:url({F('Inter-700.ttf')})}}
@font-face{{font-family:Inter;font-weight:800;src:url({F('Inter-800.ttf')})}}
*{{box-sizing:border-box;margin:0}} body{{font-family:Inter;-webkit-font-smoothing:antialiased}}
.tel{{width:412px;height:915px;position:relative;overflow:hidden;border-radius:44px;flex:none}}
.marco{{padding:10px;border-radius:54px;background:linear-gradient(160deg,#3f3f46,#18181b 40%,#09090b);box-shadow:0 30px 60px rgba(0,0,0,.45),inset 0 0 0 1.5px rgba(255,255,255,.12);flex:none;position:relative}}
.marco::after{{content:"";position:absolute;top:24px;left:50%;width:12px;height:12px;margin-left:-6px;border-radius:6px;background:#000;box-shadow:inset 0 0 0 2px #1f1f23}}
.fondo{{position:absolute;inset:0}} .trazas{{position:absolute;inset:0;width:100%;height:100%}}
.estado{{position:relative;height:40px;padding:12px 26px 0;display:flex;justify-content:space-between;font:600 14px Inter}}
.titgrupo{{position:relative;font:700 11px Inter;letter-spacing:.14em;padding:0 26px 12px}}
.grid{{position:relative;display:grid;grid-template-columns:repeat(4,1fr);row-gap:18px;padding:0 14px 14px}}
.app{{display:flex;flex-direction:column;align-items:center;gap:7px}}
.nom{{font:500 11.5px Inter;text-shadow:0 1px 2px rgba(0,0,0,.08);white-space:nowrap}}
.chip{{display:inline-flex;align-items:center;gap:6px;padding:7px 11px;border-radius:999px;font:600 12px Inter;white-space:nowrap;backdrop-filter:blur(14px)}}
.boton{{display:inline-flex;align-items:center;gap:5px;padding:8px 13px;border-radius:12px;font:600 13px Inter}}
.puntos{{position:absolute;left:0;right:0;bottom:122px;display:flex;justify-content:center;gap:6px}}
.puntos span{{height:6px;border-radius:3px;display:block}}
.dock{{position:absolute;left:14px;right:14px;bottom:30px;height:78px;border-radius:28px;display:flex;justify-content:space-around;align-items:center;backdrop-filter:blur(22px)}}
.gesto{{position:absolute;bottom:9px;left:50%;width:120px;margin-left:-60px;height:4.5px;border-radius:3px;opacity:.75}}
.redondo{{width:52px;height:52px;border-radius:26px;display:flex;align-items:center;justify-content:center;backdrop-filter:blur(14px)}}
'''

def tel(html, marco=True):
    t = f'<div class="tel">{html}</div>'
    return f'<div class="marco">{t}</div>' if marco else t

def pagina(cuerpo, fondo_pag, ancho):
    return f'<!doctype html><html><head><meta charset="utf-8"><style>{CSS}</style></head><body style="background:{fondo_pag};width:{ancho}px">{cuerpo}</body></html>'

def rotulo(txt, sub, oscuro=True):
    c = '#FAFAFA' if oscuro else '#18181B'; s = '#A1A1AA' if oscuro else '#71717A'
    return f'<div style="text-align:center;margin-top:22px"><div style="font:700 20px Inter;color:{c}">{txt}</div><div style="font:500 14px Inter;color:{s};margin-top:4px">{sub}</div></div>'

FONDO_OSC = 'radial-gradient(80% 60% at 50% 0%, #172554 0%, #09090B 60%)'
FONDO_CLA = 'radial-gradient(80% 60% at 50% 0%, #dbeafe 0%, #F4F4F5 60%)'

def composicion(items, oscuro=True, titulo=None, flechas=False):
    cols = []
    for i, (h, r, s) in enumerate(items):
        cols.append(f'<div style="display:flex;flex-direction:column;align-items:center">{tel(h)}{rotulo(r, s, oscuro)}</div>')
        if flechas and i < len(items) - 1:
            c = '#60A5FA' if oscuro else '#2563EB'
            cols.append(f'<div style="align-self:center;margin-top:-60px;display:flex;flex-direction:column;align-items:center;gap:6px;font:600 13px Inter;color:{c}"><span style="font-size:30px">⇆</span>deslizá</div>')
    tit = ''
    if titulo:
        c = '#FAFAFA' if oscuro else '#18181B'; s = '#A1A1AA' if oscuro else '#52525B'
        tit = f'<div style="text-align:center;padding:56px 0 8px"><div style="font:800 40px Inter;letter-spacing:-.02em;color:{c}">{titulo[0]}</div><div style="font:500 18px Inter;color:{s};margin-top:10px">{titulo[1]}</div></div>'
    n = len(items)
    ancho = n * 432 + (n - 1) * (110 if flechas else 48) + 140
    cuerpo = f'<div id="c" style="padding:30px 70px 60px;background:{FONDO_OSC if oscuro else FONDO_CLA}">{tit}<div style="display:flex;justify-content:center;gap:{"24px" if flechas else "48px"};margin-top:30px">{"".join(cols)}</div></div>'
    return pagina(cuerpo, '#09090B' if oscuro else '#F4F4F5', ancho), ancho

def banner():
    t = T(True)
    peq = lambda h: f'<div style="transform:scale(.62);transform-origin:top left;width:{432*.62}px;height:{935*.62}px">{tel(h)}</div>'
    cuerpo = f'''<div id="c" style="width:1600px;height:640px;position:relative;overflow:hidden;background:#07070a">
      <div style="position:absolute;inset:0">{fondo(t, True)}</div>
      <div style="position:absolute;left:96px;top:150px;width:600px">
        <div style="display:flex;align-items:center;gap:18px"><img src="{F('launcher.svg')}" style="width:84px;height:84px;border-radius:22px;box-shadow:0 12px 30px rgba(0,0,0,.5)">
          <div style="font:800 64px Inter;letter-spacing:-.03em;color:#FAFAFA">Launcher <span style="color:#60A5FA">JB</span></div></div>
        <div style="font:500 24px/1.45 Inter;color:#D4D4D8;margin-top:28px">La pantalla de inicio de mi celular, hecha a medida:
          todas las apps JB juntas, el calendario a un deslizamiento y un tema claro, oscuro o automático.</div>
        <div style="display:flex;gap:10px;margin-top:30px">
          {''.join(f'<img src="{F(JB[k][1])}" style="width:52px;height:52px;border-radius:14px">' for k in ['serie','trabajo','gastos','presupuestos','calendario','musica','resenas'])}</div>
      </div>
      <div style="position:absolute;right:40px;top:40px;display:flex;gap:22px;transform:rotate(-4deg) scale(.92);transform-origin:right top">
        <div style="margin-top:70px">{peq(panel(True))}</div><div>{peq(inicio(True))}</div><div style="margin-top:70px">{peq(calendario(True))}</div></div>
    </div>'''
    return pagina(cuerpo, '#07070a', 1600), 1600

async def main():
    out = SALIDA
    trabajos = {
      'banner': banner(),
      'pantallas': composicion([(panel(True), 'Panel JB', 'a la izquierda'), (inicio(True), 'Inicio', 'la primera que ves'), (calendario(True), 'Calendario', 'a la derecha')],
                               True, ('Tres pantallas, un deslizamiento', 'Panel ← Inicio → Calendario'), flechas=True),
      'claro-oscuro': composicion([(inicio(False), 'Claro', 'de día'), (inicio(True), 'Oscuro', 'de noche')], True),
      'claro-oscuro-panel': composicion([(panel(False), 'Panel JB · claro', ''), (calendario(False), 'Calendario · claro', '')], False),
      'cajon': composicion([(cajon(True), 'Todas las apps', 'deslizando hacia arriba'), (ajustes(True), 'Tema', 'claro · oscuro · automático')], True),
      'bloqueo': composicion([(bloqueo(False, '14:00', 'Sábado 19 de diciembre'), 'Bloqueo de día', 'fondo claro'), (bloqueo(True, '22:30', 'Sábado 19 de diciembre'), 'Bloqueo de noche', 'fondo oscuro')], True),
    }
    solo = sys.argv[1:]
    async with async_playwright() as p:
        b = await p.chromium.launch(args=['--allow-file-access-from-files'])
        for nombre, (html, ancho) in trabajos.items():
            if solo and nombre not in solo: continue
            f = pathlib.Path('/tmp') / f'_{nombre}.html'; f.write_text(html, encoding='utf-8')
            pg = await b.new_page(viewport={'width': ancho, 'height': 800}, device_scale_factor=1.25 if nombre != 'banner' else 1.5)
            await pg.goto(f.as_uri()); await pg.wait_for_timeout(400)
            await pg.locator('#c').screenshot(path=str(out / f'{nombre}.png'))
            await pg.close()
        await b.close()
    print('ok')

asyncio.run(main())
