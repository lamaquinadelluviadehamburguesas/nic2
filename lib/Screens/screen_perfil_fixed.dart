import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:firebase_auth/firebase_auth.dart';
import '../Models/usuario.dart';
import '../Services/firestore_Services.dart';
import '../Services/storage_service.dart';

class ScreenPerfilFixed extends StatefulWidget {
  const ScreenPerfilFixed({super.key});

  @override
  State<ScreenPerfilFixed> createState() => _ScreenPerfilFixedState();
}

class _ScreenPerfilFixedState extends State<ScreenPerfilFixed> {
  final Firestoreservice _firestoreService = Firestoreservice();
  final StorageService _storageService = StorageService();
  Usuario? _usuario;
  bool _isLoading = true;
  bool _isEditing = false;

  // Controladores para los campos de edición
  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _emprendimientoController = TextEditingController();
  final TextEditingController _numeroController = TextEditingController();
  final TextEditingController _correoController = TextEditingController();
  final TextEditingController _ubicacionController = TextEditingController();
  final TextEditingController _descripcionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Verificar si hay un usuario autenticado
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null) {
        final usuario = await _firestoreService.getCurrentUser();
        if (usuario != null) {
          setState(() {
            _usuario = usuario;
            _fillControllers();
          });
        } else {
          _createDefaultUser();
        }
      } else {
        _createDefaultUser();
      }
    } catch (e) {
      print('Error loading user data: $e');
      _createDefaultUser();
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _createDefaultUser() {
    final user = FirebaseAuth.instance.currentUser;
    final userId = user?.uid ?? 'default_user';
    final userEmail = user?.email ?? 'usuario@ejemplo.com';
    
    _usuario = Usuario(
      id: userId,
      nombre: 'Usuario',
      emprendimiento: 'Mi Emprendimiento',
      numero: '',
      correo: userEmail,
      ubicacion: '',
      descripcionEmprendimiento: 'Descripción de mi emprendimiento...',
      productosServicios: List.generate(9, (index) => ''),
    );
    _fillControllers();
  }

  void _fillControllers() {
    if (_usuario != null) {
      _nombreController.text = _usuario!.nombre;
      _emprendimientoController.text = _usuario!.emprendimiento;
      _numeroController.text = _usuario!.numero;
      _correoController.text = _usuario!.correo;
      _ubicacionController.text = _usuario!.ubicacion;
      _descripcionController.text = _usuario!.descripcionEmprendimiento;
    }
  }

  Future<void> _saveChanges() async {
    if (_usuario == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final updatedUser = _usuario!.copyWith(
        nombre: _nombreController.text,
        emprendimiento: _emprendimientoController.text,
        numero: _numeroController.text,
        correo: _correoController.text,
        ubicacion: _ubicacionController.text,
        descripcionEmprendimiento: _descripcionController.text,
      );

      final success = await _firestoreService.saveUser(updatedUser);
      if (success) {
        setState(() {
          _usuario = updatedUser;
          _isEditing = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Perfil actualizado exitosamente')),
          );
        }
      } else {
        throw Exception('Error al guardar los cambios');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al guardar: $e')),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _changeProfileImage() async {
    setState(() { _isLoading = true; });
    try {
      String? imageUrl;
      if (kIsWeb) {
        final bytes = await _storageService.pickImageBytesWeb();
        if (bytes == null) { setState(() { _isLoading = false; }); return; }
        imageUrl = await _storageService.uploadProfileImageBytes(_usuario!.id, bytes);
      } else {
        final XFile? image = await _showImageSourceDialog();
        if (image == null) { setState(() { _isLoading = false; }); return; }
        imageUrl = await _storageService.uploadProfileImage(_usuario!.id, image);
      }

      if (imageUrl != null) {
        final updatedUser = _usuario!.copyWith(fotoPerfil: imageUrl);
        final success = await _firestoreService.saveUser(updatedUser);
        if (success) {
          setState(() { _usuario = updatedUser; });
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
          SnackBar(content: Text('Error al actualizar foto: $e')),
        );
      }
    } finally {
      setState(() { _isLoading = false; });
    }
  }

  Future<void> _changeProductImage(int index) async {
    setState(() { _isLoading = true; });
    try {
      String? imageUrl;
      if (kIsWeb) {
        final bytes = await _storageService.pickImageBytesWeb();
        if (bytes == null) { setState(() { _isLoading = false; }); return; }
        imageUrl = await _storageService.uploadProductImageBytes(_usuario!.id, bytes, index);
      } else {
        final XFile? image = await _showImageSourceDialog();
        if (image == null) { setState(() { _isLoading = false; }); return; }
        imageUrl = await _storageService.uploadProductImage(_usuario!.id, image, index);
      }

      if (imageUrl != null) {
        final currentProducts = List<String>.from(_usuario!.productosServicios ?? []);
        if (currentProducts.length <= index) {
          currentProducts.addAll(List.filled(index - currentProducts.length + 1, ''));
        }
        currentProducts[index] = imageUrl;

        final updatedUser = _usuario!.copyWith(productosServicios: currentProducts);
        final success = await _firestoreService.saveUser(updatedUser);
        if (success) {
          setState(() { _usuario = updatedUser; });
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Imagen de producto actualizada')),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al actualizar imagen: $e')),
        );
      }
    } finally {
      setState(() { _isLoading = false; });
    }
  }

  Future<XFile?> _showImageSourceDialog() async {
    return showModalBottomSheet<XFile?>(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Galería'),
                onTap: () async {
                  Navigator.of(context).pop();
                  final image = await _storageService.pickImageFromGallery();
                  if (image != null && mounted) {
                    Navigator.of(context).pop(image);
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Cámara'),
                onTap: () async {
                  Navigator.of(context).pop();
                  final image = await _storageService.pickImageFromCamera();
                  if (image != null && mounted) {
                    Navigator.of(context).pop(image);
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF1E3A8A),
        body: Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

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
          onTap: _isEditing ? _changeProfileImage : null,
          child: Stack(
            children: [
              CircleAvatar(
                radius: 60,
                backgroundColor: Colors.white.withOpacity(0.1),
                backgroundImage: _usuario?.fotoPerfil != null
                    ? NetworkImage(_usuario!.fotoPerfil!)
                    : null,
                child: _usuario?.fotoPerfil == null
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
        // Nombre
        _buildEditableField(
          'Nombre',
          _usuario?.nombre ?? 'Usuario',
          _nombreController,
          Icons.person,
        ),
        const SizedBox(height: 8),
        // Información del emprendimiento
        _buildInfoField('Emprendimiento', _usuario?.emprendimiento ?? 'Mi Emprendimiento', Icons.business),
        _buildInfoField('Número', _usuario?.numero ?? 'No especificado', Icons.phone),
        _buildInfoField('Correo', _usuario?.correo ?? 'No especificado', Icons.email),
        _buildInfoField('Ubicación', _usuario?.ubicacion ?? 'No especificado', Icons.location_on),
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
              style: const TextStyle(color: Colors.white, fontSize: 18),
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
                    style: const TextStyle(color: Colors.white, fontSize: 18),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildInfoField(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: const Color(0xFF60A5FA).withOpacity(0.3), width: 1),
        ),
      ),
      child: Row(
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
                  _usuario?.descripcionEmprendimiento ?? 'No hay descripción disponible',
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
            final products = _usuario?.productosServicios ?? [];
            final imageUrl = index < products.length ? products[index] : null;
            
            return GestureDetector(
              onTap: _isEditing ? () => _changeProductImage(index) : null,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color(0xFF60A5FA).withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: imageUrl != null && imageUrl.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return _buildEmptyProductSlot(index);
                          },
                        ),
                      )
                    : _buildEmptyProductSlot(index),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildEmptyProductSlot(int index) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: const Color(0xFF60A5FA).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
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
