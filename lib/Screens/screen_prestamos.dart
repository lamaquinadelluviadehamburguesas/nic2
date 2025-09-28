import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pay_nic/Navigation/drawer.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

/// Pantalla de préstamos con el NUEVO DISEÑO basado en el mockup.
///
/// Notas de cambio:
/// - Se aplicó un tema oscuro personalizado.
/// - Cada elemento se compone de imagen a la izquierda y una tarjeta de
///   información a la derecha con filas de icono + etiqueta + valor.
/// - Botón de acción (flecha) abre WhatsApp usando `url_launcher`.
class PrestamosScreen extends StatelessWidget {
  const PrestamosScreen({super.key});

  // Fallbacks locales: asigna un logo según el nombre de la financiera
  // cuando el documento de Firestore no trae el campo `logo`.
  static const Map<String, String> _nameToLogo = {
    'InstaCredit': 'assets/instacredit.jpeg',
    'CrediFacil': 'assets/credifacil.jpeg',
    'Fundeser': 'assets/fundeser.jpeg',
    'Prodesa': 'assets/prodesa.jpeg',
  };

  // Fallbacks locales: asigna un enlace de WhatsApp según el nombre cuando
  // el documento no trae el campo `whatsapp`.
  static const Map<String, String> _nameToWhatsapp = {
    'InstaCredit': 'https://wa.me/50587319212',
    'CrediFacil': 'https://wa.me/50588880002',
    'Fundeser': 'https://wa.me/50588880003',
    'Prodesa': 'https://wa.me/50588880004',
  };

  // Override global: fuerza que TODAS las tarjetas escriban a este número
  // y con este mensaje, independientemente del dato que venga de Firestore.
  static const String _overridePhone = '50589476063';
  static const String _overrideMessage = 'Buenos días, vengo a hacer un préstamo';

  @override
  Widget build(BuildContext context) {
    // Paleta del NUEVO DISEÑO
    const Color background = Color(0xFF0E0D29); // Fondo general oscuro
    const Color appBarColor = Color(0xFF1A1F5C); // Color de la AppBar
    const Color cardColor = Color(0xFF1E245B); // Tarjeta de información (lado derecho)
    const Color accent = Color(0xFF02C0F1); // Color acento (flecha e íconos)
    const Color textPrimary = Colors.white;
    const Color textSecondary = Color(0xFFBFD3FF);

    return Scaffold(
      backgroundColor: background,
      drawer: const DrawerApp(),
      // AppBar según el mockup: oscura, sin sombra y con línea inferior tenue
      appBar: AppBar(
        backgroundColor: appBarColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Prestamos',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2),
          child: Container(height: 2, color: Colors.white24),
        ),
      ),
      // Lista conectada a Firestore
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('Prestamos').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Error al cargar datos'));
          }
          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(child: Text('Sin datos de préstamos'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data();
              final nombre = _readNombre(docs[index].id, data);
              final interes = _readInteres(data);
              final plazo = _readPlazo(data);
              final monto = _readMonto(data);
              final logo = data['logo'] as String? ?? _nameToLogo[nombre] ?? 'assets/logo.png';
              // Construimos el enlace de WhatsApp. Si hay override global,
              // se prioriza sobre el campo `whatsapp` de Firestore.
              final String whatsapp = _buildWhatsappUrl(
                overridePhone: _overridePhone,
                overrideMessage: _overrideMessage,
                fallback: data['whatsapp'] as String? ?? _nameToWhatsapp[nombre],
              );

              // Contenedor que envuelve imagen + tarjeta de detalles (toda la tarjeta es táctil)
              return InkWell(
                onTap: () => _openWhatsapp(context, whatsapp),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF17163E),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Imagen a la izquierda (con bordes redondeados)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          logo,
                          width: 96,
                          height: 96,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Tarjeta de información a la derecha (título + 3 filas)
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      nombre,
                                      style: const TextStyle(
                                        color: textPrimary,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    // Fila: tasa de interés
                                    _InfoRow(
                                      icon: Icons.percent_rounded,
                                      label: 'Tasa de Interés',
                                      value: interes,
                                      labelColor: textSecondary,
                                      valueColor: textPrimary,
                                      iconColor: accent,
                                    ),
                                    // Fila: plazo del préstamo
                                    _InfoRow(
                                      icon: Icons.calendar_month_rounded,
                                      label: 'Plazo',
                                      value: plazo,
                                      labelColor: textSecondary,
                                      valueColor: textPrimary,
                                      iconColor: accent,
                                    ),
                                    // Fila: monto del préstamo
                                    _InfoRow(
                                      icon: Icons.attach_money_rounded,
                                      label: 'Monto de Préstamo',
                                      value: '$monto C\$',
                                      labelColor: textSecondary,
                                      valueColor: textPrimary,
                                      iconColor: accent,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Flecha de acción (toque en toda la tarjeta ya abre WhatsApp)
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: accent,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color labelColor;
  final Color valueColor;
  final Color iconColor;

  /// Pequeño componente reutilizable para mostrar una fila "icono + etiqueta + valor".
  /// Esto mantiene la consistencia visual y reduce código repetido.
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.labelColor,
    required this.valueColor,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(width: 8),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(color: labelColor, fontSize: 12.5),
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    color: valueColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ==== Helpers de mapeo y apertura de WhatsApp ====

/// Lee el nombre. Puede venir como campo `Name` (según una de tus capturas),
/// `nombre` o simplemente usamos el id del documento.
String _readNombre(String docId, Map<String, dynamic> data) {
  return (data['Name'] as String?) ?? (data['nombre'] as String?) ?? docId;
}

/// Lee la tasa de interés. Acepta `Taza de Interes`, `Taza de interes`, `Interes`,
/// `interes` y distintos tipos (número o string). Devuelve string con `%`.
String _readInteres(Map<String, dynamic> data) {
  final dynamic raw = data['Taza de Interes'] ?? data['Taza de interes'] ?? data['Interes'] ?? data['interes'];
  if (raw == null) return '-';
  if (raw is num) return '${raw.toString()}%';
  final s = raw.toString();
  return s.contains('%') ? s : '$s%';
}

/// Lee el plazo. Acepta `Plazo` como número (meses) o string ("12 Meses").
String _readPlazo(Map<String, dynamic> data) {
  final dynamic raw = data['Plazo'] ?? data['plazo'];
  if (raw == null) return '-';
  if (raw is num) return '${raw.toString()} Meses';
  final s = raw.toString();
  return s.contains('Mes') ? s : '$s Meses';
}

/// Lee el monto y lo formatea con separador de miles; acepta `Monto`,
/// `Monto de Pretamo`/`Monto de Prestamo` o `monto`.
String _readMonto(Map<String, dynamic> data) {
  final dynamic raw = data['Monto'] ?? data['Monto de Prestamo'] ?? data['Monto de Pretamo'] ?? data['monto'];
  if (raw == null) return '-';
  final num? n = raw is num ? raw : num.tryParse(raw.toString());
  if (n == null) return raw.toString();
  // Formateo manual simple con separador de miles (evita dependencia extra)
  final s = n.toStringAsFixed(0);
  final buf = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    final idx = s.length - i;
    buf.write(s[i]);
    final next = i + 1;
    if (idx > 1 && (s.length - next) % 3 == 0) buf.write(',');
  }
  return buf.toString();
}

/// Abre WhatsApp de forma segura en móvil y web. Si no hay enlace, muestra SnackBar.
Future<void> _openWhatsapp(BuildContext context, String? urlString) async {
  if (urlString == null || urlString.isEmpty) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay enlace de WhatsApp')),
      );
    }
    return;
  }
  final Uri url = Uri.parse(urlString);
  // Preferimos externalApplication en móvil; en web abrirá en nueva pestaña.
  if (await canLaunchUrl(url)) {
    await launchUrl(
      url,
      // En móviles abre la app externa; en web abre nueva pestaña.
      mode: kIsWeb ? LaunchMode.platformDefault : LaunchMode.externalApplication,
      webViewConfiguration: const WebViewConfiguration(enableJavaScript: true),
    );
  } else {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo abrir WhatsApp')),
      );
    }
  }
}

/// Construye el enlace de WhatsApp con número y mensaje.
/// - Si se provee `overridePhone`, se arma `https://wa.me/<numero>?text=<mensaje>`.
/// - Si no hay override, retorna `fallback` (por ejemplo, una URL guardada en Firestore).
String _buildWhatsappUrl({
  String? overridePhone,
  String? overrideMessage,
  String? fallback,
}) {
  // Si hay override, lo construimos con wa.me
  if (overridePhone != null && overridePhone.isNotEmpty) {
    final encodedMsg = Uri.encodeComponent(overrideMessage ?? '');
    return 'https://wa.me/$overridePhone?text=$encodedMsg';
  }
  // Si no, usamos el fallback tal cual
  return fallback ?? '';
}
