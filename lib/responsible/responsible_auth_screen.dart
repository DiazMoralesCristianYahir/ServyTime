import 'package:flutter/material.dart';

import 'responsible_data.dart';
import 'responsible_welcome_screen.dart';

class ResponsibleAuthScreen extends StatefulWidget {
  const ResponsibleAuthScreen({super.key});
  @override
  State<ResponsibleAuthScreen> createState() => _ResponsibleAuthScreenState();
}

class _ResponsibleAuthScreenState extends State<ResponsibleAuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  final _organization = TextEditingController();
  final _program = TextEditingController();
  bool _registering = true;
  bool _hidePassword = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirmation.dispose();
    _organization.dispose();
    _program.dispose();
    super.dispose();
  }

  String? _required(String? value) => value == null || value.trim().isEmpty
      ? 'Este campo es obligatorio.'
      : null;

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final data = ResponsibleData();
    data.email = _email.text.trim();
    if (_registering) {
      data.name = _name.text.trim();
      data.organization = _organization.text.trim();
      data.program = _program.text.trim();
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ResponsibleWelcomeScreen(data: data),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Acceso Responsable')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(22),
                children: [
                  Text(
                    _registering ? 'Registro de responsable' : 'Iniciar sesión',
                    style: const TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _registering
                        ? 'Cuéntanos un poco sobre ti y la organización donde supervisas el servicio social.'
                        : 'Ingresa con el correo y contraseña de tu cuenta demostrativa.',
                    style: const TextStyle(color: Color(0xFFAFC0D5)),
                  ),
                  const SizedBox(height: 24),
                  if (_registering) ...[
                    const _SectionLabel('Datos del responsable'),
                    _field(_name, 'Nombre completo', validator: _required),
                  ],
                  _field(
                    _email,
                    'Correo electrónico',
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (_required(value) != null) return _required(value);
                      if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                          .hasMatch(value!.trim()))
                        return 'Escribe un correo válido.';
                      return null;
                    },
                  ),
                  _field(
                    _password,
                    'Contraseña',
                    obscure: _hidePassword,
                    suffix: IconButton(
                      onPressed: () =>
                          setState(() => _hidePassword = !_hidePassword),
                      icon: Icon(
                        _hidePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                    validator: (value) {
                      if (_required(value) != null) return _required(value);
                      if (_registering && value!.length < 6)
                        return 'Usa al menos 6 caracteres.';
                      return null;
                    },
                  ),
                  if (_registering) ...[
                    _field(
                      _confirmation,
                      'Confirmar contraseña',
                      obscure: _hidePassword,
                      validator: (value) {
                        if (_required(value) != null) return _required(value);
                        return value != _password.text
                            ? 'Las contraseñas no coinciden.'
                            : null;
                      },
                    ),
                    const SizedBox(height: 12),
                    const _SectionLabel('Datos de la organización'),
                    _field(
                      _organization,
                      'Institución u organización',
                      validator: _required,
                    ),
                    _field(
                      _program,
                      'Programa o área de servicio social',
                      validator: _required,
                    ),
                  ],
                  const SizedBox(height: 10),
                  FilledButton(
                    onPressed: _submit,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      child: Text(
                        _registering ? 'Crear cuenta' : 'Iniciar sesión',
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        setState(() => _registering = !_registering),
                    child: Text(
                      _registering
                          ? '¿Ya tienes cuenta? Inicia sesión'
                          : '¿No tienes cuenta? Regístrate',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    bool obscure = false,
    Widget? suffix,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 13),
      child: TextFormField(
        controller: controller,
        validator: validator,
        keyboardType: keyboardType,
        obscureText: obscure,
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: suffix,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: Text(
      text,
      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
    ),
  );
}
