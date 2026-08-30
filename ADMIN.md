# Hábitos — Guia de Administração

> Para quem **mantém** o projecto (autor ou contribuidores com acesso de
> escrita). Documenta decisões arquitecturais, reversíveis vs. finais, e
> como fazer mudanças não triviais.

## Estado actual

**Estável e em produção pessoal.** Stack em Flutter 3.41.2.

| Item | Valor |
|---|---|
| Versão app | `1.0.0+1` (`pubspec.yaml`) |
| Última release funcional | commit `05e7c48` (2026-07-14), APK debug em `build/app/outputs/flutter-apk/app-debug.apk` |
| Tests | 87/87 verde em 8 ficheiros |
| Analyzer | 0 issues |
| CI | GitHub Actions em `.github/workflows/ci.yml` |
| License | MIT |
| Plataforma primária | Android (Firebase Firestore para sync opcional) |
| Release flow | `release.yml` triggered por tags `v*` (ver § Release workflow abaixo) |

### Histórico recente (Jul 2026)

| Data | Mudança | Branch | Commit |
|---|---|---|---|
| 2026-07-14 | Limpa imports dead do `app_localizations` + migra 8 `withOpacity → withValues` | `fix/analyze-cleanup` | `ebcfbd7` |
| 2026-07-14 | Remove `firebase_auth`, `google_sign_in` (deps dead) | `chore/drop-firebase-auth` | `69c8bbf` |
| 2026-07-14 | Reescreve README em PT contra `lib/features/*` | `docs/readme-refresh` | `6c5b7a1` |
| 2026-07-14 | Guts do FCM dead-wiring (5 métodos + handler); mantém `firebase_messaging` em pubspec | `chore/gut-fcm-dead-wiring` | `d577cc5` |
| 2026-07-14 | Test suite real (34 testes, ~400 LoC) | `test/build-real-suite` | `719e328` + `ccbc1fa` |
| 2026-07-14 | Soft-retire NFP (hidden da nav, código mantido) | `chore/nfp-soft-retire` | `51a594b` |
| 2026-07-14 | Calendar refresh PR1 — projector `MoveableFeasts.forYear(int)`, remove 97 rows hardcoded | `feat/calendar-moveable-feasts-pr1` | `ed51f71` (merge `472102e`) |
| 2026-07-14 | Calendar refresh PR2 — year-aware `getFeastForDate` | `feat/calendar-moveable-feasts-pr2` | `febb690` (merge `5afdb34`) |
| 2026-07-14 | Calendar refresh PR3 — edge cases (Lent weekdays, Ember Days, Sundays after Easter 6, Rogation Wed) | `feat/calendar-moveable-feasts-pr3` | `86c1807` (merge `05e7c48`) |
| 2026-07-14 | Adiciona MIT LICENSE, USER/ADMIN/AGENTS | `docs/catholic-app-foundation-pack-2026-07-14` | pendente |
| 2026-08-29 | Release workflow tag-driven (`release.yml`); `build-name` da tag, `build-number` do `GITHUB_RUN_NUMBER` | `chore/version-automation` | (ver § Release workflow abaixo) |

### Release workflow

Como versionar e produzir uma release:

1. Decide a versão semver (e.g. `1.2.0`).
2. `git tag -a v1.2.0 -m "Release 1.2.0 — descrição curta"`.
3. `git push origin v1.2.0`.

A `.github/workflows/release.yml` corre nessa tag push e:

- Constrói o APK release com `--build-name=v1.2.0`
  (`${GITHUB_REF_NAME#v}`) e `--build-number=${GITHUB_RUN_NUMBER}`.
- Carrega o APK como artefacto nomeado
  `habitos-1.2.0-apk` (30 dias retention).
- Anexa o APK à GitHub Release com auto-generated release notes.

A versão em `pubspec.yaml` (1.0.0+1) fica como o valor *base* usado
por debug builds locais; CI ignora-a em favor da tag. Quando houver
uma release real, faz um commit subsequente a fazer `version:` match
a tag — só assim debug e release builds mostram a mesma versão no
ecrã About.

Para um build ad-hoc (sem tag) usa *Run workflow* na tab Actions.

## Decisões arquitecturais (com rationale)

### 1. Riverpod para state management

**Porquê:** API limpa, separation of concerns boa (`StateNotifier` para
estado mutável, `FutureProvider` para fetches), testável.

**Alternativas consideradas:** `Provider` puro (rejeitado — verbosidade
maior), `Bloc` (rejeitado — boilerplate desproporcionado para uma app deste
tamanho).

### 2. SharedPreferences para hábitos

**Porquê:** Hábitos são uma lista pequena de objetos JSON. SQL seria
over-engineered. SharedPreferences já está em todas as plataformas.

**Limitação conhecida:** Não escala para >1000 hábitos. Se chegar a isso,
migrar para `sqflite` ou `drift`.

### 3. Firestore (mas só para auth)

**Porquê:** Sync cross-device para utilizadores autenticados (opcional).
A app é anonymous-first, mas quem faz login Google vê os seus hábitos em
vários devices.

**Limitação conhecida:** Não há conflict resolution — overwrite do último
write wins. Suficiente para uso pessoal; não para equipas.

### 4. FCM removido das chamadas (`firebase_messaging` mantido em pubspec)

**Decisão (2026-07-14):** Removeram-se 5 métodos de FCM-flavored API + o
background handler, todos dead code. `firebase_messaging` permanece em
`pubspec.yaml` para **reactivação futura** sem ter de tocar em dependências.

**Para reactivar FCM:** ver § "Reactivar FCM" abaixo.

### 5. NFP soft-retired

**Decisão (2026-07-14):** NFP (fertilidade) foi escondida da nav bar mas o
código permanece em `lib/features/nfp/`.

**Porquê:** Feature em desenvolvimento — sem user-testing, com risco de
regulatory exposure em NL (apps de saúde têm normas CE).

**Para reactivar:** ver § "Reactivar NFP" abaixo.

### 6. Calendar data: split static + projector

**Decisão (2026-07-14, PR1):** As festas fixas (santos, datas) ficam em
`lib/features/calendar/data/catholic_feasts.dart`; as festas móveis (Easter,
Pentecostes, Advento…) são computadas em `lib/features/calendar/data/moveable_feasts.dart`
via `MoveableFeasts.forYear(int)`.

**Trade-offs:**
- ✅ Calendário correcto para qualquer ano (não só 2026)
- ✅ 97 linhas hardcoded eliminadas (Páscoa, Pentecostes, etc.)
- ⚠️ Lent-fasting-day emissor passou por 3 iterações (PR1 offset-off,
  PR3 day-walk). Edge cases (e.g. 2026 Advent Friday = Christmas) suprimidos
  — ver AGENTS.md para um PR futuro de full rubrical scheduler.

## Procedimentos

### Build APK de release

```bash
flutter clean
flutter pub get
flutter build apk --release
```

APK em `build/app/outputs/flutter-apk/app-release.apk`.

### Correr CI localmente

```bash
flutter analyze
flutter test
```

Idêntico ao `.github/workflows/ci.yml`.

### Adicionar uma nova feature

1. **Branch:** `feature/<short-name>` (nunca mexer em `main` directo)
2. **Estrutura:** `lib/features/<name>/{data,domain,presentation}/`
3. **Providers:** Riverpod (`StateNotifier` ou `FutureProvider`)
4. **Tests:** Mínimo 1 unit test por lógica nova em
   `test/features/<name>/`
5. **PR:** abrir contra `main`; CI tem que estar verde

### Actualizar dependências

```bash
flutter pub outdated          # ver o que precisa de update
flutter pub upgrade --major-versions   # confirmar breaking changes
flutter test                   # verificar que nada quebrou
```

### Reactivar FCM (notify-by-server)

1. **pubspec:** confirmar que `firebase_messaging: ^15.2.4` está (já está).
2. **AndroidManifest:** adicionar `<uses-permission android:name="android.permission.INTERNET"/>` (já deve estar).
3. **`NotificationService`:** os 5 métodos removidos precisam de ser
   restaurados. Ver o commit `d577cc5` para o que existia.
4. **Firebase Console:** configurar Cloud Messaging, gerar `google-services.json` actualizado.
5. **`NotificationService.initialize`:** re-adicionar chamadas `FirebaseMessaging.instance.getToken()`,
   `_firebaseMessagingBackgroundHandler`, listeners de `onMessage`/`onMessageOpenedApp`.
6. **Tests:** o teste smoke em `test/widget_test.dart` deve continuar verde.

### Reactivar NFP

1. **`lib/main.dart` `MainNavigation`:** remover a secção que esconde a tab NFP. Buscar por `nfp` no `lib/main.dart`.
2. **`lib/features/nfp/`:** confirmar que `nfp_screen.dart` está OK.
3. **Tests:** se NFP tiver lógica própria, adicionar pelo menos 1 unit test em `test/features/nfp/`.

### Reactivar Firebase Auth (Google Sign-In)

1. **`pubspec.yaml`:** readicionar `firebase_auth: ^5.x.x` e `google_sign_in: ^6.x.x`.
2. **`lib/features/profile/`:** re-implementar `signInGoogle()` e `signOut()` (ver `services/firebase_service.dart` para onde estavam).
3. **`google-services.json`:** confirmar SHA1 do signing key + Firebase Console config.

## Deploy (release flow)

Actualmente **não há** flow de release formal — APKs são construídos por
Joel em máquina pessoal e partilhados ad-hoc.

**Para formalizar:**
1. Tag `vX.Y.Z` no `main` em cada release.
2. GitHub Actions: adicionar job `build-release-apk` em CI.
3. GitHub Releases: upload do APK + release notes.

Não prioritário — uso é pessoal.

## Onde procurar ajuda

- Issues: [github.com/joelsansana/habitos/issues](https://github.com/joelsansana/habitos/issues)
- Project context & rationale: ver `AGENTS.md`
