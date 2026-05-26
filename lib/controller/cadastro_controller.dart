import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class CadastroController extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool isLoading = false;

  // Valida senha com critérios de segurança (RF002)
  String? validarSenha(String value) {
    if (value.isEmpty) return 'O campo senha é obrigatório';
    if (value.length < 8) return 'A senha deve ter pelo menos 8 caracteres';
    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'A senha deve conter ao menos uma letra maiúscula';
    }
    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'A senha deve conter ao menos um número';
    }
    if (!RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(value)) {
      return 'A senha deve conter ao menos um caractere especial';
    }
    return null;
  }

  String? validarEmail(String value) {
    if (value.isEmpty) return 'O campo e-mail é obrigatório';
    if (!RegExp(r"^[\w.+\-]+@[a-zA-Z0-9\-]+\.[a-zA-Z]+").hasMatch(value)) {
      return 'Informe um e-mail válido';
    }
    return null;
  }

  String? validarCampo(String value, String nomeCampo) {
    if (value.trim().isEmpty) return 'O campo $nomeCampo é obrigatório';
    return null;
  }

  Future<void> registrar({
    required BuildContext context,
    required String nome,
    required String email,
    required String telefone,
    required String curso,
    required String senha,
    required String confirmaSenha,
  }) async {
    // Validações
    final erros = [
      validarCampo(nome, 'nome'),
      validarEmail(email),
      validarCampo(telefone, 'telefone'),
      validarCampo(curso, 'curso'),
      validarSenha(senha),
      if (senha != confirmaSenha) 'As senhas não coincidem',
    ].whereType<String>().toList();

    if (erros.isNotEmpty) {
      _mostrarErro(context, erros.first);
      return;
    }

    isLoading = true;
    notifyListeners();

    try {
      // Cria usuário no Firebase Auth
      final credencial = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: senha,
      );

      final uid = credencial.user!.uid;

      // Salva dados adicionais na coleção 'usuarios' do Firestore (RF002)
      await _firestore.collection('usuarios').doc(uid).set({
        'uid': uid,
        'nome': nome.trim(),
        'email': email.trim(),
        'telefone': telefone.trim(),
        'curso': curso.trim(),
        'criadoEm': FieldValue.serverTimestamp(),
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Conta criada com sucesso! Faça o login.'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } on FirebaseAuthException catch (e) {
      if (context.mounted) {
        _mostrarErro(context, _traduzirErro(e.code));
      }
    } catch (e) {
      if (context.mounted) {
        _mostrarErro(context, 'Erro inesperado. Tente novamente.');
      }
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  String _traduzirErro(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'Este e-mail já está cadastrado.';
      case 'invalid-email':
        return 'E-mail inválido.';
      case 'weak-password':
        return 'Senha muito fraca.';
      default:
        return 'Erro ao criar conta. Tente novamente.';
    }
  }

  void _mostrarErro(BuildContext context, String mensagem) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Atenção'),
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