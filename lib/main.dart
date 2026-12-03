import 'dart:convert';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const FuelApp());

class FuelApp extends StatelessWidget {
  const FuelApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Abastece',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff087e72)),
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xfff5f7f6),
        ),
        home: const FuelHome(),
      );
}

class Vehicle {
  const Vehicle({required this.brand, required this.model, required this.year, required this.engine});
  final String brand, model, year, engine;
  Map<String, dynamic> toJson() => {'brand': brand, 'model': model, 'year': year, 'engine': engine};
  factory Vehicle.fromJson(Map<String, dynamic> json) => Vehicle(
        brand: json['brand'], model: json['model'], year: json['year'], engine: json['engine']);
}

class Fueling {
  const Fueling({required this.fuel, required this.price, required this.odometer,
    required this.liters, required this.date});
  final String fuel;
  final double price, odometer, liters;
  final DateTime date;
  double get total => price * liters;
  Map<String, dynamic> toJson() => {'fuel': fuel, 'price': price, 'odometer': odometer,
    'liters': liters, 'date': date.toIso8601String()};
  factory Fueling.fromJson(Map<String, dynamic> json) => Fueling(
        fuel: json['fuel'], price: (json['price'] as num).toDouble(),
        odometer: (json['odometer'] as num).toDouble(), liters: (json['liters'] as num).toDouble(),
        date: DateTime.parse(json['date']));
}

class FuelHome extends StatefulWidget {
  const FuelHome({super.key});
  @override
  State<FuelHome> createState() => _FuelHomeState();
}

class _FuelHomeState extends State<FuelHome> {
  Vehicle? vehicle;
  List<Fueling> fuelings = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final vehicleJson = prefs.getString('vehicle');
    final entries = prefs.getString('fuelings');
    if (!mounted) return;
    setState(() {
      vehicle = vehicleJson == null ? null : Vehicle.fromJson(jsonDecode(vehicleJson));
      fuelings = entries == null ? [] : (jsonDecode(entries) as List)
          .map((item) => Fueling.fromJson(item)).toList()
        ..sort((a, b) => a.odometer.compareTo(b.odometer));
      loading = false;
    });
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    if (vehicle == null) {
      await prefs.remove('vehicle');
      await prefs.remove('fuelings');
    } else {
      await prefs.setString('vehicle', jsonEncode(vehicle!.toJson()));
      await prefs.setString('fuelings', jsonEncode(fuelings.map((entry) => entry.toJson()).toList()));
    }
  }

  Future<void> _addVehicle() async {
    final result = await showDialog<Vehicle>(context: context, builder: (_) => const VehicleDialog());
    if (result == null) return;
    setState(() => vehicle = result);
    await _persist();
  }

  Future<void> _addFueling() async {
    final result = await showDialog<Fueling>(context: context, builder: (_) => const FuelingDialog());
    if (result == null) return;
    if (fuelings.isNotEmpty && result.odometer <= fuelings.last.odometer) {
      _message('A quilometragem deve ser maior que a do abastecimento anterior.');
      return;
    }
    setState(() {
      fuelings = [...fuelings, result]..sort((a, b) => a.odometer.compareTo(b.odometer));
    });
    await _persist();
  }

  Future<void> _deleteVehicle() async {
    final confirmed = await showDialog<bool>(context: context, builder: (context) => AlertDialog(
      title: const Text('Excluir veículo?'),
      content: const Text('O veículo e todos os abastecimentos associados serão removidos.'),
      actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Excluir'))],
    ));
    if (confirmed != true) return;
    setState(() { vehicle = null; fuelings = []; });
    await _persist();
  }

  void _message(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    if (loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Abastece', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [if (vehicle != null) IconButton(tooltip: 'Excluir veículo', onPressed: _deleteVehicle,
          icon: const Icon(Icons.delete_outline))]),
      floatingActionButton: vehicle == null ? null : FloatingActionButton.extended(
        onPressed: _addFueling, icon: const Icon(Icons.add), label: const Text('Abastecimento')),
      body: vehicle == null ? _emptyVehicle(theme) : _dashboard(theme),
    );
  }

  Widget _emptyVehicle(ThemeData theme) => Center(child: Padding(padding: const EdgeInsets.all(32),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.directions_car_filled_outlined, size: 76, color: theme.colorScheme.primary),
      const SizedBox(height: 20), const Text('Comece cadastrando seu veículo',
        style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
      const SizedBox(height: 8), const Text('Acompanhe seus gastos e o consumo a cada abastecimento.',
        textAlign: TextAlign.center),
      const SizedBox(height: 24), FilledButton.icon(onPressed: _addVehicle,
        icon: const Icon(Icons.add), label: const Text('Cadastrar veículo')),
    ])));

  Widget _dashboard(ThemeData theme) => ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 100), children: [
    _vehicleCard(theme),
    const SizedBox(height: 20),
    Row(children: [Text('Abastecimentos', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
      const Spacer(), Text('${fuelings.length} registros', style: theme.textTheme.bodySmall)]),
    const SizedBox(height: 10),
    if (fuelings.isEmpty) _card(child: const Padding(padding: EdgeInsets.all(22),
      child: Text('Ainda não há registros. Toque em “Abastecimento” para adicionar o primeiro.')))
    else ...[
      _charts(theme),
      const SizedBox(height: 8),
      ...List.generate(fuelings.length, (index) => _fuelingCard(theme, index)),
    ],
  ]);

  Widget _vehicleCard(ThemeData theme) => _card(child: Row(children: [
    CircleAvatar(radius: 26, backgroundColor: theme.colorScheme.primaryContainer,
      child: Icon(Icons.directions_car, color: theme.colorScheme.primary)),
    const SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('${vehicle!.brand} ${vehicle!.model}', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
      Text('${vehicle!.year} • ${vehicle!.engine} cc'),
    ])),
  ]));

  Widget _charts(ThemeData theme) {
    final consumptions = <FlSpot>[];
    final costs = <FlSpot>[];
    for (var i = 1; i < fuelings.length; i++) {
      final distance = fuelings[i].odometer - fuelings[i - 1].odometer;
      if (distance > 0) {
        consumptions.add(FlSpot(i.toDouble(), fuelings[i].liters > 0 ? distance / fuelings[i].liters : 0));
        costs.add(FlSpot(i.toDouble(), fuelings[i].total / distance));
      }
    }
    return _card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Evolução dos indicadores', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      if (consumptions.isEmpty) const Padding(padding: EdgeInsets.symmetric(vertical: 24),
        child: Text('Adicione mais um abastecimento para visualizar os gráficos.'))
      else ...[
        _chart('Consumo (km/L)', consumptions, theme.colorScheme.primary),
        const SizedBox(height: 18),
        _chart('Custo por distância (R\$/km)', costs, const Color(0xffe58a32)),
      ],
    ]));
  }

  Widget _chart(String title, List<FlSpot> spots, Color color) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
    SizedBox(height: 155, child: LineChart(LineChartData(
      gridData: const FlGridData(show: true, drawVerticalLine: false),
      borderData: FlBorderData(show: false),
      titlesData: const FlTitlesData(
        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 24)),
        leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 36)),
      ),
      lineBarsData: [LineChartBarData(spots: spots, isCurved: true, color: color,
        barWidth: 3, dotData: const FlDotData(show: true), belowBarData: BarAreaData(show: true, color: color.withValues(alpha: .10)))],
    ))),
  ]);

  Widget _fuelingCard(ThemeData theme, int index) {
    final entry = fuelings[index];
    final distance = index == 0 ? null : entry.odometer - fuelings[index - 1].odometer;
    final valid = distance != null && distance > 0;
    return Card(margin: const EdgeInsets.only(bottom: 10), child: Padding(padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Icon(Icons.local_gas_station, color: theme.colorScheme.primary), const SizedBox(width: 8),
          Expanded(child: Text(entry.fuel, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold))),
          Text('R\$ ${entry.total.toStringAsFixed(2)}', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        ]),
        const SizedBox(height: 6),
        Text('${_date(entry.date)} • ${entry.odometer.toStringAsFixed(0)} km'),
        Text('${entry.liters.toStringAsFixed(2)} L × R\$ ${entry.price.toStringAsFixed(2)}/L'),
        if (index == 0) const Padding(padding: EdgeInsets.only(top: 8), child: Text('Abastecimento de referência inicial'))
        else if (valid) Padding(padding: const EdgeInsets.only(top: 8), child: Wrap(spacing: 16, children: [
          Text('${(distance / entry.liters).toStringAsFixed(2)} km/L'),
          Text('R\$ ${(entry.total / distance).toStringAsFixed(2)}/km'),
        ])) else const Padding(padding: EdgeInsets.only(top: 8), child: Text('Quilometragem precisa superar o registro anterior.')),
      ])));
  }

  Widget _card({required Widget child}) => Card(child: Padding(padding: const EdgeInsets.all(16), child: child));
  String _date(DateTime date) => '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
}

class BrasilApi {
  static const _base = 'https://brasilapi.com.br/api/fipe';
  static Future<List<Map<String, dynamic>>> brands({http.Client? client}) async {
    final uri = Uri.parse('$_base/marcas/v1/carros');
    final response = await (client == null ? http.get(uri) : client.get(uri));
    if (response.statusCode != 200) {
      throw Exception('API error HTTP ${response.statusCode}: ${response.body}');
    }
    return (jsonDecode(response.body) as List).cast<Map<String, dynamic>>();
  }
  static Future<List<Map<String, dynamic>>> models(String code, {http.Client? client}) async {
    final uri = Uri.parse('$_base/veiculos/v1/carros/$code');
    final response = await (client == null ? http.get(uri) : client.get(uri));
    if (response.statusCode != 200) {
      throw Exception('API error HTTP ${response.statusCode}: ${response.body}');
    }
    return (jsonDecode(response.body) as List).cast<Map<String, dynamic>>();
  }
}

class VehicleDialog extends StatefulWidget {
  const VehicleDialog({super.key});
  @override
  State<VehicleDialog> createState() => _VehicleDialogState();
}

class _VehicleDialogState extends State<VehicleDialog> {
  final _form = GlobalKey<FormState>();
  final _year = TextEditingController(), _engine = TextEditingController();
  List<Map<String, dynamic>> brands = [], models = [];
  Map<String, dynamic>? brand, model;
  bool loadingBrands = true, loadingModels = false;
  String? error;

  @override
  void initState() { super.initState(); _loadBrands(); }
  Future<void> _loadBrands() async {
    try { final result = await BrasilApi.brands(); if (mounted) setState(() { brands = result; loadingBrands = false; }); }
    catch (e) { if (mounted) setState(() { error = e.toString(); loadingBrands = false; }); }
  }
  Future<void> _selectBrand(Map<String, dynamic>? value) async {
    setState(() { brand = value; model = null; models = []; loadingModels = value != null; error = null; });
    if (value == null) return;
    try { final result = await BrasilApi.models(value['valor'].toString());
      if (mounted) setState(() { models = result; loadingModels = false; }); }
    catch (e) { if (mounted) setState(() { error = e.toString(); loadingModels = false; }); }
  }
  String? _required(String? value) => value == null || value.trim().isEmpty ? 'Campo obrigatório' : null;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Cadastrar veículo'),
    content: SizedBox(width: 440, child: SingleChildScrollView(child: Form(key: _form, child: Column(mainAxisSize: MainAxisSize.min, children: [
      if (loadingBrands) const LinearProgressIndicator()
      else DropdownButtonFormField<Map<String, dynamic>>(
        initialValue: brand, isExpanded: true, decoration: const InputDecoration(labelText: 'Marca'),
        items: brands.map((item) => DropdownMenuItem(value: item, child: Text(item['nome']))).toList(),
        onChanged: _selectBrand, validator: (_) => brand == null ? 'Selecione uma marca' : null),
      const SizedBox(height: 10),
      if (loadingModels) const LinearProgressIndicator()
      else DropdownButtonFormField<Map<String, dynamic>>(
        initialValue: model, isExpanded: true, decoration: const InputDecoration(labelText: 'Modelo'),
        items: models.map((item) => DropdownMenuItem(value: item, child: Text(item['modelo']))).toList(),
        onChanged: models.isEmpty ? null : (value) => setState(() => model = value),
        validator: (_) => model == null ? 'Selecione um modelo' : null),
      TextFormField(controller: _year, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Ano'), validator: _required),
      TextFormField(controller: _engine, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Cilindrada (cc)'), validator: _required),
      if (error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text('$error', style: const TextStyle(color: Colors.red))),
    ])))),
    actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
      FilledButton(onPressed: () {
        if (_form.currentState!.validate()) {
          Navigator.pop(context, Vehicle(brand: brand!['nome'], model: model!['modelo'],
            year: _year.text.trim(), engine: _engine.text.trim()));
        }
      }, child: const Text('Salvar'))],
  );
}

class FuelingDialog extends StatefulWidget {
  const FuelingDialog({super.key});
  @override
  State<FuelingDialog> createState() => _FuelingDialogState();
}

class _FuelingDialogState extends State<FuelingDialog> {
  final _form = GlobalKey<FormState>();
  final _price = TextEditingController(), _odometer = TextEditingController(), _liters = TextEditingController();
  String fuel = 'Gasolina';
  DateTime date = DateTime.now();
  double? _number(String? value) => double.tryParse((value ?? '').replaceAll(',', '.'));
  String? _positive(String? value) { final number = _number(value); return number == null || number <= 0 ? 'Informe um valor maior que zero' : null; }

  Future<void> _pickDate() async {
    final selected = await showDatePicker(context: context, initialDate: date, firstDate: DateTime(2000), lastDate: DateTime.now());
    if (selected == null || !mounted) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(date));
    setState(() => date = DateTime(selected.year, selected.month, selected.day, time?.hour ?? date.hour, time?.minute ?? date.minute));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Novo abastecimento'),
    content: SizedBox(width: 440, child: SingleChildScrollView(child: Form(key: _form, child: Column(mainAxisSize: MainAxisSize.min, children: [
      DropdownButtonFormField<String>(initialValue: fuel, decoration: const InputDecoration(labelText: 'Combustível'),
        items: const ['Etanol', 'Gasolina', 'Diesel'].map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
        onChanged: (value) => setState(() => fuel = value!)),
      TextFormField(controller: _price, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Preço por litro (R\$)'), validator: _positive),
      TextFormField(controller: _odometer, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Quilometragem (km)'), validator: _positive),
      TextFormField(controller: _liters, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Litros abastecidos'), validator: _positive),
      const SizedBox(height: 12), OutlinedButton.icon(onPressed: _pickDate, icon: const Icon(Icons.calendar_month),
        label: Text('${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}  ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}')),
    ])))),
    actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
      FilledButton(onPressed: () {
        if (_form.currentState!.validate()) {
          Navigator.pop(context, Fueling(fuel: fuel, price: _number(_price.text)!,
            odometer: _number(_odometer.text)!, liters: _number(_liters.text)!, date: date));
        }
      }, child: const Text('Salvar'))],
  );
}
