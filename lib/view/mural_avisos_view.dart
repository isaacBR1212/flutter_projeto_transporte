import 'package:flutter/material.dart';

class MuralAvisosView extends StatelessWidget {
  const MuralAvisosView({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> avisos = [
      {
        'titulo': 'Atraso na Van #12',
        'mensagem': 'Devido ao trânsito na Rodovia Anhanguera, chegaremos com 15 min de atraso.',
        'data': '10 min atrás',
        'urgente': true
      },
      {
        'titulo': 'Troca de Veículo',
        'mensagem': 'Hoje a rota de Ribeirão será feita pelo ônibus da empresa parceira.',
        'data': '1 hora atrás',
        'urgente': false
      },
      {
        'titulo': 'Confirmação de Retorno',
        'mensagem': 'A saída da FATEC hoje será pontualmente às 22:15.',
        'data': '3 horas atrás',
        'urgente': false
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Mural de Avisos"),
        backgroundColor: const Color(0xFF0083B0),
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        itemCount: avisos.length,
        itemBuilder: (context, index) {
          final aviso = avisos[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
            child: ListTile(
              leading: Icon(
                aviso['urgente'] ? Icons.warning : Icons.info,
                color: aviso['urgente'] ? Colors.red : Colors.blue,
              ),
              title: Text(aviso['titulo'], style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 5),
                  Text(aviso['mensagem']),
                  const SizedBox(height: 5),
                  Text(aviso['data'], style: const TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
              isThreeLine: true,
            ),
          );
        },
      ),
    );
  }
}