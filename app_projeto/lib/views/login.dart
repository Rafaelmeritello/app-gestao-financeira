import 'package:app_gestor_financeiro/globals.dart';
import 'package:app_gestor_financeiro/controlers/login_controler.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Se você precisar limpar o storage, pode descomentar a linha abaixo.
      // Lembre-se que isso vai apagar os dados toda vez que a tela de login for aberta.
      // await storage.deleteAll();
    });
  }

  Future<void> _login(BuildContext context) async {

    if (!_formKey.currentState!.validate()) {
       setState(() => _isLoading = false);
       return;
    }


    if (await Globais().verificarConexaoInternet() == false) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Você está sem conexão!')),
      );
      setState(() => _isLoading = false);
      return;
    }

    final email = _emailController.text;
    final password = _passwordController.text;


    try {
      String response = await get_login_token(email, password);
      print('Resposta : $response');

      if (response == "erro") {
        if (!context.mounted) return;
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Erro'),
            content: const Text("Email ou senha inválidos."),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  setState(() => _isLoading = false);
                },
                child: const Text('OK'),
              )
            ],
          ),
        );
        return; // Retorna aqui para não continuar a execução
      }

      final pacote = <String, dynamic>{"email": email};
      await Globais().update_secure_info();

      if (!context.mounted) return;
      context.go(Globais().rota_inicial, extra: pacote);

    } catch (e) {
      print('Erro ao fazer login: $e');
      if (!context.mounted) return;
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Erro Inesperado'),
          content: const Text("Ocorreu um erro interno. Tente novamente mais tarde."),
          actions: [
            TextButton(
              onPressed: () {
                 Navigator.pop(context);
                 setState(() => _isLoading = false);
              },
              child: const Text('OK'),
            )
          ],
        ),
      );
    } finally {
       // Garante que o loading pare, exceto em caso de sucesso na navegação
       if (mounted) {
         setState(() => _isLoading = false);
       }
    }
  }


  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              colorScheme.primary.withOpacity(0.8),
              colorScheme.primaryContainer,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                children: [
                  _criarCabecalho(textTheme),
                  const SizedBox(height: 32),
                  _criar_form_login(theme, colorScheme),
                  const SizedBox(height: 24),
        
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _criarCabecalho(TextTheme textTheme) {
    return Column(
      children: [
        Container(
          height: 120,
          width: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          child: ClipOval(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Image.asset('lib/assets/images/icon-md.png'),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Bem-vindo(a) !',
          textAlign: TextAlign.center,
          style: textTheme.headlineMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Acesse a conta',
          textAlign: TextAlign.center,
          style: textTheme.titleMedium?.copyWith(color: Colors.white70),
        ),
      ],
    );
  }

  Widget _criar_form_login(ThemeData theme, ColorScheme colorScheme) {
    return Card(
      elevation: 8.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: 'Seu Email',
                  prefixIcon: Icon(Icons.person_outline, color: colorScheme.primary),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0)),
                ),
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor, digite seu email.';
                  }
                  if (!RegExp(r'\S+@\S+\.\S+').hasMatch(value)) {
                    return 'Por favor, digite um email válido.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),
              TextFormField(
                controller: _passwordController,
                obscureText: !_isPasswordVisible,
                decoration: InputDecoration(
                  labelText: 'Senha',
                  prefixIcon: Icon(Icons.lock_outline, color: colorScheme.primary),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0)),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _isPasswordVisible
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: colorScheme.secondary,
                    ),
                    onPressed: () {
                      setState(() => _isPasswordVisible = !_isPasswordVisible);
                    },
                  ),
                ),
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) {
                  if (!_isLoading) {
                     setState(() => _isLoading = true);
                     _login(context);
                  }
                },
                 validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor, digite sua senha.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),
           
              const SizedBox(height: 16.0),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorScheme.primary,
                  foregroundColor: colorScheme.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                  textStyle: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                onPressed: _isLoading ? null : () {
                  setState(() => _isLoading = true);
                  _login(context);
                },
                child: _isLoading
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 3,
                        ),
                      )
                    : const Text('ENTRAR'),
              ),
            ],
          ),
        ),
      ),
    );
  }


}
