import 'package:flutter/material.dart';

import '../../../core/models/quadra_model.dart';
import '../../../core/services/guest_agendamentos_service.dart';

class GuestAgendamentoRascunho {
  final QuadraModel quadra;
  final DateTime dataInicio;
  final DateTime dataFim;
  final int quantidadeSecoes;

  const GuestAgendamentoRascunho({
    required this.quadra,
    required this.dataInicio,
    required this.dataFim,
    required this.quantidadeSecoes,
  });

  String get dataFormatada {
    final d = dataInicio.day.toString().padLeft(2, '0');
    final m = dataInicio.month.toString().padLeft(2, '0');
    return '$d/$m/${dataInicio.year}';
  }

  String get intervaloHorario {
    String fmt(DateTime dt) =>
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    return '${fmt(dataInicio)} - ${fmt(dataFim)}';
  }
}

class GuestAgendamentoFormController extends ChangeNotifier {
  final GuestAgendamentosService _service = GuestAgendamentosService();

  List<QuadraModel> quadras = [];
  QuadraModel? quadraSelecionada;
  DateTime? dataSelecionada;
  List<DateTime> horariosLivres = [];
  String? horarioSelecionado;
  String? quantidadeSecoes = '1';

  final dataController = TextEditingController();

  bool isLoadingQuadras = false;
  bool isLoadingHorarios = false;
  String? erroQuadras;

  final List<String> opcoesSecoes = ['1', '2', '3', '4'];

  List<String> get quadrasDisponiveis => quadras.map((q) => q.nome).toList();

  String get duracaoDaQuadra {
    if (quadraSelecionada == null) return '';
    return '${quadraSelecionada!.duracaoSessaoMin} min';
  }

  List<String> get horariosDisponiveisFormatados =>
      horariosLivres.map(_formatarHora).toList();

  String _formatarHora(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  GuestAgendamentoRascunho? get rascunhoAtual {
    if (quadraSelecionada == null ||
        dataSelecionada == null ||
        horarioSelecionado == null ||
        quantidadeSecoes == null) {
      return null;
    }

    final partesHora = horarioSelecionado!.split(':');
    final hora = int.parse(partesHora[0]);
    final minuto = int.parse(partesHora[1]);

    final dataInicio = DateTime(
      dataSelecionada!.year,
      dataSelecionada!.month,
      dataSelecionada!.day,
      hora,
      minuto,
    );

    final secoes = int.parse(quantidadeSecoes!);
    final duracaoTotalMin = quadraSelecionada!.duracaoSessaoMin * secoes;
    final dataFim = dataInicio.add(Duration(minutes: duracaoTotalMin));

    return GuestAgendamentoRascunho(
      quadra: quadraSelecionada!,
      dataInicio: dataInicio,
      dataFim: dataFim,
      quantidadeSecoes: secoes,
    );
  }

  Future<void> inicializar() async {
    isLoadingQuadras = true;
    erroQuadras = null;
    notifyListeners();

    try {
      final pagina = await _service.listarQuadras(pagina: 1, tamanho: 100);
      quadras = pagina.itens;
    } catch (e) {
      erroQuadras = e.toString().replaceAll('Exception: ', '');
      quadras = [];
    } finally {
      isLoadingQuadras = false;
      notifyListeners();
    }
  }

  Future<void> alterarQuadra(String? nomeQuadra) async {
    if (nomeQuadra == null) return;
    quadraSelecionada = quadras.where((q) => q.nome == nomeQuadra).firstOrNull;
    horarioSelecionado = null;
    horariosLivres = [];
    notifyListeners();

    if (quadraSelecionada != null && dataSelecionada != null) {
      await _carregarHorariosLivres();
    }
  }

  void alterarSecoes(String? nova) {
    quantidadeSecoes = nova;
    notifyListeners();
  }

  void alterarHorario(String? novo) {
    horarioSelecionado = novo;
    notifyListeners();
  }

  Future<void> selecionarData(BuildContext context) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: dataSelecionada != null && !dataSelecionada!.isBefore(today)
          ? dataSelecionada!
          : today,
      firstDate: today,
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      dataSelecionada = picked;
      final dia = picked.day.toString().padLeft(2, '0');
      final mes = picked.month.toString().padLeft(2, '0');
      dataController.text = '$dia/$mes/${picked.year}';
      horarioSelecionado = null;
      horariosLivres = [];
      notifyListeners();

      if (quadraSelecionada != null) {
        await _carregarHorariosLivres();
      }
    }
  }

  Future<void> _carregarHorariosLivres() async {
    if (quadraSelecionada == null || dataSelecionada == null) return;

    isLoadingHorarios = true;
    notifyListeners();

    try {
      horariosLivres = await _service.buscarHorariosLivres(
        quadraId: quadraSelecionada!.id,
        data: dataSelecionada!,
      );
    } catch (_) {
      horariosLivres = [];
    } finally {
      isLoadingHorarios = false;
      notifyListeners();
    }
  }

  String? validarCampos() {
    if (quadraSelecionada == null) return 'Selecione uma quadra.';
    if (dataSelecionada == null) return 'Selecione o dia do agendamento.';
    if (horarioSelecionado == null) return 'Selecione o horário de início.';
    if (quantidadeSecoes == null) return 'Selecione a quantidade de seções.';
    return null;
  }

  void limparFormulario() {
    quadraSelecionada = null;
    dataSelecionada = null;
    dataController.clear();
    horariosLivres = [];
    horarioSelecionado = null;
    quantidadeSecoes = '1';
    notifyListeners();
  }

  @override
  void dispose() {
    dataController.dispose();
    super.dispose();
  }
}
