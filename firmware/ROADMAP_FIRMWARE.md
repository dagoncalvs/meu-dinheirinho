# Roadmap do firmware — Cofrinho (ESP32 CYD 320×240)

Levantamento do que falta para o dispositivo ficar **funcional localmente**,
dividido em fases. Fonte da verdade do contrato da API:
`ESP32_FIRMWARE_GUIA.md` + Swagger em `http://<ip-do-mac>:3000/docs`.

> **O backend não é gargalo.** Os 10 endpoints `/device/*` que o design precisa
> já existem (migration `20260730215618_device_config_tarefas_extrato_quiz`).
> O `ENDPOINTS_DEVICE_FALTANTES.md` descreve o estado de 30/jul **antes** dessa
> rodada e está obsoleto — mantido só como registro das decisões.

---

## 1. Estado atual

| Camada | Arquivo | Estado |
|---|---|---|
| HTTP de baixo nível | `src/net/ApiClient.cpp` | ✅ pronto (GET/POST, Bearer, timeout) |
| Cliente dos endpoints | `src/services/DeviceApi.cpp` | ✅ 10 de 10 endpoints |
| Structs de domínio | `src/domain/Models.h` | ✅ completo |
| Token em NVS | `src/storage/DeviceStore.cpp` | ✅ no build, token e calibração do touch |
| Wi-Fi | `src/net/WifiManager.cpp` | ✅ não-bloqueante + portal de configuração com QR |
| UI Serial (pré-display) | `src/ui/SerialUi.cpp` + `SerialDiag.cpp` | ✅ andaime de bancada (sai na Fase 4) |
| UI LVGL | `src/ui/Tela*.cpp` | ✅ 10 telas do design implementadas |
| Entrada (touch) | `src/input/Touch.cpp` | ✅ XPT2046 + `lv_indev`, calibração no NVS |
| Navegação e tema | `src/ui/Navegador.cpp`, `Tema.cpp` | ✅ pilha de telas, timeout, paleta derivada |
| Sessão (token/config/401) | `src/app/Sessao.cpp` | ✅ |
| Orquestrador antigo | `src/main.cpp.wifibak` | 📦 só falta reaproveitar o backoff (Fase 5) |

---

## 2. Design nativo 320×240

O designer entregou um arquivo **feito para este display**:
`Meu Dinheirinho App Design (4)/Cofrinho Dispositivo 320x240.dc.html`. Ele
substitui a adaptação que eu tinha derivado do arquivo de 4,3" — aquela seção
saiu daqui porque não vale mais.

O que o próprio arquivo declara: *"mesma identidade, porém com um foco por
tela: menos elementos decorativos, hierarquia mais curta e números ainda
maiores"*, texto mínimo de 13px em peso 800, alvos de toque ≥48px e botão
principal de 52–56px.

**Todos os valores abaixo foram MEDIDOS no arquivo do designer**, não
estimados — cores computadas, tamanhos de fonte e caixas lidos do DOM.

### Três famílias de tela

| Família | Fundo | Telas |
|---|---|---|
| Conteúdo | `#F4F6FB` claro, texto `#15223B` | menu, tarefa, meta, quiz, config, não pareado |
| Repouso | gradiente do tema escolhido | 01 |
| Comemoração | cor de ponta a ponta | tarefa feita (verde), meta atingida (âmbar→coral), quiz certo (azul→teal), mesada (verde) |

Isso inverteu a premissa da implementação anterior, em que **tudo** era azul
com texto branco.

### Paleta (medida)

`#2563EB` azul · `#0FA3A6` teal · `#FF9F1C` âmbar · `#EF8A00` âmbar escuro ·
`#FF6B57` coral · `#12A150` verde · `#E5484D` vermelho · `#15223B` tinta ·
`#6B7A90` tinta suave · `#E7EBF1` linha · `#EAF1FF` tile de ícone ·
`#E1E7F0` trilho · `#E5F6EC` fundo de badge verde · `#FFF3DE` fundo de alerta

### Tipografia

Escada gerada com `lv_font_conv` a partir da Nunito variável instanciada em
peso 900 (`fontTools`): **10, 13, 15, 18, 22, 30** em Latin-1 + travessão, e
**38, 46** só com dígitos e pontuação (relógio e saldo) — subconjunto que
derruba essas duas de ~65KB para ~7KB cada.

### Mascotes

Duas famílias, como o designer separou:
- **Repouso** (`porquinhos-repouso/`, 96×80): claros, de alto contraste sobre o
  gradiente colorido. Convertidos para `src/img/porquinho_repouso_*.c`.
- **Config** (`porquinhos/`, 84×70): coloridos, para a prévia e os seletores
  sobre fundo claro. São os que já estavam embarcados.

### Onde eu me afastei do design, e por quê

1. **Tela 04 (tarefa concluída)** — o design diz "Você ganhou +R$ 2,00 / Novo
   saldo: R$ 130,50". Seria mentira: `POST /device/tarefas/{id}/concluir` não
   credita nada. A tela comemora o aviso e diz o que vem *quando confirmarem*.
   Na tela 09 (mesada) o "novo saldo" ficou — ali é verdade, o depósito já
   está no ledger.
2. **Tela 10 (parear)** — o código de 6 dígitos do design **foi implementado**.
   A recusa anterior ("credencial fraca") valia para um código que fosse a
   credencial permanente; não é o caso. No modelo do RFC 8628 ele é um
   bilhete de resgate de 10 minutos, de uso único, que sozinho não busca
   token nenhum — quem busca é um segredo de 43 caracteres que só o cofrinho
   conhece. O QR do design não foi feito: ele seria lido pelo celular do
   responsável, o que exigiria deep link no app. Fica o mascote no lugar dele.
3. **"Pergunta 1 de 3"** virou "X de Y respondidas" — a pergunta é sorteada, e
   numerá-la sugeriria uma ordem que não existe.
4. **Sparkline removido do repouso** — o design 2,8" o eliminou. A série
   continua vindo do `/device/resumo`, só não é desenhada.
5. **Apelido somente leitura** na config — não há teclado em 320×240. Quem
   edita é o responsável, no app.

### Pendências de arte

- **Ícones**: o design usa cama, videogame, alvo, troféu, moeda. Estão como
  símbolos do LVGL (`OK`, `GPS`, `EDIT`, `REFRESH`) — funcionais, mas não são
  os do designer. Viram imagens embarcadas quando valer a pena.
- **Emoji das metas**: continua não exibido (fontes Latin-1).

---

## 3. Fases

### Fase 0 — Reunificar o build ✅

Nada de tela nova; é arrumar a fundação que já está escrita mas desligada.

- `build_src_filter` passa a incluir `storage/` e `ui/`
- Token resolvido pelo NVS (`DeviceStore`) com semeadura única a partir do
  `secrets.h` — como no `main.cpp.wifibak`
- `WifiManager` no lugar do `WiFi.begin` cru, **não-bloqueante** (não pode
  congelar o LVGL no boot) e com intervalo mínimo entre reconexões
- `GET /health` no boot, para separar "rede caiu" de "token inválido"
- Reação a 401: limpa o NVS e trava num estado visível, sem martelar a API

**Entregável:** a tela de repouso de hoje, com token em flash e reconexão.

### Fase 1 — Touch ✅ (revisada durante a Fase 4)

- Driver do XPT2046 escrito à mão (`src/input/Touch.cpp`), no **HSPI** — o
  TFT_eSPI ocupa o VSPI, que é seu default quando `USE_HSPI_PORT` não é
  definido, e as `build_flags` não definem
- Detecção de contato pelo pino **T_IRQ** (GPIO36), mediana de 7 amostras por
  eixo e descarte de leituras nos extremos da escala (ruído do painel)
- Calibração de **2 pontos** persistida no NVS (`DeviceStore::setCalibTouch`).
  Guarda as leituras **cruas**, não um fator já calculado: se a rotação do
  display mudar, só a fórmula muda e a calibração continua valendo
- **Calibração de 3 pontos.** Os dois primeiros (cantos opostos) dão escala e
  inversão; o terceiro, **fora da diagonal** (superior-direito), é o único que
  revela **eixos trocados** — o painel é nativamente retrato e o display roda
  pra paisagem, então o X do painel pode seguir o Y da tela. Com só dois
  alvos diagonais, painel trocado e normal produzem a MESMA reta, e o defeito
  aparece só no uso: toques espelhados na diagonal
- **Recalibrar:** segure o dedo na tela e ligue/resete a placa (janela de 600ms
  no boot). O firmware apaga a calibração e refaz os três toques
- Debounce: a 1ª leitura do contato é descartada (painel assentando) e a
  soltura exige ausências **seguidas** — o PENIRQ oscila durante o toque. O
  contador de pressão NÃO zera a cada leitura vazia: zerava, e com oscilação
  o toque não registrava nunca
- Leitura do ponteiro a 15ms (padrão do LVGL é 30ms), pra pegar toque curto
- `Touch::registrarLvgl()` pluga tudo como ponteiro do LVGL — a partir daqui
  qualquer widget responde a toque sozinho
- **Entregável:** o card de saldo da tela de repouso virou alvo de toque
  (força um refresh). É a semente da Fase 3: o mesmo gesto vai abrir o menu

### Fase 2 — Fechar a camada de dados ✅

- `getTarefas()`, `concluirTarefa()`, `getExtrato()` e `putConfig()` — os 10
  endpoints `/device/*` agora têm cliente
- `ApiClient::put()` (só existiam GET e POST)
- Structs `Tarefa` e `TransacaoDispositivo`, com os enums `TarefaStatus` e
  `TransacaoTipo` traduzidos na borda: quem consome a API não compara string
- `DeviceConfigUpdate` com um flag por campo — sem `std::optional` aqui, e
  "apelido vazio" precisa ser distinguível de "não mexi no apelido"
- `respondidas`/`total` no `QuizPergunta` e `explicacao` no `QuizResultado`
- **Correção:** o ArduinoJson converte JSON `null` para a string `"null"` (ele
  serializa o valor quando não é texto). Campos anuláveis do backend —
  `apelido`, `corTema`, `descricao` — apareceriam escritos "null" na tela.
  Um helper `lerString()` devolve `""` nesses casos, aplicado a todo o parse
- **Andaime:** `src/ui/SerialDiag.cpp` exercita tudo pelo Serial Monitor
  (`h` lista os comandos). É descartado na Fase 4

### Fase 3 — Shell de navegação ✅

Reestruturação: o `main.cpp` virou orquestrador (~95 linhas) e cada
responsabilidade ganhou módulo.

- **`Tela`** — contrato de uma tela. O Navegador cria a raiz LVGL e a destrói
  na saída, então nenhuma tela apaga os próprios widgets
- **`Navegador`** — pilha (não "trocar de tela": o design tem ida e volta,
  menu → tarefa → tarefa concluída → voltar). Timeout de 30s pelo
  `lv_disp_get_inactive_time()`, que o LVGL já mantém — sem instrumentar o Touch
- **`Tema`** — a paleta inteira derivada de UMA cor, a `corTema` do
  `/device/config`, com fallback para quando vier `null` (que é o estado real
  da criança de teste). Brilho por PWM no GPIO21, com piso de 15% — 0 apagaria
  a tela e pareceria defeito
- **`Sessao`** — token, config e a reação ao 401 num lugar só
- **`Display`** e **`Calibracao`** — TFT+LVGL e o fluxo dos dois toques,
  tirados do `main.cpp`
- **`Formato::reais()`** — uma única fonte de verdade para dinheiro
- **Telas:** repouso (01) extraída, menu (02) novo, e `TelaEmBreve` como
  placeholder de 03–11 para a navegação poder ser exercitada inteira

### Fase 4 — Telas de feature ✅

`Widgets` reúne as peças repetidas (título, cartão, botão, voltar) — com dez
telas, ajustar padding em dez lugares é como interfaces ficam tortas.

- **Tarefas (03):** o design mostra uma tarefa; a API devolve várias, então
  virou lista rolável com um "Já fiz!" por item. `CONCLUIDA` aparece como
  "aguardando aprovação", **sem botão** — apertar de novo não faria nada
- **Tarefa feita (04):** ver "Correções obrigatórias" abaixo
- **Metas (05) e meta atingida (06):** uma classe só, dois estados. O
  "quanto já guardei" é `min(saldo, alvo)` — não há pote por meta
- **Quiz (07/08):** enunciado e alternativas rolam juntos, então pergunta
  longa empurra as opções em vez de ser cortada. Alternativas **quebram
  linha**: truncar uma opção de resposta muda o sentido dela
- **Mesada (09):** não vem do menu — aparece sozinha quando a tela de repouso
  detecta no extrato um `DEPOSITO` mais recente que o último conhecido. É o
  mais perto de push que a arquitetura permite. No primeiro ciclo após o boot
  ele só registra a linha de base, senão todo boot recomemoraria mesada velha
- **Config (11):** mascote + cor, sem teclado. Cinco cores fixas

**Entregável: device funcional localmente.** ✅

#### Correções obrigatórias sobre o design

1. **Tela 04** dizia "Você ganhou +R$ 2,00 / Novo saldo: R$ 130,50". Seria
   mentira: `POST /device/tarefas/{id}/concluir` **não credita nada**. A tela
   passa a comemorar o aviso e dizer que a recompensa vem quando o
   responsável confirmar. Na tela 09 (mesada) o "novo saldo" é verdade — o
   depósito já está no ledger.
2. **Tela 08** só mostra "+R$" quando a API devolve `recompensada: true`.
   Acertar de novo uma pergunta já paga devolve `acertou: true` com
   `recompensada: false` (regra anti-farm); anunciar o valor ali seria
   dinheiro que não existe.
3. **"Pergunta X de Y"** virou "X de Y já respondidas": a pergunta é
   sorteada, e a numeração sugeriria uma ordem que não existe.

#### Armadilha do LVGL que custou caro

**Todo `lv_obj_create` nasce com `LV_OBJ_FLAG_CLICKABLE`** (`lv_obj.c:436`), e
`lv_chart`/`lv_bar` também. Só `lv_label`, `lv_img` e `lv_line` são inertes de
fábrica. O LVGL faz hit-test do filho mais profundo pra fora: um widget
decorativo clicável **captura o evento e o descarta em silêncio** se não tiver
handler — sem log, sem aviso, com cara de defeito de hardware.

Na tela de repouso o card de saldo (300×156, cobrindo y 64–220) engolia quase
todos os toques, porque o handler estava na raiz. Regra pro resto do projeto:
**todo `lv_obj`/`lv_chart`/`lv_bar` decorativo leva
`lv_obj_clear_flag(..., LV_OBJ_FLAG_CLICKABLE)`.**

#### Pendências conhecidas

- O campo `emoji` das metas **não é exibido**: as fontes embarcadas são
  Latin-1 e desenhariam um retângulo vazio. Precisa de fonte com emoji ou de
  sprites embarcados.
- **Tela 10** existe como `TelaPareamento` e é o destino de dois estados:
  cofrinho sem token (primeiro boot) e token rejeitado (401). É a única tela
  `fixa()` — o relógio de inatividade não a leva de volta ao repouso.
- O andaime `SerialDiag` continua no build — ainda é útil pra testar sem
  tocar na tela. Pode ser removido quando incomodar.

### Fase 5 — Robustez ✅

**`src/net/Rede.cpp` — chamadas de API sem congelar a tela.** O `HTTPClient`
bloqueia até a resposta chegar, e não há como bombear o LVGL de dentro de uma
chamada bloqueante numa thread só. A chamada passou a rodar numa task no
**núcleo 0** (o `loop()` do Arduino vive no 1), enquanto o núcleo 1 segue
desenhando e lendo o toque. As telas continuam escrevendo código síncrono —
muda só o envelope:

    ApiStatus st = Rede::executar("resumo", [&]{ return DeviceApi::getResumo(r); });

- **Backoff 2s/5s/15s** (o `BACKOFF_MS` que estava declarado e nunca usado),
  também com a tela viva. Só repete em `ErroRede`: 401/403/404 são definitivos
- **Reentrância recusada.** Enquanto se espera, o LVGL continua despachando
  eventos e um toque pode disparar outra chamada. A segunda é recusada como
  `ErroRede`, estado que todas as telas já sabem tratar
- **Navegação aborta o retry.** Durante o backoff o `Navegador::tick()` não
  roda, então tocar "Voltar" ficaria até 22s sem efeito. `Rede` consulta
  `Navegador::temPedidoPendente()` e para de insistir. A tentativa **em voo**
  não é interrompida — ela escreve em memória de quem chamou, e abortá-la
  deixaria a tela ser destruída com a escrita pendente

**Cache offline.** `TelaRepouso` guarda o último resumo confirmado. Os objetos
de tela são estáticos e sobrevivem à remontagem, então voltar do menu mostra o
saldo na hora (sem piscar "R$ --,--"), e queda de rede passa a exibir
"Sem conexão — último saldo conhecido" em vez de apagar o valor. O saldo de
cinco minutos atrás é mais útil pra criança do que um traço.

**Som** (`src/ui/Som.cpp`): sequências curtas e **não bloqueantes** — um
`delay()` pra segurar a nota recriaria o defeito que esta fase veio corrigir.
Volume vem do `/device/config` (quem define é o responsável, no app).
⚠️ **Não verificado em hardware:** o alto-falante do CYD é um conector JST e
muitas placas vêm sem ele. Sem alto-falante o código roda e não faz barulho.

### Fase 6 — Pré-produção (fora do "funcional localmente")

- **HTTPS + CA pinning** — exigido pela Seção 8 da arquitetura; hoje é HTTP puro
- ~~Provisionamento de Wi-Fi e token~~ ✅ **feito**. O token vem do pareamento
  por código (RFC 8628) e o Wi-Fi do portal de configuração: o cofrinho sobe um
  AP próprio e exibe um QR no formato `WIFI:T:WPA;...`, que a câmera do celular
  reconhece como "conectar-se a esta rede". O `secrets.h` virou só semente de
  bancada, usada uma vez e aposentada por uma marca no NVS.
  - Abre sozinho em três casos: sem rede gravada, credencial que não entra em
    20s, e rede conhecida fora do ar há 5 minutos (mudança de senha ou de casa).
    Queda curta de roteador **não** abre — seria transformar dez segundos de
    problema numa reconfiguração.
  - Com o portal no ar, a rede gravada continua sendo tentada em segundo plano:
    se ela voltar, o portal se fecha sozinho.
  - Provisionamento por BLE (celular nunca sai da rede de casa) fica como
    trabalho futuro, depois do deploy — mexe no rádio e na RAM de um dispositivo
    que hoje funciona.
- Se o app for mostrar bateria/versão do firmware: endpoint novo
  `POST /device/status` (não existe no backend)

---

## 4. Decisões já tomadas

- **Resolução:** 320×240 (CYD), com as adaptações da seção 2.
- **Pareamento:** por código, no modelo do RFC 8628. O cofrinho pede um código
  (`POST /device/pareamento`), exibe os 6 dígitos, e consulta de 3 em 3
  segundos (`GET /device/pareamento?codigoDispositivo=`) até o responsável
  digitar no app. O token nasce só nessa consulta — antes dela não existe nem
  em texto nem em hash. Trocar de criança não exige `erase_flash`: o token é
  substituído em runtime e a calibração do touch (outras chaves do NVS)
  nunca é tocada.
- **HTTPS:** o cofrinho fala com `api.goncalvescode.com.br` validando o
  certificado contra um pacote de 5 raízes (`include/ca_raizes.h`). Raiz e não
  folha porque a folha da Cloudflare dura 90 dias; cinco e não uma porque a
  Cloudflare troca de autoridade emissora sem avisar.
  - O `ApiClient` adia a chamada enquanto o relógio não foi acertado pelo NTP:
    o ESP32 acorda em 1970 e rejeitaria um certificado emitido em 2026 por
    "ainda não válido", com um erro que não aponta para o relógio.
  - **O watchdog da task ociosa do core 0 está desligado** (`disableCore0WDT()`
    em `Rede::begin`). Ele aborta o dispositivo se a task ociosa não rodar por
    5 segundos, e o core 0 aqui é dedicado a chamadas de rede bloqueantes com
    timeout de 15 — três vezes o limite. Qualquer requisição lenta reiniciava o
    cofrinho. Não esconde travamento: a tela é desenhada no core 1 e congelaria.
- **Dinheiro:** o firmware nunca decide nada — só exibe e envia intenção.
