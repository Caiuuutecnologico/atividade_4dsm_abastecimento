# Abastece

Aplicativo Flutter para cadastrar um veículo, registrar abastecimentos e acompanhar os gastos, o consumo médio (km/L) e o custo por quilômetro (R$/km). Os registros ficam salvos no dispositivo e permanecem disponíveis ao reabrir o app.

## Executar

1. Instale o Flutter compatível com a versão do SDK indicada em `pubspec.yaml`.
2. Na raiz do projeto, execute `flutter pub get`.
3. Inicie um emulador ou conecte um dispositivo e execute `flutter run`.

O cadastro de marca e modelo consulta a BrasilAPI, portanto essa etapa exige conexão com a internet. O restante dos dados é armazenado localmente.

## API e bibliotecas

- [BrasilAPI – FIPE](https://brasilapi.com.br/docs#tag/FIPE): consulta de marcas e modelos de carros.
- `http`: chamadas HTTP para a BrasilAPI.
- `shared_preferences`: persistência local do veículo e abastecimentos em JSON.
- `fl_chart`: gráficos de evolução do consumo e custo por quilômetro.

## Funcionalidades

- Cadastro de um veículo (marca, modelo, ano e cilindrada), com marca e modelo vindos da BrasilAPI.
- Exclusão do veículo mediante confirmação, removendo junto os abastecimentos.
- Registro do combustível, preço por litro, hodômetro, litros e data/hora.
- Cálculo do total por abastecimento, consumo km/L e custo R$/km a partir do segundo registro.
- Dashboard com histórico e gráficos dos indicadores.

## Capturas de tela

Adicione nesta seção capturas das telas de cadastro do veículo, dashboard e registro de abastecimento antes da entrega.
