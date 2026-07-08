import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/utils/responsive.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notificationsEnabled = true;
  bool _autoBackup = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Configuración')),
      body: Padding(
        padding: Responsive.all(context, 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ajustes generales',
              style: TextStyle(fontSize: Responsive.fontSize(context, 20), fontWeight: FontWeight.bold),
            ),
            SizedBox(height: Responsive.height(context, 16)),
            SwitchListTile(
              title: const Text('Notificaciones activas'),
              value: _notificationsEnabled,
              onChanged: (v) => setState(() => _notificationsEnabled = v),
            ),
            SwitchListTile(
              title: const Text('Copia de seguridad automática'),
              value: _autoBackup,
              onChanged: (v) => setState(() => _autoBackup = v),
            ),
            SizedBox(height: Responsive.height(context, 24)),
            ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Configuración guardada')),
                );
              },
              child: const Text('Guardar cambios'),
            ),
          ],
        ),
      ),
    );
  }
}