// =============================================================================
// TELA PRINCIPAL
// Gerencia o BottomNavigationBar e a lista global de ativos.
// Conecta TelaCarteira e TelaSimulador repassando dados via callbacks.
// =============================================================================

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; /// REQUISITO CUMPRIDO: PERSISTÊNCIA — shared_preferences importado

import '../models/ativo.dart';
import 'tela_carteira.dart';
import 'tela_simulador.dart';

/// REQUISITO CUMPRIDO: STATEFULWIDGET — TelaPrincipal controla qual aba está ativa
class TelaPrincipal extends StatefulWidget {
  const TelaPrincipal({super.key});

  @override
  State<TelaPrincipal> createState() => _TelaPrincipalState();
}

class _TelaPrincipalState extends State<TelaPrincipal> {
  var paginaAtual = 0;
  final List<Ativo> ativos = [];
  bool carregou = false;

  @override
  void initState() {
    super.initState();
    carregarAtivos();
  }

  /// REQUISITO CUMPRIDO: PERSISTÊNCIA — lê a lista salva no dispositivo ao iniciar
  Future<void> carregarAtivos() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? dados = prefs.getStringList('ativos');
    setState(() {
      if (dados != null) {
        ativos.clear();
        ativos.addAll(dados.map((i) => Ativo.fromJson(jsonDecode(i))));
      }
      carregou = true;
    });
  }

  /// REQUISITO CUMPRIDO: PERSISTÊNCIA — salva a lista no dispositivo sempre que muda
  Future<void> salvarAtivos() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        'ativos', ativos.map((a) => jsonEncode(a.toJson())).toList());
  }

  // Helper que aplica qualquer alteração na lista e já persiste — evita
  // repetir setState + salvarAtivos() em cada callback
  void _atualizar(VoidCallback alteracao) {
    setState(alteracao);
    salvarAtivos();
  }

  void adicionarAtivo(Ativo ativo) =>
      _atualizar(() => ativos.add(ativo));

  void alterarParticipacao(int index, bool valor) =>
      _atualizar(() => ativos[index].participaSimulacao = valor);

  void adicionarLancamento(int index, Lancamento lancamento) =>
      _atualizar(() => ativos[index].lancamentos.add(lancamento)); /// REQUISITO CUMPRIDO: PERSISTÊNCIA — salva ao adicionar lançamento

  @override
  Widget build(BuildContext context) {
    var paginas = [
      TelaCarteira(
        ativos: ativos,
        carregou: carregou,
        onAdicionarAtivo: adicionarAtivo,
        onAlterarParticipacao: alterarParticipacao,
        onAdicionarLancamento: adicionarLancamento,
      ),
      TelaSimulador(ativos: ativos),
    ];

    return Scaffold(
      body: paginas.elementAt(paginaAtual),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: paginaAtual,
        fixedColor: Colors.blue,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet),
            label: 'Minha Carteira',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.show_chart),
            label: 'Simulador',
          ),
        ],
        onTap: (int index) {
          setState(() {
            paginaAtual = index;
          });
        },
      ),
    );
  }
}
