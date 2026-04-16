import 'package:flutter/material.dart';

class PerfilView extends StatefulWidget {
  const PerfilView({super.key});

  @override
  State<PerfilView> createState() => _PerfilViewState();
}

class _PerfilViewState extends State<PerfilView> {
  final _nomeController = TextEditingController(text: "");
  final _emailController = TextEditingController(text: "");
  final _telefoneController = TextEditingController(text: "");
  final _cursoController = TextEditingController(text: "");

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
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Perfil atualizado com sucesso!')),
              );
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 50,
              backgroundColor: Color(0xFF0083B0),
              child: Icon(Icons.person, size: 60, color: Colors.white),
            ),
            const SizedBox(height: 30),
            
            _buildEditField("Nome", _nomeController, Icons.person),
            const SizedBox(height: 15),
            _buildEditField("E-mail", _emailController, Icons.email),
            const SizedBox(height: 15),
            _buildEditField("Telefone", _telefoneController, Icons.phone),
            const SizedBox(height: 15),
            _buildEditField("Curso/FATEC", _cursoController, Icons.school),
            
            const SizedBox(height: 40),
            
            TextButton.icon(
              onPressed: () {
                Navigator.pushReplacementNamed(context, '/'); 
              },
              icon: const Icon(Icons.exit_to_app, color: Colors.red),
              label: const Text("Sair da Conta", style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEditField(String label, TextEditingController controller, IconData icon) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
    );
  }
}