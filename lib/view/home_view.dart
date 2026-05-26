import 'package:flutter/material.dart';
import 'lista_viagens_view.dart';
import 'mural_avisos_view.dart';
import 'pesquisa_view.dart';
import 'perfil_view.dart';
import 'sobre_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int _indiceAtual = 0;

  final List<Widget> _telas = [
    const ListaViagensView(),
    const MuralAvisosView(),
    const PesquisaView(),   // RF006 - tela exclusiva de pesquisa
    const PerfilView(),
    const SobreView(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _telas[_indiceAtual],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _indiceAtual,
        onTap: (index) => setState(() => _indiceAtual = index),
        selectedItemColor: const Color(0xFF0083B0),
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home), label: 'Início'),
          BottomNavigationBarItem(
              icon: Icon(Icons.notifications), label: 'Avisos'),
          BottomNavigationBarItem(
              icon: Icon(Icons.search), label: 'Pesquisa'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person), label: 'Perfil'),
          BottomNavigationBarItem(
              icon: Icon(Icons.info), label: 'Sobre'),
        ],
      ),
    );
  }
}