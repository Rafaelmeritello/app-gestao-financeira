import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

// Função que exibe o diálogo e retorna os dados inseridos.
Future<Map<String, dynamic>?> mostrarAtualizarSaldoDialog(BuildContext context) {
  final formKey = GlobalKey<FormState>();
  final valorController = TextEditingController();
  final descricaoController = TextEditingController();

  return showDialog<Map<String, dynamic>?>(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
        title: Text(
          'Registrar Novo Saldo',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: valorController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Novo Saldo (R\$)',
                  prefixIcon: const Icon(Icons.attach_money),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor, insira um valor.';
                  }
                  if (double.tryParse(value.replaceAll(',', '.')) == null) {
                    return 'Por favor, insira um número válido.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
   
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            child: Text('Cancelar', style: GoogleFonts.poppins()),
            onPressed: () {
              context.pop();
            },
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.0),
              ),
            ),
            child: Text('Salvar', style: GoogleFonts.poppins()),
            onPressed: () {
              if (formKey.currentState!.validate()) {
                final valor = double.parse(valorController.text.replaceAll(',', '.'));
                final descricao = descricaoController.text;
                Navigator.of(context).pop({
                  'valor': valor,
                  'descricao': descricao.isNotEmpty ? descricao : null,
                });
              }
            },
          ),
        ],
      );
    },
  );
}