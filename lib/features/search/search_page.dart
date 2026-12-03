import 'package:flutter/material.dart';
import 'package:noctune/core/widgets/placeholder_page.dart';

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) => const PlaceholderPage(
        title: 'Buscar',
        icon: Icons.search,
        message: 'Próximamente: búsqueda en tu biblioteca',
      );
}