<div class="capa">

![](imagens/logo-iade.png){.logo}

# ES STOCK — GESTÃO DE INVENTÁRIO COM CÓDIGO QR

<p class="sub">Manual do Utilizador (3.ª entrega)</p>
<p class="emp">ElectroSmart Solutions, S.A. (empresa fictícia)</p>

<p class="f"><b>Universidade:</b> Universidade Europeia</p>
<p class="f"><b>Faculdade:</b> IADE — Faculdade de Design, Tecnologia e Comunicação</p>
<p class="f"><b>Unidade Curricular:</b> Projeto Mobile</p>
<p class="f"><b>Curso:</b> Licenciatura em Engenharia Informática</p>
<p class="f"><b>Ano letivo:</b> 2026–2027 (3.º semestre)</p>
<p class="f"><b>Grupo:</b> 07</p>
<p class="f"><b>Localização:</b> Campus Empresarial — Algarve, Portugal</p>
<p class="f"><b>Ferramenta de implementação:</b> Flutter/Dart, Node.js e MySQL</p>
<p class="f"><b>Repositório GitHub:</b> <a href="https://github.com/DorivaldoDomingos/es-stock">https://github.com/DorivaldoDomingos/es-stock</a></p>
<p class="f"><b>Mockups no Figma:</b> <a href="https://www.figma.com/design/iTl0La3VYJ54sVbYtJSMl0">https://www.figma.com/design/iTl0La3VYJ54sVbYtJSMl0</a></p>

<hr>

<p class="f"><b>Membros do grupo:</b></p>
<p class="m">1 — Alcides Sequeira — N.º 20252127</p>
<p class="m">2 — Dorivaldo Domingos — N.º 20252018</p>
<p class="m">3 — Vladmir Benoliel — N.º 20251897</p>

<div class="dt"><p><b>Docente:</b></p><p>Fábio Guilherme</p><p style="margin-top:6mm">Dezembro de 2026</p></div>

</div>

# 1. Para que serve a aplicação

O ES Stock permite controlar o material do armazém com o telemóvel. Lê-se o QR Code do artigo, vê-se o stock e regista-se uma **entrada** (material que chega de um fornecedor) ou uma **saída** (material entregue a um cliente). A app avisa quando um artigo chega ao stock mínimo e guarda todos os movimentos num histórico.

**Quem usa:** o **operador** regista movimentos e consulta; o **gestor** faz o mesmo e ainda cria e edita artigos, cria contas de funcionários e vê as estatísticas.


# 2. Antes de começar

1. O computador do grupo (servidor) tem de estar ligado, com a API a correr (`npm start`) e o MySQL ativo.
2. O telemóvel Android tem de estar na **mesma rede Wi-Fi** do computador.
3. Na primeira vez, indica-se o **endereço do servidor** no ecrã de login, por exemplo `http://192.168.1.25:3000` (o IP do computador).
4. Contas de teste (palavra-passe `EsStock2026!`): gestor `dorivaldo.domingos@electrosmart.pt`; operadores `alcides.sequeira@electrosmart.pt` e `vladmir.benoliel@electrosmart.pt`.

# 3. Entrar na aplicação

![Ecrã de login](imagens/manual/01_login.png){width=26%}

1. Escreve o **email** e a **palavra-passe**.
2. Confirma o **endereço do servidor** (aparece por baixo do botão).
3. Toca em **Entrar**.

**Criar conta:** toca em **Criar conta**, preenche nome, email e palavra-passe. As contas novas são sempre de **operador**; o gestor é criado pelo grupo.

![Criar conta (mockup)](imagens/manual/02_registo.png){width=26%}

# 4. Ecrã inicial

![Início](imagens/manual/03_inicio.png){width=26%}

Mostra o teu nome e perfil, o resumo («N movimentos hoje · N unidades saíram nos últimos 7 dias»), os atalhos **Ler QR Code**, **Artigos**, **Alertas** e **Histórico**, e os artigos em alerta. Toca nas **iniciais** (canto superior) para abrir **O meu perfil** ou **Terminar sessão**.

# 5. Consultar artigos

![Lista de artigos](imagens/manual/04_artigos.png){width=26%}

1. Toca em **Artigos**.
2. Pesquisa pelo **nome** ou pelo **código** e filtra por **categoria**.
3. Toca num artigo para ver a ficha: categoria, localização, fornecedor mais recente, stock atual, stock mínimo e estado (**ok**, **baixo** ou **sem stock**).

# 6. Registar uma saída (material entregue a um cliente)

![Ler QR Code](imagens/manual/05_ler_qr.png){width=26%}

1. Toca em **Ler QR Code** e aponta a câmara para a etiqueta. Se não conseguires ler, toca em **Introduzir código** e escreve-o (exemplo: `ES-CAB-0107`).
2. A app mostra a ficha do artigo. Toca em **Registar saída**.

![Registar saída](imagens/manual/06_registar_saida.png){width=26%}

3. Indica a **quantidade** e escolhe o **cliente**.
4. Toca em **Confirmar saída**. Se a quantidade for maior do que o stock, a app recusa e diz quantas unidades existem.

![Confirmação](imagens/manual/07_confirmacao.png){width=26%}

5. O ecrã de confirmação mostra o stock antes e depois (por exemplo, «Stock: 7 → 2») e avisa se o artigo ficou no mínimo.

# 7. Registar uma entrada (material que chega de um fornecedor)

O processo é igual ao da saída: lê o QR Code, toca em **Registar entrada**, indica a **quantidade**, escolhe o **fornecedor** e toca em **Confirmar entrada**. O stock aumenta.

# 8. Alertas

![Alertas](imagens/manual/08_alertas.png){width=26%}

**Alertas** lista os artigos com stock igual ou abaixo do mínimo, do mais crítico para o menos crítico. É a lista do que é preciso repor.

![Aviso de stock baixo](imagens/manual/16_aviso_stock.png){width=26%}

**Aviso automático.** Enquanto a sessão está iniciada, a app confirma o stock de minuto a minuto. Quando um artigo fica sem stock ou no mínimo, aparece uma **notificação** no telemóvel (também com a app em segundo plano) e uma faixa «Stock baixo» dentro da app. Cada artigo só é avisado uma vez, até o stock voltar a subir. Na primeira vez, o Android pede autorização para enviar notificações: aceita. Com a app fechada não há aviso.

# 9. Histórico

![Histórico e filtros](imagens/manual/09_historico.png){width=26%}

Mostra todas as entradas e saídas, da mais recente para a mais antiga, com o artigo, a quantidade, quem registou, o cliente ou fornecedor e o stock depois do movimento. Toca em **Filtros** para escolher o tipo (entrada ou saída), o período e o utilizador, e em **Limpar** para voltar à lista completa.

# 10. Cadastrar um material novo (gestor)

![Novo artigo](imagens/manual/10_novo_artigo.png){width=26%}

1. Em **Artigos**, toca em **Novo artigo**.
2. Preenche **nome**, **categoria**, **localização**, **unidade** e **stock mínimo**. O código `ES-XXX-0000` é gerado pelo servidor.
3. **Material que já tem código** (QR ou código de barras de fábrica): em **Ler QR Code**, lê o código. Se não existir, a app mostra **Material não registado** e o gestor toca em **Cadastrar** para o criar com esse código.
4. Toca em **Guardar**.

![Etiqueta QR](imagens/manual/11_etiqueta_qr.png){width=26%}

5. Na ficha do artigo, abre **QR Code do artigo** e toca em **Imprimir etiqueta** para gerar a etiqueta (70 × 50 mm) em PDF.

# 11. Estatísticas e stock mínimo (gestor)

![Estatísticas](imagens/manual/12_estatisticas.png){width=26%}

**Estatísticas e stock mínimo** mostra o consumo semanal médio de cada artigo e o desvio padrão, e sugere um stock mínimo calculado por simulação de Monte Carlo (cobre 95% dos casos). A sugestão serve de apoio: quem decide é o gestor.

# 12. Editar um artigo (gestor)

![Editar artigo](imagens/manual/14_editar_artigo.png){width=26%}

1. Abre a ficha do artigo e toca no menu **⋮**, depois em **Editar artigo** (só aparece ao gestor).
2. Altera o **nome**, a **categoria**, a **localização**, a **unidade** ou o **stock mínimo**.
3. Toca em **Guardar alterações**. A ficha volta a abrir com os dados novos.

O **código QR não muda**, por isso as etiquetas já impressas continuam a funcionar. O stock não se edita aqui: altera-se com entradas e saídas.

# 13. Criar a conta de um funcionário (gestor)

![Nova conta de funcionário (mockup)](imagens/manual/15_nova_conta.png){width=26%}

1. Em **O meu perfil**, toca em **Criar conta de funcionário**.
2. Preenche o **nome**, o **email**, a **palavra-passe inicial** (mínimo 8 caracteres), o **perfil** (Operador ou Gestor) e, se quiseres, o **cargo**.
3. Toca em **Criar conta**. A tua sessão não muda; a pessoa já pode entrar com o email e a palavra-passe.

# 14. O meu perfil

![O meu perfil](imagens/manual/13_perfil.png){width=26%}

Mostra o teu número de funcionário, nome, cargo, perfil, NIF, email, telefone e morada. Toca em **Terminar sessão** para sair. O gestor vê também o botão **Criar conta de funcionário**.

# 15. Problemas frequentes

| Problema | O que fazer |
|---|---|
| «Erro de servidor» ou a app não liga | Confirma que o computador está ligado, que a API corre e que o telemóvel está na mesma rede Wi-Fi. Corrige o endereço do servidor no login |
| A câmara não abre | Aceita a permissão da câmara nas definições da app; se falhar, usa **Introduzir código** |
| «Stock insuficiente» | A saída não pode ser maior do que o stock; confirma a quantidade |
| «Material não registado» | O código ainda não existe; peça ao gestor para o cadastrar |
| «Demasiadas tentativas falhadas» | Depois de 10 palavras-passe erradas seguidas, o acesso com esse email fica bloqueado 15 minutos. Espera ou pede ao gestor para confirmar a palavra-passe |
| Não recebo avisos de stock baixo | Confirma que aceitaste as notificações nas definições do Android e que a sessão está iniciada; com a app fechada não há aviso |
| Esqueci-me da palavra-passe | Peça ao grupo para a repor (a recuperação automática não está disponível nesta versão) |
