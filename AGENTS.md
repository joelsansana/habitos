# AGENTS.md — Working with Hábitos

> Para quem faz code review ou contribui — incluindo **agentes de IA**.
> Destina-se a quem precisa de mexer no código e manter a sanidade.

## TL;DR

- Flutter 3.41.2 + Riverpod 2.5 + Firebase (Firestore só).
- **Conventional commits + branches + PRs.** Nunca mexer em `main` directo.
- 87/87 testes verdes é o gate mínimo de merge.
- Calendar data: split entre tabela estática (fixed feasts) e projector
  (moveable feasts via Easter anchor).

## Project layout

```
lib/
├── main.dart                    # Welcome + MainNavigation
├── core/                        # Cross-feature utilities (mostly empty)
├── features/
│   ├── habits/
│   ├── calendar/
│   │   ├── data/
│   │   │   ├── catholic_feasts.dart        # Tabela estática (santos, datas fixas)
│   │   │   └── moveable_feasts.dart        # Projector: MoveableFeasts.forYear(int)
│   │   └── presentation/calendar_screen.dart
│   ├── readings/
│   ├── saint/
│   ├── lectio_divina/
│   ├── nfp/                                 # Hidden, código mantido
│   ├── profile/
│   └── settings/
├── services/
│   ├── firebase_service.dart
│   └── notification_service.dart            # Apenas flutter_local_notifications (FCM descontinuado)
└── l10n/
    └── app_pt.arb                           # Apenas PT
test/
├── widget_test.dart                         # Smoke (app loads)
└── features/
    ├── calendar/
    │   ├── catholic_feasts_test.dart
    │   ├── get_feast_for_date_test.dart
    │   ├── moveable_feasts_test.dart
    │   └── moveable_feasts_pr3_test.dart
    ├── habits/
    │   ├── habit_repository_test.dart
    │   └── habit_test.dart
    └── readings/
        ├── rosary_mysteries_test.dart
        └── saint_service_test.dart
```

## Build & run

```bash
flutter pub get
flutter analyze              # 0 issues esperados
flutter test                 # 87/87 esperados
flutter run                  # debug em dispositivo/emulador
flutter build apk --release  # APK release
```

## Conventions

### Git workflow (HARD RULE)

- **Branches:** `feature/<name>`, `fix/<name>`, `chore/<name>`, `docs/<name>`,
  `refactor/<name>`, `test/<name>`.
- **Sempre PR contra `main`** — nunca merge directo.
- **Conventional commits** (type(scope): description).
- **`main` deve estar sempre verde** (CI = `flutter analyze` + `flutter test`).
- **Antes do PR:** corre localmente `flutter analyze` + `flutter test`.

### Estrutura de feature

Cada feature segue **vertical slicing**:

```
lib/features/<feature>/
├── data/          # Repositories, services (load/save)
├── domain/        # Pure dart types (no Flutter imports)
└── presentation/  # Screens, providers, widgets
```

Feature sem lógica de negócio pode ter só `presentation/`. Mas um
`domain/` é obrigatorio se houver tipos reusáveis (e.g. `Habit`,
`LectioDivina`, `CatholicFeast`, `MoveableFeast`).

### State management

- **Riverpod** para tudo. `StateNotifier` para estado mutável,
  `FutureProvider` para fetches assíncronos, `StateProvider` para vals
  simples.
- Sem `setState` directo fora de UI local trivial (e.g. tab index).
- Sem `bloc`, `redux`, `mobx`. Decidido em 2026.

### i18n

- Apenas **PT** (`app_pt.arb`). Não há EN/ES/etc.
- Strings hardcoded em `.dart` são anti-pattern. Use `AppLocalizations.of(context).xxx`.
- Excepção: nomes de festas / santos são strings fixas para o calendário
  PT — não estão em l10n.

### Tests

- **Unit:** `test/features/<feature>/<thing>_test.dart`. Cobrir lógica de
  negócio (não UI).
- **Widget:** apenas 1 smoke (`widget_test.dart`). Não está nos planos
  aumentar — a app não tem lógica de UI complexa.
- **Calendar (obrigatório):** mudanças no projector ou na tabela de festas
  exigem **novos testes** que falham antes da fix e passam depois. Ver
  `moveable_feasts_pr3_test.dart` como referência de cobertura.

### Lints

- `package:flutter_lints/flutter.yaml` (em `analysis_options.yaml`).
- 8 instâncias de `withOpacity` → `withValues(alpha: ...)` (Jul 2026, PR
  `fix/analyze-cleanup`). Não usar `withOpacity` novo.
- Não usar `*` imports.

## Common gotchas

### `.difference(...).inDays` e DST

Local midnight April 5 minus 63 days as seconds pode dar `.inDays` = 62
porque `Duration` é medido em segundos. Para comparações "dias entre datas",
usar `DateTime.utc` ou comparar `year/month/day` em vez de `Duration.inDays`.

Pattern:
```dart
// ❌ Frágil em timezones com DST
expect(a.difference(b).inDays, 63);

// ✅ Resistente
expect(a.year, b.year + ...);
expect(a.month, b.month);
expect(a.day, b.day);
```

### Moveable-feast projector (calendar)

Para adicionar uma nova festa móvel (e.g. "Santa Maria Madalena
celebração fixa" — espera, esse é fixo), ver a metodologia em
`moveable_feasts.dart` — a entrada típica é:

```dart
// Easter +N dias
final anchor = _addDays(easter, N);
out.add(MoveableFeast(name: '...', date: anchor, ...));
```

Para festas que **dependem da weekday** (Ember Days, Lent fasting), usar
walk-forward (ver `_addLentFastingDays`, `_addAdventEmberDays`) em vez de
offset fixo — offset só funciona quando o anchor está sempre na mesma
weekday.

### FCM é dead-wiring

`firebase_messaging` está em pubspec mas **nenhum código chama**. Não
adicionar FCM-flavored methods novos sem reactivar primeiro (ver
`ADMIN.md` § Reactivar FCM).

### NFP é hidden

`lib/features/nfp/` existe; tab está escondida. Não apagar o código
mesmo que pareça morto. Se quiser reativar ver `ADMIN.md`.

## Calendar: edge cases conhecidos (não corrigidos)

Estes são **conhecidos** mas não são críticos. Anotados aqui para um PR
futuro de "**full rubrical scheduler**":

1. **Advent Ember Days colliding with Christmas:**
   Implementação actual suprime Advent Ember Days em Dec 24/25. Rubrical
   correct behaviour seria movê-los para weekdays adjacentes livres.
   Documentado em `moveable_feasts.dart` § `_addAdventEmberDays`.

2. **Lent fasting on Mon/Tue/Wed of Holy Week:**
   Implementação actual pára no dia antes de Holy Week Mon. Rubrical
   correct behaviour: Mon/Tue/Wed of Holy Week são dias de jejum no 1962
   rubrical. O projector prefere as entradas nomeadas (`Segunda-feira
   Santa`, etc.) que são adicionadas separadamente em `forYear`.

3. **Sundays after Pentecost — quando parar?**
   Implementação actual para em Christ the King (último domingo de
   Outubro). Rubrical correct: para no 1º domingo de Advento (que pode ser
   27 Nov ou antes, dependendo do ano).

4. **Pre-Lent + Sundays after Pentecost overlap em alguns anos?**
   Em anos com Páscoa muito cedo (e.g. 2008 = Mar 23), pode haver overlap.
   Não testado.

Se algum destes vier a aparecer como issue, abrir uma task "full rubrical
scheduler" com prioridade baixa.

## Where to look for help

| Pergunta | Onde |
|---|---|
| "Como uso a app como utilizador?" | `USER.md` |
| "Como reverter / desactivar uma decisão arquitectural?" | `ADMIN.md` |
| "Como faço X em código?" | `AGENTS.md` (este ficheiro) + `lib/features/<X>/` |
| "Qual é a rationale por trás de Y?" | `AGENTS.md` § "Common gotchas" ou `ADMIN.md` § Decisões arquitecturais |
| "Há issue / bug?" | [GitHub Issues](https://github.com/joelsansana/habitos/issues) |

## When contributing

1. Abrir branch `feature/<name>` ou `fix/<name>`.
2. Implementar + adicionar testes.
3. `flutter analyze` + `flutter test` 100% verde.
4. Abrir PR.
5. Esperar review do Joel.

## When reviewing (Joel ou outros)

- Mudanças no calendar (especialmente `moveable_feasts.dart`): **novos
  testes são obrigatórios**. A tabela de santos pode crescer sem novos
  testes; o projector não.
- Mudanças no `main.dart` (router, nav, providers globais): impacto
  grande. Justificar bem no PR.
- Mudanças em `pubspec.yaml`: dependência nova é um gate. Explicar porquê,
  e manter `flutter_lints`/`flutter_test` mínimas.
- Não fazer squash de commits diferentes em PR. Manter histórico granular.
