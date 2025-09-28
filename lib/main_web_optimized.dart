import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

import 'dart:typed_data';

void main() {
  runApp(const PayNicApp());
}

class PayNicApp extends StatelessWidget {
  const PayNicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PayNic',
      theme: ThemeData(
        primarySwatch: Colors.green,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reuniones Virtuales'),
        backgroundColor: const Color(0xFF71DD43),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ProfileScreen(),
                ),
              );
            },
          ),
        ],
      ),
      drawer: const CustomDrawer(),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.business_center,
              size: 100,
              color: Color(0xFF71DD43),
            ),
            SizedBox(height: 20),
            Text(
              'Bienvenido a PayNic',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Tu plataforma de negocios',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Funcionalidad de agregar
        },
        backgroundColor: const Color(0xFF71DD43),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class CustomDrawer extends StatelessWidget {
  const CustomDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: const Color(0xFFC0FDB0),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(
                color: Color(0xFFC0FDB0),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundImage: AssetImage('assets/logo.png'),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'PayNic',
                    style: TextStyle(color: Colors.black, fontSize: 24),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.people_alt),
              title: const Text('Rueda de negocios'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.memory),
              title: const Text('Asistente PayNic'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.monetization_on),
              title: const Text('Préstamos'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Perfil'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ProfileScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 99),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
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

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isEditing = false;
  
  // Controladores para los campos editables
  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _emprendimientoController = TextEditingController();
  final TextEditingController _numeroController = TextEditingController();
  final TextEditingController _correoController = TextEditingController();
  final TextEditingController _ubicacionController = TextEditingController();
  final TextEditingController _descripcionController = TextEditingController();
  
  // Datos del usuario
  String _nombre = 'Usuario';
  String _emprendimiento = 'Mi Emprendimiento';
  String _numero = 'No especificado';
  String _correo = 'usuario@ejemplo.com';
  String _ubicacion = 'No especificado';
  String _descripcion = 'Descripción de mi emprendimiento...';
  Uint8List? _fotoPerfil;
  final List<Uint8List?> _productosImagenes = List.filled(9, null);

  @override
  void initState() {
    super.initState();
    _fillControllers();
  }

  void _fillControllers() {
    _nombreController.text = _nombre;
    _emprendimientoController.text = _emprendimiento;
    _numeroController.text = _numero;
    _correoController.text = _correo;
    _ubicacionController.text = _ubicacion;
    _descripcionController.text = _descripcion;
  }

  Future<void> _pickImage() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        if (file.bytes != null) {
          setState(() {
            _fotoPerfil = file.bytes;
          });
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Foto de perfil actualizada')),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al seleccionar imagen: $e')),
        );
      }
    }
  }

  Future<void> _pickProductImage(int index) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        if (file.bytes != null) {
          setState(() {
            _productosImagenes[index] = file.bytes;
          });
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Imagen de producto agregada')),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al seleccionar imagen: $e')),
        );
      }
    }
  }

  void _saveChanges() {
    setState(() {
      _nombre = _nombreController.text;
      _emprendimiento = _emprendimientoController.text;
      _numero = _numeroController.text;
      _correo = _correoController.text;
      _ubicacion = _ubicacionController.text;
      _descripcion = _descripcionController.text;
      _isEditing = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Cambios guardados exitosamente')),
    );
  }

  void _showImageDialog(Uint8List imageBytes) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.black,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppBar(
                backgroundColor: Colors.black,
                title: const Text('Imagen', style: TextStyle(color: Colors.white)),
                leading: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              Expanded(
                child: InteractiveViewer(
                  child: Image.memory(
                    imageBytes,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E3A8A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E3A8A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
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
            icon: Icon(
              _isEditing ? Icons.save : Icons.edit,
              color: _isEditing ? Colors.green : const Color(0xFF60A5FA),
            ),
            onPressed: _isEditing ? _saveChanges : () {
              setState(() {
                _isEditing = true;
              });
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Sección de perfil
              _buildProfileSection(),
              const SizedBox(height: 20),
              // Sección de descripción
              _buildDescriptionSection(),
              const SizedBox(height: 20),
              // Sección de productos/servicios
              _buildProductsSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileSection() {
    return Column(
      children: [
        // Foto de perfil
        GestureDetector(
          onTap: _isEditing ? _pickImage : null,
          child: Stack(
            children: [
              CircleAvatar(
                radius: 60,
                backgroundColor: Colors.white.withOpacity(0.1),
                backgroundImage: _fotoPerfil != null 
                    ? MemoryImage(_fotoPerfil!)
                    : null,
                child: _fotoPerfil == null
                    ? const Icon(Icons.person, size: 60, color: Colors.white)
                    : null,
              ),
              if (_isEditing)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Color(0xFF60A5FA),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.edit,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Información del usuario
        _buildEditableField('Nombre', _nombre, _nombreController, Icons.person),
        _buildEditableField('Emprendimiento', _emprendimiento, _emprendimientoController, Icons.business),
        _buildEditableField('Número', _numero, _numeroController, Icons.phone),
        _buildEditableField('Correo', _correo, _correoController, Icons.email),
        _buildEditableField('Ubicación', _ubicacion, _ubicacionController, Icons.location_on),
      ],
    );
  }

  Widget _buildEditableField(String label, String value, TextEditingController controller, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: const Color(0xFF60A5FA).withOpacity(0.3), width: 1),
        ),
      ),
      child: _isEditing
          ? TextField(
              controller: controller,
              style: const TextStyle(color: Colors.white, fontSize: 16),
              decoration: InputDecoration(
                labelText: label,
                labelStyle: const TextStyle(color: Color(0xFF60A5FA)),
                border: InputBorder.none,
                prefixIcon: Icon(icon, color: const Color(0xFF60A5FA)),
              ),
            )
          : Row(
              children: [
                Icon(icon, color: const Color(0xFF60A5FA), size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    value,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildDescriptionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Descripción del Emprendimiento:',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFF60A5FA).withOpacity(0.3)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: _isEditing
              ? TextField(
                  controller: _descripcionController,
                  maxLines: 4,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: 'Describe tu emprendimiento...',
                    hintStyle: TextStyle(color: Colors.white54),
                  ),
                )
              : Text(
                  _descripcion,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
        ),
      ],
    );
  }

  Widget _buildProductsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.only(bottom: 8),
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: Color(0xFF60A5FA), width: 1),
            ),
          ),
          child: const Text(
            'Mis productos O Servicios',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemCount: 9,
          itemBuilder: (context, index) {
            final imageBytes = _productosImagenes[index];
            return GestureDetector(
              onTap: () {
                if (imageBytes != null) {
                  _showImageDialog(imageBytes);
                } else if (_isEditing) {
                  _pickProductImage(index);
                }
              },
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color(0xFF60A5FA).withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: imageBytes != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.memory(
                          imageBytes,
                          fit: BoxFit.cover,
                        ),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _isEditing ? Icons.add_photo_alternate : Icons.image,
                            color: const Color(0xFF60A5FA),
                            size: 30,
                          ),
                          if (_isEditing)
                            const Text(
                              'Agregar',
                              style: TextStyle(
                                color: Color(0xFF60A5FA),
                                fontSize: 12,
                              ),
                            ),
                        ],
                      ),
              ),
            );
          },
        ),
      ],
    );
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _emprendimientoController.dispose();
    _numeroController.dispose();
    _correoController.dispose();
    _ubicacionController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }
}
