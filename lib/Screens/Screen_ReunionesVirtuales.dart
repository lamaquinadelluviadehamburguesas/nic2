import 'package:flutter/material.dart';
import 'package:pay_nic/Models/Ruedas_Negocios.dart';
import 'package:pay_nic/Screens/screen_CrearReunionVirtual.dart';
import 'package:pay_nic/navigation/drawer.dart';
import 'package:pay_nic/services/firestore_Services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RuedaNegociosScreen extends StatefulWidget {
  const RuedaNegociosScreen({super.key});

  @override
  _RuedaNegociosScreenState createState() => _RuedaNegociosScreenState();
}

class _RuedaNegociosScreenState extends State<RuedaNegociosScreen> {
  final FirebaseFirestore _db = Firestoreservice().getDb();

  Stream<List<Ruedas_Negocios>> _getPublicacionesStream() {
    return _db.collection('RuedaNegocio').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Ruedas_Negocios(
          nombre_empresa: doc['nombre_empresa'],
          tema: doc['tema'],
          descripcion: doc['descripcion'],
          link: doc['link'],
          fecha: doc['fecha'],
          hora: doc['hora'],
        );
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const DrawerApp(),
      
      appBar: AppBar(
        title: const Text('Reuniones Virtuales'),
        backgroundColor: const Color(0xFF71DD43),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.pushNamed(context, '/perfil');
            },
          ),
        ],
      ),
      
      body: StreamBuilder<List<Ruedas_Negocios>>(
        stream: _getPublicacionesStream(), // Escucha los cambios en tiempo real
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          } else if (snapshot.hasError) {
            return const Center(
              child: Text('Error al obtener reuniones'),
            );
          } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
            final publicaciones = snapshot.data!;
            return Padding(
              padding: const EdgeInsets.all(8.0),
              child: ListView.builder(
                itemCount: publicaciones.length,
                itemBuilder: (context, index) {
                  final publicacion = publicaciones[index];
                  return Card(
                    elevation: 2,
                    
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Nombre de la empresa",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            publicacion.nombre_empresa,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            "Tema",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(publicacion.tema),
                          const SizedBox(height: 10),
                          const Text(
                            "Descripcion",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(publicacion.descripcion),
                          const SizedBox(height: 10),
                          const Text(
                            "Link",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            publicacion.link,
                            style: const TextStyle(color: Colors.blue),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            "Fecha",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(publicacion.fecha),
                          const SizedBox(height: 10),
                          const Text(
                            "Hora",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(publicacion.hora),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          } else {
            return const Center(
              child: Text('No hay reuniones disponibles'),
            );
          }
        },
      ),
      floatingActionButton: FloatingActionButton( 
        onPressed: () {
          // Navegar a la pantalla de creación de rueda de negocio
           /* Navigator.pushNamed(context, '/crearRuedaNegocio');*/

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CrearRuedaNegocioScreen(),
            ),
          );
        },
        backgroundColor: const Color(0xFF71DD43),
        child: const Icon(Icons.add),
      ),
      
    );
    
  }
}
