// ═══════════════════════════════════════════════════════════════════════════════════════════
//  PALETAS DE LOS TRES ESTILOS (claro y oscuro)
// ═══════════════════════════════════════════════════════════════════════════════════════════
//  Son EXACTAMENTE los colores de las maquetas (docs/maquetas/maquetas.py → PAL), así la app se ve
//  como se aprobó. Cada estilo trae además su tipografía (reloj y títulos) y la forma de sus
//  marcos de ícono:
//   · Circuito — Inter fina, azul eléctrico, vidrio esmerilado; íconos redondeados.
//   · Arcano   — Cormorant y Cinzel, oro viejo sobre violeta noche / pergamino; íconos REDONDOS
//                con filete dorado (como un sello).
//   · Rúnico   — Cinzel, turquesa de aurora sobre azul glaciar / escarcha; íconos de piedra con
//                esquinas más rectas.
//  [paletaDe] decide claro u oscuro con el tema elegido (auto: claro de 7:00 a 18:59).
// ═══════════════════════════════════════════════════════════════════════════════════════════
import 'package:flutter/material.dart';

/// Las palabras del anillo rúnico, en protogermánico escrito en futhark antiguo (CONCEPTO.md):
/// de día «dagaz sowilō» (día · sol), de noche «nahts mēnō» (noche · luna).
const runasDia = 'ᛞᚨᚷᚨᛉ᛫ᛊᛟᚹᛁᛚᛟ';
const runasNoche = 'ᚾᚨᚺᛏᛊ᛫ᛗᛖᚾᛟ';

/// Las 24 runas del futhark antiguo, en orden (la variante «futhark» del Rúnico).
const futhark = 'ᚠᚢᚦᚨᚱᚲᚷᚹᚺᚾᛁᛃᛇᛈᛉᛊᛏᛒᛖᛗᛚᛜᛞᛟ';

class Paleta {
  const Paleta({
    required this.estilo,
    required this.oscuro,
    required this.bg,
    required this.card,
    required this.cardS,
    required this.borde,
    required this.fuerte,
    required this.suave,
    required this.tenue,
    required this.acento,
    required this.sobreAcento,
    required this.acentoF,
    required this.verde,
    required this.rojo,
    required this.ambar,
    required this.ico1,
    required this.ico2,
    required this.glifo,
    required this.icoBorde,
    required this.brillo,
    required this.fReloj,
    required this.pReloj,
    required this.fTit,
  });

  final String estilo;
  final bool oscuro;
  final Color bg, card, cardS, borde, fuerte, suave, tenue, acento, sobreAcento, acentoF, verde, rojo, ambar, ico1, ico2, glifo, icoBorde;

  /// Halo de color detrás de los íconos y el reloj (solo en oscuro).
  final Color? brillo;
  final String fReloj, fTit;
  final FontWeight pReloj;

  bool get arcano => estilo == 'arcano';
  bool get runico => estilo == 'runico';
  bool get circuito => estilo == 'circuito';

  /// Radio del marco de ícono para un tamaño dado.
  double radioIcono(double tam) => tam * (arcano ? .5 : runico ? .22 : .27);

  /// Estilo de los títulos de grupo («APPS JB», «PARA VOS»).
  TextStyle get tituloGrupo => circuito
      ? TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w700, fontSize: 11, letterSpacing: 1.5, color: tenue)
      : TextStyle(fontFamily: 'Cinzel', fontWeight: FontWeight.w600, fontSize: 11.5, letterSpacing: 2.3, color: tenue);

  TextStyle texto(double tam, {FontWeight peso = FontWeight.w500, Color? color, double? alto}) =>
      TextStyle(fontFamily: 'Inter', fontSize: tam, fontWeight: peso, color: color ?? fuerte, height: alto);

  ThemeData get tema => ThemeData(
        useMaterial3: true,
        brightness: oscuro ? Brightness.dark : Brightness.light,
        fontFamily: 'Inter',
        scaffoldBackgroundColor: Colors.transparent,
        colorScheme: ColorScheme.fromSeed(seedColor: acento, brightness: oscuro ? Brightness.dark : Brightness.light, primary: acento, onPrimary: sobreAcento, surface: cardS),
        splashFactory: InkSparkle.splashFactory,
      );
}

const _paletas = <(String, bool), Paleta>{
  ('circuito', true): Paleta(
      estilo: 'circuito', oscuro: true, bg: Color(0xFF09090B), card: Color(0xA818181B), cardS: Color(0xFF131315), borde: Color(0x14FFFFFF),
      fuerte: Color(0xFFFAFAFA), suave: Color(0xFFD4D4D8), tenue: Color(0xFFA1A1AA), acento: Color(0xFF60A5FA), sobreAcento: Color(0xFFFFFFFF),
      acentoF: Color(0x293B82F6), verde: Color(0xFF34D399), rojo: Color(0xFFF87171), ambar: Color(0xFFFBBF24), ico1: Color(0xFF2C2C33),
      ico2: Color(0xFF0B0B0E), glifo: Color(0xFFE4E4E7), icoBorde: Color(0x17FFFFFF), brillo: Color(0x383B82F6),
      fReloj: 'Inter', pReloj: FontWeight.w300, fTit: 'Inter'),
  ('circuito', false): Paleta(
      estilo: 'circuito', oscuro: false, bg: Color(0xFFF4F4F5), card: Color(0xB8FFFFFF), cardS: Color(0xFFFFFFFF), borde: Color(0x1418181B),
      fuerte: Color(0xFF18181B), suave: Color(0xFF3F3F46), tenue: Color(0xFF71717A), acento: Color(0xFF2563EB), sobreAcento: Color(0xFFFFFFFF),
      acentoF: Color(0xFFE0EAFF), verde: Color(0xFF047857), rojo: Color(0xFFB91C1C), ambar: Color(0xFFB45309), ico1: Color(0xFFFFFFFF),
      ico2: Color(0xFFE4E4E7), glifo: Color(0xFF2563EB), icoBorde: Color(0x1218181B), brillo: null,
      fReloj: 'Inter', pReloj: FontWeight.w300, fTit: 'Inter'),
  ('arcano', true): Paleta(
      estilo: 'arcano', oscuro: true, bg: Color(0xFF0C0816), card: Color(0x9E1C1230), cardS: Color(0xFF170F28), borde: Color(0x33E0B84F),
      fuerte: Color(0xFFF6EDDA), suave: Color(0xFFE4D5B7), tenue: Color(0xFFA99CBB), acento: Color(0xFFE3BC57), sobreAcento: Color(0xFF1A1020),
      acentoF: Color(0x21E3BC57), verde: Color(0xFF86EFAC), rojo: Color(0xFFFCA5A5), ambar: Color(0xFFF5A65B), ico1: Color(0xFF2C1B4A),
      ico2: Color(0xFF0D0818), glifo: Color(0xFFEBC865), icoBorde: Color(0x73E3BC57), brillo: Color(0x4D8B5CF6),
      fReloj: 'Cormorant', pReloj: FontWeight.w500, fTit: 'Cinzel'),
  ('arcano', false): Paleta(
      estilo: 'arcano', oscuro: false, bg: Color(0xFFF3EAD7), card: Color(0xBDFFFAEF), cardS: Color(0xFFFBF6EA), borde: Color(0x2E78501E),
      fuerte: Color(0xFF2B1D10), suave: Color(0xFF4A3622), tenue: Color(0xFF8A7358), acento: Color(0xFF8B5A1C), sobreAcento: Color(0xFFFFF8EA),
      acentoF: Color(0xFFF1E1BF), verde: Color(0xFF2F6B3F), rojo: Color(0xFF9B2C2C), ambar: Color(0xFFA35A12), ico1: Color(0xFFFFF9EC),
      ico2: Color(0xFFE9DABB), glifo: Color(0xFF7A4E17), icoBorde: Color(0x598B5A1C), brillo: null,
      fReloj: 'Cormorant', pReloj: FontWeight.w500, fTit: 'Cinzel'),
  ('runico', true): Paleta(
      estilo: 'runico', oscuro: true, bg: Color(0xFF061014), card: Color(0x9E0B1A20), cardS: Color(0xFF0C1A20), borde: Color(0x267DD3FC),
      fuerte: Color(0xFFECF7FA), suave: Color(0xFFCFE3EA), tenue: Color(0xFF8FA9B3), acento: Color(0xFF5EEAD4), sobreAcento: Color(0xFF04201C),
      acentoF: Color(0x1F5EEAD4), verde: Color(0xFF86EFAC), rojo: Color(0xFFFCA5A5), ambar: Color(0xFFFCD34D), ico1: Color(0xFF1D2C33),
      ico2: Color(0xFF061014), glifo: Color(0xFF99F6E4), icoBorde: Color(0x595EEAD4), brillo: Color(0x332DD4BF),
      fReloj: 'Cinzel', pReloj: FontWeight.w400, fTit: 'Cinzel'),
  ('runico', false): Paleta(
      estilo: 'runico', oscuro: false, bg: Color(0xFFEEF4F6), card: Color(0xB8FFFFFF), cardS: Color(0xFFF8FBFC), borde: Color(0x1F1E4050),
      fuerte: Color(0xFF0F2530), suave: Color(0xFF28424E), tenue: Color(0xFF5E7782), acento: Color(0xFF1F6F8B), sobreAcento: Color(0xFFFFFFFF),
      acentoF: Color(0xFFDCEEF3), verde: Color(0xFF2F6B3F), rojo: Color(0xFF9B2C2C), ambar: Color(0xFFA16207), ico1: Color(0xFFFFFFFF),
      ico2: Color(0xFFD6E5EA), glifo: Color(0xFF1F6F8B), icoBorde: Color(0x401F6F8B), brillo: null,
      fReloj: 'Cinzel', pReloj: FontWeight.w400, fTit: 'Cinzel'),
};

/// ¿Va oscuro? 'auto': oscuro de 19:00 a 6:59.
bool esOscuro(String tema, DateTime ahora) => switch (tema) {
      'claro' => false,
      'oscuro' => true,
      _ => ahora.hour < 7 || ahora.hour >= 19,
    };

Paleta paletaDe(String estilo, String tema, DateTime ahora) =>
    _paletas[(estilo, esOscuro(tema, ahora))] ?? _paletas[('circuito', true)]!;

Paleta paletaFija(String estilo, bool oscuro) => _paletas[(estilo, oscuro)] ?? _paletas[('circuito', oscuro)]!;

const nombresEstilo = {'circuito': 'Circuito', 'arcano': 'Arcano', 'runico': 'Rúnico'};
const descripcionEstilo = {
  'circuito': 'Pistas de circuito con pulsos de luz azul. Limpio y técnico.',
  'arcano': 'Círculos de magia y alquimia europea, oro viejo y polvo que sube.',
  'runico': 'Aurora boreal, montañas nevadas y un anillo de runas con palabras reales.',
};
