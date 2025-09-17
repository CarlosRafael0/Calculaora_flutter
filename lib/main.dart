import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculadora Flutter',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const CalculadoraPage(),
    );
  }
}

class CalculadoraPage extends StatefulWidget {
  const CalculadoraPage({super.key});

  @override
  State<CalculadoraPage> createState() => _CalculadoraPageState();
}

class _CalculadoraPageState extends State<CalculadoraPage> {
  String _expressao = '';
  String _resultado = '';

  void _adicionar(String valor) {
    setState(() {
      _expressao += valor;
    });
  }

  void _limpar() {
    setState(() {
      _expressao = '';
      _resultado = '';
    });
  }

  void _calcular() {
    try {
      double resultado = avaliarExpressao(_expressao);
      setState(() {
        _resultado = resultado.toString();
      });
    } catch (e) {
      setState(() {
        _resultado = 'Erro';
      });
    }
  }

  Widget _botao(String texto, {Color? cor, Function()? onPressed}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: cor ?? Colors.grey[200],
            foregroundColor: Colors.black,
            padding: const EdgeInsets.symmetric(vertical: 24),
          ),
          onPressed: onPressed ?? () => _adicionar(texto),
          child: Text(
            texto,
            style: const TextStyle(fontSize: 24),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculadora Flutter'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: Colors.black12,
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _expressao,
                  style: const TextStyle(fontSize: 32),
                ),
                const SizedBox(height: 8),
                Text(
                  _resultado,
                  style: const TextStyle(fontSize: 28, color: Colors.blue),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    _botao('7'),
                    _botao('8'),
                    _botao('9'),
                    _botao('/', cor: Colors.orange),
                  ],
                ),
                Row(
                  children: [
                    _botao('4'),
                    _botao('5'),
                    _botao('6'),
                    _botao('*', cor: Colors.orange),
                  ],
                ),
                Row(
                  children: [
                    _botao('1'),
                    _botao('2'),
                    _botao('3'),
                    _botao('-', cor: Colors.orange),
                  ],
                ),
                Row(
                  children: [
                    _botao('0'),
                    _botao('.', cor: Colors.orange),
                    _botao('C', cor: Colors.red, onPressed: _limpar),
                    _botao('+', cor: Colors.orange),
                  ],
                ),
                Row(
                  children: [
                    _botao('=', cor: Colors.green, onPressed: _calcular),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Função para avaliar expressões simples
double avaliarExpressao(String expr) {
  expr = expr.replaceAll(' ', '');
  final regex = RegExp(r'(\d+(\.\d+)?|[+\-*/])');
  final tokens = regex.allMatches(expr).map((m) => m.group(0)!).toList();

  // Resolve * e /
  for (int i = 0; i < tokens.length; i++) {
    if (tokens[i] == '*' || tokens[i] == '/') {
      double a = double.parse(tokens[i - 1]);
      double b = double.parse(tokens[i + 1]);
      if (tokens[i] == '/' && b == 0) {
        throw Exception('Divisão por zero não é permitida.');
      }
      double res = tokens[i] == '*' ? a * b : a / b;
      tokens.replaceRange(i - 1, i + 2, [res.toString()]);
      i = i - 1;
    }
  }

  // Resolve + e -
  double resultado = double.parse(tokens[0]);
  for (int i = 1; i < tokens.length; i += 2) {
    String op = tokens[i];
    double num = double.parse(tokens[i + 1]);
    if (op == '+') {
      resultado += num;
    } else if (op == '-') {
      resultado -= num;
    }
  }

  return resultado;
}
