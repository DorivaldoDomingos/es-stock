import 'package:flutter/material.dart';
import '../controllers/utilizador_controller.dart';
import '../routes.dart';
import '../services/api_service.dart';
import 'tema/app_theme.dart';
import 'widgets/botoes.dart';

// Ficha de quem fez login: abre ao tocar nas iniciais (por exemplo «DD») no início.
class PerfilView extends StatefulWidget {
  const PerfilView({super.key});

  @override
  State<PerfilView> createState() => _PerfilViewState();
}

class _PerfilViewState extends State<PerfilView> {
  late Future<Map<String, dynamic>> _ficha;

  @override
  void initState() {
    super.initState();
    _ficha = UtilizadorController.ficha();
  }

  // NIF em grupos de três: 213 243 547
  String _nif(String nif) {
    if (nif.length != 9) return nif;
    return '${nif.substring(0, 3)} ${nif.substring(3, 6)} ${nif.substring(6)}';
  }

  String _texto(Object? valor) {
    final t = valor?.toString().trim() ?? '';
    return t.isEmpty ? '—' : t;
  }

  Widget _linha(IconData icone, String titulo, String valor, {bool mono = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, size: 20, color: AppColors.muted),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.muted)),
                const SizedBox(height: 2),
                Text(valor,
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        fontFamily: mono ? 'monospace' : null)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _conteudo(Map<String, dynamic> f) {
    final id = f['id'];
    final perfil = '${f['perfil'] ?? ''}';
    final nome = _texto(f['nome']);
    final idTexto = 'F-${id.toString().padLeft(4, '0')}';
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: Column(
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: AppColors.blue,
                child: Text(UtilizadorController.iniciais,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w800)),
              ),
              const SizedBox(height: 12),
              Text(nome,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(_texto(f['cargo']),
                  style: const TextStyle(color: AppColors.muted)),
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: perfil == 'gestor'
                      ? AppColors.lime
                      : AppColors.infoBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(perfil.isEmpty ? '' : perfil.toUpperCase(),
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppColors.navy)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              _linha(Icons.badge_outlined, 'ID de funcionário', idTexto,
                  mono: true),
              const Divider(height: 1),
              _linha(Icons.work_outline, 'Cargo', _texto(f['cargo'])),
              const Divider(height: 1),
              _linha(Icons.verified_user_outlined, 'Perfil de acesso',
                  perfil.isEmpty ? '—' : perfil),
              const Divider(height: 1),
              _linha(Icons.numbers, 'NIF',
                  f['nif'] == null ? '—' : _nif('${f['nif']}')),
              const Divider(height: 1),
              _linha(Icons.email_outlined, 'Email', _texto(f['email'])),
              const Divider(height: 1),
              _linha(Icons.phone_outlined, 'Telefone', _texto(f['telefone'])),
              const Divider(height: 1),
              _linha(Icons.location_on_outlined, 'Morada', _texto(f['morada'])),
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (UtilizadorController.gestor) ...[
          BotaoPrincipal(
            texto: 'Criar conta de funcionário',
            icone: Icons.person_add_alt_1,
            onPressed: () => Navigator.pushNamed(context, Rotas.novaConta),
          ),
          const SizedBox(height: 10),
        ],
        BotaoSecundario(
          texto: 'Terminar sessão',
          icone: Icons.logout,
          onPressed: () {
            UtilizadorController.sair();
            Navigator.pushNamedAndRemoveUntil(
                context, Rotas.login, (route) => false);
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('O meu perfil')),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _ficha,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            final erro = snapshot.error;
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                    erro is ApiErro
                        ? erro.mensagem
                        : 'Não foi possível carregar o perfil.',
                    textAlign: TextAlign.center),
              ),
            );
          }
          return _conteudo(snapshot.data!);
        },
      ),
    );
  }
}
