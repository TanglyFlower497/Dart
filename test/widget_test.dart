import 'package:finac/main.dart';
import 'package:finac/presentation/viewmodels/finance_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Carrega a HomePage e navega entre abas', (tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => FinanceViewModel()),
        ],
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Finanças na Palma da Mão'), findsOneWidget);
    expect(find.text('Módulos Educacionais'), findsOneWidget);

    await tester.tap(find.text('Desafios'));
    await tester.pumpAndSettle();
    expect(find.text('Desafios Gamificados'), findsOneWidget);

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    expect(find.text('Perfil do Investidor'), findsOneWidget);
  });
}