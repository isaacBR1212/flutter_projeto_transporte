import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../controller/aviso_controller.dart';
import 'form_aviso_view.dart';

class MuralAvisosView extends StatelessWidget {
  const MuralAvisosView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AvisoController();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Mural de Avisos"),
        backgroundColor: const Color(0xFF0083B0),
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF0083B0),
        foregroundColor: Colors.white,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const FormAvisoView()),
          );
        },
        child: const Icon(Icons.add_alert),
      ),
      // RF005 - StreamBuilder para avisos em tempo real
      body: StreamBuilder<QuerySnapshot>(
        stream: controller.streamAvisos(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Erro ao carregar avisos.\nVerifique sua conexão.',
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
                  Icon(Icons.notifications_none, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Nenhum aviso no momento.\nToque em + para publicar.',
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
              final urgente = data['urgente'] == true;

              return Card(
                margin:
                    const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                child: ListTile(
                  leading: Icon(
                    urgente ? Icons.warning : Icons.info,
                    color: urgente ? Colors.red : Colors.blue,
                  ),
                  title: Text(
                    data['titulo'] ?? '',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(data['mensagem'] ?? ''),
                      if ((data['rota'] ?? '').isNotEmpty)
                        Text('Rota: ${data['rota']}',
                            style: const TextStyle(
                                fontSize: 11, color: Colors.grey)),
                    ],
                  ),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Editar (RF004)
                      IconButton(
                        icon: const Icon(Icons.edit,
                            size: 20, color: Colors.grey),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => FormAvisoView(
                                docId: docId,
                                dadosIniciais: data,
                              ),
                            ),
                          );
                        },
                      ),
                      // Deletar
                      IconButton(
                        icon: const Icon(Icons.delete,
                            size: 20, color: Colors.red),
                        onPressed: () async {
                          final confirma = await showDialog<bool>(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text('Remover aviso'),
                              content: const Text(
                                  'Deseja remover este aviso?'),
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
                            await controller.deletarAviso(context, docId);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}