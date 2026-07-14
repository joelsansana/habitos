# Hábitos — Guia de Utilizador

> Para quem **usa** a app (você, a sua família, amigos). Não precisa de
> saber programar.

## O que é

Hábitos é uma aplicação para Católicos construirem e manterem **hábitos
diários de fé**. Inclui:

- Acompanhamento de **hábitos pessoais** (rezar o terço, ler as escrituras,
  meditar…) com streaks automáticos
- **Calendário litúrgico** completo (Calendário Tridentino / Romano
  tradicional, com festas fixas, festas móveis, dias de jejum e abstinência)
- **Santo do Dia**
- **Lectio Divina** guiada em 4 passos
- **Via Sacra** com meditações
- **Orações** tradicionais
- **Rosário** com os mistérios do dia
- **Notificações locais** configuráveis

Aplicação anónima — não precisa de criar conta.

## Como instalar (Android)

```bash
# Source build
flutter build apk --release
adb install build/app/outputs/flutter-apk/app-release.apk

# Ou baixar do GitHub Releases (quando existir)
```

Versão de debug pré-construída disponível em
`build/app/outputs/flutter-apk/app-debug.apk` no repositório de source.

## Primeiros passos

1. **Abrir a app** → ecrã de boas-vindas → tocar em **"Get Started"**
2. **Criar o primeiro hábito** no ecrã Home → toque no **"+"**
3. **Marcar feito** → toca no quadrado ao lado do hábito para o marcar como
   cumprido hoje. A streak conta-se automaticamente.
4. **Mudar o dia** → o calendário marca automaticamente o dia corrente. As
   **festas móveis** aparecem dinamicamente (Páscoa, Pentecostes, etc.)
5. **Notificações** → Perfil → escolher hora e hábitos a lembrar

## Funcionalidades

### Home (Hábitos)

- Criar hábitos personalizados
- Marcar/desmarcar (toque no quadrado)
- Streak actual vs. melhor streak pessoal
- Persistência local (SharedPreferences)

### Calendário

- **Vista mensal** com dias marcados
- **Dia seleccionado**: nome da festa, dia da semana, indicação de:
  - **Preceito** (dia de obrigação)
  - **Jejum** (jejum parcial ou total)
  - **Abstinência** (parcial ou total)
  - **Movida** (festa móvel computada — ex. Páscoa)
- As festas móveis são **calculadas para qualquer ano** a partir da Páscoa
  do ano (Easter → Pentecostes → Corpus Christi → Advento…).

### Leituras

Quatro tabs:

- **Diário** — Santo do Dia + meditações
- **Rosário** — Mistérios do dia (Gloriosos, Gozosos, Dolorosos, Luminosos)
  com meditações completas
- **Via Sacra** — 14 estações com meditações guiadas
- **Orações** — Coleção de orações tradicionais
- **Música** — Música litúrgica / Gregorian Chant

### Perfil

- Estatísticas agregadas (total de hábitos, dias streak, % de aderência)
- Settings de notificações
- Conta (sign-in / sign-out — Google Sign-In opcional)

### Santo

- Santo do dia automático baseado na data
- Lista completa disponível

### Lectio Divina

- Prática guiada em 4 etapas: **Lectio → Meditatio → Oratio → Contemplatio**
- Reflexões pré-escritas para acompanhar

## Privacidade

- Dados de hábitos guardam-se no dispositivo (SharedPreferences)
- Não há tracking, analytics, ou recolha de dados externos
- Login opcional via Google (Firestore); sessão pode ser apagada em
  Perfil → Sign-Out

## Onde pedir ajuda

- Reportar bugs / pedir features: [GitHub Issues](https://github.com/joelsansana/habitos/issues)
- Email: ver `ADMIN.md`

---

## Perguntas frequentes

**A app funciona offline?**
Sim — os hábitos e calendário estão no dispositivo. O Santo do Dia também
está localmente. Só o login Google (opcional) precisa de rede.

**Posso mudar a hora da notificação?**
Sim — Perfil → Notificações → escolher hora.

**Posso exportar os meus hábitos?**
Não nesta versão. Track em [GitHub Issues](https://github.com/joelsansana/habitos/issues).

**O calendário está errado nalgum dia?**
Se vir uma festa fora do esperado, abra uma issue com a data e o santo — o
projeto tem **87 testes cobrindo o calendário** e provavelmente é um edge
case não testado. Ver `AGENTS.md` § Onde procurar ajuda.

**A funcionalidade NFP desapareceu do menu. Onde está?**
Foi intencionalmente removida do menu em 2026-07-14 (feature em
desenvolvimento). O código-fonte mantém-se em `lib/features/nfp/` mas não
está exposto ao utilizador. Ver `ADMIN.md` § Reactivar NFP.
