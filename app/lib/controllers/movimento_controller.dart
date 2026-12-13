import '../models/artigo.dart';
import '../models/movimento.dart';
import '../services/api_service.dart';

// Movimentos: histórico com filtros, resumo do dia e registo de entradas e saídas.
class MovimentoController {
  static List<String> utilizadores = [];
  static List<Movimento> movimentos = [];
  static FiltroMovimentos filtro = const FiltroMovimentos();

  static int _hoje = 0;
  static int _saidas7 = 0;

  // nome -> id dos clientes (destino das saídas) e dos fornecedores (origem das entradas)
  static final Map<String, int> _clienteIds = {};
  static final Map<String, int> _fornecedorIds = {};

  static List<String> get clientes => _clienteIds.keys.toList();
  static List<String> get fornecedores => _fornecedorIds.keys.toList();

  static int? idFornecedor(String nome) => _fornecedorIds[nome];

  // utilizadores (para o filtro), resumo e histórico com o filtro atual
  static Future<void> carregarBase() async {
    final lista = await ApiService.get('/utilizadores') as List<dynamic>;
    utilizadores = lista.map((u) => u['nome'] as String).toList();

    final listaClientes = await ApiService.get('/clientes') as List<dynamic>;
    _clienteIds.clear();
    for (final c in listaClientes) {
      _clienteIds[c['nome'] as String] = c['id'] as int;
    }
    final listaFornecedores =
        await ApiService.get('/fornecedores') as List<dynamic>;
    _fornecedorIds.clear();
    for (final f in listaFornecedores) {
      _fornecedorIds[f['nome'] as String] = f['id'] as int;
    }

    final resumo =
        await ApiService.get('/movimentos/resumo') as Map<String, dynamic>;
    _hoje = resumo['movimentosHoje'] as int;
    _saidas7 = resumo['saidasUltimos7Dias'] as int;

    await carregar(filtro);
  }

  // pede ao servidor o histórico já filtrado
  static Future<void> carregar(FiltroMovimentos novo) async {
    filtro = novo;
    final query = <String, String>{
      if (novo.tipo != null) 'tipo': novo.tipo!.api,
      if (novo.maxDias < 100000) 'dias': '${novo.maxDias}',
      if (novo.utilizador != 'Todos') 'utilizador': novo.utilizador,
      if (novo.artigo.isNotEmpty) 'artigo': novo.artigo,
    };
    final lista = await ApiService.get('/movimentos', query: query) as List<dynamic>;
    movimentos = lista
        .map((e) => Movimento.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // últimos movimentos de um artigo (ficha do artigo)
  static Future<List<Movimento>> doArtigo(String codigo) async {
    final lista = await ApiService.get('/movimentos',
        query: {'codigo': codigo, 'limite': '4'}) as List<dynamic>;
    return lista
        .take(4)
        .map((e) => Movimento.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static int movimentosHoje() => _hoje;

  static int saidasUltimos7Dias() => _saidas7;

  // regista a entrada (de um fornecedor) ou a saída (para um cliente) no servidor;
  // as regras (stock suficiente, cliente ou fornecedor válido) são validadas lá
  static Future<ResultadoMovimento> registar({
    required Artigo artigo,
    required TipoMovimento tipo,
    required int quantidade,
    required String destinoOrigem,
  }) async {
    final saida = tipo == TipoMovimento.saida;
    final dados = await ApiService.post('/movimentos', {
      'codigo': artigo.codigo,
      'tipo': tipo.api,
      'quantidade': quantidade,
      if (saida) 'clienteId': _clienteIds[destinoOrigem],
      if (!saida) 'fornecedorId': _fornecedorIds[destinoOrigem],
    }) as Map<String, dynamic>;

    return ResultadoMovimento(
      artigo: artigo,
      tipo: tipo,
      quantidade: quantidade,
      destinoOrigem: destinoOrigem,
      stockDepois: dados['stockDepois'] as int,
    );
  }

  static String dataDe(int diasAtras) {
    final d = DateTime.now().subtract(Duration(days: diasAtras));
    final dia = d.day.toString().padLeft(2, '0');
    final mes = d.month.toString().padLeft(2, '0');
    return '$dia/$mes/${d.year}';
  }

  static String tituloDoDia(int diasAtras) {
    if (diasAtras == 0) return 'HOJE';
    if (diasAtras == 1) return 'ONTEM';
    return dataDe(diasAtras);
  }
}
