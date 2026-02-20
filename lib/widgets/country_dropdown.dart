import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_demo/providers/countries_provider.dart';

class CountryDropdown extends ConsumerWidget{
  final String? selectedCountry;
  final ValueChanged<String?> onChanged;
  final bool enabled;

  const CountryDropdown({
    super.key,
    required this.selectedCountry,
    required this.enabled,
    required this.onChanged,
});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final countriesAsync = ref.watch(countriesProvider);

    return countriesAsync.when(
        data: (countries) => DropdownButtonFormField(
          value: selectedCountry,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Country',
              border: OutlineInputBorder(),
            ),
            items: countries
            .map((country) => DropdownMenuItem(
                child: Text(country.name),
              value: country.name,
            )).toList(),
            onChanged: enabled ? onChanged : null,
          validator: (value) {
            if(value == null || value.isEmpty) {
              return 'Please select a country';
            }
            return null;
          },
        ),
        error: (e, _) => const TextField(
          enabled: false,
          decoration: InputDecoration(
            labelText: 'Country',
            border: OutlineInputBorder(),
            errorText: 'Failed to load countries. Please restart.'
          ),
        ),
        loading: () => const TextField(
          enabled: false,
          decoration: InputDecoration(
            labelText: 'Country',
            border: OutlineInputBorder(),
            suffixIcon: SizedBox(
              width: 20,
              height: 20,
              child: Padding(padding: EdgeInsets.all(12),
              child: CircularProgressIndicator(strokeWidth: 2,),
              ),
            )
          ),
        ),
    );
  }
}