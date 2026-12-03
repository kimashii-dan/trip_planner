import 'package:flutter/material.dart';

import 'country.dart';
import 'country_tile.dart';

class CountryList extends StatelessWidget {
  const CountryList({super.key, required this.items});

  final List<Country> items;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 600) {
          return GridView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 320,
              mainAxisExtent: 72,
            ),
            itemCount: items.length,
            itemBuilder: (_, i) => CountryTile(country: items[i]),
          );
        }
        return ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: items.length,
          itemBuilder: (_, i) => CountryTile(country: items[i]),
        );
      },
    );
  }
}
