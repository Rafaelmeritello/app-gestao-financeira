
int calcularDiasAteProximoQuintoDiaUtil() {
  final agora = DateTime.now();

  var proximoMes = DateTime(agora.year, agora.month + 1, 1);

  int diasUteisContados = 0;
  int diasCalendario = 0;
  

  while (diasUteisContados < 5) {
    diasCalendario++;
    final diaAtual = proximoMes;
    

    if ( diaAtual.weekday != DateTime.sunday) {
      diasUteisContados++;
    }
    

    if (diasUteisContados < 5) {
      proximoMes = proximoMes.add(const Duration(days: 1));
    }
  }


  final diferenca = proximoMes.difference(agora);


  return diferenca.inDays + 1;
}