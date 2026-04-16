import 'package:flutter/material.dart';

class DetalhesViagemView extends StatelessWidget {
  final Map<String, String> viagem;

  const DetalhesViagemView({super.key, required this.viagem});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Detalhes da Rota"),
        backgroundColor: const Color(0xFF0083B0),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            height: 200,
            width: double.infinity,
            color: Colors.grey[300],
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.map, size: 50, color: Colors.grey),
                Text("Mapa em Tempo Real (Simulação)", style: TextStyle(color: Colors.grey)),
              ],
            ),
          ),
          
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(viagem['rota']!, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                Text("Motorista: ${viagem['motorista']}", style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 10),
                const Divider(),
                const Text("Passageiros Confirmados:", style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),

         
          Expanded(
            child: ListView(
              children: const [
                ListTile(leading: Icon(Icons.person), title: Text("Isaac Leonardo")),
                ListTile(leading: Icon(Icons.person), title: Text("Ana Silva")),
                ListTile(leading: Icon(Icons.person), title: Text("Carlos Oliveira")),
              ],
            ),
          ),

          // Botão de Check-in 
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Embarque confirmado com sucesso!')),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0083B0),
                  foregroundColor: Colors.white,
                ),
                child: const Text("REALIZAR CHECK-IN", style: TextStyle(fontSize: 18)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}