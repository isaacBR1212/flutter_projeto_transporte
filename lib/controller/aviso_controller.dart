import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AvisoController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser!.uid;

  // RF005 - Stream de avisos em tempo real
  Stream<QuerySnapshot> streamAvisos() {
    return _firestore
        .collection('usuarios')
        .doc(_uid)
        .collection('avisos')
        .orderBy('criadoEm', descending: true)
        .snapshots();
  }

  // RF003 - Inserir aviso
  Future<void> inserirAviso({
    required BuildContext context,
    required String titulo,
    required String mensagem,
    required bool urgente,
    required String categoria,
    required String rota,
  }) async {
    try {
      await _firestore
          .collection('usuarios')
          .doc(_uid)
          .collection('avisos')
          .add({
        'titulo': titulo.trim(),
        'mensagem': mensagem.trim(),
        'urgente': urgente,
        'categoria': categoria.trim(),
        'rota': rota.trim(),
        'criadoEm': FieldValue.serverTimestamp(),
        'uid': _uid,
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Aviso publicado com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erro ao publicar aviso. Tente novamente.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // RF004 - Atualizar aviso
  Future<void> atualizarAviso({
    required BuildContext context,
    required String docId,
    required String titulo,
    required String mensagem,
    required bool urgente,
    required String categoria,
    required String rota,
  }) async {
    try {
      await _firestore
          .collection('usuarios')
          .doc(_uid)
          .collection('avisos')
          .doc(docId)
          .update({
        'titulo': titulo.trim(),
        'mensagem': mensagem.trim(),
        'urgente': urgente,
        'categoria': categoria.trim(),
        'rota': rota.trim(),
        'atualizadoEm': FieldValue.serverTimestamp(),
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Aviso atualizado com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erro ao atualizar aviso. Tente novamente.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Deletar aviso
  Future<void> deletarAviso(BuildContext context, String docId) async {
    try {
      await _firestore
          .collection('usuarios')
          .doc(_uid)
          .collection('avisos')
          .doc(docId)
          .delete();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Aviso removido.'), backgroundColor: Colors.orange),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erro ao remover aviso.'), backgroundColor: Colors.red),
        );
      }
    }
  }
}