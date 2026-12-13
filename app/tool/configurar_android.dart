// Prepara o Android para usar a API, a câmara e as notificações.
// Executar na pasta da app, depois de "flutter create ." e "flutter pub get":
//   dart run tool/configurar_android.dart
import 'dart:io';

void main() {
  final manifesto = File('android/app/src/main/AndroidManifest.xml');
  if (!manifesto.existsSync()) {
    stderr.writeln('Não encontrei android/app/src/main/AndroidManifest.xml. '
        'Corra primeiro "flutter create ." na pasta da app.');
    exit(1);
  }

  _configurarManifesto(manifesto);
  _configurarGradle();
}

void _configurarManifesto(File ficheiro) {
  var texto = ficheiro.readAsStringSync();
  var alterado = false;

  const permissoes = [
    '<uses-permission android:name="android.permission.INTERNET"/>',
    '<uses-permission android:name="android.permission.CAMERA"/>',
    // Android 13 ou superior: permissão para mostrar notificações
    '<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>',
  ];
  for (final p in permissoes) {
    final nome = RegExp(r'android:name="([^"]+)"').firstMatch(p)!.group(1)!;
    if (!texto.contains(nome)) {
      texto = texto.replaceFirst('<application', '$p\n    <application');
      alterado = true;
    }
  }

  // a API em http (sem certificado) precisa disto a partir do Android 9
  if (!texto.contains('usesCleartextTraffic')) {
    texto = texto.replaceFirst(
        '<application', '<application android:usesCleartextTraffic="true"');
    alterado = true;
  }

  if (alterado) {
    ficheiro.writeAsStringSync(texto);
    stdout.writeln('AndroidManifest.xml atualizado.');
  } else {
    stdout.writeln('AndroidManifest.xml já estava configurado.');
  }
}

// O plugin das notificações precisa de "core library desugaring" ativo no Gradle.
void _configurarGradle() {
  final kts = File('android/app/build.gradle.kts');
  final groovy = File('android/app/build.gradle');
  final ficheiro = kts.existsSync() ? kts : (groovy.existsSync() ? groovy : null);
  if (ficheiro == null) {
    stderr.writeln('Não encontrei android/app/build.gradle(.kts). '
        'Ative o desugaring à mão (ver docs/notificacoes.md).');
    return;
  }

  var texto = ficheiro.readAsStringSync();
  if (texto.contains('coreLibraryDesugaring')) {
    stdout.writeln('${ficheiro.path} já estava configurado.');
    return;
  }

  final eKts = ficheiro.path.endsWith('.kts');
  final ativar = eKts
      ? 'isCoreLibraryDesugaringEnabled = true'
      : 'coreLibraryDesugaringEnabled true';
  final dependencia = eKts
      ? 'coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")'
      : "coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.1.4'";

  final bloco = RegExp(r'compileOptions\s*\{');
  if (!bloco.hasMatch(texto)) {
    stderr.writeln('Não encontrei "compileOptions" em ${ficheiro.path}. '
        'Ative o desugaring à mão (ver docs/notificacoes.md).');
    return;
  }
  texto = texto.replaceFirstMapped(
      bloco, (m) => '${m.group(0)}\n        $ativar');
  texto = '$texto\ndependencies {\n    $dependencia\n}\n';
  ficheiro.writeAsStringSync(texto);
  stdout.writeln('${ficheiro.path} atualizado (desugaring ativo).');
}
