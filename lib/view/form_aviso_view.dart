import 'package:flutter/material.dart';
import '../controller/aviso_controller.dart';

class FormAvisoView extends StatefulWidget {
  final String? docId;
  final Map<String, dynamic>? dadosIniciais;

  const FormAvisoView({super.key, this.docId, this.dadosIniciais});

  @override
  State<FormAvisoView> createState() => _FormAvisoViewState();
}

class _FormAvisoViewState extends State<FormAvisoView> {
  final _controller = AvisoController();

  late final TextEditingController _tituloController;
  late final TextEditingController _mensagemController;
  late final TextEditingController _rotaController;
  late String _categoria;
  late bool _urgente;
  bool _isLoading = false;

  bool get _editando => widget.docId != null;

  final _categorias = ['Atraso', 'Troca de veículo', 'Cancelamento', 'Informativo', 'Outro'];

  @override
  void initState() {
    super.initState();
    final d = widget.dadosIniciais;
    _tituloController = TextEditingController(text: d?['titulo'] ?? '');
    _mensagemController = TextEditingController(text: d?['mensagem'] ?? '');
    _rotaController = TextEditingController(text: d?['rota'] ?? '');
    _urgente = d?['urgente'] ?? false;
    _categoria = d?['categoria'] ?? 'Informativo';
    if (!_categorias.contains(_categoria)) _categoria = 'Informativo';
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _mensagemController.dispose();
    _rotaController.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    setState(() => _isLoading = true);

    if (_editando) {
      await _controller.atualizarAviso(
        context: context,
        docId: widget.docId!,
        titulo: _tituloController.text,
        mensagem: _mensagemController.text,
        urgente: _urgente,
        categoria: _categoria,
        rota: _rotaController.text,
      );
    } else {
      await _controller.inserirAviso(
        context: context,
        titulo: _tituloController.text,
        mensagem: _mensagemController.text,
        urgente: _urgente,
        categoria: _categoria,
        rota: _rotaController.text,
      );
    }

    if (mounted) {
      setState(() => _isLoading = false);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_editando ? 'Editar Aviso' : 'Novo Aviso'),
        backgroundColor: const Color(0xFF0083B0),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _tituloController,
              decoration: const InputDecoration(
                labelText: 'Título do aviso',
                prefixIcon: Icon(Icons.title),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            TextFormField(
              controller: _mensagemController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Mensagem',
                prefixIcon: Icon(Icons.message),
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 15),
            TextFormField(
              controller: _rotaController,
              decoration: const InputDecoration(
                labelText: 'Rota afetada (opcional)',
                prefixIcon: Icon(Icons.route),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            DropdownButtonFormField<String>(
              value: _categoria,
              decoration: const InputDecoration(
                labelText: 'Categoria',
                prefixIcon: Icon(Icons.category),
                border: OutlineInputBorder(),
              ),
              items: _categorias
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (val) => setState(() => _categoria = val!),
            ),
            const SizedBox(height: 10),
            SwitchListTile(
              title: const Text('Aviso urgente?'),
              subtitle: const Text('Destaca o aviso com ícone de alerta'),
              value: _urgente,
              activeColor: const Color(0xFF0083B0),
              onChanged: (val) => setState(() => _urgente = val),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _salvar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0083B0),
                  foregroundColor: Colors.white,
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        _editando ? 'SALVAR ALTERAÇÕES' : 'PUBLICAR AVISO',
                        style: const TextStyle(fontSize: 16),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}