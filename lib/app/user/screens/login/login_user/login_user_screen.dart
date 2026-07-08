import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/utils/responsive.dart';
import 'package:flutter_application_1/app/data/carrito_global.dart';
import 'package:flutter_application_1/core/styles/input_styles.dart';
import 'package:flutter_application_1/core/styles/text_styles.dart';
import 'package:flutter_application_1/core/styles/button_styles.dart';
import 'package:flutter_application_1/core/validators/login_validators.dart';
import 'package:flutter_application_1/services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final AuthService _authService = AuthService();
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isSubmitting = false;
  late final AnimationController _animController;
  late final Animation<Offset> _slide;
  late final Animation<double> _fade;

  // Estado inicial

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _animController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 560),
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.16),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _fade = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final formWidth = screenWidth < 420 ? screenWidth * 0.9 : 420.0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          color: AppColors.primaryDark,
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: FadeTransition(
                opacity: _fade,
                child: SlideTransition(
                  position: _slide,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        SizedBox(width: double.maxFinite),
                        Hero(
                          tag: "logo",
                          child: Image.asset(
                            "assets/img/image.png",
                            width: Responsive.width(context, 100),
                          ),
                        ),
                        SizedBox(height: Responsive.height(context, 20)),
                        Text(
                          "Usuario",
                          style: AppTextStyles.h1.copyWith(
                            color: AppColors.primaryDark,
                          ),
                        ),

                        SizedBox(height: Responsive.height(context, 10)),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            PrimaryButton(
                              label: 'Iniciar sesión',
                              onPressed: () {},
                              width: Responsive.width(context, 150),
                            ),
                            SizedBox(width: Responsive.width(context, 12)),
                            GestureDetector(
                              onTap: () =>
                                  Navigator.pushNamed(context, "signup"),
                              child: Container(
                                padding: Responsive.symmetric(
                                  context,
                                  horizontal: 18,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(28),
                                  border: Border.all(
                                    color: AppColors.primaryLight,
                                  ),
                                ),
                                child: Text(
                                  'Registrarse',
                                  style: AppTextStyles.h2.copyWith(
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: Responsive.height(context, 20)),
                        SizedBox(
                          width: formWidth,
                          child: TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: AppInputStyles.defaultInput(
                              label: "Correo electronico",
                              isPassword: false,
                              obscureText: false,
                              onToggleObscure: null,
                              suffix: null,
                            ),
                            validator: Validators.email,
                          ),
                        ),
                        SizedBox(height: Responsive.height(context, 12)),
                        SizedBox(
                          width: formWidth,
                          child: TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            obscuringCharacter: '*',
                            decoration: AppInputStyles.defaultInput(
                              label: "Contraseña",
                              isPassword: true,
                              obscureText: _obscurePassword,
                              onToggleObscure: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                              suffix: null,
                            ),
                            validator: Validators.password,
                          ),
                        ),
                        SizedBox(height: Responsive.height(context, 20)),
                        PrimaryButton(
                          label: _isSubmitting ? 'Ingresando...' : 'Ingresar',
                          width: formWidth,
                          icon: const Icon(
                            Icons.login,
                            color: Colors.white,
                            size: 18,
                          ),
                          onPressed: _isSubmitting
                              ? null
                              : () async {
                                  final ok = _formKey.currentState!.validate();
                                  if (!ok) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Corrija los errores del formulario',
                                        ),
                                      ),
                                    );
                                    return;
                                  }

                                  setState(() => _isSubmitting = true);

                                  try {
                                    final result = await _authService.login(
                                      email: _emailController.text.trim(),
                                      password: _passwordController.text,
                                    );

                                    if (!mounted) return;

                                    if (result['inactive'] == true) {
                                      await _showVerificationDialog(
                                        result['correo'] as String,
                                      );
                                      return;
                                    } else if (result['success'] == true) {
                                      if (CarritoGlobal().isFromCart) {
                                        CarritoGlobal().isFromCart = false;
                                        Navigator.pushReplacementNamed(
                                          context,
                                          "carrito",
                                        );
                                      } else {
                                        Navigator.pushReplacementNamed(
                                          context,
                                          "principal",
                                        );
                                      }
                                    } else {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            result['message'] ??
                                                'Error de login',
                                          ),
                                        ),
                                      );
                                    }
                                  } catch (e) {
                                    if (!mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Error de conexión: $e'),
                                      ),
                                    );
                                  } finally {
                                    if (mounted) {
                                      setState(() => _isSubmitting = false);
                                    }
                                  }
                                },
                        ),
                        SizedBox(height: Responsive.height(context, 10)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Text(
              "Al ingresar aceptas los ''Terminos y Condiciones''",
              style: TextStyle(
                fontSize: Responsive.fontSize(context, 14),
                color: AppColors.muted,
              ),
            ),
            SizedBox(height: Responsive.height(context, 20)),
          ],
        ),
      ),
    );
  }

  Future<void> _showVerificationDialog(String correo) async {
    final codigoController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    String? errorMessage;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Cuenta inactiva'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Revisa tu correo y escribe el código de 6 dígitos que te enviamos.',
                  ),
                  const SizedBox(height: 12),
                  Form(
                    key: formKey,
                    child: TextFormField(
                      controller: codigoController,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      decoration: const InputDecoration(
                        labelText: 'Código de verificación',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().length != 6) {
                          return 'Ingresa un código de 6 dígitos';
                        }
                        return null;
                      },
                    ),
                  ),
                  if (errorMessage != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      errorMessage!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;

                    final verifyResult = await _authService.verifyCode(
                      correo: correo,
                      codigo: codigoController.text.trim(),
                    );

                    if (verifyResult['success'] == true) {
                      if (mounted) {
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              verifyResult['message'] ??
                                  'Cuenta verificada, vuelve a iniciar sesión.',
                            ),
                          ),
                        );
                      }
                    } else {
                      setState(() {
                        errorMessage = verifyResult['message'];
                      });
                    }
                  },
                  child: const Text('Verificar'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
