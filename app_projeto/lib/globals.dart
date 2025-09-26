import 'dart:io';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
class Globais {
  static final Globais _singleton = Globais._internal();
    final storage = FlutterSecureStorage();

  factory Globais() {
    return _singleton;
  }
  String? email = "";
  String? token = "";



  Future<void> update_secure_info() async{
    this.email = await storage.read(key: 'email');

   this.token = await storage.read(key: 'login_token');
    
 
  }
   String rota_inicial = '/inicial_financeiro';
   Map<String,dynamic>? info_update;

// // producao
//      final String api_url = "http://187.72.13.211";

  //teste
  final String api_url = "http://192.168.0.50:3000";






Future<bool> verificarConexaoInternet() async {
  try {

    final List<ConnectivityResult> connectivityResult = await (Connectivity().checkConnectivity());


    if (connectivityResult.contains(ConnectivityResult.mobile) ||
        connectivityResult.contains(ConnectivityResult.wifi) 
    
    ) {

      return true;
    } else if (connectivityResult.contains(ConnectivityResult.none)) {
    
      return false;
    } else {
 
      return false;
    }
  } catch (e) {

  
    return false; 
  }
}














  Globais._internal();
}