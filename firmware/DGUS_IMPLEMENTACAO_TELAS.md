# Mapa de implementação das telas no DGUS — Cofrinho (T5L / DMG48270C043)

Passo a passo para configurar as 11 telas no **DGUS V7.6 (build V7649)** — a versão
**estável/recomendada** para T5L (kernel **DGUSII**) — já pensando na conversa futura
com o firmware do ESP32. Painel **480×272 px**, touch resistivo. Convenção do
ecossistema: **dinheiro em centavos, inteiro** (ver `ESP32_FIRMWARE_GUIA.md`).

> Regra de ouro da divisão de trabalho: **o fundo (ICL) carrega tudo que é fixo**
> (gráficos, molduras, rótulos, "R$"); **o VP carrega só o que muda** (nome,
> saldo, %, seleção…). O ESP32 nunca redesenha nada — só escreve valores em VPs.

---

## Parte 0 — Qual versão do DGUS usar (análise)

**Use o V7.6 (V7649) — é o que está aberto na sua máquina. Deixe o V8.0.0 de lado.**

- **V7.6 (V7649)**: versão **madura e recomendada** pela DWIN para T5L. Tudo do
  ecossistema (VP, `82/83`, `0x0084`, `13/14.bin`, ICL, HZK) funciona aqui. Traz
  duas coisas que ajudam MUITO no seu momento (sem ESP32 ligado):
  - **Serial Communication Preview** — simula o serial no preview do projeto, ou
    seja, dá pra **testar os VPs/frames da Parte F sem o ESP32 conectado** (você
    "finge" ser o MCU e vê o valor aparecer na tela). É o que destrava você agora.
  - **Font Generation Tool integrada** (ASCII + GBK + Unicode num só lugar) e adição
    de controles em lote (útil pras 5 caixas de código, swatches de cor, etc.).
- **V8.0.0**: é **BETA público** (a própria DWIN avisa: instabilidades, recursos
  incompletos). **Não** use como base do projeto. Também **não** precisa dele "só pra
  fonte" — o V7.6 gera fonte sozinho. Misturar libs geradas em versões diferentes só
  traz dor de cabeça. Guarde o V8 para curiosidade.

> No print, o caminho `DGUS_V7649\DGUS_V7649` confirma: você está no **V7.6**. As
> abas do topo (**Icon Show / Text Show / Graph Show / Touch / Setting / Show**) e o
> painel **Images View** à esquerda são o layout dessa versão — o mapa abaixo usa
> esses nomes.

---

## Parte A — Criar o projeto (uma vez)

1. Abra o **DGUS V7.6 (V7649)** → **File ▸ New** → escolha o modelo/kernel **T5L**.
2. Defina a resolução **480 × 272** (exatamente; o "270" do nome comercial não é a
   resolução — usar 480×270 desalinha tudo). ✅ Você já fez isto.
3. A pasta do projeto vira o `DWIN_SET`. As imagens entram pelo painel **Images View**
   (esquerda): botão **+** adiciona cada fundo como uma página; as setas **^ v**
   reordenam. ✅ Você já inseriu as 11. (Na hora do **Generate**, o V7.6 empacota tudo
   no ICL automaticamente — ver Parte G.)
4. Prepare as **fontes Nunito** — procedimento completo na **Parte A′** logo abaixo
   (é a parte mais trabalhosa; faça antes de posicionar os textos).
5. Em **Setting** (CFG do projeto) deixe pré-ajustado (detalhe na Parte G): **baud
   115200**, **8N1**, **auto-upload de toque ligado**.

## Parte A′ — Fontes (Nunito): instalar e gerar

> Ponto que engana quem vem de app/web: no DGUS **não existe "usar a .ttf direto"**.
> Você **instala** a Nunito no Windows e depois **gera bibliotecas de fonte** (uma por
> tamanho+peso). O firmware/tela só referenciam o **ID** da biblioteca.

**1. Instalar a Nunito no Windows (obrigatório):**
   - Baixe a Nunito (Google Fonts) → descompacte os `.ttf`.
   - Selecione os pesos que o design usa (Bold, ExtraBold, Black) → clique com o
     botão direito → **Instalar para todos os usuários**.
   - Motivo: o gerador de fonte do DGUS lista **apenas fontes instaladas no Windows**.
     Se a Nunito não estiver instalada, ela não aparece e o texto sai na fonte errada.

As ferramentas ficam na aba **Welcome**, caixa **"DGUS config tool"** (canto inferior).

**2. Gerar o 0# (fonte ASCII base — usada pelos números):**
   - Welcome ▸ **`0# word bank generating`**.
   - Escolha **Nunito**, um caractere largo (M ou W), ajuste **scale/shift** até caber
     na grade → gerar **`0_DWIN_ASC.HZK`**.
   - É o que o **Data Variable** (saldo, valores, %) usa por padrão (Font ID 0).

**3. Gerar as bibliotecas de texto Nunito (uma por tamanho+peso):**
   - Welcome ▸ **`Gray Word Library Generator`** — este gera **fonte cinza
     (anti-aliased)**, que deixa a Nunito **lisa igual ao design** (use este, não o
     `DGUS Font` comum, que sai serrilhado).
   - Para cada linha da tabela: escolha a Nunito no **peso** indicado, defina o
     **tamanho (dot matrix)** e atribua o **ID**. Gere uma biblioteca por linha.
   - ⚠️ **Faixa válida de Font ID: `0` e `23–127`** (o painel "Identified parameter"
     mostra isso ao lado de *Font ID*). IDs 1–22 são reservados — por isso o plano
     abaixo começa em **24**.

**Plano de IDs de fonte (design → poucas bibliotecas, todos no range válido):**

| ID | Nunito (peso) | Tamanho aprox. | Onde aparece |
|---|---|---|---|
| 0 | (ASCII 0#) | 16–48 | base de todo Data Variable (números) |
| 24 | Black (900) | 48 px | relógio, saldo em destaque, títulos de comemoração |
| 26 | Black (900) | 32 px | "Você conseguiu!", "Acertou!", nomes grandes |
| 28 | ExtraBold (800) | 26 px | nome da tarefa/meta, enunciado do quiz |
| 30 | Bold (700) | 18 px | corpo, alternativas, rótulos médios, badges |
| 32 | ExtraBold (800) | 12 px | rótulos MAIÚSCULOS pequenos ("MEU SALDO") |

> Consolide em ~5 tamanhos. Cada tamanho novo = mais uma biblioteca, e o espaço de
> fontes é limitado. Não gere uma por px do design.

**4. Referenciar nos controles:** ao adicionar um Text Display / Data Variable, no
   campo **Font ID** (painel Property) informe o ID da tabela e ajuste **Font size**
   para o tamanho gerado. É isso que faz o texto sair na Nunito certa.

**5. Conferência:** o `0_DWIN_ASC.HZK` e as bibliotecas geradas têm que estar no
   `DWIN_SET` junto com os `.bin` na hora de gravar (Parte G). Fonte que não foi pro
   cartão = texto sumido ou quadradinho na tela.

## Parte B — Fundos e páginas (ICL)

1. No V7.6 você já adicionou os 11 fundos pelo **Images View** (✅). Na hora do
   **Generate** eles são empacotados em ICL automaticamente — **não precisa** rodar
   nada manual. (Se um dia quiser gerar/inspecionar o ICL à mão, o utilitário é o
   **`DWIN ICL generation`** na aba Welcome.) No T5L não se usa JPEG solto.
2. Os IDs 00–10 **são os IDs de página** no DGUS. A ordem importa: o ESP32 troca de
   tela por número de página (Parte F).
3. Regra mental de página: **ID da página = número do fundo**.

| Página | Fundo | Tela |
|---|---|---|
| 0 | `00_repouso` | Repouso / relógio |
| 1 | `01_menu` | Início (menu) |
| 2 | `02_tarefa` | Tarefa de hoje |
| 3 | `03_tarefa_ok` | Tarefa concluída |
| 4 | `04_meta` | Progresso da meta |
| 5 | `05_meta_ok` | Meta atingida |
| 6 | `06_quiz` | Pergunta do quiz |
| 7 | `07_quiz_ok` | Resposta certa |
| 8 | `08_mesada` | Mesada recebida |
| 9 | `09_parear` | Parear |
| 10 | `10_config` | Configurações |

## Parte C — Tipos de controle que você vai usar (regra geral)

Coloque cada controle **por cima do espaço vazio** deixado no fundo, na posição do
`LEIA-ME.txt`. Onde acha cada um nas abas do V7.6:

- **Text Show** → Text Display (texto), Text Input (teclado).
- **Graph Show** → Data Variable Display (números), barra/progresso, curva em tempo
  real (o gráfico do saldo), QR Code.
- **Icon Show** → Icon Variable/Display (imagem por índice): mascote, ícones, anéis
  de seleção.
- **Touch** → Return Key Code, Basic Touch (troca de página, teclado), ajuste
  incremental/slider.
- **Find VP** (barra superior) → checa uso e sobreposição de VPs. **Setting** → CFG.
  **Generate** → compila os `.bin`.

Tipos e como configurar:

- **Text Display** (texto dinâmico): nome, tarefa, enunciado, alternativas, data,
  relógio. Reserve N palavras (2 chars por palavra). ESP32 envia bytes ASCII/GBK.
- **Data Variable Display** (número): saldo, valores, %, contadores. Para dinheiro,
  configure **tipo de dado = *4 (long, 32 bits = 2 palavras)**, **casas decimais = 2**.
  Assim o ESP32 envia **centavos crus** (`12850`) e a tela mostra `128.50`.
  ⚠️ O separador decimal padrão do DGUS é **ponto**. Se você exigir a **vírgula**
  brasileira, a alternativa é mandar o valor já formatado como **texto** (Text
  Display) em vez de Data Variable. Decida isso agora, tela a tela (recomendo:
  vírgula só nos destaques grandes via texto; resto com ponto está OK).
- **Bargraph / Progress** (barra): barra da meta (0–100). Mapeia o VP `%` para a
  largura sobre o trilho vazio do fundo.
- **Icon Variable / Icon Display** (imagem por índice): mascote/porquinho, ícone da
  tarefa, ícone da meta. O VP guarda o **índice** do ícone na biblioteca; troca a
  imagem sem redesenhar.
- **QR Code** (controle de QR): tela Parear. O VP guarda o **texto** (`qrData`) e a
  tela renderiza o QR.
- **Return Key Code** (toque que reporta): "Já fiz!", alternativas A/B, "Salvar".
  Ao tocar, a tela **envia um frame de volta** ao ESP32 com o código da tecla.
- **Incremental / Basic Touch (Page switch)**: navegação que não precisa do MCU
  (voltar ⟨, abrir menu). Toque troca de página localmente.
- **Keyboard (Basic Touch → Keyboard)**: só na tela Config, para editar o apelido.

> "R$" é **estático** (está no fundo). Os controles numéricos mostram só o número.

## Parte D — Mapa de VPs (endereços em palavras, hex)

VPs **globais** (mesmo endereço referenciado em várias páginas — defina o controle em
cada tela apontando para o mesmo VP):

| VP | Campo | Tipo | Tamanho |
|---|---|---|---|
| `0x1000` | Nome da criança | Text | 16 palavras (32 chars) |
| `0x1010` | Saldo (centavos) | Data *4, 2 dec | 2 palavras |
| `0x1012` | Ganho da semana (centavos) | Data *4, 2 dec | 2 palavras |
| `0x1014` | Qtd. de selos | Data *2 | 1 palavra |
| `0x1015` | Mascote/porquinho (índice) | Icon var | 1 palavra |
| `0x1016` | Cor do tema (índice) | Icon/var | 1 palavra |

Por tela (blocos separados, sem sobrepor):

| VP | Campo | Página | Tipo |
|---|---|---|---|
| `0x1020` | Relógio "HH:MM" | 0 | Text 3w |
| `0x1023` | Data por extenso | 0 | Text 12w |
| `0x1030` | Inicial do nome | 1 | Text 1w |
| `0x1031` | Tarefas novas (qtd) | 1 | Data *2 |
| `0x1032` | Metas (%) | 1 | Data *2 |
| `0x1040` | Descrição da tarefa | 2 | Text 16w |
| `0x1050` | Valor da tarefa (centavos) | 2 | Data *4, 2 dec |
| `0x1052` | Ícone da tarefa (índice) | 2 | Icon var |
| `0x1053` | Página atual da tarefa | 2 | Data *2 |
| `0x1054` | Total de tarefas | 2 | Data *2 |
| `0x1060` | Ganho da tarefa (centavos) | 3 | Data *4, 2 dec |
| `0x1070` | Descrição da meta | 4 | Text 16w |
| `0x1080` | Meta — atual (centavos) | 4 | Data *4, 2 dec |
| `0x1082` | Meta — alvo (centavos) | 4 | Data *4, 2 dec |
| `0x1084` | Meta — % atingido | 4 | Data *2 (0–100) + Bargraph |
| `0x1085` | Meta — falta (centavos) | 4 | Data *4, 2 dec |
| `0x1087` | Ícone da meta (índice) | 4 | Icon var |
| `0x1090` | Meta atingida — descrição | 5 | Text 16w |
| `0x10A0` | Meta atingida — alvo (centavos) | 5 | Data *4, 2 dec |
| `0x10B0` | Quiz — número da pergunta | 6 | Data *2 |
| `0x10B1` | Quiz — total de perguntas | 6 | Data *2 |
| `0x10B2` | Quiz — recompensa (centavos) | 6 | Data *4, 2 dec |
| `0x10B4` | Quiz — enunciado | 6 | Text 40w |
| `0x10E0` | Quiz — alternativa A | 6 | Text 24w |
| `0x1100` | Quiz — alternativa B | 6 | Text 24w |
| `0x1120` | Quiz — seleção (0/1/2) | 6 | Data *2 (borda dinâmica) |
| `0x1130` | Quiz OK — mensagem | 7 | Text 24w |
| `0x1148` | Quiz OK — ganho (centavos) | 7 | Data *4, 2 dec |
| `0x1150` | Mesada — valor (centavos) | 8 | Data *4, 2 dec |
| `0x1160` | Parear — `qrData` | 9 | Text/QR 64w |
| `0x11A0` | Parear — código 6 dígitos | 9 | Text 3w |
| `0x11B0` | Config — apelido (edição) | 10 | Text 16w |
| `0x11C0` | Config — mascote selecionado | 10 | Data *2 |
| `0x11C1` | Config — cor selecionada | 10 | Data *2 |

**Return Key Codes** (toque → ESP32 recebe; ver Parte F):

| Código | Botão | Página |
|---|---|---|
| `0x0010` | "Já fiz!" (concluir tarefa) | 2 |
| `0x0021` | Alternativa A | 6 |
| `0x0022` | Alternativa B | 6 |
| `0x00A0` | "Salvar" (config) | 10 |

> Deixe `0x0084` reservado — é o **VP de sistema de troca de página** (não use para dados).

## Parte E — Passo a passo por tela

Em cada tela: coloque o fundo ICL da página, depois adicione os controles abaixo nas
posições do `LEIA-ME.txt`, apontando para os VPs da Parte D.

**Página 0 — Repouso**
1. Text `0x1000` (nome) · Text `0x1020` (relógio) · Text `0x1023` (data).
2. Data `0x1010` (saldo) · Data `0x1012` (badge semana).
3. Icon var `0x1015` (mascote). (Curva de saldo: opcional, Icon estático por ora.)
4. Toque em qualquer lugar → Basic Touch "page switch" p/ página 1 (acordar).

**Página 1 — Menu**
1. Text `0x1030` (inicial) · Text `0x1000` (nome) · Data `0x1010` (saldo) ·
   Data `0x1012` (badge) · Data `0x1014` (selos).
2. Data `0x1031` (tarefas novas) · Data `0x1032` (metas %).
3. 3 toques "page switch": card Tarefas→2, Metas→4, Quiz→6. Botão ⚙ → 10. ⟨ → 0.

**Página 2 — Tarefa**
1. Icon var `0x1052` · Text `0x1040` (descrição) · Data `0x1050` (valor).
2. Data `0x1053`/`0x1054` (contador, só se houver >1 tarefa).
3. **Return Key Code `0x0010`** no botão "Já fiz!" (o ESP32 decide creditar).
4. ⟨ → page switch para 1.

**Página 3 — Tarefa concluída**
1. Text `0x1000` (nome) · Data `0x1060` (ganho) · Data `0x1010` (novo saldo).
2. Sem toque obrigatório; ESP32 troca para 1 após alguns segundos (ou toque→1).

**Página 4 — Meta (progresso)**
1. Icon var `0x1087` · Text `0x1070` (nome da meta).
2. Data `0x1080` (atual) · Data `0x1082` (alvo) · Data `0x1085` (falta).
3. **Bargraph** ligado a `0x1084` (0–100) sobre o trilho; Data `0x1084` mostra "%".
4. ⟨ → 1.

**Página 5 — Meta atingida**
1. Text `0x1090` (meta) · Data `0x10A0` (alvo) · Text `0x1000` (nome).
2. Toque → 1 (ou ESP32 volta sozinho).

**Página 6 — Pergunta do quiz**
1. Data `0x10B0`/`0x10B1` (n de t) · Data `0x10B2` (recompensa).
2. Text `0x10B4` (enunciado) · Text `0x10E0` (alt A) · Text `0x1100` (alt B).
3. Seleção: as bordas das caixas A/B são **Icon Variable** controladas por `0x1120`
   (0=nenhuma, 1=A, 2=B). Ao tocar A/B, o toque escreve `0x1120` **e** dispara o
   Return Key Code.
4. **Return Key Code `0x0021`** (A) e **`0x0022`** (B). ⟨ → 1.

**Página 7 — Resposta certa**
1. Text `0x1130` (mensagem) · Data `0x1148` (ganho).
2. Toque → 6 (próxima) ou → 1. O ESP32 decide se há próxima pergunta.

**Página 8 — Mesada recebida**
1. Data `0x1150` (valor) · Data `0x1010` (novo saldo).
2. Toque → 0/1 (ESP32 normalmente traz esta tela por evento e volta sozinho).

**Página 9 — Parear**
1. **QR control** ligado a `0x1160` (`qrData`).
2. Text `0x11A0` (código de 6 dígitos, fallback digitável).
3. ⟨ → 1.

**Página 10 — Configurações**
1. **Keyboard** editando Text `0x11B0` (apelido).
2. Icon var `0x1015` (prévia do mascote) · Text `0x11B0` (prévia do apelido) ·
   Data `0x1010` (prévia do saldo).
3. 5 opções de mascote → cada toque escreve `0x11C0`; 5 cores → escreve `0x11C1`
   (o anel de seleção é Icon Variable lendo esses VPs).
4. **Return Key Code `0x00A0`** no botão "Salvar" (ESP32 persiste via API/NVS).
5. ⟨ → 1.

## Parte F — Protocolo ESP32 ⇄ DGUS (referência)

Header sempre `5A A5`. `LEN` = nº de bytes a partir do próprio LEN
(`CMD` + `VP` + dados). MSB primeiro.

**Escrever número (ex.: saldo = 12850 centavos → VP `0x1010`, 32 bits):**
```
5A A5 07 82 10 10 00 00 32 32
                └───┬───┘  (0x00003232 = 12850)
LEN=07  CMD=82  VP=1010  dado=4 bytes
```

**Escrever texto (ex.: nome "Helena" → VP `0x1000`, ASCII, termine com 0xFFFF):**
```
5A A5 0B 82 10 00 48 65 6C 65 6E 61 FF FF
                 H  e  l  e  n  a  (fim)
```

**Trocar de página (ir para a página 10):**
```
5A A5 07 82 00 84 5A 01 00 0A
              VP=0084  5A01   pág=0x0A(10)
```

**Ler um VP (ex.: ler seleção do quiz em `0x1120`, 1 palavra):**
```
5A A5 04 83 11 20 01
resposta → 5A A5 06 83 11 20 01 00 01   (valor = 1 → alternativa A)
```

**Toque reportado (Return Key Code — o ESP32 escuta):**
Com auto-upload ligado, tocar em "Já fiz!" faz a tela enviar de volta o frame com o
código configurado (`0x0010`). O ESP32 lê a UART, casa o código com a tela atual e
age (ex.: `POST` da tarefa; no quiz, `0x0021/0x0022` viram `alternativaEscolhida`).

> Ligação de contexto com o firmware: o ESP32 **exibe** (escreve VPs) e **envia
> intenções** (recebe Return Key Codes) — nada de lógica de dinheiro na tela.
> Ver Seção 1 do `ESP32_FIRMWARE_GUIA.md`.

## Parte G — CFG, geração e gravação

1. **CFG**: gere/ajuste com o utilitário **`Config Generator`** (aba Welcome) —
   **baud 115200**, **8N1**, e ligue o **auto-upload de variável de toque** (para os
   Return Key Codes chegarem ao ESP32). Há também o atalho **"Data auto-uploading"** no
   painel *Identified parameter* da aba Welcome.
2. **File → Save** e **File → Generate** (barra superior): o DGUS produz **13.bin**
   (config de toque) e **14.bin** (config de exibição/variáveis), além do **ICL**
   (imagens) e das fontes na pasta `DWIN_SET`.
3. Copie **todo** o `DWIN_SET` (bin + icl + fontes + cfg) para um **microSD FAT32**
   (cluster 4K). Alternativa sem SD: gravar por serial com o **`UART Download Tool`**.
4. **Desligue** a tela → insira o SD → **ligue**: tela lê o cartão; ao terminar mostra
   "SD card process END!". Desligue, remova o SD, ligue de novo.

> Antes de ter o ESP32: use o **Serial Communication Preview** (menu **Show** /
> preview do projeto) para mandar os frames da Parte F e ver os VPs atualizando na
> tela simulada — valida tudo sem hardware.

## Parte H — Checklist antes de plugar no ESP32

- [ ] Nunito **instalada no Windows**; `0# word bank` (ASCII) + bibliotecas cinza
      (`Gray Word Library Generator`, IDs 24–32) geradas e no `DWIN_SET` (Parte A′).
      Textos referenciam os Font IDs certos (range válido: 0 e 23–127).
- [ ] Resolução 480×272 confirmada; fundos batem pixel a pixel.
- [ ] Cada campo dinâmico tem um VP da Parte D, **sem sobreposição**.
- [ ] Números de dinheiro = Data *4 com 2 casas; decisão ponto/vírgula registrada.
- [ ] Bargraph da meta ligado a `0x1084`; QR ligado a `0x1160`.
- [ ] 4 Return Key Codes criados (`0x0010`, `0x0021`, `0x0022`, `0x00A0`).
- [ ] CFG: 115200 8N1 + auto-upload de toque ligado.
- [ ] Testado com o **Serial Communication Preview do próprio V7.6** (ou um terminal
      serial) mandando os frames da Parte F — **sem precisar do ESP32 ligado**. Isso
      valida a tela agora e separa bug de tela de bug de firmware. É o caminho pra você
      avançar enquanto a conexão física não existe.
- [ ] Próximo passo no firmware: um módulo `ui/DwinUi` que implemente a interface
      `Ui.h` escrevendo esses VPs (substitui a `SerialUi` — ver Fase 6 do guia).

---

### Fontes consultadas
- DWIN — T5L_DGUSII Application Development Guide (protocolo, VP, geração 13/14.bin, ICL).
- DWIN Tool Page / T5L DGUS tutoriais (kernel T5L, fluxo de projeto).
- Notas práticas de framing UART (5A A5 / 82 / 83 / troca de página 0x0084).
