import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/http_helper.dart';
import '../models/agendamento_model.dart';
import '../models/quadra_model.dart';
import 'agendamentos_service.dart';
import 'auth_service.dart';
import 'quadras_service.dart';

class GuestAgendamentosService {
  static const String _guestTokenKey = 'guest_token';
  static const String _guestNomeKey = 'guest_nome';
  static const String _guestTelefoneKey = 'guest_telefone';

  Future<String?> obterTokenConvidado() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_guestTokenKey);
    if (token == null || token.trim().isEmpty) return null;
    return token;
  }

  Future<({String? nome, String? telefone})> obterDadosSalvosConvidado() async {
    final prefs = await SharedPreferences.getInstance();
    return (
      nome: prefs.getString(_guestNomeKey),
      telefone: prefs.getString(_guestTelefoneKey),
    );
  }

  Future<void> _salvarDadosConvidado({
    required String token,
    required String nome,
    required String telefone,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_guestTokenKey, token);
    await prefs.setString(_guestNomeKey, nome);
    await prefs.setString(_guestTelefoneKey, telefone);
  }

  Future<PaginaQuadras> listarQuadras({
    int pagina = 1,
    int tamanho = 100,
    String? busca,
  }) async {
    final queryParams = <String, String>{
      'pagina': pagina.toString(),
      'tamanho': tamanho.toString(),
      if (busca != null && busca.trim().isNotEmpty) 'busca': busca.trim(),
    };

    final uri = Uri.parse('${AuthService.baseUrl}/convidado/quadras')
        .replace(queryParameters: queryParams);

    final response = await http.get(
      uri,
      headers: const {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      final body = decodificarJson(response);
      final listaBruta =
          (body['itens'] ?? body['items'] ?? body['dados'] ?? [])
              as List<dynamic>;

      final itens = listaBruta
          .map((e) => QuadraModel.fromJson(e as Map<String, dynamic>))
          .toList();

      final total =
          (body['total'] ?? body['totalItens'] ?? itens.length) as int;
      final totalPaginas =
          (body['totalPaginas'] ?? body['paginas'] ?? 1) as int;

      return PaginaQuadras(
        itens: itens,
        pagina: (body['pagina'] ?? pagina) as int,
        tamanho: (body['tamanho'] ?? tamanho) as int,
        total: total,
        totalPaginas: totalPaginas < 1 ? 1 : totalPaginas,
      );
    }

    throw Exception(extrairMensagemErro(response, 'Erro ao carregar quadras.'));
  }

  Future<List<DateTime>> buscarHorariosLivres({
    required int quadraId,
    required DateTime data,
  }) async {
    final dataIso =
        '${data.year.toString().padLeft(4, '0')}-${data.month.toString().padLeft(2, '0')}-${data.day.toString().padLeft(2, '0')}';

    final uri = Uri.parse(
      '${AuthService.baseUrl}/convidado/agendamentos/livres/$quadraId',
    ).replace(queryParameters: {'data': dataIso});

    final response = await http.get(
      uri,
      headers: const {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      final body = decodificarJson(response);
      final lista = (body['horariosLivres'] ?? []) as List<dynamic>;
      return lista.map((e) => DateTime.parse(e as String).toLocal()).toList();
    }

    throw Exception(
      extrairMensagemErro(response, 'Erro ao buscar horários livres.'),
    );
  }

  Future<AgendamentoModel> criarAgendamento({
    required int quadraId,
    required DateTime dataInicio,
    required DateTime dataFim,
    required String nome,
    required String telefone,
    double valorTotal = 0.0,
  }) async {
    final tokenAtual = await obterTokenConvidado();
    final uri = Uri.parse('${AuthService.baseUrl}/convidado/agendamentos');

    final headers = <String, String>{
      'Content-Type': 'application/json',
      if (tokenAtual != null) 'X-Convidado-Token': tokenAtual,
    };

    final response = await http.post(
      uri,
      headers: headers,
      body: jsonEncode({
        'quadraId': quadraId,
        'dataInicio': dataInicio.toIso8601String(),
        'dataFim': dataFim.toIso8601String(),
        'nome': nome.trim(),
        'telefone': telefone.trim(),
        'valorTotal': valorTotal,
        if (tokenAtual != null) 'convidadoToken': tokenAtual,
      }),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      final body = decodificarJson(response);
      final tokenRetornado = (body['convidadoToken'] as String?) ?? tokenAtual;
      if (tokenRetornado != null && tokenRetornado.isNotEmpty) {
        await _salvarDadosConvidado(
          token: tokenRetornado,
          nome: nome.trim(),
          telefone: telefone.trim(),
        );
      }
      return AgendamentoModel.fromJson(
        body['agendamento'] as Map<String, dynamic>,
      );
    }

    throw Exception(
      extrairMensagemErro(response, 'Erro ao criar agendamento.'),
    );
  }

  Future<PaginaAgendamentos> listarMeusAgendamentos({
    int pagina = 1,
    int tamanho = 10,
    String? escopo,
    String? busca,
  }) async {
    final token = await obterTokenConvidado();
    if (token == null) {
      return PaginaAgendamentos(
        itens: const [],
        pagina: 1,
        tamanho: tamanho,
        total: 0,
        totalPaginas: 1,
      );
    }

    final queryParams = <String, String>{
      'pagina': pagina.toString(),
      'tamanho': tamanho.toString(),
      if (escopo != null && escopo.isNotEmpty) 'escopo': escopo,
      if (busca != null && busca.trim().isNotEmpty) 'busca': busca.trim(),
    };

    final uri = Uri.parse('${AuthService.baseUrl}/convidado/agendamentos')
        .replace(queryParameters: queryParams);

    final response = await http.get(
      uri,
      headers: {'Content-Type': 'application/json', 'X-Convidado-Token': token},
    );

    if (response.statusCode == 200) {
      final body = decodificarJson(response);
      final lista = (body['itens'] ?? []) as List<dynamic>;

      final itens = lista
          .map((e) => AgendamentoModel.fromJson(e as Map<String, dynamic>))
          .toList();

      final totalPaginas = (body['totalPaginas'] ?? 1) as int;

      return PaginaAgendamentos(
        itens: itens,
        pagina: (body['pagina'] ?? pagina) as int,
        tamanho: (body['tamanho'] ?? tamanho) as int,
        total: (body['total'] ?? itens.length) as int,
        totalPaginas: totalPaginas < 1 ? 1 : totalPaginas,
      );
    }

    throw Exception(
      extrairMensagemErro(response, 'Erro ao carregar agendamentos.'),
    );
  }

  Future<void> cancelarAgendamento(int id) async {
    final token = await obterTokenConvidado();
    if (token == null) {
      throw Exception('Sessão de convidado não encontrada.');
    }

    final uri = Uri.parse('${AuthService.baseUrl}/convidado/agendamentos/$id');
    final response = await http.delete(
      uri,
      headers: {'Content-Type': 'application/json', 'X-Convidado-Token': token},
    );

    if (response.statusCode == 204 || response.statusCode == 200) return;

    throw Exception(
      extrairMensagemErro(response, 'Erro ao cancelar agendamento.'),
    );
  }
}
