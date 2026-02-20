import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_demo/models/country.dart';
import 'package:riverpod_demo/services/api_service.dart';

final countriesProvider = FutureProvider<List<Country>>((ref) async {
  return await ApiService.fetchCountries();
});