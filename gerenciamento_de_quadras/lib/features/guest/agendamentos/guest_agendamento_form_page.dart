import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../core/widgets/atoms/custom_toast.dart';
import '../../../core/widgets/atoms/form_dropdown.dart';
import '../../../core/widgets/atoms/form_input.dart';
import '../../../core/widgets/atoms/primary_button.dart';
import '../widgets/guest_mode_bar.dart';
import 'guest_agendamento_form_controller.dart';
import 'guest_contato_page.dart';

class GuestAgendamentoFormPage extends StatefulWidget {
  final VoidCallback onAgendamentoCriado;
  final VoidCallback onVerMeusAgendamentos;

  const GuestAgendamentoFormPage({
    super.key,
    required this.onAgendamentoCriado,
    required this.onVerMeusAgendamentos,
  });

  @override
  State<GuestAgendamentoFormPage> createState() =>
      _GuestAgendamentoFormPageState();
}

class _GuestAgendamentoFormPageState extends State<GuestAgendamentoFormPage> {
  final GuestAgendamentoFormController _controller =
      GuestAgendamentoFormController();

  @override
  void initState() {
    super.initState();
    _controller.inicializar();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _avancarParaContato() async {
    final erro = _controller.validarCampos();
    if (erro != null) {
      CustomToast.showWarning(context, erro);
      return;
    }

    final rascunho = _controller.rascunhoAtual;
    if (rascunho == null) return;

    final acao = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => GuestContatoPage(rascunho: rascunho)),
    );

    if (!mounted) return;

    if (acao == 'ver_agendamentos') {
      _controller.limparFormulario();
      widget.onAgendamentoCriado();
      widget.onVerMeusAgendamentos();
    } else if (acao == 'novo_agendamento') {
      _controller.limparFormulario();
      widget.onAgendamentoCriado();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const GuestModeBar(),
            const SizedBox(height: 16),
            const Text(
              'Novo agendamento',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: Color(0xFF0D253F),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Escolha a quadra, data e horário desejados',
              style: TextStyle(color: Colors.blueGrey, fontSize: 14),
            ),
            const SizedBox(height: 28),

            ListenableBuilder(
              listenable: _controller,
              builder: (context, child) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_controller.erroQuadras != null)
                      Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFA65C5C).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                _controller.erroQuadras!,
                                style: const TextStyle(
                                  color: Color(0xFFA65C5C),
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: _controller.inicializar,
                              child: const Text('Tentar novamente'),
                            ),
                          ],
                        ),
                      ),

                    FormDropdown(
                      label: 'Selecionar quadra',
                      hintText: _controller.isLoadingQuadras
                          ? 'Carregando quadras...'
                          : 'Escolha uma quadra',
                      value: _controller.quadraSelecionada?.nome,
                      items: _controller.quadrasDisponiveis,
                      onChanged: _controller.alterarQuadra,
                    ),

                    if (_controller.quadraSelecionada != null)
                      Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(
                            0xFF1E65D0,
                          ).withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: const Color(
                              0xFF1E65D0,
                            ).withValues(alpha: 0.2),
                          ),
                        ),
                        child: Row(
                          children: [
                            const FaIcon(
                              FontAwesomeIcons.circleInfo,
                              color: Color(0xFF1E65D0),
                              size: 16,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Duração de cada seção: ${_controller.duracaoDaQuadra} • ${_controller.quadraSelecionada!.localizacao}',
                                style: const TextStyle(
                                  color: Color(0xFF0D253F),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),

            FormInput(
              label: 'Selecionar dia',
              hintText: 'dd/mm/aaaa',
              controller: _controller.dataController,
              readOnly: true,
              onTap: () => _controller.selecionarData(context),
            ),

            ListenableBuilder(
              listenable: _controller,
              builder: (context, child) {
                final horarios = _controller.horariosDisponiveisFormatados;

                String hintHorario = 'Selecione quadra e dia primeiro';
                if (_controller.isLoadingHorarios) {
                  hintHorario = 'Buscando horários livres...';
                } else if (_controller.quadraSelecionada != null &&
                    _controller.dataSelecionada != null) {
                  hintHorario = horarios.isEmpty
                      ? 'Nenhum horário disponível neste dia'
                      : 'Selecione um horário livre';
                }

                return FormDropdown(
                  label: 'Selecionar horário de início',
                  hintText: hintHorario,
                  value: _controller.horarioSelecionado,
                  items: horarios,
                  onChanged: _controller.alterarHorario,
                );
              },
            ),

            ListenableBuilder(
              listenable: _controller,
              builder: (context, child) {
                return FormDropdown(
                  label: 'Quantidade de seções',
                  hintText: 'Selecione',
                  value: _controller.quantidadeSecoes,
                  items: _controller.opcoesSecoes,
                  onChanged: _controller.alterarSecoes,
                );
              },
            ),

            ListenableBuilder(
              listenable: _controller,
              builder: (context, child) {
                final rascunho = _controller.rascunhoAtual;
                if (rascunho == null) return const SizedBox.shrink();

                return Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(top: 4, bottom: 20),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFF1E65D0).withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 4,
                        height: 36,
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E65D0),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Horário selecionado',
                              style: TextStyle(
                                color: Colors.blueGrey,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${rascunho.dataFormatada} • ${rascunho.intervaloHorario}',
                              style: const TextStyle(
                                color: Color(0xFF0D253F),
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 12),

            PrimaryButton(
              text: 'Criar agendamento',
              icon: const FaIcon(
                FontAwesomeIcons.arrowRight,
                color: Colors.white,
                size: 18,
              ),
              onPressed: _avancarParaContato,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
