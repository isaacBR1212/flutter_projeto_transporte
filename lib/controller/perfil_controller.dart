import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class PerfilController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser!.uid;

  // RF005 - Recuperar dados do perfil em tempo real
  Stream<DocumentSnapshot> streamPerfil() {
    return _firestore.collection('usuarios').doc(_uid).snapshots();
  }

  // RF004 - Atualizar dados do perfil
  Future<void> atualizarPerfil({
    required BuildContext context,
    required String nome,
    required String telefone,
    required String curso,
  }) async {
    if (nome.trim().isEmpty || telefone.trim().isEmpty || curso.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Preencha todos os campos antes de salvar.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    try {
      await _firestore.collection('usuarios').doc(_uid).update({
        'nome': nome.trim(),
        'telefone': telefone.trim(),
        'curso': curso.trim(),
        'atualizadoEm': FieldValue.serverTimestamp(),
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Perfil atualizado com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erro ao atualizar perfil. Tente novamente.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> logout(BuildContext context) async {
    await _auth.signOut();
    if (context.mounted) {
      Navigator.pushReplacementNamed(context, '/');
    }
  }
}