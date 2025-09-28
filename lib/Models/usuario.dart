class Usuario {
  final String id;
  final String nombre;
  final String emprendimiento;
  final String numero;
  final String correo;
  final String ubicacion;
  final String descripcionEmprendimiento;
  final String? fotoPerfil;
  final List<String>? productosServicios;

  Usuario({
    required this.id,
    required this.nombre,
    required this.emprendimiento,
    required this.numero,
    required this.correo,
    required this.ubicacion,
    required this.descripcionEmprendimiento,
    this.fotoPerfil,
    this.productosServicios,
  });

  // Constructor para crear desde Firebase
  factory Usuario.fromFirestore(Map<String, dynamic> data, String id) {
    return Usuario(
      id: id,
      nombre: data['Nombre'] ?? '',
      emprendimiento: data['Emprendimiento'] ?? '',
      numero: data['Número']?.toString() ?? '',
      correo: data['correo'] ?? '',
      ubicacion: data['Ubicacion'] ?? '',
      descripcionEmprendimiento: data['Descripcion del Emprendimiento'] ?? '',
      fotoPerfil: data['fotoPerfil'],
      productosServicios: data['productosServicios'] != null 
          ? List<String>.from(data['productosServicios'])
          : null,
    );
  }

  // Método para convertir a Map para Firebase
  Map<String, dynamic> toFirestore() {
    return {
      'Nombre': nombre,
      'Emprendimiento': emprendimiento,
      'Número': numero,
      'correo': correo,
      'Ubicacion': ubicacion,
      'Descripcion del Emprendimiento': descripcionEmprendimiento,
      'fotoPerfil': fotoPerfil,
      'productosServicios': productosServicios,
    };
  }

  // Método para crear una copia con campos actualizados
  Usuario copyWith({
    String? id,
    String? nombre,
    String? emprendimiento,
    String? numero,
    String? correo,
    String? ubicacion,
    String? descripcionEmprendimiento,
    String? fotoPerfil,
    List<String>? productosServicios,
  }) {
    return Usuario(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      emprendimiento: emprendimiento ?? this.emprendimiento,
      numero: numero ?? this.numero,
      correo: correo ?? this.correo,
      ubicacion: ubicacion ?? this.ubicacion,
      descripcionEmprendimiento: descripcionEmprendimiento ?? this.descripcionEmprendimiento,
      fotoPerfil: fotoPerfil ?? this.fotoPerfil,
      productosServicios: productosServicios ?? this.productosServicios,
    );
  }
}
