import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:gestao_escolar_app/app/app.dart';
import 'package:gestao_escolar_app/config/api_config.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    Get.testMode = true;
    ApiConfig.demo = true;
  });

  tearDown(Get.reset);

  testWidgets('login → início → confirmar presença', (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const GestaoEscolarApp());
    await tester.pumpAndSettle();

    // Login
    expect(find.text('Entre com a sua conta institucional'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).last, '1234');
    await tester.tap(find.text('Entrar'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    // Início
    expect(find.text('Olá, Maria!'), findsOneWidget);
    expect(find.text('6 professores em aula · 6 por confirmar'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Paulo Varela'), 200);
    expect(find.text('Nelson Lopes'), findsOneWidget);

    // Aulas a decorrer
    await tester.scrollUntilVisible(find.text('Confirmar presenças'), -200);
    await tester.tap(find.text('Confirmar presenças'));
    await tester.pumpAndSettle();
    expect(find.text('Aulas a decorrer'), findsOneWidget);
    expect(find.text('Ana Semedo'), findsOneWidget);

    expect(find.text('Presente'), findsNothing);
    await tester.tap(find.text('Marcar falta').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Doença'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Falta registada · Ana Semedo'), findsOneWidget);
    expect(find.text('Falta · Doença'), findsOneWidget);
    expect(find.text('5'), findsWidgets); // contador "Por confirmar"

    // Fecha a snackbar e volta ao início: o contador atualizou.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Início'));
    await tester.pumpAndSettle();
    expect(find.text('6 professores em aula · 5 por confirmar'), findsOneWidget);
  });
}
