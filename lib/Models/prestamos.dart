class Prestamo {
  final String nombre;
  final String tasa;
  final String? plazo;
  final String? monto;
  final String? tasaExtra;
  final List<String>? tags;
  final String whatsappLink;

  Prestamo(
    this.nombre,
    this.tasa, {
    this.plazo,
    this.monto,
    this.tasaExtra,
    this.tags,
    required this.whatsappLink,
  });
}