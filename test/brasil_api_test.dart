import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:atividade_4dsm_abastecimento/main.dart';

void main() {
  test('models request uses the BrasilAPI FIPE vehicles route and parses the list', () async {
    final client = MockClient((request) async {
      expect(request.url.toString(),
          'https://brasilapi.com.br/api/fipe/veiculos/v1/carros/59');
      return http.Response('[{"modelo":"AMAROK","valor":"5585"}]', 200);
    });

    final result = await BrasilApi.models('59', client: client);

    expect(result, [
      {'modelo': 'AMAROK', 'valor': '5585'},
    ]);
  });

  test('brands response provides a value used as the maker code', () async {
    final client = MockClient((request) async {
      expect(request.url.toString(),
          'https://brasilapi.com.br/api/fipe/marcas/v1/carros');
      return http.Response('[{"nome":"Volkswagen","valor":"59"}]', 200);
    });

    final result = await BrasilApi.brands(client: client);

    expect(result.single, {'nome': 'Volkswagen', 'valor': '59'});
  });

  test('models error includes the HTTP status and API response', () async {
    final client = MockClient((_) async => http.Response('{"message":"Unavailable"}', 503));

    await expectLater(
      BrasilApi.models('59', client: client),
      throwsA(isA<Exception>().having(
        (error) => error.toString(),
        'message',
        allOf(contains('HTTP 503'), contains('Unavailable')),
      )),
    );
  });
}
