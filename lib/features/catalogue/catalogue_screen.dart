import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/empty_view.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import 'catalogue_notifier.dart';
import 'country_list.dart';
import 'stale_banner.dart';

class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen({super.key});

  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}

class _CatalogueScreenState extends State<CatalogueScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() {
    _search.clear();
    context.read<CatalogueNotifier>().search('');
  }

  @override
  Widget build(BuildContext context) {
    final catalogue = context.watch<CatalogueNotifier>();
    return Scaffold(
      appBar: AppBar(title: Text('Countries · ${catalogue.region}')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: 'Search countries',
                prefixIcon: Icon(Icons.search),
              ),
              onSubmitted: (value) =>
                  context.read<CatalogueNotifier>().search(value),
              onTapOutside: (_) => FocusScope.of(context).unfocus(),
            ),
          ),
          if (catalogue.stale) const StaleBanner(),
          Expanded(child: _body(catalogue)),
        ],
      ),
    );
  }

  Widget _body(CatalogueNotifier catalogue) {
    if (catalogue.loading && catalogue.items.isEmpty) {
      return const LoadingView();
    }
    if (catalogue.error case final error?) {
      return ErrorView(
        error: error,
        onRetry: () => context.read<CatalogueNotifier>().load(),
      );
    }
    if (catalogue.items.isEmpty) {
      return EmptyView(
        message: 'No countries match "${catalogue.query}".',
        actionLabel: 'Clear search',
        onAction: _clear,
      );
    }
    return RefreshIndicator(
      onRefresh: () => context.read<CatalogueNotifier>().load(),
      child: CountryList(items: catalogue.items),
    );
  }
}
