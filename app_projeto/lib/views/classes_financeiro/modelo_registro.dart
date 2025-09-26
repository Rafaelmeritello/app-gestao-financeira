class Registro {
  final String id;
  final String descricao;
  final double valor;
  final String categoria;
  final DateTime data;

  Registro({
    required this.id,
    required this.descricao,
    required this.valor,
    required this.categoria,
    required this.data,
  });

  // Futuramente,  adicionar um método fromJson 
}