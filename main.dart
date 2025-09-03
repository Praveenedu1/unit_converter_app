import 'package:flutter/material.dart';

void main() {
  runApp(const UnitConverterApp());
}

/// Main Application
class UnitConverterApp extends StatelessWidget {
  const UnitConverterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Unit Converter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const ConverterHome(),
    );
  }
}

/// Home Page
class ConverterHome extends StatefulWidget {
  const ConverterHome({super.key});

  @override
  State<ConverterHome> createState() => _ConverterHomeState();
}

class _ConverterHomeState extends State<ConverterHome> {
  final TextEditingController _controller = TextEditingController();

  // Default units
  String _fromUnit = "meters";
  String _toUnit = "feet";
  String _result = "";

  /// Conversion rates relative to base units (meters for length, kg for weight)
  final Map<String, double> _conversionRates = {
    // Length
    "meters": 1.0,
    "kilometers": 1000.0,
    "centimeters": 0.01,
    "millimeters": 0.001,
    "miles": 1609.34,
    "yards": 0.9144,
    "feet": 0.3048,
    "inches": 0.0254,

    // Weight
    "kilograms": 1.0,
    "grams": 0.001,
    "pounds": 0.453592,
    "ounces": 0.0283495,
  };

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Conversion function
  void _convert() {
    final String inputText = _controller.text.trim();

    if (inputText.isEmpty) {
      setState(() {
        _result = "⚠️ Please enter a value.";
      });
      return;
    }

    final double? input = double.tryParse(inputText);
    if (input == null) {
      setState(() {
        _result = "⚠️ Invalid number entered.";
      });
      return;
    }

    // Validate same category (length ↔ length, weight ↔ weight)
    bool isLength = _isLengthUnit(_fromUnit) && _isLengthUnit(_toUnit);
    bool isWeight = _isWeightUnit(_fromUnit) && _isWeightUnit(_toUnit);

    if (!(isLength || isWeight)) {
      setState(() {
        _result = "❌ Invalid conversion! Length to weight not allowed.";
      });
      return;
    }

    // Convert to base (meters or kg)
    double valueInBase = input * _conversionRates[_fromUnit]!;
    // Convert to target
    double output = valueInBase / _conversionRates[_toUnit]!;

    setState(() {
      // ✅ Natural language style: "100.0 meters are 328.084 feet"
      _result =
      "$input $_fromUnit are ${output.toStringAsFixed(3)} $_toUnit";
    });
  }

  /// Helper: Check if unit is length
  bool _isLengthUnit(String unit) {
    return [
      "meters",
      "kilometers",
      "centimeters",
      "millimeters",
      "miles",
      "yards",
      "feet",
      "inches",
    ].contains(unit);
  }

  /// Helper: Check if unit is weight
  bool _isWeightUnit(String unit) {
    return [
      "kilograms",
      "grams",
      "pounds",
      "ounces",
    ].contains(unit);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Unit Converter")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Enter Value:", style: TextStyle(fontSize: 18)),
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                border: UnderlineInputBorder(),
                hintText: "Enter a number",
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),

            const Text("From Unit:", style: TextStyle(fontSize: 18)),
            DropdownButton<String>(
              value: _fromUnit,
              items: _conversionRates.keys
                  .map((String value) =>
                  DropdownMenuItem(value: value, child: Text(value)))
                  .toList(),
              onChanged: (val) => setState(() => _fromUnit = val!),
            ),
            const SizedBox(height: 20),

            const Text("To Unit:", style: TextStyle(fontSize: 18)),
            DropdownButton<String>(
              value: _toUnit,
              items: _conversionRates.keys
                  .map((String value) =>
                  DropdownMenuItem(value: value, child: Text(value)))
                  .toList(),
              onChanged: (val) => setState(() => _toUnit = val!),
            ),
            const SizedBox(height: 30),

            Center(
              child: ElevatedButton(
                onPressed: _convert,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 32, vertical: 12),
                ),
                child: const Text("Convert"),
              ),
            ),
            const SizedBox(height: 20),

            Center(
              child: Text(
                _result,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
