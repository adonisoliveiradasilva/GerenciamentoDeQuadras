import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gerenciamento_de_quadras/core/models/quadra_model.dart';
import 'package:gerenciamento_de_quadras/features/auth/login_page.dart';
import 'package:gerenciamento_de_quadras/features/guest/agendamentos/guest_agendamento_form_controller.dart';
import 'package:gerenciamento_de_quadras/features/guest/agendamentos/guest_contato_page.dart';
import 'package:gerenciamento_de_quadras/features/guest/layout/guest_layout.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('LoginPage exibe opcao Agendar como convidado e abre GuestLayout', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));

    expect(find.text('Agendar como convidado'), findsOneWidget);

    await tester.ensureVisible(find.text('Agendar como convidado'));
    await tester.tap(find.text('Agendar como convidado'));
    await tester.pumpAndSettle();

    expect(find.byType(GuestLayout), findsOneWidget);
    expect(find.text('Novo agendamento'), findsWidgets);
    expect(find.text('Meus agendamentos'), findsOneWidget);
  });

  testWidgets(
    'GuestContatoPage exibe instrucao de nome completo e telefone para contato',
    (WidgetTester tester) async {
      final rascunho = GuestAgendamentoRascunho(
        quadra: const QuadraModel(
          id: 1,
          nome: 'Quadra Principal',
          localizacao: 'Bloco A',
          duracaoSessaoMin: 60,
          horarios: [],
        ),
        dataInicio: DateTime(2026, 12, 10, 14, 0),
        dataFim: DateTime(2026, 12, 10, 15, 0),
        quantidadeSecoes: 1,
      );

      await tester.pumpWidget(
        MaterialApp(home: GuestContatoPage(rascunho: rascunho)),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Preencha o nome completo e telefone para contato'),
        findsOneWidget,
      );
      expect(find.text('Nome completo'), findsOneWidget);
      expect(find.text('Telefone para contato'), findsOneWidget);
      expect(find.text('Concluir agendamento'), findsOneWidget);
      expect(find.text('Quadra Principal'), findsOneWidget);
    },
  );
}
