import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

import '../../../core/services/guest_agendamentos_service.dart';
import '../../../core/widgets/atoms/custom_toast.dart';
import '../../../core/widgets/atoms/form_input.dart';
import '../../../core/widgets/atoms/primary_button.dart';
import 'guest_agendamento_concluido_page.dart';
import 'guest_agendamento_form_controller.dart';

class GuestContatoPage extends StatefulWidget {
  final GuestAgendamentoRascunho rascunho;

  const GuestContatoPage({super.key, required this.rascunho});

  @override
  State<GuestContatoPage> createState() => _GuestContatoPageState();
}

class _GuestContatoPageState extends State<GuestContatoPage> {
  final _service = GuestAgendamentosService();
  final _nomeController = TextEditingController();
  final _telefoneController = TextEditingController();

  final _telefoneMask = MaskTextInputFormatter(
    mask: '(##) #####-####',
    filter: {'#': RegExp(r'[0-9]')},
  );

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _carregarDadosSalvos();
  }

  Future<void> _carregarDadosSalvos() async {
    final salvos = await _service.obterDadosSalvosConvidado();
    if (!mounted) return;
    if (salvos.nome != null && salvos.nome!.isNotEmpty) {
      _nomeController.text = salvos.nome!;
    }
    if (salvos.telefone != null && salvos.telefone!.isNotEmpty) {
      _telefoneController.text = _telefoneMask.maskText(salvos.telefone!);
    }
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _telefoneController.dispose();
    super.dispose();
  }

  Future<void> _concluirAgendamento() async {
    final nome = _nomeController.text.trim();
    if (nome.length < 2) {
      CustomToast.showWarning(
        context,
        'Preencha seu nome completo para continuar.',
      );
      return;
    }

    final telefoneDigitos = _telefoneController.text.replaceAll(
      RegExp(r'\D'),
      '',
    );
    if (telefoneDigitos.length < 10 || telefoneDigitos.length > 11) {
      CustomToast.showWarning(
        context,
        'Informe um telefone válido com DDD para contato.',
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final agendamento = await _service.criarAgendamento(
        quadraId: widget.rascunho.quadra.id,
        dataInicio: widget.rascunho.dataInicio,
        dataFim: widget.rascunho.dataFim,
        nome: nome,
        telefone: telefoneDigitos,
      );

      if (!mounted) return;

      final acao = await Navigator.push<String>(
        context,
        MaterialPageRoute(
          builder: (_) =>
              GuestAgendamentoConcluidoPage(agendamento: agendamento),
        ),
      );

      if (!mounted) return;
      Navigator.pop(context, acao ?? 'ver_agendamentos');
    } catch (e) {
      if (!mounted) return;
      CustomToast.showError(context, e.toString().replaceAll('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final rascunho = widget.rascunho;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF0D253F)),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E65D0).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Etapa 2 de 2',
                  style: TextStyle(
                    color: Color(0xFF1E65D0),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Seus dados',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: Color(0xFF0D253F),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Preencha o nome completo e telefone para contato',
              style: TextStyle(color: Colors.blueGrey, fontSize: 14),
            ),
            const SizedBox(height: 24),

            // Resumo do horário selecionado
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: const Color(0xFF1E65D0).withValues(alpha: 0.18),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E65D0).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: FaIcon(
                        FontAwesomeIcons.calendarCheck,
                        color: Color(0xFF1E65D0),
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          rascunho.quadra.nome,
                          style: const TextStyle(
                            color: Color(0xFF0D253F),
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${rascunho.dataFormatada} • ${rascunho.intervaloHorario}',
                          style: const TextStyle(
                            color: Colors.blueGrey,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            FormInput(
              label: 'Nome completo',
              hintText: 'Digite seu nome completo',
              controller: _nomeController,
              keyboardType: TextInputType.name,
            ),

            FormInput(
              label: 'Telefone para contato',
              hintText: '(00) 00000-0000',
              controller: _telefoneController,
              keyboardType: TextInputType.phone,
              inputFormatters: [_telefoneMask],
            ),

            Container(
              margin: const EdgeInsets.only(top: 4, bottom: 28),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1E65D0).withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: const Color(0xFF1E65D0).withValues(alpha: 0.16),
                ),
              ),
              child: const Row(
                children: [
                  FaIcon(
                    FontAwesomeIcons.circleInfo,
                    color: Color(0xFF1E65D0),
                    size: 16,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Usaremos seu nome e telefone apenas para identificar e confirmar sua reserva na quadra.',
                      style: TextStyle(
                        color: Color(0xFF0D253F),
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            PrimaryButton(
              text: 'Concluir agendamento',
              icon: const FaIcon(
                FontAwesomeIcons.circleCheck,
                color: Colors.white,
                size: 18,
              ),
              isLoading: _isLoading,
              onPressed: _concluirAgendamento,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
