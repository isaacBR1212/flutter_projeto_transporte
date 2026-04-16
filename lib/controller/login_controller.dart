import 'package:flutter/material.dart';
import '../view/home_view.dart'; 

class LoginController extends ChangeNotifier {
  
  String? validarEmail(String value) {
    if (value.isEmpty) {
      return 'O campo e-mail é obrigatório';
    }
    if (!RegExp(r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
        .hasMatch(value)) {
      return 'Informe um e-mail válido';
    }
    return null;
  }

  // Validação de senha
  String? validarSenha(String value) {
    if (value.isEmpty) {
      return 'O campo senha é obrigatório';
    }
    if (value.length < 6) {
      return 'A senha deve ter pelo menos 6 caracteres';
    }
    return null;
  }

  // simular o login
  void realizarLogin(BuildContext context, String email, String senha) {
    String? erroEmail = validarEmail(email);
    String? erroSenha = validarSenha(senha);

    if (erroEmail == null && erroSenha == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Autenticando...')),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeView()),
      );
      
    } else {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Erro de Validação'),
          content: Text(erroEmail ?? erroSenha ?? 'Erro desconhecido'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }
}