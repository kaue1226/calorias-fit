# caloriasFit — plano completo do projeto

> Documento de produto e implementação para orientar a construção do primeiro MVP. A proposta prioriza Android, funcionamento offline e dados guardados no aparelho.

## Instrução obrigatória para a IA que executar este plano

Antes de iniciar qualquer implementação, a IA deve verificar se existe `memoria.md` na raiz do projeto `caloriasFit`. Se não existir, deve criá-lo antes de alterar ou gerar qualquer arquivo de código. Se já existir, deve lê-lo integralmente antes de trabalhar.

`memoria.md` é o registro contínuo de contexto e progresso do projeto. Ao final de cada etapa de trabalho, a IA deve atualizá-lo com:

- objetivo e escopo atuais;
- decisões confirmadas e regras de produto;
- tecnologias e estrutura implementadas;
- arquivos criados ou alterados e propósito de cada mudança;
- comandos executados e resultado observado, sem afirmar verificações que não foram feitas;
- pendências, problemas conhecidos e decisões ainda abertas;
- próximo passo concreto para continuar.

A IA deve manter as informações concisas, datadas e fiéis ao estado real do repositório. Não apagar histórico útil; corrigir entradas antigas quando ficarem incorretas e registrar a correção. Em caso de divergência, respeitar instruções mais recentes do usuário, atualizar o plano ou a memória conforme necessário e deixar a decisão explícita. Antes de encerrar uma sessão, salvar o estado atual em `memoria.md`, mesmo que a etapa tenha terminado com erro ou esteja incompleta.

Na retomada do trabalho, ler primeiro `memoria.md`, depois consultar as seções relevantes deste plano e inspecionar o estado atual dos arquivos antes de continuar. O `memoria.md` não substitui este plano: registra o que já aconteceu e o próximo passo; este documento descreve o que o produto deve fazer e como implementá-lo.

### Modelo inicial de `memoria.md`

```markdown
# Memória do projeto caloriasFit

## Estado atual
- Última atualização: AAAA-MM-DD
- Etapa atual:
- Resumo:

## Decisões confirmadas
-

## Implementado
-

## Arquivos relevantes
- `caminho/arquivo`: responsabilidade e mudanças importantes.

## Verificações executadas
- Comando/ação — resultado observado.

## Pendências e problemas conhecidos
-

## Próximo passo
1.
```

## 1. Visão do produto

O **caloriasFit** é um aplicativo pessoal de acompanhamento de alimentação e exercícios. A pessoa registra o que comeu e o que treinou, acompanha estimativas de calorias e vê sua consistência ao longo do tempo. A experiência deve incentivar a volta ao hábito com progresso claro, metas realistas e uma ofensiva configurada conforme a rotina individual.

### Objetivos do MVP

- Registrar refeições e alimentos com quantidade em gramas ou medidas comuns.
- Registrar cardio e treino, estimar calorias gastas e permitir corrigir a estimativa.
- Mostrar um resumo diário no dashboard.
- Configurar dias planejados para treinar e calcular a ofensiva sem penalizar dias de descanso programados.
- Manter os recursos principais disponíveis sem internet.
- Salvar os dados localmente no celular, sem conta ou servidor.
- Gerar um APK instalável em Android.

### Fora do primeiro MVP

- Sincronização entre aparelhos, login e backend.
- Integração com relógios, Google Fit ou Health Connect.
- Banco completo de alimentos conectado à internet.
- Planos clínicos, prescrição de dieta ou promessa de resultado de saúde.
- Publicação na Play Store; o primeiro resultado distribuível é um APK.

## 2. Recomendação tecnológica

### Stack escolhida

| Parte | Tecnologia | Motivo |
|---|---|---|
| Aplicativo | Flutter + Dart | Uma base de código mobile, interface consistente e caminho direto para Android APK; permite ampliar para iOS depois. |
| Interface | Material 3 do Flutter | Componentes acessíveis, responsivos e adequados a navegação inferior e formulários. |
| Banco local | SQLite com `sqflite` | Dados estruturados relacionados (dias, refeições, itens, exercícios e agenda), sem depender da rede. |
| Datas e formatos | `intl` | Datas, horários e números formatados para português do Brasil. |
| Estado | `provider` ou `riverpod` | Separar telas dos dados e atualizar dashboard depois de salvar registros. Escolher uma opção no início; recomendação: `provider` para reduzir a curva do MVP. |
| Catálogo de alimentos | JSON local embutido + SQLite | Catálogo próprio com estimativas por 100 g, importado no primeiro uso e pesquisável sem internet; alimentos personalizados também podem ser cadastrados. |
| Gráficos | `fl_chart` (fase posterior) | Gráficos simples de tendência semanal, sem necessidade no primeiro incremento funcional. |
| Build Android | Flutter CLI + Android SDK | Gera APK localmente. Android Studio pode fornecer SDK, emulador e ferramentas. |

Flutter documenta SQLite como opção de persistência local para Android e outros sistemas; o SQLite mantém os registros no aparelho sem exigir um serviço online. O APK pode ser gerado com `flutter build apk` depois que o ambiente Android estiver instalado e configurado. Referências: [Flutter: persistência com SQLite](https://docs.flutter.dev/cookbook/persistence/sqlite), [Flutter: build e release Android](https://docs.flutter.dev/deployment/android).

**Por que não começar com uma aplicação web/PWA:** o requisito explícito é instalar um APK e manter uso offline previsível. Flutter dá um fluxo direto para um app Android instalado. React Native com Expo também seria viável, mas não é necessário introduzir esse fluxo para este escopo.

### Diretriz visual

O estilo será minimalista, amigável e motivador, inspirado em princípios gerais de gamificação: progresso visível, pequenas conquistas e linguagem positiva. Não copiar mascote, ilustrações, ícones ou identidade visual do Duolingo. Oferecer tema claro, tema escuro e opção “seguir o sistema”, com contraste acessível nos dois temas.

### O que “offline” significa neste projeto

Todas as telas, cálculos, cadastros, catálogo e consultas funcionam localmente. Internet não é exigida para abrir ou usar o aplicativo. O catálogo inicial é incluído no APK e importado para SQLite no primeiro uso. O aplicativo não sincroniza dados com a nuvem.

Os dados no armazenamento privado do aplicativo podem ser removidos ao desinstalar o app ou limpar seus dados. Portanto, antes de uma distribuição mais ampla, incluir exportação/importação de backup local é recomendável. Não prometer recuperação automática sem nuvem.

## 3. Estrutura de navegação

Uma barra fixa inferior terá quatro destinos:

1. **Início** — dashboard do dia.
2. **Exercícios** — lista dos exercícios registrados e ação para adicionar.
3. **Alimentação** — refeições e alimentos registrados e ação para adicionar.
4. **Perfil** — dados corporais opcionais e configuração da meta da ofensiva.

No MVP, configurações de perfil e rotina podem ser abertas por um ícone no topo do dashboard. A barra inferior deve continuar visível nas três áreas principais. Formulários podem abrir como tela dedicada ou folha modal alta; em celular, tela dedicada costuma dar mais espaço e clareza.

## 4. Requisitos funcionais

### 4.1 Dashboard

O início mostra a data selecionada e um resumo que atualiza ao salvar qualquer registro:

- calorias consumidas no dia;
- calorias gastas com exercícios no dia;
- saldo informativo calculado como consumidas menos gastas;
- refeições e exercícios do dia, em cartões resumidos;
- ofensiva atual, dias planejados e próximo dia planejado;
- atalho para adicionar alimento e exercício;
- navegação para datas anteriores para consultar histórico.

O dashboard não deve chamar o saldo de “déficit” nem calcular necessidade calórica diária sem dados e método apropriados. No MVP, é apenas um resumo dos registros informados.

### 4.2 Exercícios

Cada registro tem data, hora, categoria, nome/tipo, duração, calorias estimadas, origem da estimativa e observação opcional. Categorias iniciais: **Cardio** e **Treino**.

#### Cardio

Campos:

- tipo/atividade (por exemplo: corrida, caminhada, bicicleta ou outro texto);
- distância em km;
- duração em minutos;
- ritmo médio calculado, quando distância e duração forem válidas;
- passada média opcional, em passos por km;
- calorias estimadas;
- opção para informar/substituir pelas calorias do relógio.

Fórmulas de apresentação:

- `ritmo_min_por_km = duração_minutos / distância_km` quando distância > 0;
- `passos_estimados = distância_km × passos_por_km` somente se a pessoa informou passos por km.

Calorias são uma estimativa, não uma medição. No MVP, a pessoa pode usar uma estimativa por MET configurável por atividade com peso corporal opcional: `kcal ≈ MET × 3,5 × peso_kg / 200 × duração_min`. O catálogo de MET e seus valores precisam ser identificados como aproximações; se não houver peso, pode-se usar um valor de referência configurado e exibir que é uma estimativa genérica. Alternativamente, a primeira versão pode usar calorias por minuto configuráveis por tipo de atividade. Qualquer valor manual digitado deve substituir o estimado como valor contabilizado, preservando no registro a origem e, se útil, a estimativa original.

#### Treino

Campos:

- modalidade ou nome do treino (musculação, funcional, yoga, outro);
- duração em minutos;
- calorias estimadas;
- campo opcional de calorias informadas por relógio;
- observação opcional.

Não é necessário exigir séries, repetições, carga ou grupo muscular para o primeiro MVP. Esses detalhes podem virar uma evolução sem dificultar o registro rápido.

#### Comportamento do formulário

- A categoria selecionada determina quais campos aparecem.
- O total estimado atualiza enquanto duração/distância e demais entradas mudam.
- O usuário pode ativar “informar calorias manualmente” e editar o valor.
- Validar valores positivos e unidades claramente visíveis.
- Salvar mantém o formulário e o dashboard sincronizados.
- Permitir editar e excluir registros, com confirmação antes da exclusão.

### 4.3 Alimentação

Um registro de refeição contém data, horário, tipo da refeição, lista de itens e observação opcional. Tipos iniciais: café da manhã, lanche da manhã, almoço, café da tarde/lanche, jantar e ceia. Permitir “Outro”.

Cada item contém nome do alimento, quantidade, unidade, calorias por porção/base e calorias calculadas. Opções de unidade iniciais:

- gramas (g) e mililitros (ml), quando houver densidade/valor por 100 g ou 100 ml;
- unidade;
- colher de chá, colher de sopa, xícara/copo, fatia e porção, com equivalência cadastrada para aquele alimento.

O sistema não deve assumir que uma colher ou um copo têm o mesmo peso para todos os alimentos. Para medidas caseiras, guardar a conversão específica do alimento (por exemplo, uma porção cadastrada equivale a X gramas). Mostrar a equivalência antes de calcular quando ela existir. Caso não exista, permitir registrar calorias manualmente ou escolher gramas.

Fórmula para alimento com base por 100 g/ml:

`kcal_item = quantidade_g (ou ml) × kcal_por_100 / 100`

O usuário poderá adicionar vários itens na mesma refeição. O total da refeição é a soma dos itens; o total diário é a soma das refeições daquele dia. Deve ser possível editar e excluir refeição ou item. Ao excluir um item, recalcular os totais.

O catálogo inicial é uma lista própria e local de alimentos comuns, com valores aproximados de kcal por 100 g/ml. Cada resultado deve estar marcado como estimativa, sem se apresentar como dado clínico ou exato. A pessoa pode pesquisar no catálogo offline, informar quantidade, corrigir kcal pelo rótulo e cadastrar itens próprios. A base embarcada fica em `assets/data/foods.json` e é importada para SQLite no primeiro uso; itens de refeições já registrados preservam o valor usado à época.

### 4.4 Rotina e ofensiva

A ofensiva representa **cumprimento da rotina pessoal**, não necessariamente treino diário. No Perfil, a pessoa escolhe quantos dias pretende treinar por semana (meta de 1 a 7). A meta é flexível: não exige dias fixos da semana. Cada exercício registrado conta para o progresso semanal; dias de descanso não são tratados como falha.

Regras propostas:

1. O perfil guarda a meta semanal de treinos, entre 1 e 7.
2. Cada exercício registrado (cardio ou treino) soma uma sessão na semana; para consistência diária, sessões no mesmo dia contam como um único dia ativo.
3. A ofensiva continua enquanto a pessoa cumpre a meta em semanas consecutivas; uma semana em andamento não é marcada como falha antes de terminar.
4. A interface mostra progresso da semana (por exemplo, “2 de 3 dias”), sessões restantes e comemora o cumprimento da meta.
5. Alterar a meta vale a partir da semana seguinte, para não reescrever o histórico nem facilitar mudanças retroativas.
6. A pessoa pode registrar previamente um período de pausa/descanso planejado; o período é exibido e a regra de continuidade deve ser comunicada claramente.
7. O app incentiva sem punir: linguagem acolhedora, celebrações discretas ao cumprir metas e mensagem de retomada após uma pausa, sem alertas de culpa.

**Definição de ofensiva:** contar dias planejados cumpridos consecutivos, ignorando dias de descanso e exceções registradas antes do dia começar. Se um dia planejado terminar sem exercício e sem exceção, a ofensiva é encerrada. Configurações de rotina precisam ser versionadas por data para cálculo histórico correto.

Questão importante para implementação: mudanças retroativas poderiam inflar a ofensiva. Por isso, guardar histórico de versões de rotina e não permitir que alterações atuais mudem dias passados. No MVP, não é necessário criar notificações; elas podem ser adicionadas depois, com consentimento do sistema operacional.

### 4.5 Perfil — “Meu corpo” e preferências

Configurações locais mínimas:

- idade, gênero, peso, percentual de gordura corporal e unidades, todos opcionais e armazenados localmente;
- peso atual e sua data de atualização, usados em estimativas de exercício; os demais dados só entram em cálculos quando houver uma fórmula definida e explicada;
- meta semanal de treinos (1 a 7 dias) e data de início da próxima vigência;
- formato de 12/24 horas conforme preferência do aparelho;
- edição de atividades e alimentos personalizados;
- unidade padrão de distância;
- tema: claro, escuro ou seguir o tema do sistema;
- backup/exportação local em fase posterior.

Na aba Perfil, apresentar duas áreas: **Meu corpo** (campos opcionais) e **Minha ofensiva** (meta semanal e progresso). O usuário pode usar o app sem preencher nenhum dado corporal.

Não exigir nome, e-mail, login ou dados pessoais para usar o MVP.

## 5. Modelo de dados local

Banco SQLite versionado. Datas devem ser armazenadas em formato ISO (`YYYY-MM-DD`) no fuso local para registros de dia; horários em `HH:mm` ou timestamp local acompanhado de regra de conversão definida. Valores de calorias podem ser armazenados como inteiro ou decimal consistente (recomendação: kcal arredondadas para inteiro para exibição; manter cálculo decimal até arredondar).

### Tabelas sugeridas

#### `exercise_entries`

- `id` (INTEGER PRIMARY KEY)
- `local_date` (TEXT, obrigatório)
- `time_of_day` (TEXT, obrigatório)
- `category` (`cardio` ou `training`)
- `activity_type` (TEXT)
- `duration_minutes` (REAL)
- `distance_km` (REAL, nullable)
- `steps_per_km` (REAL, nullable)
- `estimated_kcal` (REAL)
- `final_kcal` (REAL, obrigatório)
- `calorie_source` (`estimate`, `manual`, `watch`)
- `notes` (TEXT, nullable)
- `created_at`, `updated_at` (TEXT)

#### `meals`

- `id`
- `local_date`
- `time_of_day`
- `meal_type`
- `notes` (nullable)
- `created_at`, `updated_at`

#### `food_items`

- `id`
- `meal_id` (chave estrangeira para `meals`)
- `name`
- `quantity` (REAL)
- `unit` (TEXT)
- `grams_per_unit` (REAL, nullable)
- `kcal_per_100` (REAL, nullable)
- `calculated_kcal` (REAL)
- `calorie_source` (`catalog`, `custom`, `manual`)
- `created_at`, `updated_at`

#### `food_catalog` (semente inicial e alimentos pessoais)

- `id`, `name`, `base_unit`, `kcal_per_100`, `source_label`, `is_custom`
- tabela opcional relacionada para equivalências de medida, com alimento, unidade e gramas/ml por medida.

#### `routine_versions`

- `id`
- `effective_from` (TEXT, data)
- `planned_weekdays` (JSON/texto ou relação normalizada)
- `created_at`

#### `routine_exceptions`

- `id`, `local_date`, `type` (descanso/indisponível), `note`, `created_at`

#### `settings`

Preferências pequenas, como unidade e peso atual. Dados de domínio importantes ficam em tabelas próprias, não em um grande objeto de preferências.

#### `body_profile`

- um registro local único com `age_years`, `gender`, `weight_kg`, `body_fat_percent`, `updated_at`;
- todos os atributos podem ser nulos; validar limites plausíveis sem exigir preenchimento.

`routine_versions` deve guardar `weekly_training_target` (1–7) e `effective_from`. O cálculo agrupa dias ativos distintos por semana e compara com a meta vigente naquela semana.

### Integridade e migrações

- Ativar chaves estrangeiras do SQLite.
- Criar índice por `local_date` em refeições e exercícios.
- Usar transação ao salvar refeição com vários itens.
- Definir `user_version` e migrações explícitas para evoluir o schema sem apagar os dados.
- Não apagar/recriar o banco em atualização normal.

## 6. Arquitetura de código

Separar interface, regras e persistência desde o início, sem criar camadas em excesso:

```text
lib/
  main.dart
  app/
    app.dart
    theme.dart
    navigation.dart
  features/
    dashboard/
      dashboard_screen.dart
      dashboard_controller.dart
    exercises/
      exercise_list_screen.dart
      exercise_form_screen.dart
      exercise_repository.dart
      calorie_estimator.dart
    meals/
      meals_screen.dart
      meal_form_screen.dart
      meal_repository.dart
      food_calculator.dart
      open_food_facts_client.dart
    routine/
      routine_screen.dart
      streak_calculator.dart
      routine_repository.dart
    settings/
      settings_screen.dart
  data/
    app_database.dart
    migrations.dart
    models/
  shared/
    widgets/
    formatting/
```

Os nomes podem mudar durante a implementação, mas as responsabilidades devem continuar separadas:

- telas coletam e exibem dados;
- calculadoras puras calculam calorias, ritmo e ofensiva;
- repositórios fazem leitura/escrita no SQLite;
- dashboard consulta os repositórios e compõe os totais.

## 7. Fluxos principais

### Registrar exercício

1. Abrir aba **Exercícios** e tocar em **Adicionar**.
2. Escolher Cardio ou Treino.
3. Informar data, hora, atividade e duração; cardio também informa distância e passada opcional.
4. Ver a estimativa recalculada imediatamente.
5. Opcionalmente informar o valor do relógio ou editar o valor final.
6. Salvar no SQLite.
7. Atualizar lista, dashboard e ofensiva correspondente à data.

### Registrar refeição

1. Abrir aba **Alimentação** e tocar em **Adicionar refeição**.
2. Selecionar tipo, data e horário.
3. Buscar alimento local ou criar alimento personalizado.
4. Informar quantidade e unidade; ver calorias por item.
5. Adicionar outros itens se necessário.
6. Salvar refeição e itens juntos em transação.
7. Atualizar total alimentar do dia no dashboard.

### Consultar ofensiva

1. Configurar os dias planejados e a data inicial.
2. O aplicativo identifica os dias previstos no período.
3. Para cada dia planejado já encerrado, verifica exercício concluído ou exceção válida.
4. Ignora dias não planejados.
5. Mostra ofensiva atual e histórico em linguagem clara.

## 8. Etapas de implementação

### Etapa 0 — Preparar ambiente

1. Instalar Flutter SDK estável e adicionar `flutter/bin` ao PATH.
2. Instalar Android Studio e Android SDK (ou configurar Android SDK equivalente).
3. Executar `flutter doctor` e corrigir os itens Android indicados.
4. Criar o projeto `calorias_fit` com identificador de pacote próprio, por exemplo `br.com.seunome.caloriasfit` (definir antes de builds distribuídos).
5. Criar a estrutura base, tema, navegação inferior com três abas e inicialização do banco.

### Etapa 1 — Esqueleto navegável

1. Criar Início, Exercícios, Alimentação e Perfil.
2. Adicionar estado vazio útil em cada tela.
3. Aplicar tema Material 3 minimalista, nomes em português, tamanhos de toque acessíveis e layout para telas pequenas.
4. Criar paletas clara e escura e opção para acompanhar o tema do sistema.
5. Confirmar navegação e estados sem dados.

### Etapa 2 — Banco e exercícios

1. Implementar schema SQLite e migração inicial.
2. Criar modelo/repositório de exercício.
3. Criar formulário condicional para Cardio e Treino.
4. Implementar estimativa, edição manual e registro da origem das calorias.
5. Implementar lista, edição e exclusão.

### Etapa 3 — Alimentação

1. Criar tabelas de refeição, item, catálogo local e referência da fonte do alimento.
2. Implementar adição de refeição e múltiplos alimentos.
3. Implementar cálculo por 100 g/ml e equivalências específicas por alimento.
4. Permitir alimento personalizado e calorias manuais.
5. Adicionar busca local no catálogo embutido e opção de cadastrar alimentos personalizados.
6. Implementar edição, exclusão e totais.

### Etapa 4 — Dashboard

1. Consultar totais por dia no banco.
2. Mostrar consumidas, gastas e saldo informativo.
3. Mostrar cartões de refeições e exercícios com atalhos.
4. Permitir mudar a data consultada.
5. Atualizar os dados depois de inclusão, edição ou remoção.

### Etapa 5 — Rotina e ofensiva

1. Implementar cadastro opcional dos dados corporais em SQLite.
2. Implementar meta semanal de 1–7 dias e versão com início de vigência.
3. Criar calculadora da sequência de semanas com metas cumpridas, sem contar duas sessões no mesmo dia como dois dias ativos.
4. Mostrar progresso da semana e celebração ao atingir a meta.
5. Revisar a linguagem motivacional para incentivar retomada sem culpa.

### Etapa 6 — Acabamento e APK

1. Tratar campos vazios, teclado, validação e estados de carregamento/erro.
2. Revisar acessibilidade, contraste, rótulos e formatos brasileiros.
3. Implementar exportação e importação de backup local antes de uso prolongado (recomendado).
4. Gerar APK de release com `flutter build apk --release`.
5. Entregar o arquivo em `build/app/outputs/flutter-apk/app-release.apk` e instruções de instalação.

## 9. Critérios de aceite do MVP

- O app abre e navega pelas quatro abas sem internet.
- Registros persistem depois de fechar e reabrir o aplicativo.
- Cardio calcula ritmo quando distância e duração estão preenchidas.
- Exercício mostra estimativa e permite informar valor manual ou de relógio.
- Uma refeição aceita vários itens e atualiza os totais corretamente.
- Medidas caseiras só convertem quando a equivalência do alimento está definida.
- Catálogo inicial de alimentos pode ser pesquisado sem internet e os valores são apresentados como estimativas.
- Alimentos personalizados e alterações manuais ficam persistidos localmente.
- Dashboard reflete inclusão, edição e exclusão de registros.
- Rotina semanal ignora dias de descanso e exceções válidas na ofensiva.
- Perfil permite salvar idade, gênero, peso e percentual de gordura corporal opcionais no SQLite.
- Meta semanal de 1–7 dias mostra progresso e mantém a ofensiva quando a meta é cumprida por semanas consecutivas.
- Alterar a meta só afeta semanas futuras e não altera o histórico anterior.
- APK release é produzido e instala em aparelho Android compatível.
- Erros de entrada não encerram o aplicativo nem gravam registros inválidos.

## 10. Decisões de produto a confirmar antes de codificar a parte final

Estas escolhas podem ser configuradas durante o projeto, mas precisam ficar explícitas:

1. O primeiro lançamento será somente Android ou também precisa de iPhone depois?
2. A ofensiva deve contar treinos planejados cumpridos (recomendado) ou qualquer atividade física registrada?
3. Para estimar calorias, a pessoa aceita cadastrar peso corporal opcional ou prefere estimativa genérica por atividade?
4. O catálogo inicial de alimentos deve ser pequeno e editável, ou o usuário fornecerá uma lista própria?
5. Qual estilo visual inicial: energético/colorido, minimalista ou escuro?

## 11. Riscos e decisões para manter simples

- **Estimativas variam:** peso, intensidade e equipamento alteram gasto real. Sempre rotular como estimativa e permitir correção.
- **Medidas caseiras variam:** colher, copo e fatia dependem do alimento e do tamanho. Usar equivalência por alimento e permitir g/ml.
- **Ofensiva pode frustrar:** não tratar descanso planejado como falha; tornar regras visíveis e não alterar histórico retroativamente.
- **Dados ficam no aparelho:** sem nuvem, troca de celular e desinstalação podem perder histórico. Priorizar backup local antes de divulgar amplamente.
- **Base de alimentos tem licença e qualidade:** verificar procedência, permissão de redistribuição e fonte dos valores antes de incluir uma base de terceiros no APK.
- **Escopo pode crescer:** manter relógios, notificações, dieta automatizada e sincronização fora do primeiro ciclo para entregar primeiro um diário confiável.

## 12. Referências oficiais

- [Flutter — persistir dados com SQLite](https://docs.flutter.dev/cookbook/persistence/sqlite)
- [Flutter — escolher armazenamento para o app](https://docs.flutter.dev/data-and-backend/persistence/choose-a-database)
- [Flutter — build e release Android](https://docs.flutter.dev/deployment/android)

## 13. Decisões já confirmadas

- A ofensiva conta treinos planejados cumpridos; basta registrar ao menos um exercício (cardio ou treino) no dia planejado. Dias de descanso configurados não interrompem a sequência.
- Peso corporal será opcional para estimar calorias gastas; a pessoa pode editar/substituir a estimativa, inclusive pelo valor do relógio.
- O catálogo é próprio, vem embutido no APK e é salvo em SQLite. Os valores são estimativas por 100 g/ml, com cadastro manual e edição local.
- Interface minimalista e amigável, com inspiração em princípios gerais de gamificação, sem reutilizar a identidade visual do Duolingo; oferecer tema claro, escuro e seguir o sistema.
- Navegação inferior terá quatro páginas, incluindo Perfil. Perfil contém “Meu corpo” (idade, gênero, peso e percentual de gordura corporal opcionais) e “Minha ofensiva” (meta semanal flexível de 1–7 dias).
- A ofensiva semanal conta dias distintos com exercício (cardio ou treino), compara com a meta e mantém sequência em semanas consecutivas cumpridas; gamificação deve motivar sem culpa ou cópia visual do Duolingo.
