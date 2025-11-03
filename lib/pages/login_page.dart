import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:supabase_quickstart/main.dart';
import 'package:supabase_quickstart/pages/account_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _isLoading = false;
  bool _redirecting = false;
  bool _useMagicLink = true; // Toggle entre magic link y password
  late final TextEditingController _emailController = TextEditingController();
  late final TextEditingController _passwordController = TextEditingController();
  late final StreamSubscription<AuthState> _authStateSubscription;

  Future<void> _signIn() async {
    try {
      setState(() {
        _isLoading = true;
      });
      
      if (_useMagicLink) {
        // Método 1: Magic Link (requiere deep linking)
        await supabase.auth.signInWithOtp(
          email: _emailController.text.trim(),
          emailRedirectTo:
              kIsWeb ? null : 'io.supabase.flutterquickstart://login-callback/',
        );
        if (mounted) {
          context.showSnackBar('¡Revisa tu email! Te enviamos un enlace mágico.');
          _emailController.clear();
        }
      } else {
        // Método 2: Email + Contraseña (funciona en todas las plataformas)
        final email = _emailController.text.trim();
        final password = _passwordController.text.trim();
        
        if (password.isEmpty) {
          if (mounted) {
            context.showSnackBar('Por favor ingresa tu contraseña', isError: true);
          }
          return;
        }
        
        try {
          // Primero intenta hacer login
          await supabase.auth.signInWithPassword(
            email: email,
            password: password,
          );
          if (mounted) {
            context.showSnackBar('¡Bienvenido de vuelta!');
          }
        } on AuthException catch (e) {
          // Si el usuario no existe, créalo automáticamente
          if (e.message.toLowerCase().contains('invalid') || 
              e.message.toLowerCase().contains('not found')) {
            await supabase.auth.signUp(
              email: email,
              password: password,
            );
            if (mounted) {
              context.showSnackBar('¡Cuenta creada! Bienvenido.');
            }
          } else {
            rethrow;
          }
        }
      }
    } on AuthException catch (error) {
      if (mounted) context.showSnackBar(error.message, isError: true);
    } catch (error) {
      if (mounted) {
        context.showSnackBar('Error inesperado: $error', isError: true);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void initState() {
    _authStateSubscription = supabase.auth.onAuthStateChange.listen(
      (data) {
        if (_redirecting) return;
        final session = data.session;
        if (session != null) {
          _redirecting = true;
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const AccountPage()),
          );
        }
      },
      onError: (error) {
        if (error is AuthException) {
          context.showSnackBar(error.message, isError: true);
        } else {
          context.showSnackBar('Error inesperado', isError: true);
        }
      },
    );
    super.initState();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _authStateSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Iniciar Sesión')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
        children: [
          // Toggle entre métodos de autenticación
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                children: [
                  Text(
                    _useMagicLink 
                        ? '🔗 Modo: Magic Link (requiere email)'
                        : '🔐 Modo: Email + Contraseña',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _useMagicLink = !_useMagicLink;
                      });
                    },
                    child: Text(
                      _useMagicLink 
                          ? 'Cambiar a Email + Contraseña'
                          : 'Cambiar a Magic Link',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          
          // Instrucciones
          Text(
            _useMagicLink
                ? 'Ingresa tu email y te enviaremos un enlace mágico para iniciar sesión'
                : 'Ingresa tu email y contraseña (se creará automáticamente si no existe)',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 18),
          
          // Campo de Email
          TextFormField(
            controller: _emailController,
            decoration: const InputDecoration(
              labelText: 'Email',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.email),
            ),
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
          ),
          const SizedBox(height: 18),
          
          // Campo de Contraseña (solo si no usa magic link)
          if (!_useMagicLink) ...[
            TextFormField(
              controller: _passwordController,
              decoration: const InputDecoration(
                labelText: 'Contraseña',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock),
                helperText: 'Mínimo 6 caracteres',
              ),
              obscureText: true,
              autocorrect: false,
            ),
            const SizedBox(height: 18),
          ],
          
          // Botón de acción
          ElevatedButton(
            onPressed: _isLoading ? null : _signIn,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: _isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(
                    _useMagicLink 
                        ? 'Enviar Magic Link' 
                        : 'Iniciar Sesión / Registrarse',
                    style: const TextStyle(fontSize: 16),
                  ),
          ),
          
          // Información adicional
          if (_useMagicLink) ...[
            const SizedBox(height: 12),
            const Text(
              '💡 Revisa tu bandeja de entrada y SPAM',
              style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
