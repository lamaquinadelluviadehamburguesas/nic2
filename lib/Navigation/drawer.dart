import 'package:flutter/material.dart';
import 'package:pay_nic/Models/Ruedas_Negocios.dart';
import 'package:pay_nic/Screens/Screen_ReunionesVirtuales.dart';
import 'package:pay_nic/Screens/screen_chat_ia.dart';
import 'package:pay_nic/Screens/screen_prestamos.dart';
import 'package:pay_nic/services/LoginWithGoogle/Cerrar_Sesion.dart';

class DrawerApp extends StatelessWidget {
  const DrawerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      // Asociamos correctamente el Drawer al Scaffold
      child: Container(
        color: const Color(0xFFC0FDB0), // Color de fondo del drawer
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            const DrawerHeader(
              decoration: BoxDecoration(
                color: Color(0xFFC0FDB0), // Color de la cabecera del Drawer
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CircleAvatar(
                    radius: 40, // Tamaño de la imagen
                    backgroundImage: AssetImage(
                      'assets/logo.png',
                    ), // Imagen de ejemplo
                  ),
                  SizedBox(height: 10), // Espacio entre la imagen y el texto
                  Text(
                    'PayNic',
                    style: TextStyle(color: Colors.black, fontSize: 24),
                    textAlign: TextAlign.left,
                  ),
                ],
              ),
            ),
            const Divider(
              color: Colors.grey,
              height: 1,
              thickness: 1,
              indent: 10,
              endIndent: 10,
            ),

            ListTile(
              leading: const Icon(Icons.people_alt), // Ícono
              title: const Text('Rueda de negocios'),
              onTap: () {
                Navigator.pop(context); // Cerrar el drawer primero
                Navigator.pushReplacementNamed(context, '/');
              },
            ),

            ListTile(
              leading: const Icon(Icons.memory), // Ícono
              title: const Text('Asistente PayNic'),
              onTap: () {
                Navigator.pop(context); // Cerrar el drawer primero
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ChatScreen()),
                );
              },
            ),

            ListTile(
              leading: const Icon(Icons.monetization_on), // Ícono
              title: const Text('Préstamos'),
              onTap: () {
                Navigator.pop(context); // Cerrar el drawer primero
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const PrestamosScreen()),
                );
              },
            ),

            ListTile(
              leading: const Icon(Icons.chat), // Ícono
              title: const Text('Comunidad'),
              tileColor: Colors
                  .lightGreen, // Color de fondo para la opción seleccionada
              onTap: () {
                Navigator.pop(context); // Cerrar el drawer primero
                Navigator.pushNamed(context, "/comunidad");
              },
            ),
            ListTile(
              leading: const Icon(Icons.person), // Ícono
              title: const Text('Perfil'),
              onTap: () {
                Navigator.pop(context); // Cerrar el drawer primero
                Navigator.pushNamed(context, "/perfil");
              },
            ),
            const SizedBox(height: 99),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context); // Cerrar el drawer primero
                signOutGoogle();
                Navigator.pushNamed(context, "/login");
              },
              icon: const Icon(Icons.logout, color: Colors.black),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF71DD43),
              ),
              label: const Text(
                'Cerrar sesión',
                style: TextStyle(fontSize: 18, color: Colors.black),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
