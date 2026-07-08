import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/utils/responsive.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileViewPage extends StatefulWidget {
  const ProfileViewPage({super.key});

  @override
  State<ProfileViewPage> createState() => _ProfileViewPageState();
}

class _ProfileViewPageState extends State<ProfileViewPage> {
  String _nombre = 'Usuario';
  String _correo = '';

  @override
  void initState() {
    super.initState();
    _cargarSesion();
  }

  Future<void> _cargarSesion() async {
    final prefs = await SharedPreferences.getInstance();
    final nombre = prefs.getString('user_name');
    final correo = prefs.getString('user_email');
    if (!mounted) return;
    setState(() {
      if (nombre != null && nombre.isNotEmpty) _nombre = nombre;
      if (correo != null && correo.isNotEmpty) _correo = correo;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Perfil'),
        backgroundColor: const Color(0xFF7DB6F5),
      ),
      body: Padding(
        padding: Responsive.all(context, 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 36,
                  backgroundColor: Color(0xFF7DB6F5),
                  child: Icon(Icons.person, color: Colors.white, size: 36),
                ),
                SizedBox(width: Responsive.width(context, 16)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _nombre,
                        style: TextStyle(
                          fontSize: Responsive.fontSize(context, 20),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: Responsive.height(context, 6)),
                      const Text(
                        'Cliente',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: Responsive.height(context, 24)),
            const Text(
              'Información de contacto',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: Responsive.height(context, 8)),
            ListTile(
              leading: const Icon(Icons.email_outlined),
              title: Text(_correo.isNotEmpty ? _correo : 'Sin correo'),
            ),
            SizedBox(height: Responsive.height(context, 24)),
            ElevatedButton.icon(
              onPressed: () async {
                await Navigator.pushNamed(context, 'profile_edit');
                // Al volver de editar, refrescamos por si hubo cambios.
                _cargarSesion();
              },
              icon: const Icon(Icons.edit),
              label: const Text('Editar perfil'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1A6DFF),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
