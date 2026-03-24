import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_input.dart';
import '../widgets/custom_button.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';
import 'usuario/usuario_home_screen.dart';
import 'tecnico/tecnico_home_screen.dart';
import 'admin/admin_home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  final AuthService _authService = AuthService();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final usuario = await _authService.login(
        _emailController.text.trim(),
        _passwordController.text,
      );

      if (mounted) {
        _navigateToHome(usuario!);
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Credenciales incorrectas. Intenta de nuevo.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _navigateToHome(UserModel usuario) {
    Widget screen;
    if (usuario.esAdmin) {
      screen = const AdminHomeScreen();
    } else if (usuario.esTecnico) {
      screen = const TecnicoHomeScreen();
    } else {
      screen = const UsuarioHomeScreen();
    }

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => screen),
      (route) => false,
    );
  }

  void _fillDemoCredentials(String role) {
    switch (role) {
      case 'admin':
        _emailController.text = 'admin@empresa.com';
        _passwordController.text = 'admin123';
        break;
      case 'redes':
        _emailController.text = 'redes@empresa.com';
        _passwordController.text = 'redes123';
        break;
      case 'hardware':
        _emailController.text = 'hardware@empresa.com';
        _passwordController.text = 'hardware123';
        break;
      case 'software':
        _emailController.text = 'software@empresa.com';
        _passwordController.text = 'software123';
        break;
      case 'usuario':
        _emailController.text = 'usuario@empresa.com';
        _passwordController.text = 'usuario123';
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 40),
                _buildHeader(),
                const SizedBox(height: 40),
                _buildLoginForm(),
                const SizedBox(height: 24),
                if (_errorMessage != null) _buildError(),
                const SizedBox(height: 24),
                _buildLoginButton(),
                const SizedBox(height: 32),
                _buildDemoAccounts(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Icon(
            Icons.support_agent,
            size: 40,
            color: AppTheme.primaryColor,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Bienvenido',
          style: Theme.of(context).textTheme.headlineMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'Inicia sesión para continuar',
          style: Theme.of(context).textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildLoginForm() {
    return Column(
      children: [
        CustomInput(
          controller: _emailController,
          label: 'Correo electrónico',
          hint: 'Ingresa tu correo',
          prefixIcon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Por favor ingresa tu correo';
            }
            if (!value.contains('@')) {
              return 'Ingresa un correo válido';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        CustomInput(
          controller: _passwordController,
          label: 'Contraseña',
          hint: 'Ingresa tu contraseña',
          prefixIcon: Icons.lock_outline,
          obscureText: _obscurePassword,
          suffixIcon: IconButton(
            icon: Icon(
              _obscurePassword ? Icons.visibility : Icons.visibility_off,
              color: AppTheme.textSecondary,
            ),
            onPressed: () {
              setState(() {
                _obscurePassword = !_obscurePassword;
              });
            },
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Por favor ingresa tu contraseña';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildError() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.errorColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppTheme.errorColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _errorMessage!,
              style: const TextStyle(color: AppTheme.errorColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginButton() {
    return CustomButton(
      text: 'Iniciar sesión',
      icon: Icons.login,
      isLoading: _isLoading,
      onPressed: _login,
    );
  }

  Widget _buildDemoAccounts() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Cuentas de prueba:',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildDemoChip('Admin', 'admin', AppTheme.primaryColor),
            _buildDemoChip('Redes', 'redes', AppTheme.redesColor),
            _buildDemoChip('Hardware', 'hardware', AppTheme.hardwareColor),
            _buildDemoChip('Software', 'software', AppTheme.softwareColor),
            _buildDemoChip('Usuario', 'usuario', AppTheme.successColor),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Toca una cuenta para autocompletar',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _buildDemoChip(String label, String role, Color color) {
    return ActionChip(
      label: Text(label),
      avatar: CircleAvatar(
        backgroundColor: color,
        child: Text(
          label[0],
          style: const TextStyle(color: Colors.white, fontSize: 12),
        ),
      ),
      onPressed: () => _fillDemoCredentials(role),
    );
  }
}
