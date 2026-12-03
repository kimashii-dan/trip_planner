import 'package:flutter/material.dart';

import '../../core/app/routes.dart';
import 'country.dart';

class CountryTile extends StatelessWidget {
  const CountryTile({super.key, required this.country});

  final Country country;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      trailing: SizedBox(
        width: 48,
        child: Image.network(
          country.flagUrl,
          errorBuilder: (_, _, _) => const Icon(Icons.flag),
        ),
      ),
      title: Text(country.name.common),
      subtitle: Text(country.region),
      onTap: () => Navigator.pushNamed(
        context,
        Routes.countryDetail,
        arguments: country,
      ),
    );
  }
}
