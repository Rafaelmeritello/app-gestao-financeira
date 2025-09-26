class Saldo {
  final double valor;
  final String? descricao;
  final DateTime dataRegistro;

  Saldo({
    required this.valor,
    this.descricao,
    required this.dataRegistro,
  });

  // Futuramente, adicionar um método fromJson 

}