import 'package:flutter/material.dart';
import '../controllers/artigo_controller.dart';
import '../controllers/dados_controller.dart';
import '../models/artigo.dart';
import '../services/api_service.dart';
import 'widgets/avisos.dart';
import 'widgets/botoes.dart';
import 'widgets/campos.dart';

// Editar artigo (só o gestor): nome, categoria, localização, unidade e stock mínimo.
// O código QR não muda, porque já está impresso nas etiquetas.
class EditarArtigoView extends StatefulWidget {
  final Artigo artigo;

  const EditarArtigoView({super.key, required this.artigo});

  @override
  State<EditarArtigoView> createState() => _EditarArtigoViewState();
}

class _EditarArtigoViewState extends State<EditarArtigoView> {
  late final TextEditingController _nome;
  late final TextEditingController _minimo;
  late final TextEditingController _unidade;
  String? _categoria;
  String? _localizacao;
  bool _aGuardar = false;

  @override
  void initState() {
    super.initState();
    final a = widget.artigo;
    _nome = TextEditingController(text: a.nome);
    _minimo = TextEditingController(text: '${a.stockMinimo}');
    _unidade = TextEditingController(text: a.unidade);
    _categoria = ArtigoController.categorias.contains(a.categoria)
        ? a.categoria
        : null;
    _localizacao = ArtigoController.localizacoes.contains(a.localizacao)
        ? a.localizacao
        : null;
  }

  @override
  void dispose() {
    _nome.dispose();
    _minimo.dispose();
    _unidade.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final nome = _nome.text.trim();
    final minimo = int.tryParse(_minimo.text.trim());
    final unidade = _unidade.text.trim();
    if (nome.isEmpty) {
      mostrarErro(context, 'Indique o nome do artigo.');
      return;
    }
    if (_categoria == null) {
      mostrarErro(context, 'Escolha a categoria.');
      return;
    }
    if (minimo == null || minimo < 0) {
      mostrarErro(context, 'O stock mínimo tem de ser um número inteiro (0 ou mais).');
      return;
    }
    if (unidade.isEmpty || unidade.length > 10) {
      mostrarErro(context, 'Indique a unidade (até 10 caracteres).');
      return;
    }

    setState(() => _aGuardar = true);
    try {
      final atualizado = await ArtigoController.editar(
        widget.artigo,
        nome: nome,
        categoria: _categoria!,
        localizacao: _localizacao,
        unidade: unidade,
        stockMinimo: minimo,
      );
      try {
        await DadosController.carregarTudo();
      } on ApiErro {
        // o artigo já foi guardado; as listas atualizam na próxima ligação
      }
      if (!mounted) return;
      Navigator.pop(context, atualizado);
    } on ApiErro catch (e) {
      if (!mounted) return;
      setState(() => _aGuardar = false);
      mostrarErro(context, e.mensagem);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Editar artigo')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              children: [
                CampoTexto(
                  etiqueta: 'Nome',
                  controller: _nome,
                ),
                CampoSelecao(
                  etiqueta: 'Categoria',
                  dica: 'Escolha a categoria',
                  valor: _categoria,
                  opcoes: ArtigoController.categorias,
                  onChanged: (v) => setState(() => _categoria = v),
                ),
                CampoSelecao(
                  etiqueta: 'Localização',
                  dica: 'Zona e prateleira',
                  icone: Icons.location_on_outlined,
                  valor: _localizacao,
                  opcoes: ArtigoController.localizacoes,
                  onChanged: (v) => setState(() => _localizacao = v),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: CampoTexto(
                          etiqueta: 'Stock mínimo',
                          controller: _minimo,
                          teclado: TextInputType.number,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: CampoTexto(
                          etiqueta: 'Unidade',
                          controller: _unidade,
                        ),
                      ),
                    ),
                  ],
                ),
                Aviso(
                  'O código ${widget.artigo.codigo} não muda, por isso as etiquetas já impressas continuam a funcionar. O stock altera-se com entradas e saídas.',
                  informativo: true,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: SafeArea(
              top: false,
              child: BotaoPrincipal(
                texto: _aGuardar ? 'A guardar...' : 'Guardar alterações',
                onPressed: _aGuardar ? null : _guardar,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
