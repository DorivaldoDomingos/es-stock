import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../controllers/artigo_controller.dart';
import '../controllers/dados_controller.dart';
import '../models/artigo.dart';

// Avisa quando um artigo chega ao stock mínimo ou fica sem stock.
// Enquanto a app está aberta (com a sessão iniciada) volta a pedir os dados à API
// de minuto a minuto. Cada artigo só é avisado uma vez, até o stock voltar a subir.
// O aviso aparece como notificação do Android e também como faixa dentro da app.
// Se as notificações do sistema falharem, a faixa dentro da app continua a funcionar.
class NotificacaoService {
  // usada pelo MaterialApp para mostrar a faixa em qualquer ecrã
  static final GlobalKey<ScaffoldMessengerState> mensageiro =
      GlobalKey<ScaffoldMessengerState>();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const Duration _intervalo = Duration(minutes: 1);

  static bool _sistemaPronto = false;
  static bool _ativo = false;
  static Timer? _vigia;
  static final Set<int> _jaAvisados = <int>{};

  // notificações do sistema só no Android (na web e no ambiente de testes não existem)
  static bool get _suportado =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static Future<void> _prepararSistema() async {
    if (!_suportado || _sistemaPronto) return;
    try {
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      await _plugin.initialize(const InitializationSettings(android: android));
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      _sistemaPronto = true;
    } catch (e) {
      debugPrint('Notificações do sistema indisponíveis: $e');
    }
  }

  // começa a vigiar o stock (chamado quando o ecrã principal abre)
  static Future<void> iniciar() async {
    _ativo = true;
    await _prepararSistema();
    if (!_ativo) return; // a sessão terminou enquanto se preparava
    _vigia?.cancel();
    await _verificar();
    if (!_ativo) return;
    _vigia?.cancel();
    _vigia = Timer.periodic(_intervalo, (_) => _atualizar());
  }

  // para de vigiar (sessão terminada)
  static void parar() {
    _ativo = false;
    _vigia?.cancel();
    _vigia = null;
    _jaAvisados.clear();
  }

  static Future<void> _atualizar() async {
    try {
      await DadosController.carregarTudo();
    } catch (_) {
      return; // sem ligação ou sessão expirada: tenta de novo no minuto seguinte
    }
    if (_ativo) await _verificar();
  }

  static Future<void> _verificar() async {
    final alertas = ArtigoController.alertas();
    final ids = alertas.map((a) => a.id).toSet();
    // artigos que recuperaram stock podem ser avisados outra vez no futuro
    _jaAvisados.removeWhere((id) => !ids.contains(id));

    final novos = alertas.where((a) => !_jaAvisados.contains(a.id)).toList();
    if (novos.isEmpty) return;
    _jaAvisados.addAll(novos.map((a) => a.id));
    await _avisar(novos);
  }

  static String _corpo(List<Artigo> novos) {
    if (novos.length == 1) {
      final a = novos.first;
      return a.semStock
          ? '${a.nome}: sem stock.'
          : '${a.nome}: ${a.stock} ${a.unidade} (mínimo ${a.stockMinimo}).';
    }
    final nomes = novos.take(3).map((a) => a.nome).join(', ');
    final resto = novos.length > 3 ? ' e mais ${novos.length - 3}' : '';
    return '${novos.length} artigos precisam de reposição: $nomes$resto.';
  }

  static Future<void> _avisar(List<Artigo> novos) async {
    final texto = _corpo(novos);

    // faixa dentro da app
    mensageiro.currentState?.showSnackBar(
      SnackBar(
        content: Text('Stock baixo · $texto'),
        duration: const Duration(seconds: 6),
      ),
    );

    // notificação do Android (aparece também com a app em segundo plano)
    if (!_sistemaPronto) return;
    try {
      await _plugin.show(
        1,
        'Stock baixo',
        texto,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'stock_baixo',
            'Stock baixo',
            channelDescription: 'Avisos de artigos abaixo do stock mínimo',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
      );
    } catch (e) {
      debugPrint('Não foi possível mostrar a notificação: $e');
    }
  }
}
