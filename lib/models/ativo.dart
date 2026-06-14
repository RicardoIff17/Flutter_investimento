// =============================================================================
// MODELOS DE DADOS
// Contém as classes Lancamento e Ativo, usadas em ambas as telas.
// =============================================================================

// Função utilitária compartilhada entre TelaCarteira e DialogLancamento
String fmt(double valor) =>
    'R\$ ${valor.toStringAsFixed(2).replaceAll('.', ',')}';

// -----------------------------------------------------------------------------
// LANÇAMENTO — representa uma operação de compra ou venda registrada pelo usuário
// -----------------------------------------------------------------------------
class Lancamento {
  String operacao; // "Compra" ou "Venda"
  int quantidade;
  double preco;
  double outrosCustos;
  String data;

  Lancamento({
    required this.operacao,
    required this.quantidade,
    required this.preco,
    required this.outrosCustos,
    required this.data,
  });

  double get valorTotal => (quantidade * preco) + outrosCustos;

  Map<String, dynamic> toJson() => {
        'operacao': operacao,
        'quantidade': quantidade,
        'preco': preco,
        'outrosCustos': outrosCustos,
        'data': data,
      };

  factory Lancamento.fromJson(Map<String, dynamic> j) => Lancamento(
        operacao: j['operacao'],
        quantidade: j['quantidade'],
        preco: (j['preco'] as num).toDouble(),
        outrosCustos: (j['outrosCustos'] as num).toDouble(),
        data: j['data'],
      );
}

// -----------------------------------------------------------------------------
// ATIVO — representa um ativo financeiro (FII ou Ação) com seus lançamentos
// -----------------------------------------------------------------------------
class Ativo {
  String nome;
  String tipo; // "FII" ou "Ação"
  bool participaSimulacao;
  List<Lancamento> lancamentos;

  Ativo({
    required this.nome,
    required this.tipo,
    this.participaSimulacao = true,
    List<Lancamento>? lancamentos,
  }) : lancamentos = lancamentos ?? [];

  // ---- Cálculos derivados dos lançamentos ----

  int get quantidade {
    int total = 0;
    for (final l in lancamentos) {
      if (l.operacao == 'Compra') total += l.quantidade;
      if (l.operacao == 'Venda') total -= l.quantidade;
    }
    return total < 0 ? 0 : total;
  }

  double get valorInvestido {
    double total = 0;
    for (final l in lancamentos) {
      if (l.operacao == 'Compra') total += l.valorTotal;
      if (l.operacao == 'Venda') total -= l.valorTotal;
    }
    return total < 0 ? 0 : total;
  }

  double get precoMedio {
    int qtdAcumulada = 0;
    double custoAcumulado = 0;
    for (final l in lancamentos) {
      if (l.operacao == 'Compra') {
        custoAcumulado += l.valorTotal;
        qtdAcumulada += l.quantidade;
      } else if (l.operacao == 'Venda' && qtdAcumulada > 0) {
        final proporcao = l.quantidade / qtdAcumulada;
        custoAcumulado -= custoAcumulado * proporcao;
        qtdAcumulada -= l.quantidade;
        if (qtdAcumulada < 0) qtdAcumulada = 0;
      }
    }
    return qtdAcumulada > 0 ? custoAcumulado / qtdAcumulada : 0;
  }

  Map<String, dynamic> toJson() => {
        'nome': nome,
        'tipo': tipo,
        'participaSimulacao': participaSimulacao,
        'lancamentos': lancamentos.map((l) => l.toJson()).toList(),
      };

  factory Ativo.fromJson(Map<String, dynamic> j) => Ativo(
        nome: j['nome'],
        tipo: j['tipo'],
        participaSimulacao: j['participaSimulacao'] ?? true,
        lancamentos: (j['lancamentos'] as List<dynamic>? ?? [])
            .map((l) => Lancamento.fromJson(l))
            .toList(),
      );
}
