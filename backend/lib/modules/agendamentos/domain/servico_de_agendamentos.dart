import 'dart:async';

import '../../../core/http/erros.dart';
import '../../quadras/domain/quadra_repositorio.dart';
import 'agendamento.dart';
import 'agendamento_repositorio.dart';

typedef DadosRelatorio = Map<String, dynamic>;

class ServicoDeAgendamentos {
  static const int _duracaoDoHorarioMin = 60;
  static const int _limiteDiarioMin = 120;

  final AgendamentoRepositorio _agendamentoRepositorio;
  final QuadraRepositorio _quadraRepositorio;

  ServicoDeAgendamentos(this._agendamentoRepositorio, this._quadraRepositorio);

  Future<Agendamento> criarAgendamento({
    required int quadraId,
    required int clienteId,
    required DateTime dataInicio,
    required DateTime dataFim,
    double valorTotal = 0.0,
  }) async {
    await _validarRegrasDeAgendamento(
      quadraId: quadraId,
      clienteId: clienteId,
      dataInicio: dataInicio,
      dataFim: dataFim,
    );

    final agora = DateTime.now();
    final novoAgendamento = Agendamento(
      id: 0,
      quadraId: quadraId,
      clienteId: clienteId,
      dataInicio: dataInicio,
      dataFim: dataFim,
      status: StatusAgendamento.pendente,
      valorTotal: valorTotal,
      criadoEm: agora,
      atualizadoEm: agora,
    );

    return _agendamentoRepositorio.criar(novoAgendamento);
  }

  Future<Agendamento> criarAgendamentoConvidado({
    required int quadraId,
    required String nomeConvidado,
    required String telefoneConvidado,
    required String convidadoToken,
    required DateTime dataInicio,
    required DateTime dataFim,
    double valorTotal = 0.0,
  }) async {
    await _validarRegrasDeAgendamento(
      quadraId: quadraId,
      convidadoToken: convidadoToken,
      dataInicio: dataInicio,
      dataFim: dataFim,
    );

    final agora = DateTime.now();
    final novoAgendamento = Agendamento(
      id: 0,
      quadraId: quadraId,
      clienteId: null,
      convidadoNome: nomeConvidado,
      convidadoTelefone: telefoneConvidado,
      convidadoToken: convidadoToken,
      dataInicio: dataInicio,
      dataFim: dataFim,
      status: StatusAgendamento.pendente,
      valorTotal: valorTotal,
      criadoEm: agora,
      atualizadoEm: agora,
    );

    return _agendamentoRepositorio.criar(novoAgendamento);
  }

  Future<Agendamento> atualizarAgendamento({
    required int agendamentoId,
    required int clienteId,
    required int quadraId,
    required DateTime dataInicio,
    required DateTime dataFim,
    required double valorTotal,
  }) async {
    final existente = await _agendamentoRepositorio.buscarPorId(agendamentoId);

    if (existente == null || existente.status == StatusAgendamento.cancelado) {
      throw const NaoEncontrado(
        'Agendamento não encontrado.',
        'AGENDAMENTO_NAO_ENCONTRADO',
      );
    }

    if (existente.clienteId != clienteId) {
      throw const ErroValidacao(
        'Você não tem permissão para alterar este agendamento.',
        codigo: 'SEM_PERMISSAO',
      );
    }

    await _validarRegrasDeAgendamento(
      quadraId: quadraId,
      clienteId: clienteId,
      dataInicio: dataInicio,
      dataFim: dataFim,
      ignorarAgendamentoId: agendamentoId,
    );

    final atualizado = Agendamento(
      id: existente.id,
      quadraId: quadraId,
      clienteId: existente.clienteId,
      quadraNome: existente.quadraNome,
      clienteNome: existente.clienteNome,
      dataInicio: dataInicio,
      dataFim: dataFim,
      status: existente.status,
      valorTotal: valorTotal,
      criadoEm: existente.criadoEm,
      atualizadoEm: DateTime.now(),
    );

    return _agendamentoRepositorio.atualizar(atualizado);
  }

  Future<void> _validarRegrasDeAgendamento({
    required int quadraId,
    int? clienteId,
    String? convidadoToken,
    required DateTime dataInicio,
    required DateTime dataFim,
    int? ignorarAgendamentoId,
  }) async {
    final inicioLocal = dataInicio.toLocal();
    final fimLocal = dataFim.toLocal();

    if (!inicioLocal.isBefore(fimLocal)) {
      throw const ErroValidacao(
        'A data de término deve ser posterior à data de início.',
        codigo: 'INTERVALO_INVALIDO',
      );
    }

    if (!inicioLocal.isAfter(DateTime.now())) {
      throw const ErroValidacao(
        'O agendamento deve ser feito para um horário no futuro.',
        codigo: 'DATA_NO_PASSADO',
      );
    }

    final duracaoMin = fimLocal.difference(inicioLocal).inMinutes;
    if (duracaoMin == 0 || duracaoMin % _duracaoDoHorarioMin != 0) {
      throw const ErroValidacao(
        'O agendamento deve ser feito em horários de 1 hora.',
        codigo: 'DURACAO_INVALIDA',
      );
    }

    final quadra = await _quadraRepositorio.buscarPorId(quadraId);
    if (quadra == null) {
      throw const NaoEncontrado(
        'Quadra não encontrada.',
        'QUADRA_NAO_ENCONTRADA',
      );
    }

    final horariosDoDia = quadra.horarios.where(
      (h) => h.diaSemana == inicioLocal.weekday,
    );

    final dentroDoFuncionamento = horariosDoDia.any((h) {
      final abertura = DateTime(
        inicioLocal.year,
        inicioLocal.month,
        inicioLocal.day,
        h.inicio.hora,
        h.inicio.minuto,
      );

      final fechamento = DateTime(
        inicioLocal.year,
        inicioLocal.month,
        inicioLocal.day,
        h.fim.hora,
        h.fim.minuto,
      );

      return !inicioLocal.isBefore(abertura) && !fimLocal.isAfter(fechamento);
    });

    if (!dentroDoFuncionamento) {
      throw const ErroValidacao(
        'O horário escolhido está fora do funcionamento da quadra.',
        codigo: 'FORA_DO_FUNCIONAMENTO',
      );
    }

    var minutosNoDia = 0;
    if (clienteId != null || convidadoToken != null) {
      final agendamentosDoUsuario = await _agendamentoRepositorio.listarTodos(
        clienteId: clienteId,
        convidadoToken: convidadoToken,
      );

      for (final ag in agendamentosDoUsuario) {
        if (ignorarAgendamentoId != null && ag.id == ignorarAgendamentoId) {
          continue;
        }

        final agInicio = ag.dataInicio.toLocal();
        final mesmoDia = agInicio.year == inicioLocal.year &&
            agInicio.month == inicioLocal.month &&
            agInicio.day == inicioLocal.day;

        if (mesmoDia) {
          final agFim = ag.dataFim.toLocal();
          minutosNoDia += agFim.difference(agInicio).inMinutes;
        }
      }
    }

    if (minutosNoDia + duracaoMin > _limiteDiarioMin) {
      throw const ErroValidacao(
        'Limite diário excedido: cada usuário pode agendar no máximo 2 horas por dia.',
        codigo: 'LIMITE_DIARIO_EXCEDIDO',
      );
    }

    final existeConflito = await _agendamentoRepositorio
        .existeConflitoDeHorario(
          quadraId,
          dataInicio,
          dataFim,
          ignorarAgendamentoId: ignorarAgendamentoId,
        );

    if (existeConflito) {
      throw const Conflito(
        'HORARIO_INDISPONIVEL',
        'Já existe um agendamento para esta quadra neste horário.',
      );
    }
  }

  Future<void> cancelarAgendamento({
    required int agendamentoId,
    required int usuarioId,
    required bool isCliente,
  }) async {
    final existente = await _agendamentoRepositorio.buscarPorId(agendamentoId);

    if (existente == null || existente.status == StatusAgendamento.cancelado) {
      throw const NaoEncontrado(
        'Agendamento não encontrado.',
        'AGENDAMENTO_NAO_ENCONTRADO',
      );
    }

    if (isCliente && existente.clienteId != usuarioId) {
      throw const ErroValidacao(
        'Você não tem permissão para cancelar este agendamento.',
        codigo: 'SEM_PERMISSAO',
      );
    }

    await _agendamentoRepositorio.cancelar(agendamentoId);
  }

  Future<void> cancelarAgendamentoConvidado({
    required int agendamentoId,
    required String convidadoToken,
  }) async {
    final existente = await _agendamentoRepositorio.buscarPorId(agendamentoId);

    if (existente == null || existente.status == StatusAgendamento.cancelado) {
      throw const NaoEncontrado(
        'Agendamento não encontrado.',
        'AGENDAMENTO_NAO_ENCONTRADO',
      );
    }

    if (!existente.isConvidado || existente.convidadoToken != convidadoToken) {
      throw const SemPermissao(
        'Você não tem permissão para cancelar este agendamento.',
      );
    }

    await _agendamentoRepositorio.cancelar(agendamentoId);
  }

  Future<List<Agendamento>> listarAgendamentos({
    int? clienteId,
    String? convidadoToken,
    String? escopo,
    String? busca,
  }) async {
    final todos = await _agendamentoRepositorio.listarTodos(
      clienteId: clienteId,
      convidadoToken: convidadoToken,
    );

    final agora = DateTime.now();
    final inicioHoje = DateTime(agora.year, agora.month, agora.day);
    final fimHoje = DateTime(agora.year, agora.month, agora.day, 23, 59, 59);

    var filtrados = todos.where((a) {
      final local = a.dataInicio.toLocal();

      switch (escopo) {
        case 'historico':
          return local.isBefore(inicioHoje);
        case 'futuros':
          return !local.isBefore(inicioHoje);
        case 'hoje':
          return !local.isBefore(inicioHoje) && !local.isAfter(fimHoje);
        default:
          return true;
      }
    }).toList();

    if (escopo == 'historico') {
      filtrados.sort((a, b) => b.dataInicio.compareTo(a.dataInicio));
    }

    if (busca != null && busca.trim().isNotEmpty) {
      final termo = busca.trim().toLowerCase();

      filtrados = filtrados.where((a) {
        final local = a.dataInicio.toLocal();

        final dataBr =
            '${local.day.toString().padLeft(2, '0')}/'
            '${local.month.toString().padLeft(2, '0')}/'
            '${local.year}';

        final quadra = (a.quadraNome ?? '').toLowerCase();
        final cliente = (a.clienteNome ?? '').toLowerCase();

        return quadra.contains(termo) ||
            cliente.contains(termo) ||
            dataBr.contains(termo);
      }).toList();
    }

    return filtrados;
  }

  Future<List<DateTime>> buscarHorariosLivres(
    int quadraId,
    DateTime dataAlvo, {
    int? ignorarAgendamentoId,
  }) async {
    final quadra = await _quadraRepositorio.buscarPorId(quadraId);

    if (quadra == null) {
      throw const NaoEncontrado(
        'Quadra não encontrada.',
        'QUADRA_NAO_ENCONTRADA',
      );
    }

    final horariosDoDia = quadra.horarios
        .where((h) => h.diaSemana == dataAlvo.weekday)
        .toList();

    if (horariosDoDia.isEmpty) return [];

    final inicioDoDia = DateTime(dataAlvo.year, dataAlvo.month, dataAlvo.day);

    final fimDoDia = DateTime(
      dataAlvo.year,
      dataAlvo.month,
      dataAlvo.day,
      23,
      59,
      59,
    );

    final agendamentosDoDia =
        (await _agendamentoRepositorio.buscarPorQuadraEData(
          quadraId,
          inicioDoDia,
          fimDoDia,
        )).where((a) => a.id != ignorarAgendamentoId).toList();

    final slotsLivres = <DateTime>[];
    final agora = DateTime.now();

    for (final horario in horariosDoDia) {
      var slotAtual = DateTime(
        dataAlvo.year,
        dataAlvo.month,
        dataAlvo.day,
        horario.inicio.hora,
        horario.inicio.minuto,
      );

      final fechamento = DateTime(
        dataAlvo.year,
        dataAlvo.month,
        dataAlvo.day,
        horario.fim.hora,
        horario.fim.minuto,
      );

      while (slotAtual.isBefore(fechamento)) {
        final fimDoSlot = slotAtual.add(
          const Duration(minutes: _duracaoDoHorarioMin),
        );

        if (fimDoSlot.isAfter(fechamento)) break;

        final ocupado = agendamentosDoDia.any((agendamento) {
          final agInicio = agendamento.dataInicio.toLocal();
          final agFim = agendamento.dataFim.toLocal();

          return slotAtual.isBefore(agFim) && fimDoSlot.isAfter(agInicio);
        });

        if (!ocupado && slotAtual.isAfter(agora)) {
          slotsLivres.add(slotAtual);
        }

        slotAtual = fimDoSlot;
      }
    }

    slotsLivres.sort((a, b) => a.compareTo(b));

    return slotsLivres;
  }

  Future<DadosRelatorio> gerarRelatorios({
    DateTime? inicio,
    DateTime? fim,
  }) async {
    final todos = await _agendamentoRepositorio.listarTodos();

    final filtrados = todos.where((a) {
      final local = a.dataInicio.toLocal();

      if (inicio != null && local.isBefore(inicio)) return false;
      if (fim != null && local.isAfter(fim)) return false;

      return true;
    }).toList();

    final contagemQuadras = <String, int>{};
    final contagemClientes = <String, int>{};

    final contagemDias = <String, int>{
      'Seg': 0,
      'Ter': 0,
      'Qua': 0,
      'Qui': 0,
      'Sex': 0,
      'Sáb': 0,
      'Dom': 0,
    };

    const nomesDias = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];

    for (final ag in filtrados) {
      final nomeQuadra = ag.quadraNome ?? 'Quadra #${ag.quadraId}';

      contagemQuadras[nomeQuadra] = (contagemQuadras[nomeQuadra] ?? 0) + 1;

      final nomeCliente =
          ag.clienteNome ??
          ag.convidadoNome ??
          (ag.clienteId != null ? 'Cliente #${ag.clienteId}' : 'Convidado');

      contagemClientes[nomeCliente] = (contagemClientes[nomeCliente] ?? 0) + 1;

      final diaIndex = ag.dataInicio.toLocal().weekday - 1;

      if (diaIndex >= 0 && diaIndex < nomesDias.length) {
        final chaveDia = nomesDias[diaIndex];

        contagemDias[chaveDia] = (contagemDias[chaveDia] ?? 0) + 1;
      }
    }

    final topQuadras = contagemQuadras.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final topClientes = contagemClientes.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return {
      'quadrasUsadas': {for (final e in topQuadras.take(5)) e.key: e.value},
      'clientesFrequentes': {
        for (final e in topClientes.take(5)) e.key: e.value,
      },
      'diasMovimentados': contagemDias,
    };
  }
}