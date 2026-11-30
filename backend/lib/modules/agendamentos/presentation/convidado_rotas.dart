import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../../../core/auth/token_aleatorio.dart';
import '../../../core/http/erros.dart';
import '../../../core/http/requisicao.dart';
import '../../../core/http/respostas.dart';
import '../../../core/paginacao/paginacao_http.dart';
import '../../quadras/domain/quadra_repositorio.dart';
import '../../quadras/domain/servico_de_quadras.dart';
import '../../quadras/presentation/quadra_json.dart';
import '../domain/servico_de_agendamentos.dart';
import 'dados_do_agendamento_convidado_dto.dart';

class ConvidadoRotas {
  final ServicoDeAgendamentos servicoDeAgendamentos;
  final ServicoDeQuadras servicoDeQuadras;

  ConvidadoRotas({
    required this.servicoDeAgendamentos,
    required this.servicoDeQuadras,
  });

  Router get router {
    final router = Router();

    router.get('/quadras', _listarQuadras);
    router.get('/agendamentos', _listarAgendamentos);
    router.post('/agendamentos', _criarAgendamento);
    router.delete('/agendamentos/<id>', _cancelarAgendamento);
    router.get(
      '/agendamentos/livres/<quadraId>',
      (Request request) =>
          _buscarHorariosLivres(request, request.params['quadraId']!),
    );

    return router;
  }

  String? _obterTokenConvidado(Request request) {
    final header = request.headers['x-convidado-token']?.trim();
    if (header != null && header.isNotEmpty) return header;

    final query = request.url.queryParameters['token']?.trim();
    if (query != null && query.isNotEmpty) return query;

    return null;
  }

  Future<Response> _listarQuadras(Request request) async {
    final parametros = request.lerPaginacao(
      camposOrdenaveis: camposOrdenaveisDeQuadra,
      ordenarPadrao: 'nome',
    );
    final pagina = await servicoDeQuadras.listar(parametros);
    return Respostas.ok(pagina.toJson((quadra) => quadra.toJson()));
  }

  Future<Response> _listarAgendamentos(Request request) async {
    final params = request.url.queryParameters;
    final pagina = (int.tryParse(params['pagina'] ?? '1') ?? 1).clamp(1, 10000);
    final tamanho = (int.tryParse(params['tamanho'] ?? '10') ?? 10).clamp(
      1,
      100,
    );

    final token = _obterTokenConvidado(request);
    if (token == null) {
      return Respostas.ok({
        'itens': <dynamic>[],
        'pagina': 1,
        'tamanho': tamanho,
        'total': 0,
        'totalPaginas': 1,
      });
    }

    final listaCompleta = await servicoDeAgendamentos.listarAgendamentos(
      convidadoToken: token,
      escopo: params['escopo'],
      busca: params['busca'],
    );

    final total = listaCompleta.length;
    final totalPaginas = total == 0 ? 1 : (total / tamanho).ceil();

    final paginaSegura = pagina.clamp(1, totalPaginas);
    final inicio = (paginaSegura - 1) * tamanho;
    final fim = (inicio + tamanho).clamp(0, total);

    final itens = inicio >= total
        ? <dynamic>[]
        : listaCompleta.sublist(inicio, fim).map((a) => a.toJson()).toList();

    return Respostas.ok({
      'itens': itens,
      'pagina': paginaSegura,
      'tamanho': tamanho,
      'total': total,
      'totalPaginas': totalPaginas,
    });
  }

  Future<Response> _criarAgendamento(Request request) async {
    final json = await request.lerJson();
    final dto = DadosDoAgendamentoConvidadoDto.deJson(json);

    final token =
        dto.convidadoToken ??
        _obterTokenConvidado(request) ??
        gerarTokenAleatorio().token;

    final agendamento = await servicoDeAgendamentos.criarAgendamentoConvidado(
      quadraId: dto.quadraId,
      nomeConvidado: dto.nome,
      telefoneConvidado: dto.telefone,
      convidadoToken: token,
      dataInicio: dto.dataInicio,
      dataFim: dto.dataFim,
      valorTotal: dto.valorTotal,
    );

    return Respostas.criado({
      'mensagem': 'Agendamento criado com sucesso',
      'id': agendamento.id,
      'convidadoToken': token,
      'agendamento': agendamento.toJson(),
    });
  }

  Future<Response> _cancelarAgendamento(Request request) async {
    final id = int.tryParse(request.params['id'] ?? '');
    if (id == null) {
      throw const ErroValidacao('id inválido.', codigo: 'ID_INVALIDO');
    }

    final token = _obterTokenConvidado(request);
    if (token == null) {
      throw const SemPermissao(
        'Identificação do convidado obrigatória para cancelar.',
      );
    }

    await servicoDeAgendamentos.cancelarAgendamentoConvidado(
      agendamentoId: id,
      convidadoToken: token,
    );

    return Respostas.semConteudo();
  }

  Future<Response> _buscarHorariosLivres(
    Request request,
    String quadraIdStr,
  ) async {
    final quadraId = int.tryParse(quadraIdStr);
    if (quadraId == null) {
      throw const ErroValidacao(
        'quadraId inválido.',
        codigo: 'QUADRA_ID_INVALIDO',
      );
    }

    final dataQuery = request.url.queryParameters['data'];
    if (dataQuery == null) {
      throw const ErroValidacao(
        'O parâmetro ?data=YYYY-MM-DD é obrigatório.',
        codigo: 'DATA_OBRIGATORIA',
      );
    }

    final dataAlvo = DateTime.tryParse(dataQuery);
    if (dataAlvo == null) {
      throw const ErroValidacao(
        'O parâmetro data deve estar no formato YYYY-MM-DD.',
        codigo: 'DATA_INVALIDA',
      );
    }

    final horariosLivres = await servicoDeAgendamentos.buscarHorariosLivres(
      quadraId,
      dataAlvo,
    );

    final horariosStrings = horariosLivres
        .map((h) => h.toIso8601String())
        .toList();

    return Respostas.ok({'data': dataQuery, 'horariosLivres': horariosStrings});
  }
}
