import 'dart:ffi';

import 'package:app_gestor_financeiro/globals.dart';
import 'package:app_gestor_financeiro/views/classes_financeiro/modelo_registro.dart';
import 'package:intl/intl.dart';

import '../views/classes_financeiro/modelo_registro.dart';
import '../views/classes_financeiro/modelo_saldo.dart';
import 'package:logger/logger.dart';

import 'package:dio/dio.dart';
class ControllerFinanceiro {

  

  Future<Saldo> getSaldoAtual() async {
var logger = Logger();
    
  Dio dio = Dio(
  BaseOptions(
    connectTimeout: const Duration(seconds: 12),
    receiveTimeout: const Duration(seconds: 5), 
    sendTimeout: const Duration(seconds: 10),    
  ),
);
    late dynamic response;
    
    response = await dio.get(
      '${Globais().api_url}/finan_routes/get_saldo',
      options: Options(headers: { 'authorization': 'Bearer '+Globais().token!})
    
    );
  
    return Saldo(
      valor: double.parse( response.data['dados']['saldo'].toString() ),
      dataRegistro: DateTime.now(),
      descricao: "Saldo inicial do mês",
    );
  }











  Future<List<Registro>> getRegistrosRecentes() async {
var logger = Logger();
      Dio dio = Dio();
    late dynamic response;
    int start = 12;
      int end = 16;
    response = await dio.get(
      '${Globais().api_url}/finan_routes/get_registros?start=12&nd=23',
      options: Options(headers: { 'authorization': 'Bearer '+Globais().token!})
    
    );
    List<dynamic> dados = response.data['dados'];

    List<Registro> registros = [] ;
    dados.forEach((item){
      String Descricao = '';
      if(double.parse( item['movimentacao'].toString()) > 0){
        Descricao = "Receita";
      }else{
        Descricao = "Despesa";
      }
   
      registros.add(Registro(id: item['_id'].toString(), descricao: Descricao, valor: double.parse( item['movimentacao'].toString()) , categoria: '', data:DateTime.parse(item['data'])));
    });
    return registros;
  }








  Future<bool> registrarNovoSaldo(double valor, String? descricao) async {

    var logger = Logger();
      Dio dio = Dio();
    late dynamic response;
    int start = 12;
      int end = 16;
    response = await dio.post(
      data: {
        "novo_saldo": valor
      },
      '${Globais().api_url}/finan_routes/add_registro',
      options: Options(headers: { 'authorization': 'Bearer '+Globais().token!})
    
    );
    Map<String, dynamic> dados = response.data;
    logger.i("Dados aqui");
    logger.i(dados['dados']);
    if(dados['dados']['sucesso'] == 0){
      return false;
    }
    return true;
  }





 Future<dynamic> setdata_calculo(DateTime data_alterar) async {
var logger = Logger();
      Dio dio = Dio();
    late dynamic response;
    String data_calculo = DateFormat('dd/MM/yyyy').format(data_alterar);

    response = await dio.post(
      data: {
        "data_calculo": data_calculo
      },
      '${Globais().api_url}/finan_routes/set_data_calculo',
      options: Options(headers: { 'authorization': 'Bearer '+Globais().token!})
    
    );
    dynamic dados = response.data['dados'];
    logger.i(dados);
    return DateTime(2024);
  }


  Future<DateTime> getdata_calculo() async {
var logger = Logger();
      Dio dio = Dio();
    late dynamic response;

    response = await dio.get(
      '${Globais().api_url}/finan_routes/get_data_calculo',
      options: Options(headers: { 'authorization': 'Bearer '+Globais().token!})
    
    );
    dynamic dados = response.data['dados']['data_calculo'].toString().split('/');
    String dia = dados[0];
    String mes = dados[1];
    String ano = dados[2];
    DateTime data = DateTime.utc(int.parse(ano),int.parse(mes),int.parse(dia));
    logger.i(data.day);
    return data;
  }


}