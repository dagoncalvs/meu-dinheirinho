# Guia de desenvolvimento do firmware ESP32 — Meu Dinheirinho

Este documento cobre tudo que o firmware do dispositivo (ESP32 + display,
conforme `arquitetura-backend.md`) precisa implementar para se integrar com
a API. Para o contrato JSON exato (schemas, todos os campos), sempre confira
**`/docs`** (Swagger UI) ou **`/docs.json`** — este arquivo é o guia de
integração, não substitui isso.

Convenção de dinheiro: **todo valor em centavos**, inteiro (ex.: `1550` =
R$ 15,50). A conversão pra exibir no display é responsabilidade do firmware —
a API nunca formata valores em reais.

---

## 1. Papel do ESP32 no ecossistema

Princípio central da arquitetura (Seção 1 do `arquitetura-backend.md`):
**o dispositivo é território não confiável.** O firmware não decide nada
sobre dinheiro — ele só:

1. **Exibe** dados que a API manda (saldo, metas, perguntas de quiz).
2. **Envia intenções** ("a criança escolheu a alternativa X") — quem decide
   se está certo, quem credita a recompensa e por quanto é sempre a API.

Isso significa: nenhuma lógica de saldo, validação de resposta de quiz ou
cálculo de recompensa deve existir no firmware. Se um dia o firmware for
comprometido/clonado, o pior que ele consegue fazer é gastar a cota de
requisições do próprio token — nunca fabricar dinheiro.

### Módulos de hardware (Seção 4.2) e o endpoint que cada um usa

| Módulo | Função | Endpoint(s) |
|---|---|---|
| Consulta (Interface de Saldo) | Mostra saldo atualizado no display, sinaliza aporte com LED/buzzer | `GET /device/saldo` |
| Gamificação (Mini-games) | Quiz de educação financeira | `GET /device/quiz/proxima`, `POST /device/quiz/responder` |
| Jornada e Conquistas | Barra de progresso das metas | `GET /device/metas` |
| Tarefas | Lista de tarefas e "avisar que fez" (sem creditar — ver Seção 4) | `GET /device/tarefas`, `POST /device/tarefas/{id}/concluir` |
| Tela de repouso (saldo + histórico) | Badge de variação semanal e sparkline | `GET /device/resumo` |
| Extrato/eventos recentes | Últimas movimentações (ex.: "mesada recebida") | `GET /device/extrato` |
| Configuração | Apelido do cofrinho, mascote, cor do tema | `GET`/`PUT /device/config` |

---

## 2. Conexão de rede

- **Wi-Fi**: o ESP32 precisa estar na mesma rede do servidor (em dev, a rede
  doméstica/local; em produção, internet pública apontando pro domínio real).
- **Base URL em desenvolvimento**: `http://<IP-da-máquina-rodando-a-API>:3000`
  (ex.: `http://192.168.0.143:3000` — descubra com `ipconfig getifaddr en0`
  no Mac que roda a API). O servidor já escuta em `0.0.0.0`, então qualquer
  dispositivo na mesma rede alcança.
- **`GET /health`**: endpoint público, sem token, sem corpo — use pra
  validar só a conectividade de rede antes de testar autenticação. Resposta:
  `200 {"status":"ok"}`.

### ⚠️ HTTPS — pendência antes de produção

O `arquitetura-backend.md` (Seção 8) exige **HTTPS/TLS obrigatório entre
ESP32 e API, com CA raiz fixada no firmware** (certificate pinning). Hoje,
em desenvolvimento local, o servidor roda em **HTTP puro** (sem TLS) — é
assim que testamos até agora, mas **não é o estado final**. Antes de ir pra
produção (ou mesmo pra testar fora da rede local), é preciso:

1. Colocar a API atrás de um serviço com TLS (ex.: nuvem com certificado
   gerenciado, ou um proxy reverso com Let's Encrypt).
2. Embarcar a CA raiz correspondente no firmware (`WiFiClientSecure` +
   `setCACert(...)`, se for Arduino-core, ou equivalente em ESP-IDF puro).

Se o firmware for testado só na rede local por enquanto, HTTP simples é
aceitável — só não deve ir pra campo (criança de verdade usando) sem TLS.

---

## 3. Credenciais: o token de dispositivo

O ESP32 **nunca faz login como usuário** — ele usa um token opaco, obtido
uma única vez no pareamento (feito pelo responsável, no app, não pelo
firmware). Detalhes:

- **Como obter**: o responsável autenticado chama
  `POST /criancas/{id}/dispositivos` (ver `README.md` / conversa anterior
  pra exemplo de curl). A resposta traz `{ "token": "...", "qrData": "..." }`.
  **Esse texto puro só aparece nessa resposta** — a API guarda só o hash
  (SHA-256) dele, então não tem como recuperar depois. Se perder, é preciso
  desparear (`DELETE /dispositivos/{id}`) e parear de novo.
- **Como o firmware recebe esse token**: isso é uma decisão de
  provisionamento que ainda precisa ser implementada no firmware. Opções
  comuns, da mais simples (prototipagem) à mais robusta (produção):
  1. **Hardcode/flash manual** — cole o token direto no código durante o
     desenvolvimento (ok pra prototipagem, nunca pra produção real).
  2. **Portal de configuração via BLE ou AP Wi-Fi** — no primeiro boot, o
     ESP32 sobe um access point próprio ou um serviço BLE, o app se conecta
     e envia o token (e as credenciais de Wi-Fi) por ali.
  3. **QR Code** — o app mostra o `qrData` retornado no pareamento; o ESP32
     (se tiver câmera, o que não é o caso do hardware descrito aqui) ou um
     companion device leria. Como este projeto não tem câmera no ESP32, essa
     opção só faz sentido se o **app** ler o QR e transferir o token por
     Wi-Fi/BLE — o QR em si é só uma forma de exibir/transportar o mesmo
     token, não um mecanismo de transferência.
  4. **Digitação manual no display** — mostra o token/código na tela do app
     e a pessoa digita no dispositivo via os botões físicos (mais tedioso,
     mas zero dependência extra).
- **Onde armazenar no firmware**: **NVS** (Non-Volatile Storage do ESP32) —
  nunca em código-fonte versionado, nunca em texto plano em um arquivo que
  vá pro Git. Bibliotecas: `Preferences.h` (Arduino-core) ou `nvs_flash`
  (ESP-IDF).
- **Expiração**: o token de dispositivo **não expira** — ele é válido até
  ser revogado (`DELETE /dispositivos/{id}`, feito pelo responsável no app).
  Diferente do token do responsável (JWT de 20 min + refresh), o ESP32 não
  precisa de nenhuma lógica de renovação.
- **Uso em toda requisição**: header
  `Authorization: Bearer <token>` — sempre, em toda chamada aos endpoints
  `/device/*`. A API resolve a criança a partir do token; o firmware nunca
  envia um `criancaId` em lugar nenhum.

---

## 4. Endpoints consumidos pelo ESP32

Todos abaixo exigem o header `Authorization: Bearer <token-do-dispositivo>`.

### `GET /device/saldo`

Sem parâmetros. Resposta:
```json
{ "criancaId": 1, "saldoCentavos": 4175 }
```
Use pra atualizar o display do "cofrinho digital". Sugestão: pollar a cada
alguns minutos, ou sempre que o usuário acordar o display (botão pressionado).

### `GET /device/metas`

Sem parâmetros. Resposta (array, pode ser vazio):
```json
[
  {
    "id": 2,
    "descricao": "Livro de aventura",
    "valorAlvoCentavos": 1000,
    "emoji": "📚",
    "percentualAtingido": 100,
    "atingidoEm": "2026-07-07T15:26:12.754Z",
    "resgatadoEm": "2026-07-07T15:26:12.754Z"
  }
]
```
`percentualAtingido` (0–100) já vem calculado — é o saldo atual dividido
pelo valor-alvo daquela meta (não existe um "pote" por meta, é um saldo
único; ver Seção 2.2 do `arquitetura-backend.md`). Use direto numa barra de
progresso, sem recalcular nada no firmware.

### `GET /device/quiz/proxima`

Sem parâmetros. Resposta (200):
```json
{
  "id": 3,
  "enunciado": "O que é uma meta financeira?",
  "alternativas": ["Um objetivo de economia...", "Um tipo de brinquedo", "Um jogo de tabuleiro"],
  "recompensaCentavos": 25,
  "respondidas": 2,
  "total": 13
}
```
A alternativa correta **nunca** vem nessa resposta — o firmware só exibe o
enunciado e as alternativas, e espera o usuário escolher um índice (0-based).

`respondidas`/`total` servem pra mostrar algo como "Pergunta 3 de 13" na
tela — mas atenção: **a pergunta sorteada é sempre aleatória**, não existe
uma sequência fixa de quiz. `respondidas` é quantas perguntas elegíveis
distintas essa criança já tentou pelo menos uma vez (acertando ou errando),
`total` é quantas perguntas elegíveis existem no momento (filtradas por
faixa etária e pelo que o responsável habilitou). É "progresso no
catálogo", não posição numa lista ordenada.

Erros possíveis:
- **403** `{ "erro": "Quiz desabilitado para esta criança" }` — o
  responsável desligou o quiz inteiro pra essa criança (interruptor geral,
  ver `QUIZ_CONTROLE_APP.md`). Trate escondendo a tela de quiz, sem tentar
  de novo imediatamente (repolle daqui a um tempo, não em loop).
- **404** `{ "erro": "Nenhuma pergunta disponível para esta faixa etária" }`
  — não há pergunta cadastrada/habilitada pra essa criança no momento.
  Mostre algo como "sem perguntas disponíveis agora".

### `POST /device/quiz/responder`

Corpo:
```json
{
  "perguntaId": 3,
  "alternativaEscolhida": 1,
  "idempotencyKey": "esp32-<algo único por tentativa>"
}
```

Resposta (200):
```json
{
  "acertou": true,
  "recompensada": true,
  "transacao": { "...": "..." },
  "explicacao": "R$ 10 - R$ 4 = R$ 6. Sempre que gastamos, subtraímos do que tínhamos."
}
```
(`transacao` só vem quando `recompensada: true`. `explicacao` pode vir
`null` — nem toda pergunta tem uma cadastrada; se vier `null`, simplesmente
não mostre nada nessa área da tela. Vem preenchida tanto quando acerta
quanto quando erra — é pedagógico, não é prêmio por acertar.)

Erros: mesmos 403/404 do endpoint anterior (quiz desligado / pergunta não
encontrada).

**`idempotencyKey` é o campo mais importante desse endpoint.** A rede
doméstica é instável — se o ESP32 enviar a resposta e não receber o retorno
(timeout), ele **vai reenviar**. Regra de ouro:

- Gere a chave **uma vez**, no momento em que o usuário confirma a resposta
  (ex.: `String(deviceId) + "-" + String(perguntaId) + "-" + String(millis())`,
  ou um UUID via `esp_random()`).
- **Reutilize a mesma chave em qualquer reenvio automático daquela mesma
  tentativa** (por timeout/erro de rede). Nunca gere uma chave nova para
  "tentar de novo" a mesma resposta — isso anula a proteção e, na pior
  hipótese, é tratado como tentativa de burlar a regra anti-farm (a
  pergunta só paga uma vez por criança, não importa quantas chaves
  diferentes cheguem).
- Só gere uma chave **nova** quando for uma resposta genuinamente nova (o
  usuário escolheu responder de novo, outra pergunta ou depois de ver o
  resultado da anterior).

### `GET /device/config`

Sem parâmetros. Resposta:
```json
{
  "nome": "Lua",
  "apelido": "Cofrinho da Lua",
  "porquinhoId": 3,
  "corTema": "#FF5733",
  "volume": 50,
  "brilho": 50
}
```
`nome` vem da criança (só leitura). `volume`/`brilho` também são só leitura
por este endpoint — quem define esses dois é o responsável, pelo app
(`PUT /dispositivos/{id}`); o firmware só lê e aplica no próprio hardware
(buzzer/LED), nunca escreve.

### `PUT /device/config`

Corpo (todos os campos opcionais — envie só o que mudou):
```json
{ "apelido": "Cofrinho da Lua", "porquinhoId": 3, "corTema": "#FF5733" }
```
Resposta: mesmo formato do `GET`. **Não envie `nome`** — é ignorado; a
criança não troca o próprio nome pelo device (Seção 5.2 do
`arquitetura-backend.md`, escopo mínimo do token de dispositivo).
`porquinhoId` é só um número — o mapeamento pra qual mascote/imagem cada id
representa é decisão do firmware (assets embarcados), a API só guarda o
número.

### `GET /device/tarefas`

Sem parâmetros. Resposta (array, pode ser vazio):
```json
[
  { "id": 4, "criancaId": 1, "descricao": "Guardar os brinquedos", "valorCentavos": 80, "status": "PENDENTE", "criadoEm": "...", "concluidoEm": null }
]
```
Traz tarefas em dois estados possíveis:
- `PENDENTE` — ainda não feita. Mostre o botão "Já fiz!".
- `CONCLUIDA` — a própria criança já avisou que fez (ver endpoint abaixo),
  está esperando o responsável aprovar no app. Mostre algo como "aguardando
  aprovação", sem botão de ação.

Assim que o responsável aprova (`PATCH /tarefas/{id}/concluir`, no app),
a tarefa vira `RECOMPENSADA` e **some** dessa lista.

### `POST /device/tarefas/{id}/concluir`

Sem corpo. Resposta: a tarefa atualizada (mesmo formato do `GET` acima).

**Importante: este endpoint não credita nenhuma recompensa.** Ele só move a
tarefa de `PENDENTE` para `CONCLUIDA` — um "aviso" de que a criança fez.
Quem credita o dinheiro é sempre o responsável, confirmando pelo próprio
app que a tarefa foi feita de verdade antes de liberar a recompensa (mesmo
princípio da Seção 1: nenhuma decisão sobre dinheiro sem checagem
confiável). Por isso, ao contrário do quiz, **não precisa de
`idempotencyKey`** aqui — chamar de novo uma tarefa que já está `CONCLUIDA`
(ou já `RECOMPENSADA`) simplesmente devolve o estado atual, sem nenhum
efeito colateral. Pode reenviar à vontade em caso de dúvida sobre timeout.

### `GET /device/extrato`

Parâmetro de query opcional: `limite` (1–100, padrão 20). Resposta (mais
recentes primeiro):
```json
[
  { "tipo": "RECOMPENSA_TAREFA", "valorCentavos": 80, "descricao": "Guardar os brinquedos", "criadoEm": "..." },
  { "tipo": "DEPOSITO", "valorCentavos": 5000, "descricao": "Mesada de julho", "criadoEm": "..." }
]
```
Versão enxuta do extrato — sem os campos internos (`idempotencyKey`,
`origemTipo`, `origemId`) que só interessam ao back-end. Útil pra mostrar
"Mesada recebida +R$ 50,00" na tela quando `tipo` for `DEPOSITO`.

### `GET /device/resumo`

Sem parâmetros. Resposta:
```json
{
  "saldoCentavos": 4754,
  "deltaSemanaCentavos": 80,
  "serie": [
    { "data": "2026-07-24", "saldoCentavos": 4674 },
    { "data": "2026-07-25", "saldoCentavos": 4674 },
    { "data": "2026-07-30", "saldoCentavos": 4754 }
  ]
}
```
`serie` traz sempre 7 pontos (um por dia, últimos 7 dias), já com o saldo
acumulado calculado — o firmware não precisa somar histórico nenhum, só
plotar os pontos direto num sparkline. `deltaSemanaCentavos` é a variação
total nesses 7 dias (pode ser negativo).

---

## 5. Tratamento de erros (todos os endpoints `/device/*`)

| Status | Significado | O que o firmware deve fazer |
|---|---|---|
| 401 | Token ausente, inválido ou **revogado** (responsável despareou o dispositivo) | Parar de tentar sozinho — precisa de um novo pareamento. Sinalizar erro visível (LED vermelho fixo, por exemplo) e não reenviar em loop. |
| 403 | Ação bloqueada por regra de negócio (hoje, só quiz desligado) | Ver seção 4 — esconder a funcionalidade específica, não é erro de conexão. |
| 404 | Recurso não encontrado (sem pergunta disponível, por ex.) | Tratar como "sem conteúdo agora", tentar de novo mais tarde. |
| 5xx / timeout / sem resposta | Falha de rede ou da API | Retry com backoff (ex.: 2s, 5s, 15s — não martelar). Para `responder`, **manter a mesma `idempotencyKey`** entre tentativas. |

---

## 6. Cadência de polling sugerida

Não existe push do servidor pro dispositivo (Seção 7.2 — o ESP32 só faz
polling, não há WebSocket/MQTT nesta arquitetura). Sugestão de cadência,
pra não sobrecarregar a API nem a rede doméstica:

- `GET /device/saldo`: a cada 2–5 minutos, e sempre que o display "acordar"
  (botão físico pressionado).
- `GET /device/metas`: junto com o saldo, ou quando o usuário navegar pra
  tela de metas.
- `GET /device/resumo`: junto com o saldo, na tela de repouso (é a mesma
  cadência — não precisa pollar mais rápido que isso, o delta é semanal).
- `GET /device/tarefas`: quando o usuário entrar na tela de tarefas, e
  opcionalmente em background a cada alguns minutos só pra atualizar o
  contador de "N novas" no menu.
- `GET /device/extrato`: só quando o usuário entrar na tela que mostra o
  extrato/eventos recentes.
- `GET /device/quiz/proxima`: só quando o usuário entrar na tela de
  mini-games (não precisa pollar em background).
- `GET /device/config`: uma vez no boot, e de novo só se o usuário entrar na
  tela de configuração (não muda sozinho, não precisa pollar).

---

## 7. O que ainda **não existe** no lado do dispositivo (não implemente contando com isso)

- **Push/"sincronizar agora"**: não há canal para o servidor avisar o
  dispositivo de nada — o firmware sempre puxa a informação.
- **Endpoint pro firmware reportar bateria/versão**: os campos existem só
  no lado do app (`GET /dispositivos`, visão do responsável) mas nada os
  preenche ainda — se isso for necessário, é um endpoint novo
  (`POST /device/status` ou similar) a ser desenhado.
- **Pareamento iniciado pelo device**: decidimos manter o modelo atual —
  o responsável pareia pelo app (`POST /criancas/{id}/dispositivos`) e o
  token é transferido pro device por fora (ver Seção 3). Não existe (e não
  está planejado por ora) um fluxo onde o próprio device gera um código/QR
  de pareamento — isso exigiria um endpoint público sem autenticação, com
  superfície de segurança própria (expiração curta, uso único, rate limit).
- **`GET`/`PUT /device/config` não expõe `volume`/`brilho` como editáveis**
  — só leitura (quem define é o responsável, via app). Se um dia o device
  precisar ajustar isso sozinho, é uma mudança pequena no mesmo endpoint.

Se algum desses for necessário pra próxima fase, aviso — são mudanças
pequenas e seguem o mesmo padrão dos demais endpoints `/device/*`.
