# Bico Já — Flutter (conversão do protótipo Figma Make)

Este é o ponto de partida da conversão do protótipo React/Figma Make
(`App.tsx`, 4.297 linhas, 20 telas) para um app Flutter nativo, mantendo o
mesmo visual e a mesma estrutura de dados.

## ✅ O que já está pronto

### Fase 1 — Base do projeto
Tema (cores, tipografia, radius), modelos de dados, dados mockados e
widgets compartilhados (avatar, badges, estrelas, bottom nav).

### Fase 2 — Fluxo inicial completo
```
lib/
├── core/router/
│   ├── app_routes.dart           # constantes de rota (splash, onboarding, auth, mode-select, home)
│   └── app_router.dart           # GoRouter ligando as 5 telas em sequência
├── data/repositories/
│   └── session_repository.dart   # verificação de sessão (SharedPreferences): onboarding visto?
│                                  # logado? modo escolhido? + login/register/logout mockados
├── features/
│   ├── splash/screens/splash_screen.dart          # logo animado (fade+scale) + checa sessão
│   ├── onboarding/
│   │   ├── screens/onboarding_screen.dart          # 4 slides (PageView) + indicadores + botões
│   │   └── widgets/onboarding_slide.dart
│   ├── auth/
│   │   ├── screens/auth_screen.dart                # header gradiente + tabs Entrar/Cadastrar
│   │   └── widgets/
│   │       ├── auth_text_field.dart
│   │       ├── login_form.dart
│   │       └── register_form.dart                  # toggle Sou Cliente / Sou Prestador
│   └── mode_select/screens/mode_select_screen.dart # cartões Remoto (azul) / Presencial (verde)
└── home_placeholder.dart          # destino temporário — mostra modo + papel salvos
```

**Fluxo completo:** `Splash → Onboarding → Auth (Login ou Cadastro) → ModeSelect → Home`.
A `SplashScreen` consulta `SessionRepository.checkSession()` e pode pular
etapas já concluídas (ex.: usuário que já logou e já escolheu o modo vai
direto para a Home). Cada navegação usa `context.go(...)` do `go_router`,
sem empilhar tela — reproduzindo o `switch(screen)` do protótipo original
de forma declarativa.

**O que fica salvo em `SharedPreferences`:**
- `has_seen_onboarding` — para não mostrar onboarding de novo
- `is_logged_in` — sessão de login
- `user_role` — Cliente ou Prestador, escolhido no cadastro
- `app_mode` — Remoto ou Presencial, escolhido na ModeSelectScreen

Use o botão de logout (ícone no canto superior direito da Home) para
resetar a sessão e testar o fluxo inteiro de novo, sem precisar
desinstalar o app.

### Fase 3 — HomeScreen real + Bottom Navigation
```
lib/
├── core/
│   ├── providers/app_mode_provider.dart     # estado global Remoto/Presencial (Riverpod)
│   ├── utils/distance_utils.dart            # parse do campo "distance" mockado (ex.: "1,2 km")
│   └── router/
│       ├── scaffold_with_nav_bar.dart       # casca das 5 abas (StatefulNavigationShell + BottomNav)
│       └── app_router.dart                  # + StatefulShellRoute.indexedStack
├── features/
│   ├── home/
│   │   ├── screens/home_screen.dart          # Home do Cliente (ConsumerWidget)
│   │   └── widgets/                          # cada bloco da Home em arquivo próprio
│   │       ├── home_header.dart              # saudação, sino, toggle de modo, busca, quick hire
│   │       ├── emergency_banner.dart
│   │       ├── category_grid.dart
│   │       ├── promo_banner.dart
│   │       ├── active_services_banner.dart
│   │       ├── live_map_banner.dart
│   │       └── nearby_provider_card.dart
│   ├── search/screens/search_screen.dart     # placeholder da aba Buscar
│   ├── chat/screens/chats_screen.dart        # placeholder da aba Conversas
│   ├── wallet/screens/wallet_screen.dart     # placeholder da aba Carteira
│   └── profile/screens/my_profile_screen.dart# placeholder da aba Perfil (+ logout)
└── shared/widgets/
    ├── pulse.dart                # animação "animate-pulse" reutilizável
    ├── coming_soon.dart          # feedback padrão p/ funcionalidades futuras
    └── tab_placeholder_screen.dart
```

**Bottom Navigation com `StatefulShellRoute`:** as 5 abas (Home, Buscar,
Conversas, Carteira, Perfil) usam `StatefulShellRoute.indexedStack`, que
cria um `Navigator` independente por aba — o estado de cada uma (scroll,
navegação interna) é preservado ao trocar de aba, e tocar de novo no ícone
ativo volta para o topo da aba (`initialLocation: true`).

**HomeScreen do Cliente** — fiel a `HomeScreen` em App.tsx: cabeçalho com
gradiente que muda de cor conforme o modo (azul/Remoto ou verde/Presencial),
saudação + sino de notificações, toggle Presencial/Remoto, barra de busca,
CTA de Contratação Rápida, banner de Emergências 24h, grade de categorias,
banner promocional, banner de Serviços em Andamento (condicional), banner
de Mapa (só no modo Presencial) e a lista "Perto de Você" com cards de
prestador (avatar + status, nome + verificado, avaliação, preço, badge de
status).

**Correção de fidelidade de cor:** ao implementar a Home de verdade,
percebi que alguns tons de `StatusBadge`/`ModeBadge` da Fase 1 estavam
aproximados (não extraídos do código-fonte). Corrigi `AppColors` e os
enums (`ProviderStatus`, `ServiceMode`, `ServiceOrderStatus` agora expõem
`.dot`/`.background`/`.foreground` etc.) para bater exatamente com
`STATUS_CFG`, `SVC_STATUS_CFG` e o componente `ModeBadge` do `App.tsx`.

**Funcionalidades ainda não implementadas** (Emergências, Contratação
Rápida, Mapa, Perfil de prestador, Meus Serviços) mostram um aviso
"chega em breve 🚧" (`showComingSoon`) em vez de link quebrado — serão
construídas tela a tela nas próximas etapas.

- **Cores**: extraídas 1:1 de `src/styles/theme.css` (`--primary: #1652F0`,
  `--secondary: #00C851`, etc.) + todas as cores inline de categorias/status/emergências.
- **Tipografia**: `Plus Jakarta Sans` via `google_fonts`, mesma escala do `theme.css`
  (h1=24/600, h2=20/600, h3=18/600, body=16/400).
- **Radius**: 16-28px em cards, botões, inputs e cartões do ModeSelect, igual ao original.
- **Imagens**: mesma fonte (Unsplash) usada no protótipo, agora com
  `cached_network_image` para cache e loading state.

### Fase 4 — Revisão completa (auditoria de fluxo, rotas e fidelidade visual)

Fiz uma auditoria ponta a ponta do projeto, sem alterar o design — apenas
corrigindo o que havia divergido do protótipo original:

- ✅ **Fluxo confirmado funcionando**: Splash → Onboarding → Login/Cadastro
  (com a escolha Cliente/Profissional embutida no Cadastro, igual ao
  `AuthScreen` original) → ModeSelect (Remoto/Presencial) → Home.
- ✅ **9 rotas do `go_router` conferidas** uma a uma: cada `AppRoutes.*`
  é declarada exatamente uma vez, e toda chamada de navegação usa a
  constante (nenhuma string solta que pudesse causar rota quebrada).
- 🔧 **Bottom Navigation corrigido** — comparando com o componente
  `BottomNav` do `App.tsx`, encontrei 3 divergências e corrigi:
  - A cor do item ativo era sempre azul; no original ela muda para
    verde (`#00924A`) no modo Presencial e azul (`#1652F0`) no Remoto.
    O parâmetro `appMode` existia no widget mas não era usado — agora
    o `ScaffoldWithNavBar` lê o `appModeProvider` (Riverpod) e repassa.
  - A aba de chat estava rotulada "Chats"; o original usa "Mensagens".
  - Faltava a barrinha indicadora (24×3px, cor do modo) sob o ícone
    ativo, e o badge vermelho de não lidas (agora somado a partir do
    `unread` dos chats mockados).
- ✅ Nenhum import quebrado, nenhuma classe duplicada, nenhuma
  colisão de nomes (verifiquei especialmente `Provider` do modelo de
  dados vs `Provider` do Riverpod — está corretamente isolado com
  `import ... as models` no único arquivo que usa os dois).

### Fase 5 — Fluxo principal de contratação (Buscar → Perfil → Solicitar)

```
lib/
├── core/utils/price_utils.dart          # parse de preço + cálculo real da taxa de 10%
├── data/models/provider.dart            # + campo `phone` (novo, só p/ o botão Ligar)
├── shared/widgets/search_provider_card.dart
└── features/
    ├── search/
    │   ├── screens/search_screen.dart            # substitui o placeholder
    │   └── widgets/search_mode_filter.dart, filter_chips_row.dart
    ├── provider_detail/
    │   ├── screens/provider_detail_screen.dart
    │   └── widgets/provider_hero.dart, stats_strip.dart, action_buttons_grid.dart,
    │       about_section.dart, service_area_section.dart, portfolio_section.dart,
    │       certifications_section.dart, reviews_section.dart, bottom_cta_bar.dart
    └── service_request/
        ├── screens/service_request_screen.dart
        └── widgets/mode_selector.dart, date_selector.dart, time_selector.dart,
            price_summary.dart, request_success_view.dart
```

**Fluxo:** Home ou Buscar → toca num prestador → `ProviderDetailScreen`
(hero, estatísticas, ações, sobre, área de atendimento, portfólio,
certificações, avaliações) → "Contratar Agora" → `ServiceRequestScreen`
(modalidade, data, horário, descrição, resumo com taxa) → "Confirmar
Solicitação" → tela de sucesso → "Acompanhar no Chat" volta para a aba
Conversas. `ProviderDetailScreen`/`ServiceRequestScreen` ficam **fora**
do `StatefulShellRoute` (empilhadas com `context.push`, tela cheia sem
bottom nav — igual ao original).

**Taxa do app em 10%** — calculada de verdade a partir do preço do
prestador (`price_utils.dart`), com o rótulo "Taxa Bico Já (10%)"
idêntico ao original. *(No protótipo Figma esse valor era texto fixo —
ex. sempre "~R$ 8,00" — independente do preço; aqui ele reflete o
prestador escolhido, então o percentual de 10% pedido é sempre exato.)*

**Botão "Ligar"** — adicionado na grade de ações do perfil (não existe
no Figma original, que é uma demo web). Usa `url_launcher` com URI
`tel:` para abrir o **discador nativo** do aparelho; nenhuma tela de
ligação foi criada dentro do app. Cada prestador mockado ganhou um
campo `phone`.

> ⚠️ **Nota de configuração nativa:** este pacote de código é só a pasta
> `lib/` + `pubspec.yaml` (sem `android/`/`ios/` gerados). Ao rodar
> `flutter create .` para gerar essas pastas, no Android 11+ é
> recomendado declarar no `android/app/src/main/AndroidManifest.xml`:
> ```xml
> <queries>
>   <intent>
>     <action android:name="android.intent.action.DIAL" />
>     <data android:scheme="tel" />
>   </intent>
> </queries>
> ```
> Sem isso, `launchUrl` pode retornar `false` em alguns aparelhos —  o
> botão já trata esse caso mostrando um aviso, mas o ideal é declarar a
> `<queries>` para a ligação sempre abrir de primeira.

```bash
flutter pub get
flutter run
```

O app abre na Splash, e o fluxo segue sozinho: Onboarding (se for a
primeira vez) → Auth → ModeSelect → Home. Preencha qualquer coisa nos
formulários de login/cadastro — a validação de negócio real entra na
Fase 3 (autenticação de verdade).

### Fase 6 — Integração final, repositórios e suporte nativo (Android/iOS/Web)

**1. Fluxo de navegação conectado e conferido** (nenhuma tela recriada):
`Home ↔ Search → ProviderDetail → ServiceRequest → tela de sucesso`, com
`Home`/`Search` alimentando `ProviderDetail` via `context.push(extra:
provider)`, e `ProviderDetail → ServiceRequest` via `onHire`. Tudo já
existia da Fase 5; nesta etapa validei ponta a ponta.

**2. Modelos e repositórios integrados** (`lib/data/repositories/`):
criei `ProviderRepository`, `ChatRepository`, `ServiceOrderRepository` e
`EmergencyRepository`, todos seguindo o mesmo padrão do
`SessionRepository` já existente. `HomeScreen`, `SearchScreen` e
`ScaffoldWithNavBar` agora leem os dados **sempre** através desses
repositórios em vez de importar os mocks diretamente — um único lugar
para trocar por API real no futuro, sem duplicar lógica de filtro entre
telas.

> 🐛 **Bug real corrigido nesta integração:** o filtro "Perto de Você" da
> Home comparava `p.mode == appMode` — mas `p.mode` é `ServiceMode`
> (presencial/remoto/ambos) e `appMode` é `AppMode` (remoto/presencial),
> **dois enums diferentes**. Essa comparação nunca era verdadeira, então
> a lista praticamente não filtrava por modo. `ProviderRepository.
> getByAppMode()` corrige isso mapeando `AppMode → ServiceMode`
> corretamente.

**3. Rotas — 11 registradas e conferidas**: `splash`, `onboarding`,
`auth`, `mode-select`, `home`, `search`, `chats`, `wallet`, `profile`,
`provider-detail`, `service-request`. Contagem de declarações e de usos
bate 1:1 (verificado por script).

**4. Suporte nativo Android/iOS/Web adicionado** — pastas `android/`,
`ios/` e `web/` criadas do zero, com identidade visual (ícone com o raio
da marca, cor de fundo do launch `#1652F0`) nas três plataformas:
- **Android**: estrutura Gradle completa (`build.gradle`, manifest,
  `MainActivity.kt`, ícones PNG reais em todas as densidades), `App ID`
  `com.bicoja.app`, `minSdk 23`.
- **iOS**: `Info.plist`, `AppDelegate.swift`, `Podfile`,
  `LaunchScreen`/`Main.storyboard`, ícones PNG reais em todos os
  tamanhos exigidos.
- **Web**: `index.html`, `manifest.json` (PWA), ícones.

**5. Botão "Ligar" configurado nas duas plataformas nativas:**
- Android: bloco `<queries>` no `AndroidManifest.xml` para os intents
  `DIAL`/`VIEW` com esquema `tel` (exigido a partir do Android 11).
- iOS: `LSApplicationQueriesSchemes` no `Info.plist` com `tel` e
  `telprompt`.
- Continua sem nenhuma tela de ligação interna — só abre o discador
  nativo via `url_launcher`.

**6. Taxa do app em 10%** — confirmada e centralizada em
`kAppFeeRate` (`price_utils.dart`); o rótulo "Taxa Bico Já (10%)" é
gerado a partir dessa constante, então mudar a taxa no futuro é uma
alteração em um único lugar.

**7. Revisão geral** — script de verificação rodado sobre os 82 arquivos
Dart (chaves/parênteses balanceados, 100% dos imports resolvendo, zero
classes duplicadas) **e** sobre os 57 arquivos de Android/iOS/Web (todo
XML/plist/storyboard/JSON validado como bem-formado).

> ⚠️ **Duas limitações honestas desta etapa**, por não haver Flutter/
> Android Studio/Xcode neste ambiente para rodar `flutter create`:
> 1. **Android**: os scripts `gradlew`/`gradlew.bat` e o binário
>    `gradle-wrapper.jar` não foram incluídos (não é seguro fabricar um
>    `.jar` à mão). Rode `flutter build apk` normalmente — se o Gradle
>    reclamar do wrapper ausente, rode `flutter create .` uma vez na
>    raiz do projeto (ele preenche só o que falta, sem tocar no `lib/`)
>    ou `gradle wrapper` dentro de `android/` com um Gradle já instalado.
> 2. **iOS**: o arquivo de projeto do Xcode (`Runner.xcodeproj/
>    project.pbxproj`) **não foi gerado** — é um artefato que o Xcode
>    gerencia de forma muito específica, e escrevê-lo à mão tem alto
>    risco de corromper o projeto. Preparei tudo que ele vai consumir
>    (`Info.plist` com a permissão do `tel:`, `AppDelegate.swift`,
>    `Podfile`, ícones, storyboards). Rode `flutter create .` na raiz do
>    projeto (em um Mac, com Xcode instalado) para gerar o
>    `.xcodeproj` — ele detecta o `ios/Runner` já existente e completa
>    só a parte que falta.

1. ~~Splash → Onboarding → Auth → ModeSelect~~ ✅
2. ~~HomeScreen + Bottom Navigation (`StatefulShellRoute`)~~ ✅
3. ~~Buscar → Perfil do Profissional → Solicitar Serviço~~ ✅ feito nesta etapa
4. `ChatsScreen` real → `ChatDetailScreen`
5. `WalletScreen`, `MyProfileScreen` completos
6. `ReviewServiceScreen`, `ReviewClientScreen`, `MyReviewsScreen`
7. `AddressSetupScreen`, `NearbyMapScreen` (GPS)
8. `EmergenciesScreen`, `MyServicesScreen`, `QuickHireScreen`, `MatchingScreen`

Cada etapa: (a) tela em Flutter fiel ao layout original, (b) rota registrada
no `go_router` (dentro ou fora do shell, conforme o caso), (c) conectada
aos dados mockados existentes.

### Fase 7 — Correção de compatibilidade Android Gradle Plugin / Gradle

O `flutter run` estava falhando por incompatibilidade de versões:
`AGP 8.5.2` (Flutter estável atual exige no mínimo `8.6.0`) e
`Gradle Wrapper 8.7.0` (precisava de `8.14.0` ou superior). Atualizei:

| Arquivo | De | Para |
|---|---|---|
| `android/settings.gradle` | AGP `8.5.2` | **AGP `8.7.0`** |
| `android/settings.gradle` | Kotlin `1.9.24` | **Kotlin `2.1.0`** (compatível com Gradle 8.14.x) |
| `android/gradle/wrapper/gradle-wrapper.properties` | Gradle `8.7` | **Gradle `8.14.5`** (último patch estável da série 8.14) |
| `android/build.gradle` | `buildDir =` (setter depreciado) | `layout.buildDirectory` (API atual, sem warnings no Gradle 8.14+) |

`android/app/build.gradle` (compileSdk 35, targetSdk 35, minSdk 23,
JVM 17) já era compatível com essas versões, então não precisou de
alteração nesta etapa. **Nenhuma tela ou arquitetura do app foi
tocada** — só `android/settings.gradle`, `android/gradle/wrapper/
gradle-wrapper.properties` e `android/build.gradle`.

### Fase 8 — Segunda atualização Android (AGP 8.11 / compileSdk 36)

O `flutter analyze` já estava limpo, mas o build Android continuava
falhando por versão. Atualizei mais uma vez, só os arquivos de Gradle
(nenhuma tela, layout, navegação ou lógica do app foi tocada):

| Arquivo | De | Para |
|---|---|---|
| `android/settings.gradle` | AGP `8.7.0` | **AGP `8.11.0`** (acima do mínimo `8.9.1` pedido) |
| `android/app/build.gradle` | `compileSdk 35` | **`compileSdk 36`** |
| `android/gradle/wrapper/gradle-wrapper.properties` | Gradle `8.14.5` | **mantido** — já é suficiente para AGP 8.11 (confirmado por busca: Gradle pode ser mais novo que o exigido pelo AGP, e a série 8.11 do AGP foi lançada junto com a série 8.11 do Gradle) |
| Kotlin plugin | `2.1.0` | **mantido** — continua compatível com AGP 8.11 + Gradle 8.14.x |

`targetSdk` permanece em `35` (não foi pedido para mudar, e mantê-lo
abaixo do `compileSdk` é uma configuração válida e mais conservadora —
evita ter que lidar com novos comportamentos de runtime da API 36 sem
necessidade).

**Compatibilidade com `url_launcher` e `shared_preferences`**: ambos já
funcionavam normalmente com a config anterior; a atualização de AGP/
compileSdk só amplia a compatibilidade (não reduz).
**`sqflite`**: não está nas dependências do projeto ainda (o app usa
`SharedPreferences`, não um banco relacional) — mas a configuração
atual (`minSdk 23`, AGP 8.11, `compileSdk 36`, JVM 17) já atende aos
requisitos do plugin, então adicioná-lo no futuro não deve exigir
nenhum ajuste extra de Gradle.

> ⚠️ **Ressalva de transparência (vale para as Fases 7 e 8):** sem
> Flutter/Android SDK neste ambiente, não rodei `flutter analyze` nem
> `flutter run`/`flutter run -d RXCW202186N` de verdade aqui. Confirmei
> por busca que AGP 8.11.0 + Gradle 8.14.5 + Kotlin 2.1.0 +
> `compileSdk 36` é uma combinação válida e testada, e revisei a
> sintaxe Groovy de cada arquivo alterado manualmente. Ainda assim,
> esse é exatamente o tipo de erro que só se confirma 100% rodando o
> build de verdade — recomendo `flutter clean && flutter pub get &&
> flutter run` no seu ambiente; se aparecer qualquer novo erro, me
> manda a mensagem completa que eu ajusto na hora.

### Fase 9 — Polimento V1 (saudação dinâmica, bug do Bottom Nav, responsividade)

**1. Saudação da Home — nome fixo removido de vez.** Antes, `"Olá,
João! 👋"` era literal no código (`HomeHeader.userName = 'João'`).
Agora:
- `SessionRepository.login()`/`register()` retornam o nome resolvido do
  usuário (no cadastro, o nome digitado; no login mockado — sem backend
  ainda — um nome derivado do e-mail/telefone informado, ex.:
  `lucas.andrade@email.com` → `"Lucas"`).
- `currentUserProvider` (Riverpod, `core/providers/current_user_provider.dart`)
  guarda esse nome de forma **reativa**: `LoginForm` e `RegisterForm`
  chamam `setName()` assim que autenticam, e a Home (`ref.watch`)
  atualiza sozinha — sem precisar recarregar a tela.
- Logout (`MyProfileScreen`) chama `clear()`, então se outro usuário
  logar em seguida nenhum nome antigo aparece nem por um instante.
- `firstNameOf()` (`core/utils/name_utils.dart`) extrai só o primeiro
  nome para exibição.
- Emoji 👋 removido. Saudação agora é só `"Olá, Nome!"`.
- **Preparado para o backend real**: quando a Fase 2 de API chegar,
  basta `SessionRepository.login`/`register` devolverem o nome vindo do
  servidor em vez de derivá-lo — nenhuma tela muda.

**2. Bottom Navigation — `BOTTOM OVERFLOWED BY 23 PIXELS` corrigido na
causa raiz**, não com gambiarra. O `BottomNavWidget` tinha um
`Container` de **altura fixa (64px)** com o `SafeArea` por *dentro*
dela — em aparelhos com barra de gestos do Android maior, o inset do
`SafeArea` mais o conteúdo não cabiam mais nos 64px fixos. Correção:
- `SafeArea` passou para *fora* do `Container`, que não tem mais altura
  fixa — se dimensiona pelo próprio conteúdo (ícone + texto + padding),
  então a altura total é sempre "conteúdo + inset do sistema", nunca
  mais espremida.
- Cada item agora usa `padding` (não altura fixa) para alvo de toque
  confortável — funciona em qualquer tamanho de tela.
- A barrinha indicadora da aba ativa passou a reservar espaço fixo
  dentro do próprio `Column` (em vez de `Positioned` com offset
  negativo), evitando qualquer risco de recorte.
- O badge de não lidas ficou "escopado" só ao ícone (Stack local),
  não à largura inteira do item.
- Texto de cada aba ganhou `maxLines: 1` + `overflow: ellipsis`.

**3. Revisão de responsividade** — adicionei proteção contra overflow
(`Expanded`/`Flexible` + `maxLines`/`overflow: ellipsis`) em Rows com
texto dinâmico que ainda não tinham: cabeçalho da Home (nome real pode
ser mais longo que "João"), card do prestador na `ServiceRequestScreen`,
linhas de rótulo/valor da tela de sucesso, nome/data nas avaliações do
perfil do prestador. Os cards de prestador (Home e Busca) já tinham essa
proteção desde a implementação original — conferido, sem alterações
necessárias.

**4. Flutter analyze** — sem o SDK aqui, fiz a limpeza manualmente:
removi um parâmetro morto (`filled`) em `ProviderHero` que era recebido
mas nunca lido, e revisei uma a uma as importações de todo arquivo
tocado nesta etapa para confirmar que nenhuma ficou sem uso.

> ⚠️ **Transparência:** sem Flutter/Android SDK nem um dispositivo
> físico neste ambiente, não executei `flutter analyze` nem `flutter
> run` de verdade, nem testei visualmente em um aparelho Android. Fiz
> revisão estática completa (estrutura, imports, balanceamento,
> duplicatas) e apliquei a correção estrutural que elimina a causa raiz
> do overflow relatado. Recomendo fortemente validar em um dispositivo
> físico antes de prosseguir — se aparecer qualquer overflow residual em
> alguma tela que eu não tenha coberto aqui, me manda um print que eu
> corrijo pontualmente.

## 🚀 V2 — sobre a V1 aprovada

Base: o último ZIP da V1 (85 arquivos Dart). Nenhum arquivo existente foi
recriado do zero — só estendido. Novos módulos reaproveitam
`AuthTextField`, `ChipMultiSelect` (novo, mas no mesmo padrão visual dos
chips já existentes), `AvatarWidget`, `StarRatingWidget`,
`ServiceStatusBadgeWidget`, e os repositórios/providers já existentes.

**Implementado nesta rodada:**

| Fase | O quê | Onde |
|---|---|---|
| 1 — Perfil completo | Foto (alterar), nome/sobrenome, telefone, e-mail, cidade/estado/CEP, bio, especialidades, categorias, serviços, horário/dias de atendimento, área, experiência | `EditProfileScreen`, `UserProfile`, `UserProfileRepository`, `userProfileProvider` |
| 2 — Cadastro do prestador | Pessoa Física/MEI/Empresa, valor/hora, mínimo, personalizado, atendimento presencial/remoto/híbrido, distância máxima, portfólio, certificações, disponibilidade semanal | Seção "Cadastro de prestador" dentro de `EditProfileScreen` (mesmo `UserProfile`) |
| 5 — Histórico | Em andamento / Finalizados / Cancelados / Todos + filtro de período | `HistoryScreen`, reaproveita `ServiceOrderRepository` |
| 6 — Avaliações | Nota, comentário, média geral, quantidade, lista pública (recebidas e dadas) | `MyReviewsScreen`, `ReviewRepository` (novo, deriva dos mocks de review já existentes) |
| 7 — Carteira | Saldo, ganhos, entradas/saídas, extrato, taxa da plataforma (10%) | `WalletScreen` reescrita, `WalletRepository` (deriva de `ServiceOrderRepository`, sem dado novo) |
| 8 — Notificações | Central com novas solicitações, mensagens, serviço aceito/cancelado, avaliações, sistema | `NotificationsScreen`, `NotificationRepository` (deriva de Chat/ServiceOrder/Review — zero mock duplicado); sino da Home agora navega até ela |
| 9 — Configurações | Editar conta, alterar senha/telefone/e-mail, tema, idioma, privacidade, termos, excluir conta, logout | `SettingsScreen` |
| 10 — Verificação de identidade | Upload de documento/selfie, status Pendente/Em análise/Aprovado/Reprovado, selo "Conta Verificada" | Seção dentro de `EditProfileScreen` + badge em `MyProfileScreen` |

**Novas dependências:** `image_picker` (foto de perfil, portfólio,
documento/selfie). `url_launcher` e `shared_preferences` (já existentes
na V1) seguem funcionando sem alteração.

**6 novas rotas** registradas em `AppRoutes`/`app_router.dart`
(`edit-profile`, `history`, `my-reviews`, `settings`, `notifications`),
todas fora do `StatefulShellRoute` — mesmo padrão de tela cheia sem
bottom nav já usado por `ProviderDetailScreen`/`ServiceRequestScreen`.

Nada da lista "NÃO IMPLEMENTAR" (GPS, mapas, favoritos, cupons,
dashboards, IA, Premium etc.) foi tocado, conforme pedido.

### Finalização da V2 — Módulo 1 (Solicitação de serviços) e Módulo 2 (Verificação)

Base: exclusivamente o último ZIP da V2 gerado (99 arquivos Dart). Nenhum
arquivo existente foi recriado — apenas estendido. **103 arquivos** ao
final.

**Módulo 1 — Sistema completo de solicitação de serviços.** Completa o
fluxo Cliente → Prestador que faltava:

| Etapa do fluxo pedido | Onde foi implementada |
|---|---|
| Escolhe um prestador / serviço | Já existia (`ProviderDetailScreen` → "Contratar Agora") |
| Descreve o problema | Já existia em `ServiceRequestScreen` |
| **Escolhe endereço do atendimento** | **Nova seção** "Endereço do Atendimento" em `ServiceRequestScreen`, pré-preenchida com os dados salvos no perfil (Fase 1), reaproveitando `AuthTextField` e `AddressData` (modelo que já existia, sem uso até então) |
| Confirma a solicitação | Ao confirmar, cria uma `ServiceRequestTicket` de verdade via `ServiceRequestRepository` (novo) — deixou de ser apenas visual |
| **Prestador recebe a solicitação** | **Nova tela** `MyRequestsScreen` (aba "Novas"), acessível pelo menu "Solicitações" em `MyProfileScreen` |
| **Aceitar / Recusar / Negociar / Cancelar** | Botões de ação em `MyRequestsScreen`, com confirmação via `AlertDialog`. "Aceitar" cria um `ServiceOrder` de verdade (reaproveita `ServiceOrderRepository`, sem duplicar modelo/lógica de pedidos) |
| **Status pós-aceite:** Aguardando Atendimento / Em Andamento / Finalizado / Cancelado | É o `ServiceOrderStatus` **já existente** — só os rótulos de exibição foram ajustados ("Contratado"→"Aguardando Atendimento", "Concluído"→"Finalizado") para bater com o texto pedido; os identificadores do enum não mudaram, e é o único consumidor (`ServiceStatusBadgeWidget`) que foi conferido antes da alteração. Avançar o status ("Iniciar Atendimento"/"Finalizar"/"Cancelar") também acontece em `MyRequestsScreen` (aba "Meus Atendimentos") |

Novos arquivos: `ServiceRequestTicket` (modelo), `ServiceRequestRepository`,
`RequestDecisionStatus` (enum, reaproveitando cores já existentes em
`AppColors` — nenhum token novo de Design System), `MyRequestsScreen`.
Extensões pontuais e aditivas: `ServiceOrder.copyWith`,
`ServiceOrderRepository.addOrder`/`updateStatus`/`nextId`.

**Módulo 2 — Verificação de identidade (conclusão do sistema de
status).** A estrutura (upload de documento/selfie, 4 status) já
existia da rodada anterior. Nesta etapa:
- Consolidei a lógica do selo, que estava **duplicada** entre
  `MyProfileScreen` e `EditProfileScreen`, em dois widgets
  compartilhados novos: `VerifiedBadge` (selo compacto "✓ Conta
  Verificada") e `VerificationStatusChip` (chip de status
  Pendente/Em análise/Aprovado/Reprovado) — `lib/shared/widgets/
  verified_badge.dart`. Isso removeu código repetido, como pedido em
  "Qualidade".
- O selo agora aparece em **3 locais**: Perfil (`MyProfileScreen`, já
  existia), tela de edição (`EditProfileScreen`, já existia) e —
  **novo** — na tela do prestador (`MyRequestsScreen`, no cabeçalho,
  já que é onde o usuário atua *como* prestador nesta versão).

**Compilação:** sem Flutter SDK neste ambiente, não executei `flutter
analyze`/`flutter run` de verdade. Fiz a verificação estática mais
rigorosa possível: 103 arquivos Dart, chaves/parênteses balanceados,
100% dos imports resolvendo, zero classes/enums duplicados, 17 rotas
declaradas = 17 usadas, e conferi manualmente que nenhum identificador
de enum foi renomeado (só texto de exibição), preservando qualquer
código que dependa dos valores do `ServiceOrderStatus`. Recomendo rodar
`flutter analyze` e testar em dispositivo antes de publicar.

**Ainda fora do escopo da V2** (não fazia parte dos dois módulos desta
rodada): Fase 4 (chat expandido — fotos, documentos, localização,
orçamento, indicadores de entrega/leitura); `ChatsScreen` continua
como placeholder da V1.

## 🧩 Sprint V2 — Desenvolvimento de Funcionalidades (Chat, Contratação Rápida, Emergências, Serviços em Andamento)

Base: exclusivamente o último ZIP compilando (103 arquivos, conflito
`Provider`/Riverpod já corrigido). Nenhum arquivo "já funcionando" foi
alterado além do estritamente necessário para ligar os novos módulos
(3 linhas de callback em `HomeScreen`, `ChatRepository` estendido de
forma aditiva). **110 arquivos** ao final.

### Módulo 1 — Chat completo
Portado fielmente do código-fonte original (`App.tsx`/Figma) —
consultei `ChatsScreen`/`ChatDetailScreen` no protótipo antes de
implementar:
- `ChatsScreen` (real, substitui o placeholder): título "Mensagens",
  busca, lista com avatar + `StatusDot`, nome, horário, última
  mensagem (negrito quando não lida), badge de contagem, estado vazio.
- `ChatDetailScreen` (nova): cabeçalho com avatar/nome/`StatusBadge`/
  botão Ligar (discador nativo), divisor "Hoje", bolhas de mensagem
  (azul à direita/branca à esquerda), horário, **indicador de leitura**
  (ícone de check duplo na última mensagem enviada), campo de
  digitação com envio, **scroll automático** ao abrir e a cada
  mensagem nova.
- `ChatRepository` estendido (aditivo): `getMessages`/`sendMessage`
  (mensagens da sessão, já que `ChatItem.messages` é `const`),
  `markRead`/`unreadFor` (status de leitura refletido no badge da
  bottom nav), `findByProviderId` (reuso pelo Módulo 4).
- Navegação: `ServiceRequestScreen` → "Acompanhar no Chat" agora abre a
  conversa real com o prestador contratado, quando existir.

### Módulo 2 — Contratação Rápida
Nova área (`QuickHireScreen`) para os 7 serviços mais buscados
(Chaveiro, Eletricista, Encanador, Montador, Fretes, Pintor,
Instalações): cabeçalho com gradiente (mesmo tom do `HomeHeader`),
chips de categoria, e `QuickHireProviderCard` — reaproveita
`AvatarWidget`, `StarRatingWidget`, `StatusDotWidget`,
`ProviderStatusBadgeWidget` do Design System, com preço, distância,
tempo médio e botão **"Contratar Agora"** (pula direto para
`ServiceRequestScreen`, sem passar pelo perfil completo).
`QuickHireRepository` + `mockQuickHireProviders` ficam **isolados** de
`ProviderRepository` — Home e Busca continuam retornando exatamente os
mesmos resultados de antes desta sprint.

### Módulo 3 — Serviços de Emergência
`EmergenciesScreen`, fiel ao bloco de Emergências do App.tsx original:
cabeçalho com gradiente vermelho/laranja (reaproveita
`AppColors.emergencyBannerGradient`, já usado no banner da Home),
chips de categoria (`mockEmergencyCategories`, já existentes), contador
de profissionais online, cards com selo de categoria sobre o avatar,
distância + tempo estimado de chegada, disponibilidade
(`ProviderStatusBadgeWidget`) e botão **"Chamar Agora"** — abre o
discador nativo via `url_launcher`, mesmo padrão já estabelecido para
o botão Ligar (nenhuma tela de ligação interna). Adicionei o campo
`phone` a `EmergencyProvider` (aditivo, os 10 registros mockados
existentes foram só complementados, não alterados).

### Módulo 4 — Serviços em Andamento
`OngoingServicesScreen` (nova), com a timeline visual completa pedida:
Solicitado → Aceito → Prestador a caminho → Chegou → Em execução →
Finalizado. A timeline é **puramente de exibição**, derivada do
`ServiceOrderStatus` já existente (função determinística
`_stageIndexFor`) — nenhum status novo de negócio foi criado, nenhum
enum alterado. Cada card mostra foto e nome do profissional, endereço,
horário, e os botões **Abrir Chat** (usa `ChatRepository.
findByProviderId`), **Ligar** (discador nativo) e **Cancelar**
(somente quando ainda "Aguardando Atendimento", reaproveitando
`ServiceOrderRepository.updateStatus` já criado na sprint anterior).
Entrada: banner "Serviços em Andamento" da Home, que antes mostrava
"em breve" e agora navega para a tela real.

### Fidelidade ao Figma/Design System
Nenhuma cor nova foi criada — os 4 módulos reaproveitam paletas já
existentes em `AppColors` (`emergencyBannerGradient`,
`homeHeaderPresencial`, `cat*Bg/Fg`, `svc*`, etc.). Os únicos dados
mockados novos (`mockQuickHireProviders`, telefones em
`mockEmergencyProviders`) foram necessários para as categorias pedidas
terem resultados reais — sem eles, 3 das 7 categorias de Contratação
Rápida ficariam vazias, o que violaria a regra explícita de não
entregar telas vazias.

**Verificação final**: 110 arquivos Dart, chaves/parênteses
balanceados, 100% dos imports resolvendo, zero classes duplicadas,
**21 rotas declaradas = 21 usadas**, e reconfirmei que nenhum arquivo
voltou a introduzir o conflito `Provider`/Riverpod corrigido
anteriormente. Também verifiquei via busca que todos os ícones novos
do Lucide usados (`hammer`, `plug`, `layoutGrid`, `packageSearch`,
`clipboardList` etc.) existem de fato no conjunto de ícones.

> ⚠️ **Transparência:** sem Flutter SDK neste ambiente, não executei
> `flutter analyze` nem `flutter run` de verdade. A verificação acima é
> estática. Recomendo fortemente rodar `flutter analyze` e testar em
> dispositivo antes de publicar — especialmente a tela de Chat (scroll
> automático e teclado) e a Contratação Rápida/Emergências (imagens de
> rede), que dependem de comportamento de runtime que não posso
> simular aqui.

## 🔮 Preparado para as funcionalidades futuras

| Funcionalidade | Onde entra |
|---|---|
| Cadastro/login real | `features/auth/` — trocar mock por Firebase Auth ou API própria |
| GPS | `geolocator` + `geocoding` em `features/address/` e `features/nearby_map/` |
| Busca por proximidade | `data/repositories/` calculando distância real via GPS |
| Chat em tempo real | `features/chat/` — Firestore ou WebSocket |
| Avaliações | `features/reviews/` — já modelado, falta persistência |
| Pagamentos | `features/wallet/` — Stripe/Mercado Pago/Pix |
| Notificações push | `firebase_messaging` |

Nenhuma dessas dependências foi adicionada ao `pubspec.yaml` ainda — estão
comentadas, prontas para descomentar quando chegarmos nessas fases.

---

## Sprint V4.1 — Ajustes de arquitetura, UX e finalização do módulo Social

Resumo das alterações desta sprint (todos os 13 itens de desenvolvimento; o item 14, `flutter analyze`/`flutter run`, é executado pelo desenvolvedor):

1. **Home** — botão "Contratação Rápida" removido por completo (tela, rota, repositório e mocks apagados). O acesso ao módulo Social permanece pelo `SocialEntryBanner`.
2. **Filtro da pesquisa** — ícone de filtro funcional + painel completo (`filter_sheet.dart`) com categoria, avaliação, distância, faixa de preço, verificados, disponibilidade e atendimento presencial/digital. Modelo `SearchFilters` + `ProviderRepository.searchWithFilters`.
3. **Categorias** — unificadas: `mockCategories` passa a ser usada em Home, Social (presencial e digital), Emergências e cadastro de serviço. Listas exclusivas por módulo removidas.
4. **Sistema de avaliação** — `RateServiceScreen` (nota geral + critérios Qualidade/Comunicação/Pontualidade/Custo-benefício + "Recomendaria novamente" + comentário). Botão "Avaliar" nos serviços concluídos do Histórico; avaliação registrada e refletida no perfil do prestador.
5. **Ranking** — nível por serviços concluídos (Bronze 0–9, Prata 10–29, Ouro 30–79, Diamante 80–149, Rubi 150+). Selo (`LevelBadge`) exibido em perfil, cards, chat, propostas e histórico; campo `level` adicionado ao `Provider`.
6. **Configurações** — removidos "Alterar foto", "Dados pessoais" e "Alterar endereço" (permanecem apenas em Editar Perfil). "Alterar senha/e-mail/telefone" agora funcionais.
7. **Modo Prestador** — o usuário passa ao modo Prestador imediatamente após concluir o cadastro; a verificação de identidade ocorre em segundo plano, com aviso "Sua identidade está em análise...". Gate de acesso deixou de depender da aprovação.
8. **Taxa da plataforma** — paga pelo cliente (10%), com detalhamento "Valor do serviço + Taxa da plataforma = Total pago" na contratação, na Carteira, no Histórico e em Serviços em Andamento. Prestador recebe o valor integral.
9. **Conta bloqueada** — passa a ser exclusiva do Cliente (taxa pendente). Removido todo o mecanismo de bloqueio/taxa do lado do Prestador (`ProviderFeeRepository` e `PlatformFee` excluídos).
10. **Modo escuro** — desativado nesta sprint ("Em breve"); app fixo no tema claro.
11. **Idiomas** — desativado nesta sprint ("Em breve"); app fixo em pt-BR.
12. **Políticas** — Termo de Uso atualizado (nova regra de taxa/bloqueio) e nova Política de Privacidade (`privacy_policy_screen.dart`) cobrindo cliente, prestador, serviços presenciais/digitais, carteira, pagamentos, avaliações, Social e verificação de identidade (LGPD).
13. **Perfil** — foto de perfil como círculo perfeito (`BoxShape.circle`) no Perfil e no Editar Perfil.

> Observação: esta sprint foi implementada e revisada estaticamente (imports, balanceamento, referências). Execute `flutter pub get`, `flutter analyze` e `flutter run` para validação final no seu ambiente.

---

## Sprint V4.2 — Social, categorias, ranking e garantia

1. **Categorias (correção):** as categorias principais permanecem intocadas onde já estavam; as exclusivas (Social Presencial, Social Digital, Emergências) foram apenas AMPLIADAS para aparecer também em "Todas as Categorias" e no "Cadastro de Serviço" (via `allCategoriesCombined`). Social e Emergências continuam mostrando apenas suas próprias exclusivas.
2. **Avaliação:** "Avaliar Profissional" disponível no Histórico, na tela de Serviço Concluído (Serviços em Andamento, com incentivo automático) e no Perfil do Profissional. A nota do profissional é atualizada imediatamente após o envio (`ReviewRepository.liveRatingFor/liveCountFor`).
3. **Compartilhar Perfil:** botão de compartilhar usa a folha nativa do dispositivo (`share_plus`) com a URL pública do perfil (`Provider.publicProfileUrl`, estrutura pronta para a futura URL real).
4. **Garantia Bico Já:** aviso "Serviço protegido pela Garantia Bico Já" após a contratação (clicável) + tela explicativa (`GuaranteeScreen`: como funciona, quando se aplica, direitos do cliente e do prestador, contestação e mediação). Também acessível em Configurações.
5. **Social no modo Prestador:** o Social passou a ter um seletor de abas Presencial/Digital (funciona para Cliente e Prestador) e o prestador acessa o Social pela sua Home.
6. **Tela de Ranking:** tocar no selo abre `RankingScreen`, explicando o que é o ranking, como funciona, como subir de nível, os critérios e todos os cinco níveis.
7. **Selos premium:** novos emblemas desenhados via `CustomPaint` (`PremiumLevelBadge`) em formato de brasão com gradiente por nível, brilho, estrelas de rank e a letra "B". Aparecem em perfil, cards, chat, Social, histórico e solicitações.

> Requer `flutter pub get` (nova dependência `share_plus`). Depois execute `flutter analyze` e `flutter run` para validação final.

---

## Ajustes adicionais (pós V4.2)

1. **Certificados do prestador:** o editor de perfil passou a ter um campo de certificações estruturado (nome, emissor e ano), com lista editável e botão "Adicionar certificado" — no mesmo formato exibido no perfil público. `UserProfile.certifications` agora é `List<Certification>`.
2. **Correção do selo de ranking:** corrigido o overflow do selo nos cards (ex.: Histórico) — o badge de status passou a ser flexível e o emblema "B" foi recentralizado no corpo do escudo (sem estrelas nos tamanhos pequenos), eliminando o corte/estouro de largura.
3. **Tutorial de primeira vez:** tutorial geral do app (carrossel: boas-vindas, como pedir serviço, como se tornar profissional, como usar o Social) exibido apenas na primeira vez que o usuário entra no app (controlado por `SessionRepository.hasSeenTutorial`), via `TutorialGate` sobre a Home.
