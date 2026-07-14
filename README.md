# Hábitos

Hábitos é uma aplicação Flutter para Católicos construirem hábitos diários de fé: oração, lectura, prática sacramental e acompanhamento ao longo do ano litúrgico.

> **Nome.** *Hábitos* é um jogo de palavras: *hábitos* (daily habits, o que a app ajuda a criar) + *hábito* (veste talar / religious habit).

## Stack

- **Flutter** (Android, iOS, Web, Linux)
- **Dart** (SDK `^3.0.0`, Flutter 3.41.2)
- **State management:** Riverpod (StateNotifier + FutureProvider)
- **Persistance local:** SharedPreferences (hábitos)
- **Backend:** Firebase (Cloud Firestore + Cloud Messaging) — `firebase_core`, `cloud_firestore`, `firebase_messaging`
- **Notificações locais:** `flutter_local_notifications` + `timezone`
- **Internacionalização:** `flutter_localizations` + `intl` (Português)

Aplicação é **anonymous-first** — não requer login. Estado de autenticação é um bool local de Riverpod, alternado pelo botão "Get Started" no ecrã de boas-vindas.

## Features (implementadas)

| Feature | Caminho | Descrição |
|---|---|---|
| **Hábitos diários** | `lib/features/habits/` | Criar, marcar, manter streak; persistido em SharedPreferences |
| **Calendário litúrgico** | `lib/features/calendar/` | Calendário com festas fixas e móveis (Easter, Pentecostes, Advento…), dias de preceito, destaque para o dia corrente |
| **Rosário** | `lib/features/readings/data/rosary_mysteries.dart` | Mistérios do dia (Glóriosos, Gozosos, Dolorosos, Luminosos) com meditações completas |
| **Via Sacra** | `lib/features/readings/presentation/readings_screen.dart` | 14 estações com meditações guiadas |
| **Santo do Dia** | `lib/features/saint/` + `lib/features/readings/data/saint_service.dart` | Santo do dia com base na data; lista completa disponível |
| **Lectio Divina** | `lib/features/lectio_divina/` | Prática guiada em 4 etapas: *Lectio → Meditatio → Oratio → Contemplatio* |
| **Orações** | `lib/features/readings/data/prayers_data.dart` | Coleção de orações tradicionais Católicas |
| **Música (Gregorian Chant)** | `lib/features/readings/presentation/readings_screen.dart` | Tab de música litúrgica |
| **NFP** | `lib/features/nfp/` | Acompanhamento de fertilidade (em desenvolvimento) |
| **Estatísticas / Perfil** | `lib/features/profile/` | Total de hábitos, dias streak, configurações |
| **Notificações push** | `lib/services/notification_service.dart` | Lembretes diários configuráveis (FCM + local) |
| **Splash screen** | `lib/main.dart` | Tema purple com app icon |
| **Offline support** | Firestore | `Settings(persistenceEnabled: true)` |

## Navegação

`MainNavigation` (em `lib/main.dart`) é o ecrã raiz depois do welcome. Barra de navegação inferior com 7 destinos:

1. **Home** — Hábitos + check-in diário
2. **Calendário** — Calendário litúrgico
3. **Leituras** — Diário · Rosário · Via Sacra · Orações · Música
4. **NFP** — Acompanhamento de fertilidade
5. **Perfil** — Estatísticas, notificações, conta
6. **Santo** — Santo do Dia
7. **Lectio** — Lectio Divina guiada

## Estrutura

```
lib/
├── main.dart                    # Entry point + WelcomeScreen + MainNavigation
├── core/                        # Utilitários transversais
├── features/                    # Feature modules (vertical slices)
│   ├── habits/
│   │   ├── data/                # HabitRepository, HabitService
│   │   └── presentation/        # HomeScreen, HabitProviders (Riverpod)
│   ├── calendar/
│   │   ├── data/catholic_feasts.dart
│   │   └── presentation/calendar_screen.dart
│   ├── readings/
│   │   ├── data/                # prayers_data, rosary_mysteries, saint_service
│   │   ├── domain/saint.dart
│   │   └── presentation/readings_screen.dart
│   ├── saint/
│   │   └── presentation/saint_screen.dart
│   ├── lectio_divina/
│   │   ├── data/lectio_service.dart
│   │   ├── domain/lectio_divina.dart
│   │   └── presentation/        # lectio_screen, lectio_providers
│   ├── nfp/                     # Fertility awareness (in development)
│   ├── profile/                 # Stats + settings + sign-in / sign-out (unused)
│   └── settings/                # Per-feature settings screens
├── services/
│   ├── firebase_service.dart    # Firebase init + Firestore helpers
│   └── notification_service.dart
└── l10n/
    └── app_localizations.dart   # PT strings
```

## Setup

### Pré-requisitos

- Flutter SDK **3.41.2** (`channel stable`, revisão `90673a4eef`)
- Dart 3.11+
- Android SDK (para build APK)
- Projecto Firebase com Cloud Firestore + Cloud Messaging activados

### Instalação

```bash
cd habitos
flutter pub get
```

### Correr

```bash
flutter run
```

### Análise e testes

```bash
flutter analyze    # 0 issues esperados
flutter test       # smoke test da app
```

### Build APK

```bash
flutter build apk --release
# APK em build/app/outputs/flutter-apk/app-release.apk
```

Debug build local:

```bash
flutter build apk --debug
# APK em build/app/outputs/flutter-apk/app-debug.apk
```

## CI

Workflow GitHub Actions em `.github/workflows/`:

- `flutter analyze`
- `flutter test`

Pin: Flutter 3.41.2 (consistente com `pubspec.yaml`).

## Convenções de código

- Lints: `package:flutter_lints/flutter.yaml` (em `analysis_options.yaml`)
- Estado: Riverpod (`StateNotifier`, `FutureProvider`, `StateProvider`)
- Feature-first: cada feature tem `data/`, `domain/`, `presentation/` quando aplicável
- Não há camada de testes além do `widget_test.dart` smoke — coverage é conhecido gap

## Estado do projecto

**Estável e em produção pessoal.** Build mais recente: 2026-04-06 (commit `8cec6c8`, "Add full year Tridentine Catholic calendar"). Stack mantém-se actual em Flutter 3.41.2; não há work-in-progress.

Próximos incrementos razoáveis (não comprometidos): ampliar a cobertura de testes, substituir FCM por workflow de push via Cloud Functions, adicionar perfil familiar.

## License

MIT
