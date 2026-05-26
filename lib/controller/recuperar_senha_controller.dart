import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class RecuperarSenhaController {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> enviarEmail(BuildContext context, String email) async {
    if (email.trim().isEmpty) {
      _mostrarMensagem(context, 'Por favor, informe seu e-mail.', erro: true);
      return;
    }

    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      if (context.mounted) {
        _mostrarMensagem(
          context,
          'E-mail de recuperação enviado! Verifique sua caixa de entrada.',
          erro: false,
        );
      }
    } on FirebaseAuthException catch (e) {
      if (context.mounted) {
        String msg;
        switch (e.code) {
          case 'user-not-found':
            msg = 'Nenhuma conta encontrada com este e-mail.';
            break;
          case 'invalid-email':
            msg = 'E-mail inválido.';
            break;
          default:
            msg = 'Erro ao enviar e-mail. Tente novamente.';
        }
        _mostrarMensagem(context, msg, erro: true);
      }
    }
  }

  void _mostrarMensagem(BuildContext context, String msg,
      {required bool erro}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: erro ? Colors.red : Colors.green,
        duration: const Duration(seconds: 4),
      ),
    );
  }
}