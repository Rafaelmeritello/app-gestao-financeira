


import 'package:app_gestor_financeiro/globals.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:logger/logger.dart';
import 'package:package_info_plus/package_info_plus.dart';

  final storage = FlutterSecureStorage();

Future<void> logout() async{
      await storage.write(key: 'login_token', value:'');
          await storage.write(key: 'email', value: '');
}


Future<String> get_login_token(email, senha) async{
  final Dio dio = Dio(); 
  try {
    final response = await dio.post(
      '${Globais().api_url}/login',
      data: {
        'email': email,
        'senha': senha,
      },
      options: Options(
        headers: {
          'Content-Type': 'application/json',
        },
      ),
    );

  try {
    if(response.data['token'].toString() == 'null'){
      print("é null");
      throw Error();
    }
    String? email;
      var logger = Logger();
 logger.i(response.data);
          await storage.write(key: 'login_token', value: response.data['token'].toString());
          await storage.write(key: 'email', value: response.data['email'].toString());

 
        } catch (e) {
          print("[Login] Erro do storage: ${e}"); 
          return "erro";
        }
   
    return response.data.toString();
  }catch(e){
    print(e);
    return("erro");
  }
}

Future<bool> validar_token(token) async{

   final Dio dio = Dio(); 
   try{
    if(!await Globais().verificarConexaoInternet()){
      return true;
    }
   final resp = await dio.post(Globais().api_url + '/check_token',
     options: Options(
         headers: {
        'Content-Type': 'application/json',
        'authorization': 'Bearer $token',
      },
     ));
    if(resp.data['message'] == "Token válido"){
      return true;
    }else{
      return false;
    }
   

   }catch(e){
    return false;
   }


}

Future<Map<String, dynamic>> validarVersao() async {
  final Dio dio = Dio();
  final PackageInfo packageInfo = await PackageInfo.fromPlatform();
  final String versaoAppAtual = packageInfo.version;

  try {
    if (!await Globais().verificarConexaoInternet()) {
      return {
        "versao": "atualizado",
        "forcar_update": "nao",
        "changelog": "",
        "link": ""
      };
    }

    final resp = await dio.get(
      Globais().api_url + '/versao',
      options: Options(
        headers: {
          'Content-Type': 'application/json',
        },
      ),
    );

    final String versaoBackend = resp.data['versao'];
    final String forcarUpdate = resp.data['forcar_update'];
    final String changelog = resp.data['changelog'] ?? '';
    final String link = resp.data['link'] ?? '';

    if (versaoBackend != versaoAppAtual) {
      return {
        "versao": versaoBackend,
        "forcar_update": forcarUpdate,
        "changelog": changelog,
        "link": link
      };
    } else {
      return {
        "versao": "atualizado",
        "forcar_update": "nao",
        "changelog": "",
        "link": ""
      };
    }

  } catch (e) {
    return {
      "versao": "erro",
      "forcar_update": "nao",
      "changelog": "",
      "link": "",
      "erro": e.toString()
    };
  }
}
