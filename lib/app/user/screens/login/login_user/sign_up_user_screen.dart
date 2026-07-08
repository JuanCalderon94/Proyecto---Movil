import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/utils/responsive.dart';
import 'package:flutter_application_1/core/styles/input_styles.dart';
import 'package:flutter_application_1/core/styles/text_styles.dart';
import 'package:flutter_application_1/core/styles/button_styles.dart';
import 'package:flutter_application_1/core/validators/login_validators.dart';
import 'package:flutter_application_1/services/auth_service.dart';

class SignUpUserScreen extends StatefulWidget {
  const SignUpUserScreen({super.key});

  @override
  State<SignUpUserScreen> createState() => _SignUpUserScreenState();
}

class _SignUpUserScreenState extends State<SignUpUserScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _lastnameController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isSubmitting = false;
  // Activado por defecto para "Registrarse"
  late final AnimationController _animController;
  late final Animation<Offset> _slide;
  late final Animation<double> _fade;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _lastnameController.dispose();
    _confirmPasswordController.dispose();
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

  String? _confirmPasswordValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Confirma tu contraseña';
    }
    if (value != _passwordController.text) {
      return 'Las contraseñas no coinciden';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final formWidth = screenWidth < 420 ? screenWidth * 0.9 : 420.0;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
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
                        SizedBox(height: Responsive.height(context, 10)),
                        Text("Usuario", style: AppTextStyles.h1),
                        SizedBox(height: Responsive.height(context, 10)),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            GestureDetector(
                              onTap: () =>
                                  Navigator.pushNamed(context, "login"),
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
                                    color: Colors.grey.shade300,
                                  ),
                                ),
                                child: Text(
                                  'Iniciar sesión',
                                  style: AppTextStyles.h2,
                                ),
                              ),
                            ),
                            SizedBox(width: Responsive.width(context, 12)),
                            PrimaryButton(
                              label: 'Registrarse',
                              onPressed: () {},
                              width: Responsive.width(context, 150),
                            ),
                          ],
                        ),
                        SizedBox(height: Responsive.height(context, 20)),
                        SizedBox(
                          width: Responsive.width(context, 300),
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
                          width: Responsive.width(context, 300),
                          child: TextFormField(
                            controller: _nameController,
                            decoration: AppInputStyles.defaultInput(
                              label: "Nombres",
                              isPassword: false,
                              obscureText: false,
                              onToggleObscure: null,
                              suffix: null,
                            ),
                            validator: (value) => value == null || value.isEmpty
                                ? 'Ingresa tus nombres'
                                : null,
                          ),
                        ),
                        SizedBox(height: Responsive.height(context, 12)),
                        SizedBox(
                          width: Responsive.width(context, 300),
                          child: TextFormField(
                            controller: _lastnameController,
                            decoration: AppInputStyles.defaultInput(
                              label: "Apellidos",
                              isPassword: false,
                              obscureText: false,
                              onToggleObscure: null,
                              suffix: null,
                            ),
                            validator: (value) => value == null || value.isEmpty
                                ? 'Ingresa tus apellidos'
                                : null,
                          ),
                        ),
                        SizedBox(height: Responsive.height(context, 12)),
                        SizedBox(
                          width: Responsive.width(context, 300),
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
                        SizedBox(height: Responsive.height(context, 12)),
                        SizedBox(
                          width: Responsive.width(context, 300),
                          child: TextFormField(
                            controller: _confirmPasswordController,
                            obscureText: _obscureConfirmPassword,
                            obscuringCharacter: '*',
                            decoration: AppInputStyles.defaultInput(
                              label: "Confirmar Contraseña",
                              isPassword: true,
                              obscureText: _obscureConfirmPassword,
                              onToggleObscure: () {
                                setState(() {
                                  _obscureConfirmPassword =
                                      !_obscureConfirmPassword;
                                });
                              },
                              suffix: null,
                            ),
                            validator: _confirmPasswordValidator,
                          ),
                        ),
                        SizedBox(height: Responsive.height(context, 20)),
                        PrimaryButton(
                          label: _isSubmitting ? 'Creando...' : 'Crear cuenta',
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
                                    final nombreCompleto =
                                        '${_nameController.text.trim()} ${_lastnameController.text.trim()}'
                                            .trim();

                                    final auth = AuthService();
                                    final result = await auth.signUp(
                                      nombre: nombreCompleto,
                                      email: _emailController.text.trim(),
                                      password: _passwordController.text,
                                      passwordConfirm:
                                          _confirmPasswordController.text,
                                    );

                                    if (!mounted) return;

                                    if (result['success'] == true) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            result['message'] ??
                                                'Usuario registrado. Revisa tu correo para verificar.',
                                          ),
                                        ),
                                      );

                                      // Mostrar diálogo para ingresar el código de verificación
                                      await _showVerificationDialog(
                                        _emailController.text.trim(),
                                      );

                                      // Después de la verificación (o si el usuario cancela), volver al login
                                      if (mounted) {
                                        Navigator.pushReplacementNamed(
                                          context,
                                          'login',
                                        );
                                      }
                                    } else {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            result['message'] ??
                                                'Error en el registro',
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
              style: TextStyle(fontSize: Responsive.fontSize(context, 16)),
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
              title: const Text('Verifica tu cuenta'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Hemos enviado un código a tu correo. Ingresa el código de 6 dígitos para activar tu cuenta.\n\nSi quieres volver a recibir el código, intenta iniciar sesión con tus credenciales.',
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

                    final auth = AuthService();
                    final verifyResult = await auth.verifyCode(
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
