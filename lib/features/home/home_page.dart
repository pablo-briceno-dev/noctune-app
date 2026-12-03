import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noctune/core/router/app_routes.dart';
import 'package:noctune/core/theme/tokens.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tu música'),
        actions: [
          IconButton(
            tooltip: 'Ajustes',
            onPressed: () => context.push(AppRoutes.settings),
            icon: const Icon(Icons.tune),
          ),
        ],
      ),
      body: Center(
        child: Text(
          'Aquí irán "Continuar escuchando" y los accesos rápidos',
          style: TextStyle(color: context.tokens.muted),
        ),
      ),
    );
  }
}
