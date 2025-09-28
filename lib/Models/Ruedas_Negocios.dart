import 'package:cloud_firestore/cloud_firestore.dart';

class Ruedas_Negocios {
  final String nombre_empresa;
  final String tema;
  final String descripcion;
  final String link;
  final String hora;
  final String fecha;

  Ruedas_Negocios(
      {required this.nombre_empresa,
      required this.tema,
      required this.descripcion,
      required this.link,
      required this.hora,
      required this.fecha});

  Ruedas_Negocios.fromMap(Map<String, dynamic> map)
      : nombre_empresa = map['nombre_empresa'],
        tema = map['tema'],
        descripcion = map['descripcion'],
        link = map['link'],
        hora = map['hora'],
        fecha = map['fecha'];

  Map<String, dynamic> toMap() {
    return {
      'nombre_empresa': nombre_empresa,
      'tema': tema,
      'descripcion': descripcion,
      'link': link,
      'hora': hora,
      'fecha': fecha
    };
  }

  factory Ruedas_Negocios.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>?;
    if (data == null) {
      throw Exception('El snapshot no contiene datos.');
    }
    return Ruedas_Negocios.fromMap(data);
  }
}
