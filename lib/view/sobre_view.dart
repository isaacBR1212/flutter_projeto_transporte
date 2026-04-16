import 'package:flutter/material.dart';

class SobreView extends StatelessWidget {
  const SobreView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Sobre o Aplicativo"),
        backgroundColor: const Color(0xFF0083B0),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Objetivo do Projeto",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              "Este aplicativo foi desenvolvido para facilitar a mobilidade de estudantes da FATEC Ribeirão Preto, permitindo o monitoramento de rotas de transporte acadêmico e integração entre alunos e motoristas.",
              style: TextStyle(fontSize: 16),
            ),
            const Divider(height: 40),
            const Text(
              "Desenvolvido por:",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Text("Isaac Leonardo", style: TextStyle(fontSize: 16)),
            const SizedBox(height: 20),
            const Text(
              "Instituição:",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Text("FATEC Ribeirão Preto", style: TextStyle(fontSize: 16)),
            const SizedBox(height: 20),
            const Text(
              "Disciplina:",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Text("Desenvolvimento de Dispositivos Móveis", style: TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}