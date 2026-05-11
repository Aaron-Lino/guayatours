import 'package:flutter/material.dart';
import '../constants/app_theme.dart';
import '../widgets/login_form.dart';
import '../widgets/register_form.dart';

// Pantalla principal de autenticación con pestañas para login y registro
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  // Controlador para las pestañas
  late TabController _tabController;
  // Controlador para el PageView
  final PageController _pageController = PageController();
  // Índice actual de la pestaña/página
  // ignore: unused_field
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // Inicializa el TabController con dos pestañas
    _tabController = TabController(length: 2, vsync: this);
    // Sincroniza el cambio de pestaña con el PageView
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        setState(() {
          _currentIndex = _tabController.index;
        });
        // Anima el cambio de página cuando se cambia de pestaña
        _pageController.animateToPage(
          _tabController.index,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    // Libera los controladores al destruir el widget
    _tabController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          // Botón para regresar a la pantalla anterior
          icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Guayaquil Tours',
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Barra de pestañas personalizada
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: AppTheme.primaryColor,
                borderRadius: BorderRadius.circular(12),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              labelColor: Colors.white,
              unselectedLabelColor: AppTheme.textSecondary,
              labelStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              tabs: const [
                Tab(height: 48, text: 'Iniciar sesión'), // Pestaña de login
                Tab(height: 48, text: 'Registrarse'), // Pestaña de registro
              ],
            ),
          ),

          // Contenido de las pestañas
          Expanded(
            child: PageView(
              controller: _pageController,
              // Sincroniza el cambio de página con el TabBar
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                });
                _tabController.animateTo(index);
              },
              // Formularios de login y registro
              children: [const LoginForm(), const RegisterForm()],
            ),
          ),
        ],
      ),
    );
  }
}
