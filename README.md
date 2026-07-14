# Hábitos

Aplicação Flutter para Católicos construirem hábitos diários de fé: oração,
leitura, prática sacramental e acompanhamento ao longo do ano litúrgico.

> **Nome.** *Hábitos* é um jogo de palavras: *hábitos* (daily habits, o que a
> app ajuda a criar) + *hábito* (veste talar / religious habit).

![Status](https://img.shields.io/badge/test-87%2F87-green) ![License](https://img.shields.io/badge/license-MIT-blue) ![Flutter](https://img.shields.io/badge/flutter-3.41.2-blue)

## Stack

- **Flutter** 3.41.2 (Android, iOS, Web, Linux)
- **Dart** SDK `^3.0.0`
- **State management:** Riverpod (`StateNotifier`, `FutureProvider`, `StateProvider`)
- **Persistência local:** SharedPreferences (hábitos) + Firestore (utilizadores autenticados)
- **Backend:** Firebase (Cloud Firestore — auth via conta anónima Google; `firebase_messaging` permanece em `pubspec.yaml` para reactivação futura de notificações push)
- **Notificações locais:** `flutter_local_notifications` + `timezone`
- **Internacionalização:** `flutter_localizations` + `intl` (Português)

Aplicação é **anonymous-first** — não requer login. O estado de autenticação é
um bool local em Riverpod, alternado pelo botão "Get Started" no ecrã de
boas-vindas.

## Features (implementadas)

| Feature | Caminho | Descrição |
|---|---|---|
| **Hábitos diários** | `lib/features/habits/` | Criar, marcar, manter streak; persistido em SharedPreferences |
| **Calendário litúrgico** | `lib/features/calendar/` | Festa fixa (santos/datas) + festa móvel computada (Easter, Pentecostes, Advento, Quatro Têmporas…), dias de preceito, dias de jejum/abstinência, destaque para o dia corrente |
| **Rosário** | `lib/features/readings/data/rosary_mysteries.dart` | Mistérios do dia (Gloriosos, Gozosos, Dolorosos, Luminosos) com meditações completas |
| **Via Sacra** | `lib/features/readings/presentation/readings_screen.dart` | 14 estações com meditações guiadas |
| **Orações** | `lib/features/readings/data/prayers_data.dart` | Coleção de orações tradicionais Católicas |
| **Santo do Dia** | `lib/features/saint/` + `lib/features/readings/data/saint_service.dart` | Santo do dia com base na data; lista completa disponível |
| **Lectio Divina** | `lib/features/lectio_divina/` | Prática guiada em 4 etapas: *Lectio → Meditatio → Oratio → Contemplatio* |
| **Música (Gregorian Chant)** | `lib/features/readings/presentation/readings_screen.dart` | Tab de música litúrgica |
| **Perfil / Estatísticas** | `lib/features/profile/` | Total de hábitos, dias streak, configurações |
| **Notificações locais** | `lib/services/notification_service.dart` | Lembretes diários configuráveis (apenas local — FCM descontinuado) |
| **NFP** | `lib/features/nfp/` | Feature de acompanhamento de fertilidade, hidden da nav (código mantido, sem tab) |

## Navegação

`MainNavigation` (em `lib/main.dart`) é o ecrã raiz depois do welcome. Barra
de navegação inferior com **6 destinos**:

1. **Home** — Hábitos + check-in diário
2. **Calendário** — Calendário litúrgico
3. **Leituras** — Rosário · Via Sacra · Orações · Música · Santo
4. **Perfil** — Estatísticas, notificações, conta
5. **Santo** — Santo do Dia
6. **Lectio** — Lectio Divina guiada

> A aba NFP está hidden (feature em desenvolvimento, código em
> `lib/features/nfp/`). Para a reativar ver `ADMIN.md` § Reactivar NFP.

## Estrutura

```
lib/
├── main.dart                    # Entry point + WelcomeScreen + MainNavigation
├── core/                        # Utilitários transversais
├── features/                    # Feature modules (vertical slices)
│   ├── habits/
│   │   ├── data/                # HabitRepository, HabitService
│   │   ├── domain/habit.dart
│   │   └── presentation/        # HomeScreen, HabitProviders (Riverpod)
│   ├── calendar/
│   │   ├── data/
│   │   │   ├── catholic_feasts.dart        # Tabela estática (santos/datas fixas)
│   │   │   └── moveable_feasts.dart        # Projector moveable-feast por ano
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
│   ├── nfp/                     # Fertility awareness (hidden da nav)
│   ├── profile/                 # Stats + settings + notificações
│   └── settings/                # Per-feature settings screens
├── services/
│   ├── firebase_service.dart    # Firebase init + Firestore helpers
│   └── notification_service.dart
└── l10n/
    └── app_pt.arb               # PT strings
```

## Setup

### Pré-requisitos

- Flutter SDK **3.41.2** (`channel stable`)
- Dart 3.11+
- Android SDK (para build APK)
- Projecto Firebase com Cloud Firestore activado (o `google-services.json`
  está versionado no repo)

### Instalação

```bash
git clone git@github.com:joelsansana/habitos.git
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
flutter test       # 87/87 testes esperados
```

### Build APK

```bash
flutter build apk --release
# APK em build/app/outputs/flutter-apk/app-release.apk

flutter build apk --debug
# APK em build/app/outputs/flutter-apk/app-debug.apk
```

## CI

Workflow GitHub Actions em `.github/workflows/ci.yml`:

- `flutter analyze`
- `flutter test`

Pin: Flutter 3.41.2 (consistente com `pubspec.yaml`). Roda em `ubuntu-latest`
em push e PR para `main`.

## Convenções de código

- Lints: `package:flutter_lints/flutter.yaml` (em `analysis_options.yaml`)
- Estado: Riverpod (`StateNotifier`, `FutureProvider`, `StateProvider`)
- Feature-first: cada feature tem `data/`, `domain/`, `presentation/` quando aplicável
- Testes: unit tests em `test/features/<feature>/`. Cobertura: 87/87 verde em 8 ficheiros (Jul 2026)

## Documentação adicional

- **[USER.md](USER.md)** — para utilizadores finais da app
- **[ADMIN.md](ADMIN.md)** — para quem mantém o projecto / reactiva features / reverte decisões
- **[AGENTS.md](AGENTS.md)** — para quem faz code review ou contribui (incl. agente de IA)

## License

[MIT](LICENSE) — Copyright © 2026 Joel Sansana
