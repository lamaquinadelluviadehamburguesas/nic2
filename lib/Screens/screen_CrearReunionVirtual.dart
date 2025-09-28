import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:pay_nic/Models/Ruedas_Negocios.dart';
import 'package:pay_nic/services/firestore_Services.dart';

class CrearRuedaNegocioScreen extends StatefulWidget {
  const CrearRuedaNegocioScreen({super.key}); // Crear un constructor vacío

  @override
  State<CrearRuedaNegocioScreen> createState() =>
      _CrearRuedaNegocioScreenState();
}

class _CrearRuedaNegocioScreenState extends State<CrearRuedaNegocioScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nombre_EmpresaController =
      TextEditingController(text: "");
  final TextEditingController _temaController = TextEditingController(text: "");
  final TextEditingController _descripcionController =
      TextEditingController(text: "");
  final TextEditingController _linkController = TextEditingController(text: "");
  final TextEditingController _fechaController =
      TextEditingController(text: "");
  final TextEditingController _horaController = TextEditingController(text: "");

  @override
  void dispose() {
    // TODO: implement dispose
    _nombre_EmpresaController.dispose();
    _temaController.dispose();
    _descripcionController.dispose();
    _linkController.dispose();
    _fechaController.dispose();
    _horaController.dispose();
    super.dispose();
  }

  final List<Ruedas_Negocios> ruedaN = [];

  void registerClient(context) async {
    final rn = Ruedas_Negocios(
      nombre_empresa: _nombre_EmpresaController.text,
      tema: _temaController.text,
      descripcion: _descripcionController.text,
      link: _linkController.text,
      hora: _horaController.text,
      fecha: _fechaController.text,
    );

    setState(() {
      ruedaN.add(rn);
    });

    // Aquí puedes realizar acciones adicionales, como guardar en una base de datos.

    // Limpiar los campos del formulario después de registrar.
    _nombre_EmpresaController.clear();
    _temaController.clear();
    _descripcionController.clear();
    _linkController.clear();
    _fechaController.clear();
    _horaController.clear();
  }

  final FirebaseFirestore _db = Firestoreservice().getDb();
  Future<void> addPublicacion(String nombreEmpresa, String tema,
      String descripcion, String link, String fecha, String hora) async {
    await _db.collection("RuedaNegocio").add({
      "nombre_empresa": nombreEmpresa,
      "tema": tema,
      "descripcion": descripcion,
      "link": link,
      "fecha": fecha,
      "hora": hora
    });
  }

  void _submitForm() async {
    await addPublicacion(
            _nombre_EmpresaController.text,
            _temaController.text,
            _descripcionController.text,
            _linkController.text,
            _fechaController.text,
            _horaController.text,
            
          )
          // ignore: use_build_context_synchronously
          .then((_) => {Navigator.pop(context)});
        
        
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      appBar: AppBar(
        title: const Text('Crear Reunión', style: TextStyle(fontSize: 18)),
        
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context); // Regresar a la pantalla anterior
          },
        ),
        actions: [
          TextButton.icon(
            onPressed: (){_submitForm(); setState(() {});},
            icon: const Icon(Icons.group, color: Color.fromARGB(255, 0, 0, 0)),
            label: const Text('Crear Reunión',
                style: TextStyle(color: Color.fromARGB(255, 0, 0, 0))),
          ),
        ],
        backgroundColor: const Color.fromARGB(
            255, 84, 241, 64), // Color más oscuro y elegante
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.max,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                TextFormField(
                  controller: _nombre_EmpresaController,
                  decoration: InputDecoration(
                    icon: const Icon(Icons.business),
                    filled: true,
                    fillColor: Colors.grey[200], // Color de fondo del campo
                    border: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(12.0), // Bordes redondeados
                      borderSide: BorderSide.none, // Sin borde visible
                    ),
                    labelText: 'Nombre de la empresa',
                    labelStyle: const TextStyle(
                        color: Color.fromARGB(
                            255, 0, 0, 0)), // Color de la etiqueta
                  ),
                ),
                _buildDivider(),
                TextFormField(
                  controller: _temaController,
                  decoration: InputDecoration(
                    icon: const Icon(Icons.topic),
                    filled: true,
                    fillColor: Colors.grey[200], // Color de fondo del campo
                    border: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(12.0), // Bordes redondeados
                      borderSide: BorderSide.none, // Sin borde visible
                    ),
                    labelText: 'Tema',
                    labelStyle: const TextStyle(
                        color: Color.fromARGB(
                            255, 0, 0, 0)), // Color de la etiqueta
                  ),
                ),
                _buildDivider(),
                TextFormField(
                  controller: _descripcionController,
                  decoration: InputDecoration(
                    icon: const Icon(Icons.description),
                    filled: true,
                    fillColor: Colors.grey[200], // Color de fondo del campo
                    border: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(12.0), // Bordes redondeados
                      borderSide: BorderSide.none, // Sin borde visible
                    ),
                    labelText: 'Descripción de la rueda de negocios',
                    labelStyle: const TextStyle(
                        color: Color.fromARGB(
                            255, 0, 0, 0)), // Color de la etiqueta
                  ),
                ),
                _buildDivider(),
                TextFormField(
                  controller: _linkController,
                  decoration: InputDecoration(
                    icon: const Icon(Icons.link),
                    filled: true,
                    fillColor: Colors.grey[200], // Color de fondo del campo
                    border: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(12.0), // Bordes redondeados
                      borderSide: BorderSide.none, // Sin borde visible
                    ),
                    labelText: 'Enlace a la reunión',
                    labelStyle: const TextStyle(
                        color: Color.fromARGB(
                            255, 0, 0, 0)), // Color de la etiqueta
                  ),
                ),
                _buildDivider(),
                TextFormField(
                  controller: _fechaController,
                  decoration: InputDecoration(
                    icon: const Icon(Icons.calendar_today),
                    filled: true,
                    fillColor: Colors.grey[200], // Color de fondo del campo
                    border: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(12.0), // Bordes redondeados
                      borderSide: BorderSide.none, // Sin borde visible
                    ),
                    labelText: 'Fecha (dd/mm/yyyy)',
                    labelStyle: const TextStyle(
                        color: Color.fromARGB(
                            255, 0, 0, 0)), // Color de la etiqueta
                  ),
                ),
                _buildDivider(),
                TextFormField(
                  controller: _horaController,
                  decoration: InputDecoration(
                    icon: const Icon(Icons.access_time),
                    filled: true,
                    fillColor: Colors.grey[200], // Color de fondo del campo
                    border: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(12.0), // Bordes redondeados
                      borderSide: BorderSide.none, // Sin borde visible
                    ),
                    labelText: 'Hora (HH:mm)',
                    labelStyle: const TextStyle(
                        color: Color.fromARGB(
                            255, 0, 0, 0)), // Color de la etiqueta
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(
      thickness: 1,
      color: Colors.grey, // Color de la línea divisoria
    );
  }
}
