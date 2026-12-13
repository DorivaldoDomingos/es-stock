import 'package:flutter/material.dart';
import '../controllers/utilizador_controller.dart';
import '../services/api_service.dart';
import 'widgets/avisos.dart';
import 'widgets/botoes.dart';
import 'widgets/campos.dart';

// Conta de funcionário criada pelo gestor, com o perfil e o cargo à escolha.
class NovaContaView extends StatefulWidget {
  const NovaContaView({super.key});

  @override
  State<NovaContaView> createState() => _NovaContaViewState();
}

class _NovaContaViewState extends State<NovaContaView> {
  final _nome = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _cargo = TextEditingController();
  String _perfil = 'Operador';
  bool _aCriar = false;

  @override
  void dispose() {
    _nome.dispose();
    _email.dispose();
    _password.dispose();
    _cargo.dispose();
    super.dispose();
  }

  Future<void> _criar() async {
    final nome = _nome.text.trim();
    final email = _email.text.trim();
    if (nome.length < 2) {
      mostrarErro(context, 'Indique o nome completo.');
      return;
    }
    if (!email.contains('@') || !email.contains('.')) {
      mostrarErro(context, 'Indique um email válido.');
      return;
    }
    if (_password.text.length < 8) {
      mostrarErro(context, 'A palavra-passe precisa de pelo menos 8 caracteres.');
      return;
    }

    setState(() => _aCriar = true);
    try {
      await UtilizadorController.criarConta(
        nomeCompleto: nome,
        email: email,
        palavraPasse: _password.text,
        perfil: _perfil.toLowerCase(),
        cargo: _cargo.text,
      );
      if (!mounted) return;
      mostrarMensagem(context, 'Conta criada para $nome ($_perfil).');
      Navigator.pop(context);
    } on ApiErro catch (e) {
      if (!mounted) return;
      setState(() => _aCriar = false);
      mostrarErro(context, e.mensagem);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nova conta de funcionário')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CampoTexto(
                etiqueta: 'Nome completo',
                dica: 'Ex.: Maria Santos',
                icone: Icons.person_outline,
                controller: _nome,
              ),
              CampoTexto(
                etiqueta: 'Email',
                dica: 'nome@electrosmart.pt',
                icone: Icons.mail_outline,
                controller: _email,
                teclado: TextInputType.emailAddress,
              ),
              CampoTexto(
                etiqueta: 'Palavra-passe inicial (mínimo 8 caracteres)',
                icone: Icons.lock_outline,
                controller: _password,
                password: true,
              ),
              CampoSelecao(
                etiqueta: 'Perfil de acesso',
                dica: 'Escolha o perfil',
                icone: Icons.verified_user_outlined,
                valor: _perfil,
                opcoes: const ['Operador', 'Gestor'],
                onChanged: (v) => setState(() => _perfil = v),
              ),
              CampoTexto(
                etiqueta: 'Cargo (opcional)',
                dica: 'Ex.: Chefe de armazém',
                icone: Icons.work_outline,
                controller: _cargo,
              ),
              const Aviso(
                'O gestor pode criar artigos, editá-los e ver as estatísticas. O operador regista entradas e saídas.',
                informativo: true,
              ),
              const SizedBox(height: 16),
              BotaoPrincipal(
                texto: _aCriar ? 'A criar conta...' : 'Criar conta',
                onPressed: _aCriar ? null : _criar,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
