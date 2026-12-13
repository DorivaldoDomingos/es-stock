# Notificação local de stock baixo

## O que faz
Quando a sessão está iniciada, a app pede os dados à API de minuto a minuto. Se um artigo ficar **sem stock** ou **no mínimo ou abaixo**, aparece:

- uma **notificação do Android** (também com a app em segundo plano), e
- uma **faixa dentro da app**, em qualquer ecrã.

Cada artigo só é avisado uma vez; se voltar a ter stock acima do mínimo e descer outra vez, é avisado de novo. Ao terminar a sessão a vigilância pára.

## Limite assumido
É uma notificação **local**: só funciona enquanto a app está aberta ou em segundo plano e o Android não a fechou. Não há notificações push com a app fechada (isso exigiria um serviço externo, como o Firebase).

## Ficheiros
- `app/lib/services/notificacao_service.dart`: toda a lógica (único ficheiro que usa o plugin).
- `app/lib/main.dart`: liga a faixa dentro da app (`scaffoldMessengerKey`).
- `app/lib/views/home_view.dart`: começa a vigiar ao abrir o ecrã principal e pára ao sair.
- `app/pubspec.yaml`: pacote `flutter_local_notifications` (versão 18).
- `app/tool/configurar_android.dart`: acrescenta a permissão `POST_NOTIFICATIONS` e ativa o *core library desugaring* no Gradle.

## Instalar (uma vez)
Na pasta `app`:

```
flutter pub get
dart run tool/configurar_android.dart
flutter run
```

O script é seguro de repetir. Na primeira vez, o Android 13 ou superior pergunta se a app pode enviar notificações: aceitar.

## Testar
1. Entrar com `dorivaldo.domingos@electrosmart.pt`. Os artigos que já estão em alerta (por exemplo ES-ALM-0003) aparecem logo.
2. Registar uma saída que deixe um artigo no mínimo, ou editar o stock mínimo dele. No máximo ao fim de um minuto aparece o aviso.

## Se o build falhar
O plugin é a única parte nova que mexe em ficheiros do Android. Se `flutter run` der erro de Gradle ou de *desugaring*:

1. Abrir `android/app/build.gradle(.kts)` e confirmar que existem `isCoreLibraryDesugaringEnabled = true` (ou `coreLibraryDesugaringEnabled true`) dentro de `compileOptions` e a linha `coreLibraryDesugaring(...)` em `dependencies`.
2. Para desistir das notificações do sistema sem perder o resto: em `pubspec.yaml` apagar a linha `flutter_local_notifications`, e em `notificacao_service.dart` apagar o `import` do plugin, `_plugin`, `_prepararSistema` e o bloco "notificação do Android" em `_avisar`. A faixa dentro da app continua a funcionar.
