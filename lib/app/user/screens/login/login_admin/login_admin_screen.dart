import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/utils/responsive.dart';
import 'package:flutter_application_1/core/styles/input_styles.dart';
import 'package:flutter_application_1/core/styles/text_styles.dart';
import 'package:flutter_application_1/core/styles/button_styles.dart';
import 'package:flutter_application_1/core/validators/login_validators.dart';
import 'package:flutter_application_1/services/auth_service.dart';

class LoginAdminScreen extends StatefulWidget {
  const LoginAdminScreen({super.key});

  @override
  State<LoginAdminScreen> createState() => _LoginAdminScreenState();
}

class _LoginAdminScreenState extends State<LoginAdminScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;
  late final AnimationController _animController;
  late final Animation<Offset> _slide;
  late final Animation<double> _fade;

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
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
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
                        const SizedBox(width: double.maxFinite),
                        Hero(
                          tag: 'logo',
                          child: Image.asset(
                            'assets/img/image.png',
                            width: Responsive.width(context, 100),
                          ),
                        ),
                        SizedBox(height: Responsive.height(context, 20)),
                        Text('Administrador', style: AppTextStyles.h1),
                        SizedBox(height: Responsive.height(context, 10)),

                        SizedBox(height: Responsive.height(context, 20)),
                        SizedBox(
                          width: formWidth,
                          child: TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: AppInputStyles.defaultInput(
                              label: 'Correo electronico',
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
                              label: 'Contraseña',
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
                          label: _isLoading ? 'Ingresando...' : 'Ingresar',
                          width: formWidth,
                          icon: const Icon(
                            Icons.login,
                            color: Colors.white,
                            size: 18,
                          ),
                          onPressed: _isLoading
                              ? null
                              : () async {
                                  if (!_formKey.currentState!.validate()) {
                                    return;
                                  }
                                  setState(() => _isLoading = true);

                                  final auth = AuthService();
                                  final result = await auth.adminLogin(
                                    email: _emailController.text.trim(),
                                    password: _passwordController.text,
                                  );

                                  if (!mounted) return;
                                  setState(() => _isLoading = false);

                                  if (result['success'] == true) {
                                    Navigator.pushReplacementNamed(
                                      context,
                                      'dashboard',
                                    );
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          result['message'] ??
                                              'Credenciales inválidas',
                                        ),
                                      ),
                                    );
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
              style: TextStyle(fontSize: Responsive.fontSize(context, 14)),
            ),
            SizedBox(height: Responsive.height(context, 20)),
          ],
        ),
      ),
    );
  }
}
