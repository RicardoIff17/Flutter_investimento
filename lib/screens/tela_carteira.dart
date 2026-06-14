// =============================================================================
// ABA 1 — MINHA CARTEIRA
// Formulário de cadastro de ativos + lista com lançamentos (compra/venda).
// Comunica-se com TelaPrincipal via callbacks.
// =============================================================================

import 'package:flutter/material.dart';
import '../models/ativo.dart';

/// REQUISITO CUMPRIDO: STATEFULWIDGET — TelaCarteira gerencia o formulário de cadastro
class TelaCarteira extends StatefulWidget {
  final List<Ativo> ativos;
  final bool carregou;
  final void Function(Ativo) onAdicionarAtivo;
  final void Function(int, bool) onAlterarParticipacao;
  final void Function(int, Lancamento) onAdicionarLancamento;

  const TelaCarteira({
    super.key,
    required this.ativos,
    required this.carregou,
    required this.onAdicionarAtivo,
    required this.onAlterarParticipacao,
    required this.onAdicionarLancamento,
  });

  @override
  State<TelaCarteira> createState() => _TelaCarteiraState();
}

class _TelaCarteiraState extends State<TelaCarteira> {
  /// REQUISITO CUMPRIDO: TEXTEDITIGCONTROLLER — controla o campo "Nome do Ativo"
  TextEditingController nomeCtrl = TextEditingController();

  /// REQUISITO CUMPRIDO: RADIOBUTTON — variável que guarda o tipo selecionado
  String tipoSelecionado = 'FII';

  @override
  void dispose() {
    nomeCtrl.dispose();
    super.dispose();
  }

  // Helper que exibe um SnackBar — evita repetir a estrutura em cada chamada
  void _mostrarSnackBar(String mensagem, Color cor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensagem),
        backgroundColor: cor,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void salvarAtivo() {
    final nome = nomeCtrl.text.trim().toUpperCase();
    if (nome.isEmpty) {
      _mostrarSnackBar('Digite o nome do ativo antes de salvar!', Colors.red);
      return;
    }
    widget.onAdicionarAtivo(Ativo(nome: nome, tipo: tipoSelecionado));
    nomeCtrl.clear();

    /// REQUISITO CUMPRIDO: SNACKBAR — exibido ao salvar com sucesso
    _mostrarSnackBar('Ativo $nome ($tipoSelecionado) cadastrado com sucesso!', Colors.green);
  }

  void abrirModalLancamento(int index) {
    showDialog(
      context: context,
      builder: (_) => DialogLancamento(
        ativo: widget.ativos[index],
        onSalvar: (lancamento) {
          widget.onAdicionarLancamento(index, lancamento);
          Navigator.pop(context);
          _mostrarSnackBar(
            '${lancamento.operacao} de ${lancamento.quantidade} ${widget.ativos[index].nome} registrada!',
            Colors.green,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Minha Carteira'),
      ),
      body: Column(
        children: [
          // ---- FORMULÁRIO DE CADASTRO ----
          Container(
            color: Colors.blue.shade50,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Cadastrar Ativo',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),

                /// REQUISITO CUMPRIDO: TEXTEDITIGCONTROLLER — TextField vinculado ao nomeCtrl
                TextField(
                  controller: nomeCtrl,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'Ticker do Ativo (ex: MXRF11, PETR4)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),

                const Text(
                  'Tipo do Ativo:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Row(
                  children: [
                    /// REQUISITO CUMPRIDO: RADIOBUTTON — opção "FII"
                    Radio<String>(
                      value: 'FII',
                      groupValue: tipoSelecionado,
                      onChanged: (v) {
                        setState(() {
                          tipoSelecionado = v!;
                        });
                      },
                    ),
                    const Text('FII (Fundo Imobiliário)'),
                    const SizedBox(width: 16),

                    /// REQUISITO CUMPRIDO: RADIOBUTTON — opção "Ação"
                    Radio<String>(
                      value: 'Ação',
                      groupValue: tipoSelecionado,
                      onChanged: (v) {
                        setState(() {
                          tipoSelecionado = v!;
                        });
                      },
                    ),
                    const Text('Ação'),
                  ],
                ),
                const SizedBox(height: 8),

                /// REQUISITO CUMPRIDO: ELEVATEDBUTTON — salva o ativo ao ser pressionado
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: salvarAtivo,
                    child: const Text('Salvar Ativo'),
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Ativos Cadastrados',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
                Text('${widget.ativos.length} ativo(s)'),
              ],
            ),
          ),

          // ---- LISTVIEW COM ATIVOS ----
          Expanded(
            child: _construirLista(),
          ),
        ],
      ),
    );
  }

  // Separado do build() igual ao padrão do professor em exemplo_list_crud
  /// REQUISITO CUMPRIDO: LISTVIEW — exibe os ativos cadastrados
  Widget _construirLista() {
    if (!widget.carregou) {
      return const Center(child: CircularProgressIndicator());
    }
    if (widget.ativos.isEmpty) {
      return const Center(child: Text('Nenhum ativo cadastrado ainda.'));
    }
    return ListView.builder(
      itemCount: widget.ativos.length,
      shrinkWrap: true,
      padding: const EdgeInsets.all(10),
      itemBuilder: (context, index) {
        return _buildCard(widget.ativos[index], index);
      },
    );
  }

  Widget _buildCard(Ativo ativo, int index) {
    final temLancamentos = ativo.lancamentos.isNotEmpty;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cabeçalho: nome, tipo e botão de lançamento
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ativo.nome,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    Text(ativo.tipo),
                  ],
                ),
                ElevatedButton(
                  onPressed: () => abrirModalLancamento(index),
                  child: const Text('+ Lançamento'),
                ),
              ],
            ),

            // Dados de posição (só aparece se tiver lançamentos)
            if (temLancamentos) ...[
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildInfo('Quantidade', '${ativo.quantidade} cotas'),
                  _buildInfo('Valor Investido', fmt(ativo.valorInvestido)),
                  _buildInfo('Preço Médio', fmt(ativo.precoMedio)),
                ],
              ),
            ],

            const Divider(),

            // Checkbox participar da simulação
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Text('Participar da Simulação'),

                /// REQUISITO CUMPRIDO: CHECKBOX — marca se o ativo participa da simulação
                Checkbox(
                  value: ativo.participaSimulacao,
                  onChanged: (v) {
                    widget.onAlterarParticipacao(index, v ?? false);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfo(String label, String valor) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        const SizedBox(height: 2),
        Text(valor,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
      ],
    );
  }
}

// =============================================================================
// DIALOG — ADICIONAR LANÇAMENTO (modal de Compra / Venda)
// Fica neste arquivo pois só é usado por TelaCarteira.
// =============================================================================
class DialogLancamento extends StatefulWidget {
  final Ativo ativo;
  final void Function(Lancamento) onSalvar;

  const DialogLancamento(
      {super.key, required this.ativo, required this.onSalvar});

  @override
  State<DialogLancamento> createState() => _DialogLancamentoState();
}

class _DialogLancamentoState extends State<DialogLancamento> {
  String operacao = 'Compra';

  TextEditingController qtdCtrl = TextEditingController(text: '1');
  TextEditingController precoCtrl = TextEditingController(text: '0.00');
  TextEditingController custosCtrl = TextEditingController(text: '0.00');

  @override
  void dispose() {
    qtdCtrl.dispose();
    precoCtrl.dispose();
    custosCtrl.dispose();
    super.dispose();
  }

  double get valorTotal {
    final qtd = int.tryParse(qtdCtrl.text) ?? 0;
    final preco = double.tryParse(precoCtrl.text.replaceAll(',', '.')) ?? 0;
    final custos = double.tryParse(custosCtrl.text.replaceAll(',', '.')) ?? 0;
    return (qtd * preco) + custos;
  }

  void salvar() {
    final qtd = int.tryParse(qtdCtrl.text) ?? 0;
    if (qtd <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Informe uma quantidade válida!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    widget.onSalvar(Lancamento(
      operacao: operacao,
      quantidade: qtd,
      preco: double.tryParse(precoCtrl.text.replaceAll(',', '.')) ?? 0,
      outrosCustos:
          double.tryParse(custosCtrl.text.replaceAll(',', '.')) ?? 0,
      data: DateTime.now().toIso8601String(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Título
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Lançamento — ${widget.ativo.nome}',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Seleção Compra / Venda via RadioButton
              const Text('Operação:',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              Row(
                children: [
                  Radio<String>(
                    value: 'Compra',
                    groupValue: operacao,
                    onChanged: (v) => setState(() => operacao = v!),
                  ),
                  const Text('Compra'),
                  const SizedBox(width: 16),
                  Radio<String>(
                    value: 'Venda',
                    groupValue: operacao,
                    onChanged: (v) => setState(() => operacao = v!),
                  ),
                  const Text('Venda'),
                ],
              ),
              const SizedBox(height: 12),

              // Campos
              TextField(
                controller: qtdCtrl,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Quantidade',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),

              TextField(
                controller: precoCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Preço em R\$',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),

              TextField(
                controller: custosCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Outros custos (Opcional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              // Valor total — usa fmt() importado de ativo.dart
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Valor total:',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(
                    fmt(valorTotal),
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Botões
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey),
                    child: const Text('Cancelar'),
                  ),

                  /// REQUISITO CUMPRIDO: ELEVATEDBUTTON — confirma o lançamento no modal
                  ElevatedButton(
                    onPressed: salvar,
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          operacao == 'Compra' ? Colors.green : Colors.red,
                    ),
                    child: const Text('Adicionar Lançamento'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
