# App do Terço — Plano de Implementação (Fase A)

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Entregar a fase A: terço completo com leitura acompanhada, ofensiva diária e calendário, temas claro e escuro, tudo offline e sem conta.

**Architecture:** Um app Flutter, MVVM do guia oficial. `lib/domain` é Dart puro (regras testáveis), `lib/data` tem repositories e services (Drift, áudio), `lib/features/*` tem View + ViewModel (`Notifier`/`AsyncNotifier` do Riverpod). Conta e Supabase ficam fora desta fase.

**Tech Stack:** Flutter (estável atual), Dart 3, flutter_riverpod, go_router, drift + sqlite3_flutter_libs, just_audio, uuid, flutter_local_notifications, mocktail. Versões: a mais recente estável compatível no dia da implementação.

**Spec:** `2026-11-28-terco-design.md` (mesma pasta; copiar para `docs/superpowers/specs/` no repositório novo)

## Global Constraints
- `lib/domain/` **nunca importa** `package:flutter`, `drift` nem `supabase` (um teste confere os imports).
- A ofensiva é **derivada** dos eventos, nunca um contador gravado.
- Um evento de oração = **uma dezena concluída**, com `id` UUID gerado no aparelho, `completedAt` em UTC, `localDate` (aaaa-mm-dd) e `tzOffsetMinutes` gravados no momento de rezar.
- "Rezou hoje" = pelo menos 1 dezena concluída no `localDate` de hoje.
- Mistérios por dia: seg e sáb Gozosos; ter e sex Dolorosos; qua e dom Gloriosos; qui Luminosos.
- Sem cadastro para usar; tudo funciona offline; textos em português do Brasil.
- Temas claro e escuro seguindo o sistema, com escolha manual no perfil.
- Cores por dezena (escuro/claro): `#6f8cff/#2f4fb3`, `#5fd0a0/#1f9d6e`, `#ffb23e/#d98400`, `#ee8ccb/#c2418f`, `#b79cff/#7a52d6`.

## Review Focus
1. Oração às 23:59 e às 00:01 no mesmo fuso: dias diferentes, ofensiva sobe uma vez por dia.
2. Viagem para outro fuso: o evento antigo mantém o `localDate` gravado.
3. Relógio do aparelho voltado para trás ou eventos com data futura: ofensiva não explode nem fica negativa.
4. App morto no meio da dezena: nenhum evento é gravado; pausar e retomar nunca grava duas vezes.
5. Áudio ausente ou com erro: o texto continua legível e o terço pode ser rezado sem voz.

---

### Task 1: Projeto e guarda de arquitetura
**Files:** Create: projeto Flutter `terco` (nome provisório), `pubspec.yaml`, `analysis_options.yaml`, `test/architecture/domain_purity_test.dart`
**Interfaces:** Produces: estrutura `lib/{app,domain,data,features}`.
- [ ] Criar o projeto e adicionar as dependências do Tech Stack.
- [ ] Escrever `domain_purity_test`: lê todos os `.dart` de `lib/domain` e falha se algum importar `package:flutter`, `drift` ou `supabase`. Colocar um arquivo `lib/domain/placeholder.dart` que o teste lê.
- [ ] Rodar `flutter test test/architecture` → PASS; criar um import proibido temporário e ver FAIL; remover.
- [ ] Commit `chore: scaffold project and domain purity test`.

### Task 2: Modelos de domínio e mistérios do dia
**Files:** Create: `lib/domain/mystery.dart`, `lib/domain/prayer_event.dart`; Test: `test/domain/mystery_test.dart`
**Interfaces:** Produces:
`enum MysteryType { gozosos, dolorosos, gloriosos, luminosos }` com `List<String> get titles` (5 nomes).
`MysteryType mysteryForWeekday(int weekday)` (1=segunda…7=domingo).
`class PrayerEvent { String id; MysteryType mysteryType; int decadeIndex; DateTime completedAt; String localDate; int tzOffsetMinutes; }`
- [ ] Testes: `mysteryForWeekday` para os 7 dias com os valores das Global Constraints; cada tipo tem 5 títulos; `decadeIndex` fora de 1–5 lança `ArgumentError`.
- [ ] Rodar → FAIL; implementar; rodar → PASS; commit.

### Task 3: Cálculo da ofensiva
**Files:** Create: `lib/domain/streak_calculator.dart`; Test: `test/domain/streak_calculator_test.dart`
**Interfaces:** Consumes: `PrayerEvent`. Produces:
`class StreakResult { int current; int longest; Set<String> prayedDates; }`
`StreakResult calculateStreak(List<PrayerEvent> events, {required String today})`
- [ ] Testes (cada um com datas explícitas): sem eventos → 0/0; vários eventos no mesmo dia contam 1; 3 dias seguidos até hoje → 3; rezou até ontem e hoje ainda não → mantém 3; buraco de um dia inteiro zera `current` mas preserva `longest`; evento com data futura em relação a `today` é ignorado; 23:59 de um dia e 00:01 do outro são dois dias (usar `localDate`, nunca `completedAt`).
- [ ] FAIL → implementar (ordenar `localDate` distintas, varrer) → PASS → commit.

### Task 4: Estrutura do terço e progresso
**Files:** Create: `lib/domain/rosary.dart`; Test: `test/domain/rosary_test.dart`
**Interfaces:** Produces:
`enum PrayerKind { sinalDaCruz, credo, paiNosso, aveMaria, gloria, ojesus, salveRainha }`
`class PrayerStep { PrayerKind kind; int? decade; }`
`List<PrayerStep> buildRosary()` e `class RosaryProgress { int decadesDone; int stepsInDecade; }`
`RosaryProgress progressAt(int stepIndex)`
- [ ] Testes: o terço tem 3 Ave-Marias iniciais + 50 nas dezenas = 53; cada dezena tem 1 Pai-Nosso, 10 Ave-Marias e 1 Glória; `progressAt(0)` = 0 dezenas; ao concluir o Glória da 2ª dezena, `decadesDone == 2`.
- [ ] FAIL → implementar → PASS → commit.

### Task 5: Banco local e repositório de eventos
**Files:** Create: `lib/data/db/app_database.dart` (tabelas `prayer_events`, `prayer_session`), `lib/data/prayer_event_repository.dart`; Test: `test/data/prayer_event_repository_test.dart`
**Interfaces:** Consumes: `PrayerEvent`. Produces:
`class PrayerEventRepository { Future<void> add(PrayerEvent e); Stream<List<PrayerEvent>> watchAll(); }`
`PrayerEvent` ganha `toRow/fromRow` (apenas no `data`).
- [ ] Testes com banco em memória: `add` + `watchAll` devolvem o evento; adicionar o mesmo `id` duas vezes não duplica; banco vazio devolve lista vazia.
- [ ] FAIL → implementar (rodar `build_runner`) → PASS → commit.

### Task 6: Sessão em andamento
**Files:** Create: `lib/data/session_repository.dart`; Test: `test/data/session_repository_test.dart`
**Interfaces:** Produces:
`class PrayerSession { MysteryType mystery; int stepIndex; String startedLocalDate; }`
`class SessionRepository { Future<void> save(PrayerSession s); Future<PrayerSession?> load({required String today}); Future<void> clear(); }`
- [ ] Testes: `load` devolve a sessão salva se `startedLocalDate == today`; devolve `null` e limpa se for de outro dia; `clear` apaga.
- [ ] FAIL → implementar → PASS → commit.

### Task 7: Áudio e destaque palavra por palavra
**Files:** Create: `lib/domain/word_timing.dart`, `lib/data/prayer_audio_service.dart`, `assets/audio/` (arquivos provisórios), `assets/audio/timings/*.json`; Test: `test/domain/word_timing_test.dart`
**Interfaces:** Produces:
`class WordTiming { String text; int startMs; }`
`int currentWordIndex(List<WordTiming> words, int positionMs)` (−1 antes da primeira palavra).
`class PrayerAudioService { Future<List<WordTiming>> timingsFor(PrayerKind kind); Stream<int> positionMs; Future<void> play(PrayerKind kind); Future<void> pause(); }`
- [ ] Testes de `currentWordIndex`: posição antes da 1ª palavra → −1; exatamente em `startMs` → essa palavra; depois da última → última. `PrayerAudioService` com arquivo ausente lança `AudioUnavailable`, que o ViewModel trata (Review Focus 5).
- [ ] FAIL → implementar a função pura e o service (`just_audio`) → PASS → commit.

### Task 8: Casca do app, temas e rotas
**Files:** Create: `lib/app/theme.dart`, `lib/app/router.dart`, `lib/app/providers.dart`, `lib/main.dart`; Test: `test/app/theme_test.dart`
**Interfaces:** Produces: `ThemeData lightTheme/darkTheme`, `themeModeProvider` (`system|light|dark`, salvo localmente), rotas `/terco`, `/leitura`, `/ofensiva`, `/perfil` com a barra inferior do mockup.
- [ ] Teste: ambos os temas definem as 5 cores de dezena (das Global Constraints) e o `ThemeMode` escolhido persiste.
- [ ] FAIL → implementar → PASS → commit.

### Task 9: Tela do terço completo
**Files:** Create: `lib/features/terco/{terco_view.dart, terco_view_model.dart, rosary_painter.dart}`; Test: `test/features/terco/terco_view_model_test.dart`, `terco_view_test.dart`
**Interfaces:** Consumes: `watchAll`, `mysteryForWeekday`, `SessionRepository`. Produces: `tercoViewModelProvider` com estado `{ MysteryType mystery; int decadesDone; int beadsInCurrent; bool hasSession }`; botão "Começar" ou "Continuar".
- [ ] Testes do ViewModel: sem sessão → "Começar" e 0 de 5; com sessão salva → "Continuar" e contas coloridas até onde parou; `escolherMisterio(MysteryType)` troca o conjunto do dia (só sem sessão em andamento) e os eventos já gravados mantêm o `mysteryType` original. Teste de widget: o painter recebe 55 contas no laço e destaca a atual.
- [ ] FAIL → implementar (`CustomPainter` como no mockup) → PASS → commit.

### Task 10: Tela de leitura
**Files:** Create: `lib/features/leitura/{leitura_view.dart, leitura_view_model.dart}`; Test: `test/features/leitura/leitura_view_model_test.dart`
**Interfaces:** Consumes: `PrayerAudioService`, `PrayerEventRepository`, `SessionRepository`, `buildRosary`. Produces: eventos gravados ao concluir cada dezena; pausar volta ao terço.
- [ ] Testes (com fakes): concluir a 10ª Ave-Maria + Glória grava **exatamente 1** `PrayerEvent` com `localDate` e `tzOffsetMinutes` corretos; pausar e retomar não grava de novo; sair no meio da dezena não grava nada e salva a sessão; áudio indisponível mantém o texto e o avanço manual funciona.
- [ ] FAIL → implementar → PASS → commit.

### Task 11: Ofensiva e calendário
**Files:** Create: `lib/features/ofensiva/{ofensiva_view.dart, ofensiva_view_model.dart}`; Test: `test/features/ofensiva/ofensiva_view_model_test.dart`
**Interfaces:** Consumes: `calculateStreak`, `watchAll`. Produces: estado com sequência atual, maior sequência e dias rezados do mês exibido.
- [ ] Testes: o estado reflete `calculateStreak`; hoje ainda sem oração aparece como "pendente" (tracejado) sem zerar a sequência; navegar de mês preserva os dias rezados.
- [ ] FAIL → implementar → PASS → commit.

### Task 12: Perfil e lembrete diário
**Files:** Create: `lib/features/perfil/*`, `lib/data/reminder_service.dart`; Test: `test/features/perfil/perfil_view_model_test.dart`
**Interfaces:** Produces: escolha de tema; `ReminderService { Future<void> schedule(TimeOfDay t); Future<void> cancel(); }` (notificação local diária).
- [ ] Testes: escolher tema atualiza `themeModeProvider`; ligar o lembrete chama `schedule` com o horário escolhido, desligar chama `cancel` (service falso).
- [ ] FAIL → implementar → PASS → commit.

### Task 13: Preparação para as lojas
**Files:** Modify: ícones, nome de exibição, `pubspec.yaml` (versão), permissões de notificação; Create: `docs/release_checklist.md`
- [ ] Trocar os áudios provisórios pelos finais e conferir o tamanho do app em release.
- [ ] Rodar `flutter analyze` e `flutter test` limpos; gerar build release de Android e iOS.
- [ ] Commit `chore: release prep`.
