import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/utils/responsive.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final notifications = [
      {
        'title': 'Stock bajo',
        'body': 'El producto Teclado Mecánico está bajo en stock.',
      },
      {
        'title': 'Nuevo pedido',
        'body': 'Se ha generado un nuevo pedido desde la tienda web.',
      },
      {
        'title': 'Backup diario',
        'body': 'Copia de seguridad completada correctamente.',
      },
    ];

    return Scaffold(
      appBar: AppBar(title: Text('Notificaciones')),
      body: SingleChildScrollView(
        padding: Responsive.all(context, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Notificaciones y alertas',
              style: TextStyle(
                fontSize: Responsive.fontSize(context, 24),
                fontWeight: FontWeight.bold,
                color: Color(0xFF2B4C6F),
              ),
            ),
            SizedBox(height: Responsive.height(context, 16)),
            ...notifications.map(
              (n) => Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.notification_important,
                    color: Colors.orange,
                  ),
                  title: Text(n['title']!),
                  subtitle: Text(n['body']!),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}