# Abastece

Aplicativo Flutter para cadastrar um veículo, registrar abastecimentos e acompanhar gastos, consumo médio (km/L) e custo por quilômetro (R$/km). Os dados são salvos no dispositivo e permanecem disponíveis ao reabrir o aplicativo.

## Executar

1. Instale uma versão do Flutter compatível com o SDK indicado em `pubspec.yaml`.
2. Na raiz do projeto, execute `flutter pub get`.
3. Inicie um emulador ou conecte um dispositivo e execute `flutter run`.

O cadastro de marca e modelo consulta a BrasilAPI e exige conexão com a internet. Os demais dados são armazenados localmente.

## API e bibliotecas

- [BrasilAPI – FIPE](https://brasilapi.com.br/docs#tag/FIPE): consulta de marcas e modelos de carros.
- `http`: chamadas HTTP para a BrasilAPI.
- `shared_preferences`: persistência local do veículo e dos abastecimentos em JSON.
- `fl_chart`: gráficos de evolução do consumo e do custo por quilômetro.

## Funcionalidades

- Cadastro de veículo (marca, modelo, ano e cilindrada), com marca e modelo consultados na BrasilAPI.
- Exclusão do veículo mediante confirmação, removendo também os abastecimentos associados.
- Registro de combustível, preço por litro, hodômetro, litros abastecidos e data/hora.
- Cálculo do total de cada abastecimento, do consumo em km/L e do custo em R$/km a partir do segundo registro.
- Dashboard com histórico e gráficos dos indicadores.

## Capturas de tela

### 1. Tela inicial

![Tela inicial do aplicativo](docs/imagem1_tela_inicial.png)

### 2. Cadastro de veículo

![Formulário de cadastro de veículo](docs/imagem2_cadastro_veiculo.png)

### 3. Cadastro de abastecimento

![Formulário de cadastro de abastecimento](docs/imagem3_cadastro_abastecimento.png)

### 4. Exclusão de veículo

![Confirmação para excluir um veículo e seus abastecimentos](docs/imagem4_exclusao_veiculo.png)

### 5. Consulta de veículo e abastecimento

![Dashboard com os dados do veículo e o histórico de abastecimentos](docs/imagem5_consultar_veiculos_abastecimento.png)
