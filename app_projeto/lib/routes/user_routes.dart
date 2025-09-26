
import 'package:app_gestor_financeiro/views/inicial_financeiro.dart';
import 'package:app_gestor_financeiro/views/login.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:app_gestor_financeiro/views/partial.dart';





final user_routes =  <RouteBase>[



  // rotas usando o layout padrão
  ShellRoute(
        builder: (BuildContext context, GoRouterState state, Widget child) {
        return LayoutPadrao(child: child);
      },

    routes: <RouteBase>[
   


                GoRoute(
      path: '/inicial_financeiro',
      builder: (BuildContext context, GoRouterState state){
       
        return Inicial();
      }

    ),




       
    ]
    
    ),
      
      
      

    GoRoute(
      path: '/login',
      builder: (BuildContext context, GoRouterState state){
       
        return LoginPage();
      }

    ),



  ];