import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import './classes_financeiro/modelo_registro.dart';
import './classes_financeiro/modelo_saldo.dart';
import '../controlers/financeiro_controller.dart';
import './utils/utilitarios_matematicos.dart';
import './classes_financeiro/dialogo_atualizar_saldo.dart';
import 'classes_financeiro/registro_list_item.dart';
import './classes_financeiro/card_saldo.dart';

class Inicial extends StatefulWidget {
  const Inicial({super.key});

  @override
  State<Inicial> createState() => _InicialState();
}

class _InicialState extends State<Inicial> {
  // O 'late' indica que vamos inicializar essa variável antes de usá-la.
  late final ControllerFinanceiro _controle_financeiro;

  // Usamos Future para lidar com os dados que vêm da "API".
  Future<Saldo>? _saldoFuturo;
  Future<List<Registro>>? _RegistrosFuturos;
   Future<DateTime> data_calculo = ControllerFinanceiro().getdata_calculo();
  @override
  void initState() {

    super.initState();
    _controle_financeiro = ControllerFinanceiro();
    _carregarDados();
  }

  // Função para buscar os dados iniciais.
  void _carregarDados() async{
    

    setState(()  {
      data_calculo = _controle_financeiro.getdata_calculo();
    
      _saldoFuturo = _controle_financeiro.getSaldoAtual();
      _RegistrosFuturos = _controle_financeiro.getRegistrosRecentes();
    });
  }

  Future<void> _abrirDialogoNovoSaldo() async {
    final resultado = await mostrarAtualizarSaldoDialog(context);

    if (resultado != null) {
      final double novoValor = resultado['valor'];
      final String? novaDescricao = resultado['descricao'];

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Registrando novo saldo...')),
      );

      
      final sucesso = await _controle_financeiro.registrarNovoSaldo(novoValor, novaDescricao);

      if (sucesso) {
        
        _carregarDados();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Saldo atualizado com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        // Se falhar, mostramos um erro.
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erro, O novo saldo precisa ser diferente do saldo atual.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
   
      body: RefreshIndicator(
        onRefresh: () async => _carregarDados(),
        child: FutureBuilder<Saldo>(
          future: _saldoFuturo,
          builder: (context, snapshotSaldo) {
    
            if (snapshotSaldo.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

          
            if (snapshotSaldo.hasError) {
              return Center(child: Text('Erro ao carregar saldo: ${snapshotSaldo.error}'));
            }

 
            if (snapshotSaldo.hasData) {
              final saldo = snapshotSaldo.data!;
              final diasRestantes = calcularDiasAteProximoQuintoDiaUtil();

              return CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: FutureBuilder(
                      future: data_calculo,
                      builder: (context, SnapshotData) {
                            
            if (SnapshotData.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

          
            if (SnapshotData.hasError) {
              return Center(child: Text('Erro ao carregar saldo: ${snapshotSaldo.error}'));
            }

                        if(SnapshotData.hasData){
                        return SaldoCard(
                          saldo: saldo.valor,
                          diasRestantes: diasRestantes,
                          dataFinal: SnapshotData.data!,
                        );
                        }
                        return Center(child: Text('Erro ao carregar saldo: ${snapshotSaldo.error}'));
                      }
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          Text(
                            'Registros Recentes',
                            style: GoogleFonts.poppins(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          SizedBox(width: 70,),
                        
                          IconButton(onPressed: _abrirDialogoNovoSaldo, icon: Icon(Icons.add_box_rounded, color: Colors.green,size: 32,))
                        ],
                      ),
                    ),
                  ),
              
                  _buildRegistrosList(),
         
                ],
              );
            }
            // Estado inicial ou sem dados
            return const Center(child: Text('Nenhum dado de saldo encontrado.'));
          },
        ),
      ),
     
    );
  }


  Widget _buildRegistrosList() {
    return FutureBuilder<List<Registro>>(
      future: _RegistrosFuturos,
      builder: (context, snapshotRegistros) {
        if (snapshotRegistros.connectionState == ConnectionState.waiting) {
      
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }
        if (snapshotRegistros.hasError) {
          return SliverToBoxAdapter(
            child: Center(child: Text('Erro ao carregar Registros: ${snapshotRegistros.error}')),
          );
        }
        if (snapshotRegistros.hasData && snapshotRegistros.data!.isNotEmpty) {
          final registros = snapshotRegistros.data!;
          return SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                return Column(
                  children: [
                    RegistroListItem(registro: registros[index]),
    

                    SizedBox(height: int.parse(index.toString()) == registros.length -1? 35 : 1,)
                  ],
                );
              },
              childCount: registros.length,
            ),
          );
        }
        return const SliverToBoxAdapter(
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(20.0),
              child: Text('Nenhum registro.'),
            ),
          ),
        );
      },
    );
  }
}