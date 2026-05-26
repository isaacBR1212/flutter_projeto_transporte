import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../controller/viagem_controller.dart';
import 'detalhes_viagem.dart';
import 'form_viagem_view.dart';

class ListaViagensView extends StatelessWidget {
  const ListaViagensView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = ViagemController();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Viagens Disponíveis'),
        backgroundColor: const Color(0xFF0083B0),
        foregroundColor: Colors.white,
      ),
      // Botão para adicionar nova viagem (RF003)
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF0083B0),
        foregroundColor: Colors.white,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const FormViagemView()),
          );
        },
        child: const Icon(Icons.add),
      ),
      // RF005 - StreamBuilder para exibição em tempo real
      body: StreamBuilder<QuerySnapshot>(
        stream: controller.streamViagens(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Erro ao carregar viagens.\nVerifique sua conexão e tente novamente.',
                textAlign: TextAlign.center,
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.directions_bus_outlined,
                      size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Nenhuma viagem cadastrada.\nToque em + para adicionar.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;
              final docId = doc.id;

              return Card(
                margin:
                    const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                child: ListTile(
                  leading: const Icon(Icons.directions_bus,
                      color: Color(0xFF0083B0)),
                  title: Text(
                    data['rota'] ?? '',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('Motorista: ${data['motorista'] ?? ''}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        data['horario'] ?? '',
                        style: const TextStyle(
                            color: Colors.blue,
                            fontWeight: FontWeight.bold),
                      ),
                      // Botão editar (RF004)
                      IconButton(
                        icon: const Icon(Icons.edit,
                            size: 20, color: Colors.grey),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => FormViagemView(
                                docId: docId,
                                dadosIniciais: data,
                              ),
                            ),
                          );
                        },
                      ),
                      // Botão deletar
                      IconButton(
                        icon: const Icon(Icons.delete,
                            size: 20, color: Colors.red),
                        onPressed: () async {
                          final confirma = await showDialog<bool>(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text('Confirmar exclusão'),
                              content: const Text(
                                  'Deseja remover esta viagem?'),
                              actions: [
                                TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    child: const Text('Cancelar')),
                                TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    child: const Text('Remover',
                                        style:
                                            TextStyle(color: Colors.red))),
                              ],
                            ),
                          );
                          if (confirma == true && context.mounted) {
                            await controller.deletarViagem(context, docId);
                          }
                        },
                      ),
                    ],
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetalhesViagemView(
                          viagem: {
                            'rota': data['rota'] ?? '',
                            'motorista': data['motorista'] ?? '',
                            'horario': data['horario'] ?? '',
                            'placa': data['placa'] ?? '',
                            'origem': data['origem'] ?? '',
                            'destino': data['destino'] ?? '',
                          },
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}