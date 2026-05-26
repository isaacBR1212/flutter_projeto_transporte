import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ViagemController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser!.uid;

  // RF005 - Stream de viagens em tempo real (separado por usuário)
  Stream<QuerySnapshot> streamViagens() {
    return _firestore
        .collection('usuarios')
        .doc(_uid)
        .collection('viagens')
        .orderBy('horario')
        .snapshots();
  }

  // RF003 - Inserir viagem
  Future<void> inserirViagem({
    required BuildContext context,
    required String rota,
    required String origem,
    required String destino,
    required String horario,
    required String motorista,
    required String placa,
  }) async {
    try {
      await _firestore
          .collection('usuarios')
          .doc(_uid)
          .collection('viagens')
          .add({
        'rota': rota.trim(),
        'origem': origem.trim(),
        'destino': destino.trim(),
        'horario': horario.trim(),
        'motorista': motorista.trim(),
        'placa': placa.trim(),
        'criadoEm': FieldValue.serverTimestamp(),
        'uid': _uid,
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Viagem cadastrada com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erro ao cadastrar viagem. Tente novamente.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // RF004 - Atualizar viagem
  Future<void> atualizarViagem({
    required BuildContext context,
    required String docId,
    required String rota,
    required String origem,
    required String destino,
    required String horario,
    required String motorista,
    required String placa,
  }) async {
    try {
      await _firestore
          .collection('usuarios')
          .doc(_uid)
          .collection('viagens')
          .doc(docId)
          .update({
        'rota': rota.trim(),
        'origem': origem.trim(),
        'destino': destino.trim(),
        'horario': horario.trim(),
        'motorista': motorista.trim(),
        'placa': placa.trim(),
        'atualizadoEm': FieldValue.serverTimestamp(),
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Viagem atualizada com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erro ao atualizar viagem. Tente novamente.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Deletar viagem
  Future<void> deletarViagem(BuildContext context, String docId) async {
    try {
      await _firestore
          .collection('usuarios')
          .doc(_uid)
          .collection('viagens')
          .doc(docId)
          .delete();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Viagem removida.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erro ao remover viagem.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}