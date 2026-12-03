import 'package:flutter/material.dart';
import 'package:noctune/core/l10n/l10n_x.dart';
import 'package:noctune/core/widgets/placeholder_page.dart';

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) => PlaceholderPage(
    title: context.l10n.searchTitle,
    icon: Icons.search,
    message: context.l10n.searchPlaceholder,
  );
}
