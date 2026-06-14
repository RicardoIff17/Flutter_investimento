// =============================================================================
// SIMULADOR DE INVESTIMENTOS E DIVIDENDOS
// Disciplina: Tópicos Avançados I
//
// Dependência — adicione ao pubspec.yaml:
//   shared_preferences: ^2.5.5
//
// Estrutura de arquivos:
//   lib/
//   ├── main.dart
//   ├── models/ativo.dart
//   └── screens/
//       ├── tela_principal.dart
//       ├── tela_carteira.dart
//       └── tela_simulador.dart
// =============================================================================

import 'package:flutter/material.dart';
import 'screens/tela_principal.dart';

void main() => runApp(const App());

/// REQUISITO CUMPRIDO: STATELESSWIDGET — App é um StatelessWidget
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Simulador de Investimentos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        appBarTheme: const AppBarTheme(backgroundColor: Colors.blue),
      ),
      home: const TelaPrincipal(),
    );
  }
}
