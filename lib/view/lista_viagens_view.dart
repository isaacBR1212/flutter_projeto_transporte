import 'package:flutter/material.dart';
import 'package:flutter_projeto_transporte/view/detalhes_viagem.dart';

class ListaViagensView extends StatelessWidget {
  const ListaViagensView({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> viagens = [
      {'rota': 'Ribeirão Preto ↔ FATEC', 'horario': '07:00', 'motorista': 'João Pedro'},
      {'rota': 'Cravinhos ↔ FATEC', 'horario': '18:30', 'motorista': 'Marcos Silva'},
      {'rota': 'Sertãozinho ↔ FATEC', 'horario': '07:15', 'motorista': 'Carlos Andrade'},
      {'rota': 'Ribeirão Preto ↔ FATEC', 'horario': '12:30', 'motorista': 'Ricardo Lima'},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Viagens Disponíveis'),
        backgroundColor: const Color(0xFF0083B0),
        foregroundColor: Colors.white,
      ),
      // RF007 - Implementação de ListView (item 98)
      body: ListView.builder(
        itemCount: viagens.length,
        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
            child: ListTile(
              leading: const Icon(Icons.directions_bus, color: Color(0xFF0083B0)),
              title: Text(viagens[index]['rota']!, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('Motorista: ${viagens[index]['motorista']}'),
              trailing: Text(
                viagens[index]['horario']!,
                style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
              ),
              onTap: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => DetalhesViagemView(viagem: viagens[index]),
    ),
  );
},
            ),
          );
        },
      ),
    );
  }
}