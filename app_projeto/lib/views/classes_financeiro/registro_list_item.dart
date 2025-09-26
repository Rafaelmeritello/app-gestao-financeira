import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'modelo_registro.dart';
import 'package:google_fonts/google_fonts.dart';

class RegistroListItem extends StatelessWidget {
  final Registro registro;

  const RegistroListItem({super.key, required this.registro});

  IconData _getIconForCategory(String category) {
        if(registro.valor > 0){
 return Icons.account_balance_wallet;
        }else{
           return Icons.payment;
        }
       
    
  }

  @override
  Widget build(BuildContext context) {
    final formatadorMoeda = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    final formatadorData = DateFormat('dd/MM/yyyy');

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
      elevation: 2.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).primaryColorLight,
          child: Icon(
            _getIconForCategory(registro.categoria),
            color: Theme.of(context).primaryColorDark,
          ),
        ),
        title: Text(
          registro.descricao,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${formatadorData.format(registro.data)}',
          style: GoogleFonts.poppins(),
        ),
        trailing: Text(
          formatadorMoeda.format(registro.valor),
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            color: registro.valor < 0? Colors.redAccent :const Color.fromARGB(255, 109, 200, 25),
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}