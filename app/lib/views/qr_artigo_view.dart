import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../models/artigo.dart';
import '../routes.dart';
import 'tema/app_theme.dart';
import 'widgets/botoes.dart';
import 'widgets/avisos.dart';

class QrArtigoView extends StatelessWidget {
  final Artigo artigo;

  const QrArtigoView({super.key, required this.artigo});

  // o tipo de letra padrão do PDF não tem acentos: tira-os só na etiqueta
  static String _semAcentos(String t) {
    const de = 'áàâãäéèêëíìîïóòôõöúùûüçñÁÀÂÃÄÉÈÊËÍÌÎÏÓÒÔÕÖÚÙÛÜÇÑ';
    const para = 'aaaaaeeeeiiiiooooouuuucnAAAAAEEEEIIIIOOOOOUUUUCN';
    final b = StringBuffer();
    for (final c in t.split('')) {
      final i = de.indexOf(c);
      b.write(i >= 0 ? para[i] : c);
    }
    return b.toString();
  }

  // etiqueta 70 x 50 mm com o QR Code, o código e o nome; abre o ecrã de impressão
  // do Android (imprimir, guardar como PDF ou partilhar)
  Future<void> _imprimir(BuildContext context) async {
    try {
      final doc = pw.Document();
      doc.addPage(
        pw.Page(
          pageFormat:
              const PdfPageFormat(70 * PdfPageFormat.mm, 50 * PdfPageFormat.mm),
          margin: const pw.EdgeInsets.all(8),
          build: (ctx) => pw.Center(
            child: pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.center,
              children: [
                pw.BarcodeWidget(
                  barcode: pw.Barcode.qrCode(),
                  data: artigo.codigo,
                  width: 92,
                  height: 92,
                ),
                pw.SizedBox(height: 4),
                pw.Text(artigo.codigo,
                    style: const pw.TextStyle(
                        fontSize: 11, fontWeight: pw.FontWeight.bold)),
                pw.Text(_semAcentos(artigo.nome),
                    textAlign: pw.TextAlign.center,
                    maxLines: 2,
                    style: const pw.TextStyle(fontSize: 8)),
              ],
            ),
          ),
        ),
      );
      await Printing.layoutPdf(
        name: 'etiqueta-${artigo.codigo}',
        onLayout: (_) async => doc.save(),
      );
    } catch (_) {
      if (context.mounted) {
        mostrarMensagem(context, 'Não foi possível abrir a impressão.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('QR Code do artigo')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  QrImageView(
                    data: artigo.codigo,
                    size: 220,
                    backgroundColor: Colors.white,
                  ),
                  const SizedBox(height: 12),
                  Text(artigo.codigo,
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'monospace')),
                  Text(artigo.nome,
                      style: const TextStyle(color: AppColors.muted)),
                ],
              ),
            ),
            const Spacer(),
            BotaoSecundario(
              texto: 'Imprimir etiqueta',
              icone: Icons.print_outlined,
              onPressed: () => _imprimir(context),
            ),
            const SizedBox(height: 10),
            BotaoPrincipal(
              texto: 'Registar entrada',
              onPressed: () => Navigator.pushNamed(context, Rotas.entrada,
                  arguments: artigo),
            ),
          ],
        ),
      ),
    );
  }
}
