import 'package:app_gestor_financeiro/controlers/financeiro_controller.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class SaldoCard extends StatefulWidget {
  final double saldo;

  final DateTime dataFinal;

  const SaldoCard({
    super.key,
    required this.saldo,
    required this.dataFinal, required int diasRestantes,
  });

  @override
  State<SaldoCard> createState() => _SaldoCardState();
}

class _SaldoCardState extends State<SaldoCard> {

  late DateTime _dataFinalSelecionada;
  late int _diasRestantes;

  @override
  void initState() {
    super.initState();
    _dataFinalSelecionada = widget.dataFinal;
    _recalcularDiasRestantes();
  }

  void _recalcularDiasRestantes() {

    final hoje = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    final dataFinal = DateTime(_dataFinalSelecionada.year, _dataFinalSelecionada.month, _dataFinalSelecionada.day);

    final diferenca = dataFinal.difference(hoje).inDays + 1;

    _diasRestantes = diferenca > 0 ? diferenca : 0;
  }

  Future<void> _selecionarData() async {
  
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(), 
      lastDate: DateTime(2150),
      locale: const Locale('pt', 'BR'),
    );

    if (picked != null && picked != _dataFinalSelecionada) {
      setState(() {
        _dataFinalSelecionada = picked;
        ControllerFinanceiro().setdata_calculo(picked);
        _recalcularDiasRestantes();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final formatadorMoeda = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

    final gastoMedio = _diasRestantes > 0 ? widget.saldo / _diasRestantes : 0.0;

    return Card(
      elevation: 8.0,
      margin: const EdgeInsets.all(16.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
      color: Theme.of(context).primaryColor,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Saldo Atual',
              style: GoogleFonts.poppins(
                color: Colors.white70,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 8),
            Text(

              formatadorMoeda.format(widget.saldo),
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 40,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            const Divider(color: Colors.white30),
            const SizedBox(height: 16),
            Text(
              'Gasto médio possível até ${DateFormat('dd/MM/yyyy').format(_dataFinalSelecionada)}:',
              style: GoogleFonts.poppins(
                color: Colors.white70,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${formatadorMoeda.format(gastoMedio)} / dia',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),

            InkWell(
              onTap: _selecionarData,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0), 
                child: Text(
                  "Ajustar data do cálculo",
                  style: GoogleFonts.poppins(

                    color: Colors.white.withOpacity(0.9),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                    decorationColor: Colors.white.withOpacity(0.9),
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}