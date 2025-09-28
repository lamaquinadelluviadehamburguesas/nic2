import 'package:flutter/material.dart';

class ScreenPerfilSimple extends StatelessWidget {
  const ScreenPerfilSimple({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E3A8A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E3A8A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Usuario',
          style: TextStyle(color: Colors.white, fontSize: 20),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: Color(0xFF60A5FA)),
            onPressed: () {
              // Funcionalidad de edición
            },
          ),
        ],
      ),
      body: const Center(
        child: Text(
          'Pantalla de Perfil - Versión Simple',
          style: TextStyle(color: Colors.white, fontSize: 24),
        ),
      ),
    );
  }
}
