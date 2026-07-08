import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/utils/responsive.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Perfil propio del administrador/dueño de la tienda.
/// Es independiente del perfil del apartado de "Usuario": usa sus propias
/// llaves de almacenamiento (admin_name / admin_email) para no mezclarse
/// con los datos de los clientes que inician sesión como usuario normal.
class AdminProfileViewPage extends StatefulWidget {
  const AdminProfileViewPage({super.key});

  @override
  State<AdminProfileViewPage> createState() => _AdminProfileViewPageState();
}

class _AdminProfileViewPageState extends State<AdminProfileViewPage> {
  String _nombre = 'Carlos Yepes';
  String _correo = 'carlosym@example.com';

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    final prefs = await SharedPreferences.getInstance();
    final nombre = prefs.getString('admin_name');
    final correo = prefs.getString('admin_email');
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
                  backgroundImage: AssetImage(
                    'assets/imagenes_para_el_flutter/profile_owner.jpg',
                  ),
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
                        'Dueño de la tienda',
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
              title: Text(_correo),
            ),
            SizedBox(height: Responsive.height(context, 24)),
            ElevatedButton.icon(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AdminProfileEditPage(),
                  ),
                );
                _cargarDatos();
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

class AdminProfileEditPage extends StatefulWidget {
  const AdminProfileEditPage({super.key});

  @override
  State<AdminProfileEditPage> createState() => _AdminProfileEditPageState();
}

class _AdminProfileEditPageState extends State<AdminProfileEditPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  bool _saving = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    final prefs = await SharedPreferences.getInstance();
    _nameCtrl.text = prefs.getString('admin_name') ?? 'Carlos Yepes';
    _emailCtrl.text = prefs.getString('admin_email') ?? 'carlosym@example.com';
    if (!mounted) return;
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('admin_name', _nameCtrl.text.trim());
    await prefs.setString('admin_email', _emailCtrl.text.trim());

    await Future.delayed(const Duration(milliseconds: 500));
    setState(() => _saving = false);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Perfil actualizado')));
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar perfil'),
        backgroundColor: const Color(0xFF7DB6F5),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: Responsive.all(context, 24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nombre completo',
                      ),
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Ingrese un nombre' : null,
                    ),
                    SizedBox(height: Responsive.height(context, 12)),
                    TextFormField(
                      controller: _emailCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Correo electrónico',
                      ),
                      validator: (v) => v == null || v.isEmpty
                          ? 'Ingrese un correo'
                          : null,
                    ),
                    SizedBox(height: Responsive.height(context, 20)),
                    ElevatedButton(
                      onPressed: _saving ? null : _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1A6DFF),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18.0,
                          vertical: 12.0,
                        ),
                        child: Text(
                          _saving ? 'Guardando...' : 'Guardar cambios',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
