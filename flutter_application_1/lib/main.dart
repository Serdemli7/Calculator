import 'package:flutter/material.dart';
import 'dart:math';
import 'package:math_expressions/math_expressions.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  String input = "";
  String result = "0";

  void onButtonPressed(String value) {
    setState(() {
      if (value == "C") {
        input = "";
        result = "0";
      } else if (value == "=") {
        calculate();
      } else if (value == "⌫") {
        if (input.isNotEmpty) {
          input = input.substring(0, input.length - 1);
        }
      } else {
        // Eğer sonuç ekranında bir değer varken yeni sayıya basılırsa ekranı temizle
        if (input == "" && result != "0" && !"+-×÷^".contains(value)) {
          result = "0";
        }
        input += value;
      }
    });
  }

void calculate() {
  if (input.isEmpty) return;

  try {
    String exp = input;

    // 1. Operatörler
    exp = exp.replaceAll("×", "*");
    exp = exp.replaceAll("÷", "/");

    // 2. Parantez Dengeleme (Eksik parantez Error sebebidir)
    int openBrackets = "(".allMatches(exp).length;
    int closeBrackets = ")".allMatches(exp).length;
    while (openBrackets > closeBrackets) {
      exp += ")";
      closeBrackets++;
    }

    // 3. SİN-COS-TAN (Bozmadığımız Kısım)
    const double degToRad = pi / 180.0;
    exp = exp.replaceAllMapped(RegExp(r'(sin|cos|tan)\(([^)]+)\)'), (Match m) {
      return "${m.group(1)}((${m.group(2)}) * $degToRad)";
    });

    // 4. LOG İÇİN KESİN ÇÖZÜM
    // Kullanıcı 'log(100)' yazdıysa bunu kütüphanenin anlayacağı '(ln(100)/ln(10))' formatına çeviriyoruz.
    // Bazı sürümlerde log() yerine ln() kullanmak daha stabildir.
    exp = exp.replaceAllMapped(RegExp(r'log\(([^)]+)\)'), (Match m) {
      // m.group(1) parantez içini alır.
      return "(ln(${m.group(1)}) / ln(10))"; 
    });

    // 5. SQRT
    exp = exp.replaceAllMapped(RegExp(r'sqrt\(([^)]+)\)'), (Match m) {
      return "sqrt(${m.group(1)})";
    });

    Parser p = Parser();
    Expression expression = p.parse(exp);
    ContextModel cm = ContextModel();
    
    // Değişkenleri bağla
    cm.bindVariable(Variable('pi'), Number(pi));
    cm.bindVariable(Variable('e'), Number(e));

    double res = expression.evaluate(EvaluationType.REAL, cm);

    setState(() {
      // 1. Çok büyük değerleri (tan 90 gibi) yakala
      // 1e15'ten büyük bir sonuç muhtemelen tanımsız bir trigonometrik değerdir.
      if (res.abs() > 1e15) {
        result = "Tanımsız"; 
      } 
      // 2. Normal sonuçları formatla
      else {
        // Çok küçük (sıfıra yakın) hataları temizle
        if (res.abs() < 1e-12) res = 0;
        
        // Tam sayı mı kontrol et
        if (res % 1 == 0) {
          result = res.toInt().toString();
        } else {
          // Gereksiz sıfırları temizleyen format
          result = res.toStringAsFixed(8).replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
        }
      }
      input = ""; // Girişi temizle
    });
  } catch (e) {
    setState(() {
      result = "Error";
      print("Hata Detayı: $e"); // Konsoldan hatayı mutlaka kontrol et
    });
  }
}

  Widget buildButton(String text, Color color) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 20),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onPressed: () => onButtonPressed(text),
          child: Text(text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        children: [
          // Ekran Alanı
          Expanded(
            child: Container(
              alignment: Alignment.bottomRight,
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(input, style: const TextStyle(fontSize: 24, color: Colors.white70)),
                  const SizedBox(height: 10),
                  Text(result, style: const TextStyle(fontSize: 48, color: Colors.white, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
          // Butonlar Alanı
          Column(
            children: [
              Row(children: [
                buildButton("sin(", Colors.blueGrey.shade800),
                buildButton("cos(", Colors.blueGrey.shade800),
                buildButton("tan(", Colors.blueGrey.shade800),
                buildButton("log(", Colors.blueGrey.shade800),
              ]),
              Row(children: [
                buildButton("sqrt(", Colors.blueGrey.shade800),
                buildButton("^", Colors.blueGrey.shade800),
                buildButton("(", Colors.blueGrey.shade800),
                buildButton(")", Colors.blueGrey.shade800),
              ]),
              Row(children: [
                buildButton("7", Colors.grey.shade900),
                buildButton("8", Colors.grey.shade900),
                buildButton("9", Colors.grey.shade900),
                buildButton("÷", Colors.orange),
              ]),
              Row(children: [
                buildButton("4", Colors.grey.shade900),
                buildButton("5", Colors.grey.shade900),
                buildButton("6", Colors.grey.shade900),
                buildButton("×", Colors.orange),
              ]),
              Row(children: [
                buildButton("1", Colors.grey.shade900),
                buildButton("2", Colors.grey.shade900),
                buildButton("3", Colors.grey.shade900),
                buildButton("-", Colors.orange),
              ]),
              Row(children: [
                buildButton("0", Colors.grey.shade900),
                buildButton(".", Colors.grey.shade900),
                buildButton("⌫", Colors.redAccent),
                buildButton("+", Colors.orange),
              ]),
              Row(children: [
                buildButton("C", Colors.red),
                buildButton("=", Colors.green),
              ]),
            ],
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}