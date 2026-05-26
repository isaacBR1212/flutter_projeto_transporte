import 'dart:convert';
import 'package:http/http.dart' as http;

class CepService {
  // RF007 - Consumo de API REST pública (ViaCEP)
  Future<Map<String, dynamic>?> buscarCep(String cep) async {
    final cepLimpo = cep.replaceAll(RegExp(r'\D'), '');

    if (cepLimpo.length != 8) return null;

    try {
      final response = await http.get(
        Uri.parse('https://viacep.com.br/ws/$cepLimpo/json/'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        if (data.containsKey('erro')) return null;
        return data;
      }
    } catch (e) {
      return null;
    }

    return null;
  }
}