import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

// RF006 - Tela exclusiva para pesquisa de dados
class PesquisaView extends StatefulWidget {
  const PesquisaView({super.key});

  @override
  State<PesquisaView> createState() => _PesquisaViewState();
}

class _PesquisaViewState extends State<PesquisaView> {
  final _searchController = TextEditingController();
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String _termoBusca = '';
  String _ordenacao = 'rota'; // campo de ordenação
  bool _ascendente = true;

  String get _uid => _auth.currentUser!.uid;

  // RF006 - Pesquisa case-insensitive usando campo searchIndex
  // Filtragem client-side após busca, pois Firestore não tem LIKE nativo
  Stream<QuerySnapshot> _streamPesquisa() {
    return _firestore
        .collection('usuarios')
        .doc(_uid)
        .collection('viagens')
        .orderBy(_ordenacao)
        .snapshots();
  }

  List<QueryDocumentSnapshot> _filtrar(List<QueryDocumentSnapshot> docs) {
    if (_termoBusca.isEmpty) return docs;
    final termo = _termoBusca.toLowerCase();
    return docs.where((doc) {
      final data = doc.data() as Map<String, dynamic>;
      final rota = (data['rota'] ?? '').toString().toLowerCase();
      final origem = (data['origem'] ?? '').toString().toLowerCase();
      final destino = (data['destino'] ?? '').toString().toLowerCase();
      final motorista = (data['motorista'] ?? '').toString().toLowerCase();
      return rota.contains(termo) ||
          origem.contains(termo) ||
          destino.contains(termo) ||
          motorista.contains(termo);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pesquisar Viagens'),
        backgroundColor: const Color(0xFF0083B0),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Campo de busca
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => setState(() => _termoBusca = val),
              decoration: InputDecoration(
                hintText: 'Buscar por rota, cidade ou motorista...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _termoBusca.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _termoBusca = '');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.grey[100],
              ),
            ),
          ),

          // Ordenação
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Text('Ordenar por: ',
                    style: TextStyle(fontWeight: FontWeight.w500)),
                const SizedBox(width: 8),
                DropdownButton<String>(
                  value: _ordenacao,
                  items: const [
                    DropdownMenuItem(value: 'rota', child: Text('Rota (A-Z)')),
                    DropdownMenuItem(
                        value: 'horario', child: Text('Horário')),
                    DropdownMenuItem(
                        value: 'motorista', child: Text('Motorista')),
                    DropdownMenuItem(
                        value: 'origem', child: Text('Origem')),
                  ],
                  onChanged: (val) => setState(() => _ordenacao = val!),
                ),
                const Spacer(),
                IconButton(
                  tooltip:
                      _ascendente ? 'Ordem crescente' : 'Ordem decrescente',
                  icon: Icon(_ascendente
                      ? Icons.arrow_upward
                      : Icons.arrow_downward),
                  onPressed: () =>
                      setState(() => _ascendente = !_ascendente),
                ),
              ],
            ),
          ),

          const Divider(),

          // Resultados
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _streamPesquisa(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(
                      child: Text('Erro ao carregar dados.'));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                var docs = snapshot.data?.docs ?? [];
                var filtrados = _filtrar(docs);

                // Inverte ordem se decrescente
                if (!_ascendente) filtrados = filtrados.reversed.toList();

                if (filtrados.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.search_off,
                            size: 64, color: Colors.grey),
                        const SizedBox(height: 16),
                        Text(
                          _termoBusca.isEmpty
                              ? 'Nenhuma viagem cadastrada.'
                              : 'Nenhum resultado para "$_termoBusca".',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                }

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 4),
                      child: Row(
                        children: [
                          Text(
                            '${filtrados.length} resultado(s)',
                            style: const TextStyle(
                                color: Colors.grey, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: filtrados.length,
                        itemBuilder: (context, index) {
                          final data = filtrados[index].data()
                              as Map<String, dynamic>;
                          return Card(
                            margin: const EdgeInsets.symmetric(
                                horizontal: 15, vertical: 6),
                            child: ListTile(
                              leading: const Icon(Icons.directions_bus,
                                  color: Color(0xFF0083B0)),
                              title: Text(
                                data['rota'] ?? '',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                '${data['origem'] ?? ''} → ${data['destino'] ?? ''}\n'
                                'Motorista: ${data['motorista'] ?? ''}',
                              ),
                              isThreeLine: true,
                              trailing: Text(
                                data['horario'] ?? '',
                                style: const TextStyle(
                                    color: Colors.blue,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}