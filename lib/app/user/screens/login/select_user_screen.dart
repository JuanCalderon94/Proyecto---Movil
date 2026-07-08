import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/utils/responsive.dart';
import 'package:flutter_application_1/core/styles/button_styles.dart';
import 'package:flutter_application_1/core/styles/text_styles.dart';

class SelectScreen extends StatefulWidget {
  const SelectScreen({super.key});

  @override
  State<SelectScreen> createState() => _SelectScreenState();
}

class _SelectScreenState extends State<SelectScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
        );
    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primaryLight.withValues(alpha: 0.035),
              AppColors.secondary.withValues(alpha: 0.025),
              AppColors.background,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Espacio superior con decoración
              Container(
                height: screenHeight * 0.15,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primary, AppColors.primaryLight],
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(40),
                    bottomRight: Radius.circular(40),
                  ),
                ),
              ),
              // Contenido principal
              Expanded(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        // Logo con sombra
                        Hero(
                          tag: "logo",
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.blue.withAlpha(
                                    (0.3 * 255).round(),
                                  ),
                                  blurRadius: 20,
                                  spreadRadius: 5,
                                ),
                              ],
                            ),
                            child: Image.asset(
                              "assets/img/image.png",
                              width: Responsive.width(context, 120),
                            ),
                          ),
                        ),
                        SizedBox(height: Responsive.height(context, 40)),
                        // Título
                        Text(
                          "¡Bienvenido(a)!",
                          style: AppTextStyles.h1.copyWith(
                            fontSize: Responsive.fontSize(context, 32),
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryDark,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: Responsive.height(context, 12)),
                        // Subtítulo
                        Text(
                          "Seleccione un tipo de usuario",
                          style: AppTextStyles.h2.copyWith(
                            fontSize: Responsive.fontSize(context, 16),
                            color: AppColors.muted,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: Responsive.height(context, 50)),
                        // Botón USUARIO
                        _buildModernButton(
                          label: "USUARIO",
                          icon: Icons.person,
                          color: AppColors.primary,
                          onPressed: () {
                            Navigator.pushNamed(context, "login");
                          },
                        ),
                        SizedBox(height: Responsive.height(context, 16)),
                        // Botón VISITANTE
                        _buildModernButton(
                          label: "VISITANTE",
                          icon: Icons.visibility,
                          color: AppColors.secondary,
                          onPressed: () {
                            Navigator.pushNamed(context, "visitante");
                          },
                        ),
                        SizedBox(height: Responsive.height(context, 30)),
                        // Botón Administrador (igual estilo que los demás, color distinto)
                        _buildModernButton(
                          label: "ADMINISTRADOR",
                          icon: Icons.admin_panel_settings,
                          color: AppColors.primaryDark,
                          onPressed: () {
                            Navigator.pushNamed(context, "login_admin");
                          },
                        ),
                        SizedBox(height: Responsive.height(context, 18)),
                        // Términos y Condiciones centrados
                        Padding(
                          padding: Responsive.symmetric(
                            context,
                            horizontal: 20,
                            vertical: 4,
                          ),
                          child: Container(
                            padding: Responsive.all(context, 12),
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight.withValues(
                                alpha: 0.022,
                              ),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppColors.primaryLight.withValues(
                                  alpha: 0.06,
                                ),
                                width: Responsive.width(context, 1.5),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.info_outline,
                                  color: AppColors.primaryDark,
                                  size: 18,
                                ),
                                SizedBox(width: Responsive.width(context, 8)),
                                Flexible(
                                  child: Text(
                                    "Al ingresar aceptas los Términos y Condiciones",
                                    style: TextStyle(
                                      fontSize: Responsive.fontSize(
                                        context,
                                        12,
                                      ),
                                      color: AppColors.primaryDark,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // (Se movió el bloque de términos al centro)
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModernButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: 280,
      height: 60,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withAlpha((0.8 * 255).round())],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withAlpha((0.3 * 255).round()),
            blurRadius: 16,
            spreadRadius: 2,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: 20),
              SizedBox(width: Responsive.width(context, 10)),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: Responsive.fontSize(context, 16),
                    letterSpacing: 0.5,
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
