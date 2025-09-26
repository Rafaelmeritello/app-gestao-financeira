// import 'dart:js_interop';



import 'package:app_gestor_financeiro/db_helper.dart';
import 'package:app_gestor_financeiro/globals.dart';
// import 'package:flutter/foundation.dart';
import 'dart:isolate';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:logger/logger.dart';
import 'routes/user_routes.dart';
import 'views/partial.dart';

import 'package:dio/dio.dart';
import 'services/notification_service.dart';
import 'controlers/login_controler.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:permission_handler/permission_handler.dart';
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

final router_admin = GoRouter(

initialLocation: Globais().rota_inicial,
 redirect: (context, state) async {
 final token = Globais().token;
 
  final isLoggedIn = token != null && token.isNotEmpty;

  // Lista de rotas que não precisam de autenticação
  final rotasPublicas = [

 
  ];

  final tentandoAcessarRotaPublica = rotasPublicas.contains(state.uri.path);

  if (!isLoggedIn && !tentandoAcessarRotaPublica) {
    return '/login';
  }

  return null; 

  },


  routes: <RouteBase>[











  
    ...user_routes

  ]
);




Future<void> pedirPermissaoNotificacao() async {
  if (await Permission.notification.isDenied) {
    await Permission.notification.request();
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Permission.notification.request();

  await Globais().update_secure_info();

  if (await validar_token(Globais().token) == false) {
    Globais().token = '';
  }
  Globais().info_update = await validarVersao();

  await AndroidAlarmManager.initialize();



  runApp(const Main());
}






class Main extends StatelessWidget {
  const Main({super.key});

@override


  
  @override
  Widget build(BuildContext context) {

    return MaterialApp.router(
      routerConfig: router_admin,
       title: 'Gestor financeiro',

       theme: ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color.fromARGB(255, 41, 187, 119), 
  ),
  useMaterial3: true, 
),
   localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('pt', 'BR'),
      ],



       
    );
  }
}















