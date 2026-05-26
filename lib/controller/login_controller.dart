import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../view/home_view.dart';

class LoginController extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  bool isLoading = false;

  String? validarEmail(String value) {
    if (value.isEmpty) return 'O campo e-mail é obrigatório';
    if (!RegExp(r"^[\w.+\-]+@[a-zA-Z0-9\-]+\.[a-zA-Z]+").hasMatch(value)) {
      return 'Informe um e-mail válido';
    }
    return null;
  }

  String? validarSenha(String value) {
    if (value.isEmpty) return 'O campo senha é obrigatório';
    if (value.length < 6) return 'A senha deve ter pelo menos 6 caracteres';
    return null;
  }

  Future<void> realizarLogin(
      BuildContext context, String email, String senha) async {
    final erroEmail = validarEmail(email.trim());
    final erroSenha = validarSenha(senha);

    if (erroEmail != null || erroSenha != null) {
      _mostrarErro(context, erroEmail ?? erroSenha!);
      return;
    }

    isLoading = true;
    notifyListeners();

    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: senha,
      );

      if (context.mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeView()),
        );
      }
    } on FirebaseAuthException catch (e) {
      if (context.mounted) {
        _mostrarErro(context, _traduzirErro(e.code));
      }
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  String _traduzirErro(String code) {
    switch (code) {
      case 'user-not-found':
        return 'Nenhuma conta encontrada com este e-mail.';
      case 'wrong-password':
        return 'Senha incorreta. Tente novamente.';
      case 'invalid-credential':
        return 'E-mail ou senha inválidos.';
      case 'user-disabled':
        return 'Esta conta foi desativada.';
      case 'too-many-requests':
        return 'Muitas tentativas. Tente novamente mais tarde.';
      default:
        return 'Erro ao fazer login. Tente novamente.';
    }
  }

  void _mostrarErro(BuildContext context, String mensagem) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Erro'),
        content: Text(mensagem),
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