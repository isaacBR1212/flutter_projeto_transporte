import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../controller/perfil_controller.dart';

class PerfilView extends StatefulWidget {
  const PerfilView({super.key});

  @override
  State<PerfilView> createState() => _PerfilViewState();
}

class _PerfilViewState extends State<PerfilView> {
  final _controller = PerfilController();
  final _nomeController = TextEditingController();
  final _telefoneController = TextEditingController();
  final _cursoController = TextEditingController();
  bool _dadosCarregados = false;

  @override
  void dispose() {
    _nomeController.dispose();
    _telefoneController.dispose();
    _cursoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Meu Perfil"),
        backgroundColor: const Color(0xFF0083B0),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            tooltip: 'Salvar perfil',
            onPressed: () {
              _controller.atualizarPerfil(
                context: context,
                nome: _nomeController.text,
                telefone: _telefoneController.text,
                curso: _cursoController.text,
              );
            },
          )
        ],
      ),
      // RF005 - StreamBuilder para exibir dados do perfil em tempo real
      body: StreamBuilder<DocumentSnapshot>(
        stream: _controller.streamPerfil(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Erro ao carregar perfil.'),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data?.data() as Map<String, dynamic>?;

          // Preenche os campos apenas na primeira carga
          if (data != null && !_dadosCarregados) {
            _dadosCarregados = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _nomeController.text = data['nome'] ?? '';
              _telefoneController.text = data['telefone'] ?? '';
              _cursoController.text = data['curso'] ?? '';
            });
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 50,
                  backgroundColor: Color(0xFF0083B0),
                  child: Icon(Icons.person, size: 60, color: Colors.white),
                ),
                const SizedBox(height: 10),
                Text(
                  data?['email'] ?? '',
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 30),
                _buildEditField("Nome", _nomeController, Icons.person),
                const SizedBox(height: 15),
                _buildEditField("Telefone", _telefoneController, Icons.phone,
                    teclado: TextInputType.phone),
                const SizedBox(height: 15),
                _buildEditField("Curso/Instituição", _cursoController,
                    Icons.school),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      _controller.atualizarPerfil(
                        context: context,
                        nome: _nomeController.text,
                        telefone: _telefoneController.text,
                        curso: _cursoController.text,
                      );
                    },
                    icon: const Icon(Icons.save),
                    label: const Text('SALVAR ALTERAÇÕES'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0083B0),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                TextButton.icon(
                  onPressed: () => _controller.logout(context),
                  icon: const Icon(Icons.exit_to_app, color: Colors.red),
                  label: const Text("Sair da Conta",
                      style: TextStyle(color: Colors.red)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildEditField(
      String label, TextEditingController controller, IconData icon,
      {TextInputType teclado = TextInputType.text}) {
    return TextFormField(
      controller: controller,
      keyboardType: teclado,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
    );
  }
}