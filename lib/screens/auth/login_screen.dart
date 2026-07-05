import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../l10n/app_localizations.dart';
import '../../config/api_config.dart';
import '../dev/dev_settings_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();
  bool _isLoading = false;
  int _logoTapCount = 0;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final result = await _authService.login(
        _emailController.text.trim(),
        _passwordController.text,
      );

      if (!mounted) return;

      final l10n = AppLocalizations.of(context)!;
      if (result.success) {
        // Навигация будет обработана в main.dart через проверку авторизации
        Navigator.of(context).pushReplacementNamed('/home');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.error ?? l10n.loginFailed),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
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
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height - MediaQuery.of(context).padding.top - MediaQuery.of(context).padding.bottom,
            ),
            child: IntrinsicHeight(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
                  const SizedBox(height: 40),
                  GestureDetector(
                    onTap: () {
                      _logoTapCount++;
                      if (_logoTapCount >= 7) {
                        _logoTapCount = 0;
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const DevSettingsScreen(),
                          ),
                        );
                      } else {
                        // Сброс счетчика через 2 секунды
                        Future.delayed(const Duration(seconds: 2), () {
                          if (mounted) {
                            _logoTapCount = 0;
                          }
                        });
                      }
                    },
                    child: Icon(
                      Icons.fitness_center,
                      size: 80,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  const SizedBox(height: 24),
                  GestureDetector(
                    onTap: () {
                      _logoTapCount++;
                      if (_logoTapCount >= 7) {
                        _logoTapCount = 0;
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const DevSettingsScreen(),
                          ),
                        );
                      } else {
                        // Сброс счетчика через 2 секунды
                        Future.delayed(const Duration(seconds: 2), () {
                          if (mounted) {
                            _logoTapCount = 0;
                          }
                        });
                      }
                    },
                    child: Text(
                      l10n.appName,
                      style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${l10n.signIn} ${l10n.translate('toContinue')}',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 48),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            labelText: l10n.email,
                            prefixIcon: const Icon(Icons.email_outlined),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                          ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                              return l10n.translate('pleaseEnterEmail');
                            }
                            if (!value.contains('@')) {
                              return l10n.invalidEmail;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
                        TextFormField(
                controller: _passwordController,
                obscureText: true,
                          decoration: InputDecoration(
                            labelText: l10n.password,
                            prefixIcon: const Icon(Icons.lock_outlined),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                          ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                              return l10n.translate('pleaseEnterPassword');
                  }
                  if (value.length < 6) {
                              return l10n.passwordTooShort;
                  }
                  return null;
                },
              ),
                        const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                          height: 50,
                child: ElevatedButton(
                            onPressed: _isLoading ? null : _handleLogin,
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                            child: _isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                    ),
                                  )
                                : Text(
                                    l10n.signIn,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                ),
              ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        l10n.translate('noAccount'),
                        style: TextStyle(color: Colors.grey[600]),
                      ),
              TextButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/register');
                },
                        child: Text(l10n.signUp),
              ),
            ],
                  ),
                  const Spacer(),
                  // Дебаг-информация об API URL (только если включен debug режим)
                  if (ApiConfig.debugMode) _buildDebugInfo(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDebugInfo() {
    final apiUrl = ApiConfig.baseUrl;
    // Используем тот же способ, что и в AuthService
    final authBaseUrl = AuthService.baseUrl;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.bug_report, size: 16, color: Colors.orange.shade700),
              const SizedBox(width: 6),
              Text(
                'DEBUG: API URL',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange.shade900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Base: $apiUrl',
            style: TextStyle(
              fontSize: 10,
              color: Colors.orange.shade800,
              fontFamily: 'monospace',
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Auth Base: $authBaseUrl',
            style: TextStyle(
              fontSize: 10,
              color: Colors.orange.shade800,
              fontFamily: 'monospace',
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Register: $authBaseUrl/register',
            style: TextStyle(
              fontSize: 10,
              color: Colors.orange.shade800,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }
}
