# MemÃ³ria do projeto caloriasFit

## Estado atual
- Ãšltima atualizaÃ§Ã£o: 2026-12-28
- Etapa atual: Flutter baixado e extraÃ­do; validar SDK e preparar Android toolchain.
- Resumo: o plano foi aprovado pelo usuÃ¡rio. A pasta `test` Ã© a raiz do projeto, com plano, memÃ³ria e primeiros arquivos Flutter.

## DecisÃµes confirmadas
- Aplicativo `caloriasFit`, inicialmente para Android, com Flutter/Dart e SQLite local.
- As telas principais sÃ£o InÃ­cio/dashboard, ExercÃ­cios e AlimentaÃ§Ã£o, com navegaÃ§Ã£o inferior.
- ExercÃ­cios podem ser cardio ou treino. A estimativa de calorias pode usar peso corporal opcional e o valor final pode ser editado/substituÃ­do pelo valor do relÃ³gio.
- AlimentaÃ§Ã£o aceita refeiÃ§Ãµes, horÃ¡rio e vÃ¡rios itens, com gramas/medidas caseiras e calorias calculadas.
- A ofensiva conta um dia planejado como cumprido quando existe ao menos um exercÃ­cio registrado (cardio ou treino); dias de descanso planejados nÃ£o interrompem a sequÃªncia.
- Busca de alimentos no Open Food Facts Ã© opcional, online e sem login para leitura; resultados selecionados ficam salvos no SQLite para uso offline. Cadastro manual permanece disponÃ­vel.
- Estilo minimalista e amigÃ¡vel, inspirado em princÃ­pios gerais de gamificaÃ§Ã£o, sem copiar a identidade visual do Duolingo. Tema claro, escuro ou seguir o sistema.
- Antes de cada sessÃ£o, ler esta memÃ³ria e o plano. Atualizar esta memÃ³ria ao fim de cada etapa.

## Implementado
- Plano completo em `PLANO_CALORIASFIT.md`.
- NavegaÃ§Ã£o inferior com InÃ­cio, ExercÃ­cios e AlimentaÃ§Ã£o em `lib/main.dart`.
- Primeira estrutura visual do dashboard, tema claro/escuro/seguir sistema (a escolha ainda nÃ£o persiste apÃ³s encerrar o app) e telas vazias orientativas.
- InicializaÃ§Ã£o do SQLite e schema inicial para exercÃ­cios, refeiÃ§Ãµes, alimentos, equivalÃªncias, rotina, exceÃ§Ãµes e configuraÃ§Ãµes em `lib/data/app_database.dart`.
- Manifesto de dependÃªncias e `.gitignore` inicial.

## Arquivos relevantes
- `PLANO_CALORIASFIT.md`: escopo do produto, stack, regras, arquitetura, etapas e critÃ©rios de aceite.
- `memoria.md`: estado persistente do projeto e instruÃ§Ãµes de continuidade.
- `pubspec.yaml`: dependÃªncias Flutter, SQLite e configuraÃ§Ã£o do pacote.
- `lib/main.dart`: entrada, temas e navegaÃ§Ã£o principal.
- `lib/data/app_database.dart`: conexÃ£o e schema SQLite inicial.
- `.gitignore`: arquivos gerados e locais nÃ£o versionÃ¡veis.

## VerificaÃ§Ãµes executadas
- `Get-ChildItem -Force C:\Users\kaue.padilha\Desktop\test`: encontrou o plano e nenhum cÃ³digo inicial.
- `Get-Command flutter` e `Get-Command dart`: nÃ£o encontrou executÃ¡veis no PATH.
- `Get-Command git`: Git disponÃ­vel em `C:\Program Files\Git\cmd\git.exe`.
- Verificados caminhos comuns de Flutter, Android Studio e Android SDK; nÃ£o encontrados.
- `Get-Command winget`: Windows Package Manager disponÃ­vel.
- `winget install --id Google.AndroidStudio --exact --accept-source-agreements --accept-package-agreements`: instalaÃ§Ã£o concluÃ­da apÃ³s confirmaÃ§Ã£o de administrador.
- Android Studio foi confirmado instalado em `C:\Program Files\Android\Android Studio`.
- Manifesto oficial do Flutter baixado em `C:\Users\kaue.padilha\Desktop\tooling\releases_windows.json`; release estÃ¡vel selecionada: 3.50.4.
- Segundo download do Flutter feito com `curl.exe` e arquivo extraÃ­do em `C:\Users\kaue.padilha\Desktop\tooling\flutter`; `flutter\bin\flutter.bat` existe. Hash/versÃ£o ainda precisam ser confirmados; a primeira tentativa anterior produziu arquivo invÃ¡lido e foi substituÃ­da.
- NÃ£o foi possÃ­vel executar `flutter create`, `flutter pub get`, anÃ¡lise Dart nem gerar APK porque Flutter/Dart/Android SDK nÃ£o estÃ£o instalados. Nenhuma compilaÃ§Ã£o foi afirmada.

## PendÃªncias e problemas conhecidos
- Ainda nÃ£o foi confirmado que o SDK Flutter extraÃ­do passa no hash oficial nem que `flutter --version` executa.
- Android Studio estÃ¡ instalado, mas Android SDK/platform-tools ainda nÃ£o foram confirmados.
- A pasta ainda nÃ£o contÃ©m os arquivos de plataforma Android que `flutter create` gera; precisam ser criados pelo Flutter CLI.
- O schema estÃ¡ na primeira versÃ£o e ainda nÃ£o hÃ¡ repositÃ³rios, formulÃ¡rios de cadastro, CRUD nem cÃ¡lculos conectados Ã s telas.
- A busca Open Food Facts requer conexÃ£o; o restante do MVP deve funcionar offline.

## PrÃ³ximo passo
1. Confirmar hash do ZIP Flutter contra o manifesto e executar `flutter --version` e `flutter doctor`.
2. Configurar Android SDK, licenÃ§as e ferramentas Android; executar `flutter create .` preservando os arquivos existentes e obter dependÃªncias.
2. Validar a compilaÃ§Ã£o inicial e depois implementar cadastro de exercÃ­cios, alimentaÃ§Ã£o e dashboard conforme `PLANO_CALORIASFIT.md`.

## Retomada â€” 2026-12-28
- O Flutter SDK 3.50.4 e Dart 3.14.4 foram extraÃ­dos; o ZIP bate com o hash SHA-256 do manifesto oficial.
- Android command-line tools foram baixadas, hash conferido, licenÃ§as aceitas, e platform-tools/platform Android 36/build-tools 36.0.0 instalados.
- Android Studio estÃ¡ instalado. Flutter CLI ficou preso na tentativa de criar arquivos Android dentro do sandbox; ainda nÃ£o foi criado APK.
- PrÃ³xima aÃ§Ã£o: repetir criaÃ§Ã£o do projeto Flutter Android com rede habilitada e preservar os arquivos lib/pubspec.yaml existentes.

## ImplementaÃ§Ã£o MVP â€” 2026-12-28
- Flutter CLI gerou o diretÃ³rio `android/` em `test`; dependÃªncias obtidas com `flutter pub get`.
- Criado `lib/data/local_repository.dart` com persistÃªncia de exercÃ­cios, refeiÃ§Ãµes/itens, exclusÃ£o e totais via SQLite.
- Criado `lib/features/log_screens.dart` com formulÃ¡rio de cardio/treino e formulÃ¡rio offline para refeiÃ§Ãµes/alimentos em gramas e kcal por 100 g; listas do dia e exclusÃ£o.
- `lib/main.dart` usa as telas funcionais de ExercÃ­cios e AlimentaÃ§Ã£o. O dashboard ainda nÃ£o estÃ¡ conectado aos totais reais.
- `flutter analyze`: zero erros; dois avisos informativos sobre `material.dart` deprecado no Flutter 3.50.4.
- `flutter build apk --release` estÃ¡ em execuÃ§Ã£o e ainda nÃ£o retornou. Nenhum APK foi confirmado como gerado.
- PendÃªncias MVP: conectar totais ao dashboard, rotina/ofensiva, persistÃªncia de tema, busca Open Food Facts com cache, correÃ§Ãµes de UX/acessibilidade e finalizar build APK.
- PrÃ³ximo passo: aguardar o build, corrigir erros se houver, ligar dashboard aos totais e gerar APK.

## SolicitaÃ§Ã£o do usuÃ¡rio â€” 2026-12-28
- O usuÃ¡rio pediu que o estado atual fosse registrado na memÃ³ria e perguntou pelo caminho do APK.
- Antes de informar um caminho, verificar se `build\app\outputs\flutter-apk\app-release.apk` existe e tem tamanho maior que zero.
- Build release anterior ainda estava em execuÃ§Ã£o na Ãºltima observaÃ§Ã£o; confirmar a sessÃ£o/processo antes de declarar o resultado.
- VerificaÃ§Ã£o posterior: o processo/sessÃ£o do build terminou, mas `build\app\outputs\flutter-apk\app-release.apk` nÃ£o existe; nÃ£o hÃ¡ APK disponÃ­vel ainda. A saÃ­da final do processo nÃ£o foi capturada, portanto repetir o build para obter um resultado verificÃ¡vel.

## MudanÃ§a de localizaÃ§Ã£o â€” 2026-12-28
- O usuÃ¡rio moveu as pastas para `C:\Users\kaue.padilha\Desktop\Desktop\Projeto\test` e `C:\Users\kaue.padilha\Desktop\Desktop\Projeto\tooling`.
- Android SDK/Flutter foram encontrados lado a lado em `Projeto\tooling`.
- Atualizado `test\android\local.properties` para apontar ao Flutter e Android SDK no novo local.
- O build anterior nÃ£o deixou APK; rastros em `build/` contÃªm caminhos antigos, entÃ£o limpar e compilar de novo a partir do novo local.

## Caminhos atualizados e build release â€” 2026-12-28
- Raiz atual do projeto: `C:\Users\kaue.padilha\Desktop\Desktop\Projeto\test`.
- Ferramentas atuais: `C:\Users\kaue.padilha\Desktop\Desktop\Projeto\tooling`.
- `android/local.properties` atualizado para apontar ao Flutter SDK e Android SDK em `Projeto\tooling`.
- `flutter clean` e `flutter pub get` concluÃ­ram no novo caminho.
- `flutter analyze` terminou com zero erros e dois avisos informativos sobre `material.dart` depreciado pelo Flutter 3.50.4.
- `flutter build apk --release` concluiu com sucesso; APK gerado em `build\app\outputs\flutter-apk\app-release.apk`, tamanho 49.193.636 bytes (46,9 MB).
- PrÃ³ximas melhorias: conectar os totais reais ao dashboard, implementar a configuraÃ§Ã£o/contagem da ofensiva, persistir tema, integrar busca Open Food Facts e validar o APK instalado em aparelho Android.

## Novas especificaÃ§Ãµes confirmadas â€” 2026-12-29
- NavegaÃ§Ã£o inferior passa a ter quatro pÃ¡ginas: InÃ­cio, ExercÃ­cios, AlimentaÃ§Ã£o e Perfil.
- Perfil terÃ¡ a Ã¡rea â€œMeu corpoâ€, com idade, gÃªnero, peso e percentual de gordura corporal, todos opcionais e salvos localmente no SQLite.
- Perfil tambÃ©m terÃ¡ â€œMinha ofensivaâ€: meta semanal flexÃ­vel de 1 a 7 dias de treino, sem exigir dias fixos.
- A ofensiva compara os dias ativos distintos de cada semana com a meta; cardio e treino contam, mas duas sessÃµes no mesmo dia contam como um dia ativo. A sequÃªncia se mantÃ©m em semanas consecutivas que atingem a meta. Semana em andamento nÃ£o falha antes de terminar; mudanÃ§as de meta valem a partir da semana seguinte.
- MotivaÃ§Ã£o deve usar progresso visÃ­vel e celebraÃ§Ãµes amigÃ¡veis, com incentivo Ã  retomada sem culpa e sem copiar identidade visual do Duolingo.
- `PLANO_CALORIASFIT.md` atualizado com essas regras, navegaÃ§Ã£o, persistÃªncia e critÃ©rios de aceite.
- Ainda nÃ£o implementado no cÃ³digo: quarta aba, perfil corporal, meta semanal e cÃ¡lculo/visual da ofensiva. PrÃ³ximos passos de implementaÃ§Ã£o devem considerar migraÃ§Ã£o SQLite e novas telas.

## ImplementaÃ§Ã£o Perfil/ofensiva â€” 2026-12-29
- `PLANO_CALORIASFIT.md` atualizado com as especificaÃ§Ãµes do Perfil e meta semanal de treino.
- Banco migrou para schema versÃ£o 2: `body_profile` para os atributos corporais opcionais e `weekly_training_target` em `routine_versions`.
- RepositÃ³rio adicionou leitura/gravaÃ§Ã£o do perfil, alteraÃ§Ã£o da meta com inÃ­cio na semana seguinte e cÃ¡lculo de dias ativos distintos/progresso de ofensiva semanal.
- Criada tela Perfil com â€œMeu corpoâ€ e â€œMinha ofensivaâ€; navegaÃ§Ã£o inferior agora tem quatro destinos.
- Dashboard lÃª totais reais de alimentaÃ§Ã£o e exercÃ­cio do SQLite.
- `flutter analyze`: zero erros, apenas avisos informativos de depreciaÃ§Ã£o de `material.dart` no Flutter 3.50.4.
- APK release atualizado com sucesso em `build\app\outputs\flutter-apk\app-release.apk`, tamanho 49.242.976 bytes (47,0 MB), compilado em 2026-12-29.
- Ainda falta testar instalaÃ§Ã£o/execuÃ§Ã£o em dispositivo Android e implementar cache de busca Open Food Facts. A escolha do tema ainda nÃ£o persiste ao reiniciar.

## Fechamento do escopo solicitado â€” 2026-12-29
- ConcluÃ­dos: dashboard com totais SQLite e progresso semanal da ofensiva; Perfil com dados corporais opcionais; seleÃ§Ã£o de tema persistida; adicionar/editar/excluir exercÃ­cios e refeiÃ§Ãµes; cÃ¡lculo de estimativa para exercÃ­cios usando peso opcional do Perfil (com sobrescrita manual); busca online Open Food Facts sob aÃ§Ã£o explÃ­cita e cache dos produtos escolhidos no SQLite; backup JSON exportar/restaurar, com confirmaÃ§Ã£o antes de substituir os dados.
- Busca OFF envia User-Agent `caloriasFit/0.1.0 (offline nutrition diary)`; validar o fluxo com rede real em aparelho e substituir/adicionar contato do app ao User-Agent antes de distribuiÃ§Ã£o pÃºblica, conforme pedido da API.
- `flutter analyze`: sem erros, apenas avisos informativos de depreciaÃ§Ã£o global de `material.dart` emitidos pelo Flutter 3.50.4.
- APK release compilado em 2026-12-29: `build\app\outputs\flutter-apk\app-release.apk`, 51.113.627 bytes (48,7 MB).
- LimitaÃ§Ãµes restantes: validaÃ§Ã£o em dispositivo fÃ­sico nÃ£o feita (ADB nÃ£o iniciou no ambiente); mediÃ§Ãµes caseiras exigem conversÃ£o informada no fluxo, catÃ¡logo pode depender dos dados colaborativos da API; idade/gÃªnero/gordura corporal sÃ£o guardados mas ainda nÃ£o entram nas fÃ³rmulas de gasto; datas sÃ£o registradas para o dia atual e nÃ£o hÃ¡ seletor de data/histÃ³rico no MVP.
- PrÃ³xima sessÃ£o deve comeÃ§ar lendo este arquivo. PrÃ³ximo passo de qualidade: conferir UX em Android real e decidir ajustes finos com o usuÃ¡rio.

## Ajustes da solicitaÃ§Ã£o â€” 2026-12-29
- Corrigida causa provÃ¡vel da API nÃ£o funcionar no APK: adicionada permissÃ£o `android.permission.INTERNET` ao manifesto Android. A busca mantÃ©m o fluxo simples de uma chamada GET ao endpoint de pesquisa do Open Food Facts, sem conta nem chave, acionada por botÃ£o e com os itens selecionados em cache local.
- O Ã­cone de fogo existente na ofensiva agora fica laranja e recebe brilho suave quando hÃ¡ progresso/uma sequÃªncia ativa; fica neutro quando nÃ£o hÃ¡ atividade.
- Dashboard ganhou o cartÃ£o `Saldo do dia = calorias consumidas - calorias gastas`, mantendo os dois cartÃµes de totais individuais.
- `flutter analyze`: sem erros, trÃªs avisos informativos de depreciaÃ§Ã£o de `material.dart`.
- APK atualizado e compilado: `build\app\outputs\flutter-apk\app-release.apk`, 51.113.987 bytes.
- Confirmar/validar a API em aparelho Android real ainda depende de instalar e usar o APK com internet; nÃ£o havia dispositivo ADB disponÃ­vel neste ambiente.

## Estado mais recente â€” 2026-12-29
- Ãšltimo pedido concluÃ­do: consertar busca da API, destacar ofensiva com fogo e adicionar saldo calÃ³rico diÃ¡rio ao dashboard.
- Manifesto Android inclui `android.permission.INTERNET`; `aapt dump permissions` confirmou a permissÃ£o dentro do APK.
- O APK mais recente Ã© `C:\Users\kaue.padilha\Desktop\Desktop\Projeto\test\build\app\outputs\flutter-apk\app-release.apk` (51.113.987 bytes).
- O saldo exibido Ã© consumidas menos gastas (por exemplo, 300 âˆ’ 200 = 100 kcal).
- O Ã­cone de fogo permanece o mesmo; sua cor/glow muda com atividade/ofensiva.
- `flutter analyze` sem erros; avisos informativos de API Flutter deprecated permanecem.
- Busca Open Food Facts ainda nÃ£o foi validada em aparelho Android real com internet; essa Ã© a prÃ³xima verificaÃ§Ã£o externa ao cÃ³digo.

## CatÃ¡logo totalmente offline â€” 2026-12-29
- A pedido do usuÃ¡rio, removida a dependÃªncia `http`, removida a permissÃ£o INTERNET do Android e excluÃ­do o cliente Open Food Facts.
- Criado `assets/data/foods.json` com 111 alimentos e estimativas de kcal por 100 g/ml; JSON validado com PowerShell. O app importa a lista para SQLite no primeiro uso e oferece busca local no formulÃ¡rio de refeiÃ§Ã£o.
- Registros antigos do catÃ¡logo de origem Open Food Facts sÃ£o removidos no seed; os snapshots de refeiÃ§Ãµes anteriores sÃ£o mantidos.
- Tela de busca agora diz â€œBuscar no catÃ¡logo offlineâ€ e identifica valores como estimativas; ainda permite cadastro manual.
- Plano atualizado para retirar API externa e descrever catÃ¡logo prÃ³prio embutido.
- `flutter analyze`: sem erros; trÃªs avisos informativos sobre `material.dart` deprecado.
- APK release compilado: `build\app\outputs\flutter-apk\app-release.apk`, 50.246.453 bytes (47,9 MB).
- Verificar o conteÃºdo do APK: confirmar asset JSON incluÃ­do e ausÃªncia de `android.permission.INTERNET` no manifesto compilado.


## GitHub — 2026-12-29
- `git init -b main` executado na raiz atual do projeto.
- Remoto `origin` configurado para `https://github.com/kaue1226/calorias-fit.git`.
- Git Credential Manager autenticou a conta `kaue1226` usando validação no navegador.
- `git ls-remote` confirmou que o remoto está acessível e ainda sem branches.
- README criado e 33 arquivos de projeto staged. `android/local.properties`, build/, `.dart_tool/` e ferramentas não entram no commit.
- Autor local do repositório definido como Kaue Padilha, `kaue1226@users.noreply.github.com`.
- Próximos passos: commit inicial, push de `main` e confirmar remoto.
- Commit inicial `1cdea0d` foi enviado com sucesso para `origin/main`; branch local acompanha `origin/main`.

## Revisão de documentação — 2026-12-29
- `PLANO_CALORIASFIT.md` cobre visão, requisitos, navegação, stack, arquitetura, schema SQLite, fluxos, fases, critérios de aceite e riscos. Atualizada a seção de decisões para registrar as escolhas já confirmadas em vez de perguntas pendentes.
- `README.md` explica recursos, dependências, execução e geração do APK.
- Este arquivo mantém o histórico em ordem cronológica; para o estado atual vale a seção mais recente, que substitui decisões anteriores (em especial, catálogo local em lugar de API externa).
- Mudança documental será enviada para `origin/main`.
