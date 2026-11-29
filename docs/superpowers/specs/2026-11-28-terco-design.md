# App do Terço — Design

Data: 2026-11-28 · Status: aguardando aprovação

## 1. Intenção

App mobile (iOS e Android) para rezar o terço com **ofensivas diárias** (estilo Duolingo) e, numa segunda fase, **grupos de oração competitivos** (estilo Gymrats). É o primeiro app independente do autor nas lojas. O objetivo é que as pessoas se divirtam, voltem todo dia e, aos poucos, a conta e outros recursos possam gerar alguma receita.

O autor também usa o projeto para estudar arquitetura. Por isso, algumas escolhas favorecem o aprendizado (separação de camadas, regras testáveis) desde que não atrasem a publicação.

## 2. Objetivos, não objetivos e anti-objetivos

**Objetivos (fase A)**
- Rezar o terço completo com **leitura em voz humana acolhedora e texto acompanhando palavra por palavra**.
- **Ofensiva** diária e calendário.
- Funcionar **offline** e **sem conta**; criar conta é opcional e vem depois.
- Tema **claro e escuro**.
- Publicar nas duas lojas.

**Objetivos (fase B, depois)**
- Conta opcional, sincronização, grupos com ranking e convite por código.

**Não objetivos agora**
- Monetização (será discutida com o app no ar), "dia de descanso" da ofensiva (ideia, não decidida), chat, feed social, outros idiomas, outras orações além do terço.

**Anti-objetivos (seria fracasso mesmo funcionando)**
- Exigir cadastro antes do primeiro terço.
- Uma ofensiva que quebra por bug de fuso horário ou de virada de dia.
- Um app pesado de baixar por causa do áudio.
- Um visual que pareça jogo e tire o clima de oração.

## 3. Restrições
- Flutter (o autor domina). Primeiro app nas lojas: simplicidade operacional pesa.
- Plano gratuito do Supabase no começo, usado só para identidade na fase A.
- Vozes geradas por IA, **uma única vez**, empacotadas no app. Conferir se a licença do serviço permite uso comercial em app publicado.

## 4. Abordagens consideradas
| | Descrição | Troca |
|---|---|---|
| **A (escolhida)** | Um app, pastas por feature, núcleo de regras em Dart puro, SQLite local, Riverpod | Publica rápido e ainda pratica camadas. Se crescer muito, será preciso dividir em pacotes. |
| B | Monorepo de pacotes com Melos | Boa lição, mas é custo de configuração sem usuário ainda. |
| C | Online-first, telas chamando o Supabase direto | Mais rápida de escrever, mas quebra o uso sem conta e offline, e espalha a regra da ofensiva. |

O autor escolheu **A com Riverpod** (preferência por Riverpod em vez de MobX, e vontade de aprendê-lo).

## 5. Arquitetura (decisões do autor e chamadas minhas)

Estilo: **MVVM conforme o guia oficial de arquitetura do Flutter** (decisão do autor).

```
lib/
  app/        rotas (go_router), temas claro/escuro, providers raiz
  domain/     Dart puro, NUNCA importa flutter, drift nem supabase
              modelos, regras da ofensiva, mistérios do dia
  data/       repositories (fonte da verdade) e services (banco, áudio, notificações, supabase depois)
  features/
    terco/     view + view_model (terço completo)
    leitura/   view + view_model (leitura acompanhada)
    ofensiva/  view + view_model
    perfil/    tema, lembretes
```

Regra de ouro: `domain/` não importa Flutter nem Supabase. Pode ser conferida por um teste que lê os imports. Cada ViewModel é um `Notifier`/`AsyncNotifier` do Riverpod.

### Dado central: o evento de oração (decisão do autor)
Cada **dezena concluída** gera um registro:

| campo | observação |
|---|---|
| `id` | UUID gerado no aparelho (idempotência no sync futuro) |
| `mysteryType`, `decadeIndex` | qual mistério e qual dezena (1 a 5) |
| `completedAt` | instante em UTC |
| `localDate` | dia local (aaaa-mm-dd) no momento de rezar |
| `tzOffsetMinutes` | fuso no momento de rezar |
| `syncedAt` | nulo até existir conta |

### Ofensiva (decisão do autor + cálculo meu)
- **Conta como "rezou hoje" a primeira dezena concluída do dia.**
- Ofensiva é **derivada**, nunca um contador que se incrementa: dias distintos em `localDate` com pelo menos um evento, em sequência.
- A ofensiva só quebra quando passa um dia inteiro sem rezar. Se hoje ainda não rezou, ontem mantém a sequência viva até o fim do dia.
- O dia usa o `localDate` gravado no momento, para não quebrar quando a pessoa viaja ou troca o fuso.

### Mistérios do dia (minha chamada, a confirmar)
Segunda e sábado: Gozosos. Terça e sexta: Dolorosos. Quarta e domingo: Gloriosos. Quinta: Luminosos. A pessoa pode escolher outro conjunto manualmente.

### Áudio e leitura (decisão do autor + minhas chamadas)
- Vozes humanas e acolhedoras, geradas por IA **uma vez** e empacotadas (decisão do autor).
- Cada oração tem um arquivo de áudio e um JSON de marcas de tempo por palavra (`texto`, `inícioMs`). Minha chamada: reproduzir com `just_audio`, destacar a palavra em andamento a partir da posição do player.
- Orações repetidas (Ave-Maria) são gravadas uma vez e reaproveitadas.

### Telas e fluxo (decisão do autor, mockups em anexo)
- **Terço completo**: cruz, haste, medalha e laço de 5 dezenas. Cada dezena tem cor própria; rezada = colorida, atual = contorno, resto = apagada. O centro mostra "N de 5 mistérios rezados".
- **Leitura**: abre ao começar; pausar volta ao terço com o progresso.
- **Ofensiva**: sequência, maior sequência e calendário.
- **Temas claro e escuro** seguindo o sistema, com escolha manual no perfil.

### Conta e sync (fase B)
- Entrar direto, criar conta depois (decisão do autor).
- Ao criar conta, os eventos locais sobem para o Supabase com os mesmos `id` (reenviar não duplica). Políticas de acesso (RLS) no banco.
- Se oferecer login com Google, oferecer também "Entrar com Apple" (exigência da App Store).

## 6. O que fica em aberto
- **Retomar de onde parou:** guardar a sessão em andamento (qual dezena e qual oração) e retomar no mesmo dia. Minha chamada inicial: retomar no mesmo dia e descartar no dia seguinte. O autor disse que resolve os detalhes ao codificar.
- Qual serviço de voz e se ele devolve as marcas de tempo (senão, usar uma ferramenta de alinhamento).
- Nome do app, identidade visual definitiva e ícone.
- Monetização, "dia de descanso" e lembretes (notificação local diária é a sugestão).
- O que o construtor decide: nomes de pacotes, estrutura de testes, fonte e acessibilidade dos textos de oração.
