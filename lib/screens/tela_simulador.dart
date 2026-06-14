// =============================================================================
// ABA 2 — SIMULADOR DE JUROS COMPOSTOS
// Recebe a lista de ativos de TelaPrincipal e usa os marcados com checkbox
// como capital inicial na fórmula de juros compostos.
// =============================================================================

import 'dart:math';
import 'package:flutter/material.dart';
import '../models/ativo.dart'; // fmt() também é importado daqui

/// REQUISITO CUMPRIDO: STATEFULWIDGET — TelaSimulador gerencia o estado do cálculo
class TelaSimulador extends StatefulWidget {
  final List<Ativo> ativos;

  const TelaSimulador({super.key, required this.ativos});

  @override
  State<TelaSimulador> createState() => _TelaSimuladorState();
}

class _TelaSimuladorState extends State<TelaSimulador> {
  /// REQUISITO CUMPRIDO: TEXTEDITIGCONTROLLER — campo "Aporte Mensal"
  TextEditingController aporteCtrl = TextEditingController();

  /// REQUISITO CUMPRIDO: TEXTEDITIGCONTROLLER — campo "Taxa de Juros Mensal"
  TextEditingController taxaCtrl = TextEditingController();

  /// REQUISITO CUMPRIDO: SLIDER — tempo em anos (1 a 30)
  double anos = 10;

  double valorFinal = 0;
  double totalInvestido = 0;
  double rendimento = 0;

  // Ativos cujo checkbox "Participar da Simulação" está marcado
  List<Ativo> get ativosParticipantes =>
      widget.ativos.where((a) => a.participaSimulacao).toList();

  // Soma do valor investido nos ativos selecionados — usado como Capital Inicial
  double get capitalInicial =>
      ativosParticipantes.fold(0.0, (soma, a) => soma + a.valorInvestido);

  @override
  void didUpdateWidget(TelaSimulador old) {
    super.didUpdateWidget(old);
    // Recalcula quando o checkbox de algum ativo muda na Aba 1
    WidgetsBinding.instance.addPostFrameCallback((_) => calcular());
  }

  @override
  void dispose() {
    aporteCtrl.dispose();
    taxaCtrl.dispose();
    super.dispose();
  }

  void calcular() {
    final aporte =
        double.tryParse(aporteCtrl.text.replaceAll(',', '.')) ?? 0;
    final taxa =
        (double.tryParse(taxaCtrl.text.replaceAll(',', '.')) ?? 0) / 100;
    final meses = (anos * 12).round();

    if (taxa <= 0) {
      setState(() {
        valorFinal = 0;
        totalInvestido = 0;
        rendimento = 0;
      });
      return;
    }

    final capital = capitalInicial;

    // Fórmula com capital inicial + aportes periódicos:
    // M = C*(1+i)^n  +  PMT * [((1+i)^n - 1) / i]
    final fator = pow(1 + taxa, meses).toDouble();
    final montanteCapital = capital * fator;
    final montanteAportes = aporte > 0 ? aporte * ((fator - 1) / taxa) : 0;
    final montante = montanteCapital + montanteAportes;

    setState(() {
      valorFinal = montante;
      totalInvestido = capital + (aporte * meses);
      rendimento = montante - totalInvestido;
    });
  }

  String formatarMoeda(double valor) {
    if (valor >= 1000000) {
      return 'R\$ ${(valor / 1000000).toStringAsFixed(2)} M';
    }
    if (valor >= 1000) {
      return 'R\$ ${(valor / 1000).toStringAsFixed(2)} mil';
    }
    return 'R\$ ${valor.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Simulador de Juros Compostos'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ---- PAINEL: capital inicial vindo da carteira ----
            const Text(
              'Capital Inicial (da Carteira)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: ativosParticipantes.isEmpty
                    ? const Text(
                        'Nenhum ativo marcado para simular.\n'
                        'Vá em "Minha Carteira" e marque o checkbox "Participar da Simulação".',
                      )
                    : Column(
                        children: [
                          ...ativosParticipantes.map(
                            (a) => ListTile(
                              title: Text(a.nome),
                              subtitle: Text(a.tipo),
                              trailing: Text(
                                a.valorInvestido > 0
                                    ? fmt(a.valorInvestido)
                                    : 'Sem lançamentos',
                              ),
                            ),
                          ),
                          const Divider(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Total (Capital Inicial):',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                'R\$ ${capitalInicial.toStringAsFixed(2)}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 15),
                              ),
                            ],
                          ),
                        ],
                      ),
              ),
            ),

            const SizedBox(height: 20),

            // ---- PARÂMETROS ----
            const Text(
              'Parâmetros da Simulação',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            /// REQUISITO CUMPRIDO: TEXTEDITIGCONTROLLER — aporte mensal
            TextField(
              controller: aporteCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => calcular(),
              decoration: const InputDecoration(
                labelText: 'Aporte Mensal (R\$)',
                hintText: 'Ex: 500',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            /// REQUISITO CUMPRIDO: TEXTEDITIGCONTROLLER — taxa de juros
            TextField(
              controller: taxaCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => calcular(),
              decoration: const InputDecoration(
                labelText: 'Taxa de Juros Mensal (%)',
                hintText: 'Ex: 1.0',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Período de Investimento:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text('${anos.round()} anos'),
              ],
            ),

            /// REQUISITO CUMPRIDO: SLIDER — componente inédito (não visto nas aulas do professor).
            /// Permite ajustar o tempo (1-30 anos) dinamicamente.
            /// O setState() dentro do onChanged reconstrói a UI em tempo real.
            Slider(
              value: anos,
              min: 1,
              max: 30,
              divisions: 29,
              label: '${anos.round()} anos',
              onChanged: (v) {
                setState(() {
                  anos = v;
                });
                calcular();
              },
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('1 ano'),
                Text('${(anos.round() * 12)} meses'),
                const Text('30 anos'),
              ],
            ),

            const SizedBox(height: 20),

            // ---- RESULTADO ----
            const Text(
              'Resultado Estimado',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: valorFinal == 0
                    ? const Center(
                        child: Text('Preencha a taxa para ver o resultado.'),
                      )
                    : Column(
                        children: [
                          _buildResultado(
                              'Valor Final Estimado',
                              formatarMoeda(valorFinal)),
                          const Divider(),
                          _buildResultado(
                              'Total Investido',
                              formatarMoeda(totalInvestido)),
                          const Divider(),
                          _buildResultado(
                              'Rendimento Total',
                              formatarMoeda(rendimento)),
                        ],
                      ),
              ),
            ),

            const SizedBox(height: 8),
            const Text(
              '* Simulação baseada em juros compostos com aportes mensais. '
              'Não representa garantia de rendimento.',
              style: TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultado(String label, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            valor,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
        ],
      ),
    );
  }
}
