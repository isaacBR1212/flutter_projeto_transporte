import 'package:flutter/material.dart';
import '../controller/viagem_controller.dart';
import '../service/cep_service.dart';

// Reutilizada para inserção (RF003) e atualização (RF004)
class FormViagemView extends StatefulWidget {
  final String? docId;
  final Map<String, dynamic>? dadosIniciais;

  const FormViagemView({super.key, this.docId, this.dadosIniciais});

  @override
  State<FormViagemView> createState() => _FormViagemViewState();
}

class _FormViagemViewState extends State<FormViagemView> {
  final _controller = ViagemController();
  final _cepService = CepService();

  late final TextEditingController _rotaController;
  late final TextEditingController _origemController;
  late final TextEditingController _destinoController;
  late final TextEditingController _horarioController;
  late final TextEditingController _motoristaController;
  late final TextEditingController _placaController;
  final TextEditingController _cepController = TextEditingController();

  bool _isLoading = false;
  bool _buscandoCep = false;
  String? _enderecoEncontrado;

  bool get _editando => widget.docId != null;

  @override
  void initState() {
    super.initState();
    final d = widget.dadosIniciais;
    _rotaController = TextEditingController(text: d?['rota'] ?? '');
    _origemController = TextEditingController(text: d?['origem'] ?? '');
    _destinoController = TextEditingController(text: d?['destino'] ?? '');
    _horarioController = TextEditingController(text: d?['horario'] ?? '');
    _motoristaController = TextEditingController(text: d?['motorista'] ?? '');
    _placaController = TextEditingController(text: d?['placa'] ?? '');
  }

  @override
  void dispose() {
    _rotaController.dispose();
    _origemController.dispose();
    _destinoController.dispose();
    _horarioController.dispose();
    _motoristaController.dispose();
    _placaController.dispose();
    _cepController.dispose();
    super.dispose();
  }

  // RF007 - Busca endereço via ViaCEP e preenche o campo origem
  Future<void> _buscarCep() async {
    setState(() {
      _buscandoCep = true;
      _enderecoEncontrado = null;
    });

    final dados = await _cepService.buscarCep(_cepController.text);

    setState(() {
      _buscandoCep = false;
      if (dados != null) {
        final logradouro = dados['logradouro'] ?? '';
        final bairro = dados['bairro'] ?? '';
        final cidade = dados['localidade'] ?? '';
        final uf = dados['uf'] ?? '';
        _enderecoEncontrado = '$logradouro, $bairro - $cidade/$uf';
        _origemController.text = '$cidade/$uf';
      } else {
        _enderecoEncontrado = 'CEP não encontrado.';
      }
    });
  }

  Future<void> _salvar() async {
    setState(() => _isLoading = true);

    if (_editando) {
      await _controller.atualizarViagem(
        context: context,
        docId: widget.docId!,
        rota: _rotaController.text,
        origem: _origemController.text,
        destino: _destinoController.text,
        horario: _horarioController.text,
        motorista: _motoristaController.text,
        placa: _placaController.text,
      );
    } else {
      await _controller.inserirViagem(
        context: context,
        rota: _rotaController.text,
        origem: _origemController.text,
        destino: _destinoController.text,
        horario: _horarioController.text,
        motorista: _motoristaController.text,
        placa: _placaController.text,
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
        title: Text(_editando ? 'Editar Viagem' : 'Nova Viagem'),
        backgroundColor: const Color(0xFF0083B0),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // RF007 - Busca de CEP via ViaCEP
            const Text(
              'Buscar cidade de origem por CEP (ViaCEP)',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _cepController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'CEP (somente números)',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _buscandoCep ? null : _buscarCep,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0083B0),
                    foregroundColor: Colors.white,
                  ),
                  child: _buscandoCep
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : const Text('Buscar'),
                ),
              ],
            ),
            if (_enderecoEncontrado != null) ...[
              const SizedBox(height: 6),
              Text(
                _enderecoEncontrado!,
                style: TextStyle(
                  fontSize: 12,
                  color: _enderecoEncontrado!.contains('não')
                      ? Colors.red
                      : Colors.green[700],
                ),
              ),
            ],
            const Divider(height: 30),
            const Text(
              'Dados da Viagem',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 16),
            _campo('Nome da Rota', _rotaController, Icons.route),
            const SizedBox(height: 15),
            _campo('Cidade de Origem', _origemController, Icons.location_on),
            const SizedBox(height: 15),
            _campo('Destino (ex: FATEC)', _destinoController, Icons.flag),
            const SizedBox(height: 15),
            _campo('Horário (ex: 07:00)', _horarioController, Icons.access_time),
            const SizedBox(height: 15),
            _campo('Nome do Motorista', _motoristaController, Icons.person),
            const SizedBox(height: 15),
            _campo('Placa do Veículo', _placaController, Icons.directions_bus),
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
                        _editando ? 'SALVAR ALTERAÇÕES' : 'CADASTRAR VIAGEM',
                        style: const TextStyle(fontSize: 16),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _campo(
      String label, TextEditingController ctrl, IconData icon) {
    return TextFormField(
      controller: ctrl,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
    );
  }
}