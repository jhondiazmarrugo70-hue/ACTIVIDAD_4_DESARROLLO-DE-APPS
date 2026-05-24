import 'package:flutter/material.dart';
import 'home_page.dart';

class LoginPage extends StatefulWidget {
  final void Function(bool) onThemeChanged;

  const LoginPage({super.key, required this.onThemeChanged});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  static const String usuarioPlaceholder = 'Nombre de usuario';
  static const String passwordPlaceholder = 'Contraseña';

  final TextEditingController usuarioController = TextEditingController(
    text: usuarioPlaceholder,
  );
  final TextEditingController passwordController = TextEditingController(
    text: passwordPlaceholder,
  );

  bool _usuarioActivo = false;
  bool _passwordActivo = false;

  @override
  void dispose() {
    usuarioController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _login() {
    final usuario = usuarioController.text.trim();
    final password = passwordController.text;

    if (usuario.isEmpty ||
        password.isEmpty ||
        usuario == usuarioPlaceholder ||
        password == passwordPlaceholder) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Ingrese usuario y contraseña")),
      );
      return;
    }

    if (usuario != 'admin' || password != 'admin') {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Credenciales incorrectas")));
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) =>
            HomePage(usuario: usuario, onThemeChanged: widget.onThemeChanged),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Lista de Compras ")),
      body: Center(
        child: Container(
          width: 420,
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF2E3B7A),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.25),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Iniciar sesión',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 26),
              const Text(
                'Usuario',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: usuarioController,
                style: TextStyle(
                  color: _usuarioActivo ? Colors.black : Colors.grey.shade700,
                ),
                decoration: InputDecoration(
                  hintText: usuarioPlaceholder,
                  prefixIcon: const Icon(Icons.person),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
                onTap: () {
                  if (!_usuarioActivo &&
                      usuarioController.text == usuarioPlaceholder) {
                    usuarioController.clear();
                    setState(() {
                      _usuarioActivo = true;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),
              const Text(
                'Contraseña',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: passwordController,
                style: TextStyle(
                  color: _passwordActivo ? Colors.black : Colors.grey.shade700,
                ),
                decoration: InputDecoration(
                  hintText: passwordPlaceholder,
                  prefixIcon: const Icon(Icons.lock),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
                obscureText: _passwordActivo,
                onTap: () {
                  if (!_passwordActivo &&
                      passwordController.text == passwordPlaceholder) {
                    passwordController.clear();
                    setState(() {
                      _passwordActivo = true;
                    });
                  }
                },
                onSubmitted: (_) => _login(),
              ),
              const SizedBox(height: 26),
              Row(
                children: [
                  const Spacer(),
                  ElevatedButton(
                    onPressed: _login,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 66, 47, 233),
                      foregroundColor: const Color.fromARGB(255, 238, 238, 238),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text('Ingresar'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
