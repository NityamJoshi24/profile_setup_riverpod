import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:riverpod_demo/models/country.dart';

class ApiService {
  static const String _baseUrl = 'https://restcountries.com/v3.1';
  static const String _contriesEndpoint = '/all?fields=name,cca2';

  static Future<List<Country>> fetchCountries() async {
    final uri = Uri.parse('$_baseUrl$_contriesEndpoint');

    try{
      final response = await http.get(uri);

      if(response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);

        final countries = data.map((json) => Country.fromJson(json)).toList();

        countries.sort((a, b) => a.name.compareTo(b.name));

        return countries;
      } else {
        throw Exception('Failed to load countries. Status code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load countries: $e');
    }
  }
}