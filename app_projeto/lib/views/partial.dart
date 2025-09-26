import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:app_gestor_financeiro/globals.dart';
import 'package:app_gestor_financeiro/controlers/login_controler.dart';

// O  is_cabecalho é usado para criar títulos de seção.
class item_drawer {
  final String titulo;
  final IconData icone;
  final String rota;
  final bool is_cabecalho;

  item_drawer({
    required this.titulo,
    required this.icone,
    this.rota = '',
    this.is_cabecalho = false,
  });
}


class LayoutPadrao extends StatefulWidget {
  final Widget child;

  final Widget fabIcon;
  final Future<void> Function()? onFabPressed;

  const LayoutPadrao({
    required this.child,
    super.key,

    this.fabIcon = const Icon(Icons.autorenew),
    this.onFabPressed,
  });

  @override
  State<LayoutPadrao> createState() => _LayoutPadraoState();
}

class _LayoutPadraoState extends State<LayoutPadrao> {


  final List<item_drawer> _drawerItems = [

    item_drawer(titulo: 'Início', icone: Icons.home_outlined, rota: Globais().rota_inicial),
   
       item_drawer(titulo: 'Logout', icone: Icons.logout, rota: '/login'),
    
   
       // DrawerItem(title: 'teste', icon: Icons.exit_to_app_outlined, route: '/teste'),
  ];

  @override
  Widget build(BuildContext context) {
    Globais().update_secure_info();
    final String email = Globais().email ?? 'email';
    final String inicial = email.isNotEmpty ? email[0].toUpperCase() : '?';
    const Color cor_primaria = Color.fromARGB(255, 55, 142, 101);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestor Financeiro'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [cor_primaria, Color.fromARGB(255, 60, 218, 55)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        foregroundColor: Colors.white,
        elevation: 4.0,
      ),

      resizeToAvoidBottomInset: false,
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            UserAccountsDrawerHeader(
              accountName: const Text(
                'Usuário Logado',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              accountEmail: Text(email),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                foregroundColor: cor_primaria,
                child: Text(
                  inicial,
                  style: const TextStyle(fontSize: 40.0, fontWeight: FontWeight.bold),
                ),
              ),
              decoration: const BoxDecoration(
                color: cor_primaria,
              ),
            ),
          //   Center(child: 
          // Globais().grupo_sankhya! == "8" ?  Text("Parceiro") :  Text("Técnico")
          

          //   ),
  
            ..._drawerItems.map((item) {
              // Se for um cabeçalho, renderiza um texto 
              if (item.is_cabecalho) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Text(
                    item.titulo,
                    style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              }
              // se nao, renderiza um ListTile
              return ListTile(
                leading: Icon(item.icone, color: Colors.grey.shade700),
                title: Text(
                  item.titulo,
                
                  style: const TextStyle(fontSize: 16.0),
                ),
                onTap: () async {
                  Navigator.pop(context);

                  if (item.rota == '/login') {
                    _handleLogout(context);
                  } else {
                    if (item.rota.isNotEmpty && context.mounted) {
                      context.go(item.rota);
                    }
                  }
                },
              );
            }).toList(),
          ],
        ),
      ),
      body: widget.child,
    );
  }

  // Função para lidar com a lógica de logout 
  Future<void> _handleLogout(BuildContext context) async {
    final bool? confirmado = await showDialog<bool>(
      context: context,
      builder: (BuildContext contextDialog) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: const Text("Confirmar Logout"),
          content: const Text(
            " Deseja continuar?",
          ),
          actions: <Widget>[
            TextButton(
              child: const Text("Cancelar"),
              onPressed: () => Navigator.of(contextDialog).pop(false),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text("Sair"),
              onPressed: () => Navigator.of(contextDialog).pop(true),
            ),
          ],
        );
      },
    );

    if (confirmado == true && context.mounted) {
  await logout();
      context.go('/login');
    }
  }
}
