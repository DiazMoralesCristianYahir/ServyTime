import 'package:flutter/material.dart';

const Color primaryColor = Color(0xFF171C27);

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Da tiempo a que termine la aparición antes de abrir la selección de rol.
    Future<void>.delayed(const Duration(milliseconds: 1800), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed('/roles');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryColor,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 850),
                builder: (context, value, child) => Opacity(
                  opacity: value,
                  child: Transform.scale(
                    scale: 0.92 + (value * 0.08),
                    child: child,
                  ),
                ),
                // El logotipo definitivo se colocará en esta ruta.
                // Mientras no exista, no se muestra una imagen provisional.
                child: Image.asset(
                  'assets/images/logo.png',
                  width: 180,
                  height: 180,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) =>
                      const SizedBox(width: 180, height: 180),
                ),
              ),
              const SizedBox(height: 18),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 900),
                builder: (context, opacity, child) =>
                    Opacity(opacity: opacity, child: child),
                child: const Text(
                  'Tu tiempo, tu progreso.',
                  style: TextStyle(color: Color(0xFFAFC0D5), fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
