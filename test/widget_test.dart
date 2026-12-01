import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:atividade_4dsm_abastecimento/main.dart';

void main() {
  testWidgets('shows vehicle registration when no vehicle is saved', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const FuelApp());
    await tester.pumpAndSettle();

    expect(find.text('Abastece'), findsOneWidget);
    expect(find.text('Comece cadastrando seu veículo'), findsOneWidget);
    expect(find.text('Cadastrar veículo'), findsOneWidget);
  });
}
