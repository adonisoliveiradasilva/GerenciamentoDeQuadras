import 'dart:convert';

import 'package:backend/app.dart';
import 'package:backend/core/paginacao/paginacao.dart';
import 'package:backend/modules/agendamentos/domain/agendamento.dart';
import 'package:backend/modules/agendamentos/domain/agendamento_repositorio.dart';
import 'package:backend/modules/agendamentos/domain/servico_de_agendamentos.dart';
import 'package:backend/modules/agendamentos/presentation/convidado_rotas.dart';
import 'package:backend/modules/quadras/domain/hora_do_dia.dart';
import 'package:backend/modules/quadras/domain/quadra.dart';
import 'package:backend/modules/quadras/domain/quadra_repositorio.dart';
import 'package:backend/modules/quadras/domain/servico_de_quadras.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

class _FakeAgendamentoRepositorio implements AgendamentoRepositorio {
  final List<Agendamento> itens = [];
  int _seq = 1;

  @override
  Future<Agendamento> criar(Agendamento agendamento) async {
    final salvo = Agendamento(
      id: _seq++,
      quadraId: agendamento.quadraId,
      clienteId: agendamento.clienteId,
      convidadoNome: agendamento.convidadoNome,
      convidadoTelefone: agendamento.convidadoTelefone,
      convidadoToken: agendamento.convidadoToken,
      quadraNome: 'Quadra Principal',
      clienteNome: agendamento.clienteNome ?? agendamento.convidadoNome,
      dataInicio: agendamento.dataInicio,
      dataFim: agendamento.dataFim,
      status: agendamento.status,
      valorTotal: agendamento.valorTotal,
      criadoEm: agendamento.criadoEm,
      atualizadoEm: agendamento.atualizadoEm,
    );
    itens.add(salvo);
    return salvo;
  }

  @override
  Future<Agendamento?> buscarPorId(int id) async {
    for (final item in itens) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Future<List<Agendamento>> listarTodos({
    int? clienteId,
    String? convidadoToken,
  }) async {
    return itens.where((a) {
      if (a.status == StatusAgendamento.cancelado) return false;
      if (clienteId != null && a.clienteId != clienteId) return false;
      if (convidadoToken != null && a.convidadoToken != convidadoToken) {
        return false;
      }
      return true;
    }).toList();
  }

  @override
  Future<Agendamento> atualizar(Agendamento agendamento) async => agendamento;

  @override
  Future<void> cancelar(int id) async {
    final index = itens.indexWhere((a) => a.id == id);
    if (index != -1) {
      final atual = itens[index];
      itens[index] = Agendamento(
        id: atual.id,
        quadraId: atual.quadraId,
        clienteId: atual.clienteId,
        convidadoNome: atual.convidadoNome,
        convidadoTelefone: atual.convidadoTelefone,
        convidadoToken: atual.convidadoToken,
        quadraNome: atual.quadraNome,
        clienteNome: atual.clienteNome,
        dataInicio: atual.dataInicio,
        dataFim: atual.dataFim,
        status: StatusAgendamento.cancelado,
        valorTotal: atual.valorTotal,
        criadoEm: atual.criadoEm,
        atualizadoEm: DateTime.now(),
      );
    }
  }

  @override
  Future<List<Agendamento>> buscarPorQuadraEData(
    int quadraId,
    DateTime inicio,
    DateTime fim,
  ) async {
    return itens.where((a) {
      return a.quadraId == quadraId &&
          a.status != StatusAgendamento.cancelado &&
          !a.dataFim.isBefore(inicio) &&
          !a.dataInicio.isAfter(fim);
    }).toList();
  }

  @override
  Future<bool> existeConflitoDeHorario(
    int quadraId,
    DateTime inicio,
    DateTime fim, {
    int? ignorarAgendamentoId,
  }) async {
    return itens.any((a) {
      if (a.status == StatusAgendamento.cancelado) return false;
      if (ignorarAgendamentoId != null && a.id == ignorarAgendamentoId) {
        return false;
      }
      return a.quadraId == quadraId &&
          inicio.isBefore(a.dataFim) &&
          fim.isAfter(a.dataInicio);
    });
  }
}

class _FakeQuadraRepositorio implements QuadraRepositorio {
  final Map<int, Quadra> quadras = {};

  @override
  Future<Quadra?> buscarPorId(int id) async => quadras[id];

  @override
  Future<Pagina<Quadra>> listar(ParametrosPaginacao parametros) async {
    final lista = quadras.values.toList();
    return Pagina<Quadra>(
      itens: lista,
      pagina: parametros.pagina,
      tamanho: parametros.tamanho,
      total: lista.length,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _FakeAgendamentoRepositorio agendamentoRepo;
  late _FakeQuadraRepositorio quadraRepo;
  late Handler app;

  setUp(() {
    agendamentoRepo = _FakeAgendamentoRepositorio();
    quadraRepo = _FakeQuadraRepositorio();

    final amanha = DateTime.now().add(const Duration(days: 1));
    quadraRepo.quadras[1] = Quadra(
      id: 1,
      nome: 'Quadra Principal',
      localizacao: 'Bloco A',
      duracaoSessaoMin: 60,
      horarios: [
        IntervaloDeFuncionamento(
          diaSemana: amanha.weekday,
          inicio: HoraDoDia(8, 0),
          fim: HoraDoDia(22, 0),
        ),
      ],
      criadoEm: DateTime.now(),
      atualizadoEm: DateTime.now(),
    );

    final servicoDeAgendamentos = ServicoDeAgendamentos(
      agendamentoRepo,
      quadraRepo,
    );
    final servicoDeQuadras = ServicoDeQuadras(quadraRepo);

    app = criarApp(
      registrarRequisicoes: false,
      modulos: [
        (
          prefixo: '/convidado',
          rotas: ConvidadoRotas(
            servicoDeAgendamentos: servicoDeAgendamentos,
            servicoDeQuadras: servicoDeQuadras,
          ).router.call,
        ),
      ],
    );
  });

  group('ConvidadoRotas - Fluxo de agendamento sem login', () {
    test('GET /convidado/quadras lista quadras sem autenticacao', () async {
      final res = await app(
        Request('GET', Uri.parse('http://localhost/convidado/quadras')),
      );

      expect(res.statusCode, 200);
      final body = jsonDecode(await res.readAsString()) as Map<String, dynamic>;
      expect((body['itens'] as List).length, 1);
      expect((body['itens'] as List).first['nome'], 'Quadra Principal');
    });

    test(
      'POST /convidado/agendamentos exige nome completo e telefone valido',
      () async {
        final amanha = DateTime.now().add(const Duration(days: 1));
        final inicio = DateTime(amanha.year, amanha.month, amanha.day, 14, 0);
        final fim = inicio.add(const Duration(hours: 1));

        final res = await app(
          Request(
            'POST',
            Uri.parse('http://localhost/convidado/agendamentos'),
            headers: {'content-type': 'application/json'},
            body: jsonEncode({
              'quadraId': 1,
              'dataInicio': inicio.toIso8601String(),
              'dataFim': fim.toIso8601String(),
              'nome': '',
              'telefone': '123',
            }),
          ),
        );

        expect(res.statusCode, 400);
        final body =
            jsonDecode(await res.readAsString()) as Map<String, dynamic>;
        final campos = (body['erro'] as Map)['campos'] as Map;
        expect(campos.containsKey('nome'), isTrue);
        expect(campos.containsKey('telefone'), isTrue);
      },
    );

    test(
      'fluxo completo do convidado: criar -> listar apenas os proprios -> impedir conflito -> cancelar',
      () async {
        final amanha = DateTime.now().add(const Duration(days: 1));
        final inicio = DateTime(amanha.year, amanha.month, amanha.day, 14, 0);
        final fim = inicio.add(const Duration(hours: 1));

        // 1. Criar agendamento como convidado
        final criarRes = await app(
          Request(
            'POST',
            Uri.parse('http://localhost/convidado/agendamentos'),
            headers: {'content-type': 'application/json'},
            body: jsonEncode({
              'quadraId': 1,
              'dataInicio': inicio.toIso8601String(),
              'dataFim': fim.toIso8601String(),
              'nome': 'Maria Silva',
              'telefone': '(31) 99999-8888',
            }),
          ),
        );

        expect(criarRes.statusCode, 201);
        final criarBody =
            jsonDecode(await criarRes.readAsString()) as Map<String, dynamic>;
        final token = criarBody['convidadoToken'] as String;
        final agendamentoId = criarBody['id'] as int;
        expect(token.isNotEmpty, isTrue);
        expect(criarBody['agendamento']['clienteNome'], 'Maria Silva');
        expect(criarBody['agendamento']['convidado'], isTrue);
        expect(criarBody['agendamento']['convidadoTelefone'], '31999998888');

        // 2. Listar agendamentos com o token do convidado
        final listarRes = await app(
          Request(
            'GET',
            Uri.parse('http://localhost/convidado/agendamentos?escopo=futuros'),
            headers: {'x-convidado-token': token},
          ),
        );
        expect(listarRes.statusCode, 200);
        final listarBody =
            jsonDecode(await listarRes.readAsString()) as Map<String, dynamic>;
        expect((listarBody['itens'] as List).length, 1);

        // 3. Outro convidado com token diferente nao ve agendamentos alheios
        final outroListarRes = await app(
          Request(
            'GET',
            Uri.parse('http://localhost/convidado/agendamentos?escopo=futuros'),
            headers: {'x-convidado-token': 'outro-token-qualquer-123456'},
          ),
        );
        expect(outroListarRes.statusCode, 200);
        final outroBody =
            jsonDecode(await outroListarRes.readAsString())
                as Map<String, dynamic>;
        expect((outroBody['itens'] as List), isEmpty);

        // 4. Outro convidado nao pode reservar o mesmo horario (409)
        final conflitoRes = await app(
          Request(
            'POST',
            Uri.parse('http://localhost/convidado/agendamentos'),
            headers: {'content-type': 'application/json'},
            body: jsonEncode({
              'quadraId': 1,
              'dataInicio': inicio.toIso8601String(),
              'dataFim': fim.toIso8601String(),
              'nome': 'Joao Souza',
              'telefone': '31988887777',
            }),
          ),
        );
        expect(conflitoRes.statusCode, 409);

        // 5. Outro convidado nao pode cancelar agendamento alheio (403)
        final cancelarOutroRes = await app(
          Request(
            'DELETE',
            Uri.parse('http://localhost/convidado/agendamentos/$agendamentoId'),
            headers: {'x-convidado-token': 'outro-token-qualquer-123456'},
          ),
        );
        expect(cancelarOutroRes.statusCode, 403);

        // 6. Proprio convidado cancela com sucesso (204)
        final cancelarRes = await app(
          Request(
            'DELETE',
            Uri.parse('http://localhost/convidado/agendamentos/$agendamentoId'),
            headers: {'x-convidado-token': token},
          ),
        );
        expect(cancelarRes.statusCode, 204);
      },
    );
  });
}
