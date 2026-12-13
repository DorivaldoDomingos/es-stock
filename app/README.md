# app/
App Flutter do ES Stock, no padrão models / controllers / views, a consumir a API REST.

```
lib/
├── main.dart, routes.dart
├── models/        # Artigo, Movimento (+ filtro e resultado), Estatistica; fromJson da API
├── controllers/   # artigo, movimento, utilizador, estatistica e dados (carregam da API e guardam em memória)
├── services/      # api_service.dart (pedidos HTTP, token, erros) e notificacao_service.dart (aviso de stock baixo)
└── views/         # ecrãs, tema e widgets reutilizáveis
tool/configurar_android.dart   # Android: permissões (internet, câmara, notificações) e Gradle
test/widget_test.dart
```

## Executar

Com a base de dados e o servidor a correr (ver README principal):

> **Windows:** se aparecer "impellerc failure: Could not write file ... stretch_effect.frag", o caminho da pasta é demasiado comprido (limite de 260 caracteres). Faça duplo clique em `COMPILAR_TELEMOVEL.bat`: copia a app para `C:\es\app` e instala no telemóvel.

```bash
flutter create .                       # só da primeira vez
flutter pub get
dart run tool/configurar_android.dart  # só para Android; seguro de repetir
flutter run -d chrome
```

Login de teste: `dorivaldo.domingos@electrosmart.pt` (gestor) ou `alcides.sequeira@electrosmart.pt` (operador), palavra-passe `EsStock2026!`.

O endereço do servidor aparece no rodapé do login e pode ser mudado ali. Emulador Android: `http://10.0.2.2:3000`. Telemóvel real: o IP do computador, na mesma rede Wi-Fi.

## Caminhos para testar

1. **Saída:** entrar como Alcides, tocar no botão do QR, introduzir `ES-SEN-0023`, registar saída de 3 unidades com destino. O artigo passa para os Alertas.
2. **Entrada:** na ficha do mesmo artigo, registar entrada de 3. Sai dos Alertas.
3. **Conta nova:** no login tocar em «Criar conta», preencher e entrar; a conta é de operador.
4. **Gestor:** entrar como Dorivaldo, Artigos → Novo artigo (o código é gerado) e Início → Estatísticas e stock mínimo → Aplicar sugestão.
5. **Editar artigo (gestor):** abrir a ficha de um artigo → menu ⋮ → Editar artigo; alterar nome, categoria, localização, unidade ou stock mínimo. O código QR não muda.
6. **Conta de funcionário (gestor):** Início → iniciais → O meu perfil → Criar conta de funcionário, com perfil Operador ou Gestor.
7. **Notificação:** deixar um artigo no stock mínimo (por exemplo, uma saída); no máximo ao fim de um minuto aparece o aviso. Ver `../docs/notificacoes.md`.

## Dependências

`http` (pedidos à API), `shared_preferences` (guarda o endereço do servidor), `qr_flutter` (gerar o QR do artigo), `mobile_scanner` (ler o QR com a câmara; no browser não é usado) e `flutter_local_notifications` (aviso de stock baixo no Android).
