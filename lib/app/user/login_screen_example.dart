import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/utils/responsive.dart';
import '../../services/auth_service.dart';
import 'package:flutter_application_1/core/styles/button_styles.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await _authService.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;

      if (result['success']) {
        // Login exitoso
        debugPrint('✅ Login exitoso');
        debugPrint('Token: ${result['token']}');
        debugPrint('Usuario: ${result['user']}');

        // Navegar a la pantalla principal
        Navigator.of(context).pushReplacementNamed('home');
      } else {
        // Error en el login
        setState(() {
          _errorMessage = result['message'];
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Error: ${e.toString()}';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: SingleChildScrollView(
        padding: Responsive.all(context, 16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Error message
            if (_errorMessage != null)
              Container(
                padding: Responsive.all(context, 12),
                margin: Responsive.only(context, bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.red.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red),
                ),
                child: Text(
                  _errorMessage!,
                  style: TextStyle(color: Colors.red.shade900),
                ),
              ),

            // Email field
            TextField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: 'Email',
                hintText: 'user@example.com',
                prefixIcon: const Icon(Icons.email),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            SizedBox(height: Responsive.height(context, 16)),

            // Password field
            TextField(
              controller: _passwordController,
              decoration: InputDecoration(
                labelText: 'Contraseña',
                prefixIcon: const Icon(Icons.lock),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              obscureText: true,
            ),
            SizedBox(height: Responsive.height(context, 24)),

            // Login button
            SizedBox(
              width: double.infinity,
              child: PrimaryButton(
                label: _isLoading ? 'Cargando...' : 'Iniciar Sesión',
                width: double.infinity,
                icon: _isLoading
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : null,
                onPressed: _isLoading ? null : _handleLogin,
              ),
            ),
            SizedBox(height: Responsive.height(context, 16)),

            // Signup link
            TextButton(
              onPressed: () {
                Navigator.of(context).pushNamed('signup');
              },
              child: const Text('¿No tienes cuenta? Regístrate aquí'),
            ),
          ],
        ),
      ),
    );
  }
}
