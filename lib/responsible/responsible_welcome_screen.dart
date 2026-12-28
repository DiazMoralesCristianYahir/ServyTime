import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'responsible_data.dart';
import 'responsible_home_screen.dart';

class ResponsibleWelcomeScreen extends StatefulWidget {
  const ResponsibleWelcomeScreen({super.key, required this.data});
  final ResponsibleData data;
  @override
  State<ResponsibleWelcomeScreen> createState() =>
      _ResponsibleWelcomeScreenState();
}

class _ResponsibleWelcomeScreenState extends State<ResponsibleWelcomeScreen> {
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Tu espacio de administración')),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(
            padding: const EdgeInsets.all(24),
            shrinkWrap: true,
            children: [
              const Icon(
                Icons.check_circle_outline,
                size: 62,
                color: Color(0xFF9ECAAE),
              ),
              const SizedBox(height: 16),
              const Text(
                '¡Tu espacio está listo!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              _InfoLine(label: 'Responsable', value: widget.data.name),
              _InfoLine(label: 'Institución', value: widget.data.organization),
              _InfoLine(label: 'Programa', value: widget.data.program),
              const SizedBox(height: 22),
              const Text(
                'Código de invitación',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 9),
              AnimatedBuilder(
                animation: widget.data,
                builder: (context, _) => Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFF263B59),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: SelectableText(
                          widget.data.invitationCode,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.3,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Copiar código',
                        icon: const Icon(Icons.copy),
                        onPressed: () async {
                          await Clipboard.setData(
                            ClipboardData(text: widget.data.invitationCode),
                          );
                          if (context.mounted)
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Código copiado.')),
                            );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: widget.data.generateCode,
                icon: const Icon(Icons.refresh),
                label: const Text('Generar otro código de demostración'),
              ),
              const Text(
                'El prestador necesitará este código para solicitar vincularse a tu organización.',
                style: TextStyle(color: Color(0xFFAFC0D5)),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => ResponsibleHomeScreen(data: widget.data),
                  ),
                ),
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 13),
                  child: Text('Ir a mi panel'),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 105,
          child: Text(label, style: const TextStyle(color: Color(0xFFAFC0D5))),
        ),
        Expanded(child: Text(value)),
      ],
    ),
  );
}
