import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:tramite_front/config/theme/app_theme.dart';

/// Widget animado que muestra burbujas de carga y mensajes de estado rotativos.
/// Se utiliza para indicar que el bot está "pensando".
class LoadingBubbles extends StatefulWidget {
  const LoadingBubbles({super.key});

  @override
  State<LoadingBubbles> createState() => _LoadingBubblesState();
}

class _LoadingBubblesState extends State<LoadingBubbles> {
  int _index = 0;
  Timer? _timer;

  final List<String> _texts = [
    "Procesando...",
    "Analizando tu consulta...",
    "Buscando información...",
    "Generando respuesta...",
    "Casi listo...",
  ];

  @override
  void initState() {
    super.initState();
    // Alterna el texto de carga cada 2 segundos
    _timer = Timer.periodic(const Duration(seconds: 2), (timer) {
      setState(() {
        _index = (_index + 1) % _texts.length;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Animación de 3 burbujas
          Row(
            children: List.generate(3, (i) {
              return Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: const BoxDecoration(
                      color: AppTheme.primaryTeal,
                      shape: BoxShape.circle,
                    ),
                  )
                  .animate(onPlay: (controller) => controller.repeat())
                  .scale(
                    duration: 600.ms,
                    delay: (i * 200).ms,
                    begin: const Offset(0.5, 0.5),
                    end: const Offset(1.2, 1.2),
                    curve: Curves.easeInOut,
                  )
                  .then()
                  .scale(
                    duration: 600.ms,
                    begin: const Offset(1.2, 1.2),
                    end: const Offset(0.5, 0.5),
                    curve: Curves.easeInOut,
                  );
            }),
          ),
          const SizedBox(width: 16),
          // Texto animado con transición
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              transitionBuilder: (Widget child, Animation<double> animation) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.0, 0.5),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: Text(
                _texts[_index],
                key: ValueKey<int>(_index),
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
