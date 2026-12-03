# Endpoints faltantes no device — análise por tela (design do Cofrinho)

Levantamento rigoroso do que **falta na API para o device (ESP32)** cobrir o design.
Regra: o cofrinho só autentica com **token de dispositivo** (`Authorization: Bearer`),
então só pode usar rotas `/device/*`. Tudo que hoje é `/criancas/*`, `/tarefas/*`,
`/dispositivos/*` é **responsável (JWT)** e o device **não** alcança.

## Endpoints `/device/*` que existem hoje
- `GET /device/saldo` → `{ criancaId, saldoCentavos }`
- `GET /device/metas` → `[{ id, descricao, valorAlvoCentavos, emoji, percentualAtingido, atingidoEm, resgatadoEm }]`
- `GET /device/quiz/proxima` → `{ id, enunciado, alternativas[], recompensaCentavos }`
- `POST /device/quiz/responder` → `{ acertou, recompensada, transacao? }`

## Mapa tela → dado → status

| Tela | Dado que o design mostra | Status no device |
|---|---|---|
| 00 Repouso | saldo | ✅ `/device/saldo` |
| 00 Repouso | nome ("Olá, {nome}") | ❌ **falta perfil** |
| 00 Repouso | relógio/data | 🕒 NTP (firmware, não é endpoint) |
| 00 Repouso | badge "+R$ na semana" | ❌ **falta extrato/resumo** |
| 00 Repouso | sparkline (evolução do saldo) | ❌ **falta histórico** |
| 00 Repouso | mascote/porquinho + cor | ❌ **falta config/preferências** |
| 01 Menu | saldo / inicial+nome | ✅ saldo · ❌ nome |
| 01 Menu | "N selos" (conquistas) | ⚠️ derivável de metas atingidas (ou definir) |
| 01 Menu | "N tarefas novas" | ❌ **falta tarefas no device** |
| 01 Menu | metas "%" | ✅ `/device/metas` (+ saldo) |
| 02 Tarefa | lista/nome/valor/ícone da tarefa | ❌ **falta `GET /device/tarefas`** |
| 02 Tarefa | botão "Já fiz!" (concluir+creditar) | ❌ **falta `POST /device/tarefas/{id}/concluir`** |
| 03 Tarefa OK | recompensa +R$ / novo saldo / nome | ❌ depende do concluir · ✅ saldo · ❌ nome |
| 04 Meta | nome/atual/alvo/%/falta/emoji | ✅ `/device/metas` + `/device/saldo` |
| 05 Meta atingida | meta/alvo/"Parabéns {nome}" | ✅ metas (atingidoEm) · ❌ nome |
| 06 Quiz | enunciado/alternativas/recompensa | ✅ `/device/quiz/proxima` |
| 06 Quiz | "Pergunta X de Y" | ⚠️ opcional — endpoint não dá posição/total |
| 07 Quiz OK | acertou/recompensada/+R$ | ✅ `/device/quiz/responder` |
| 07 Quiz OK | mensagem/explicação | ⚠️ opcional — não há campo de explicação |
| 08 Mesada | "Mesada recebida +R$ X" / novo saldo | ❌ **falta extrato/eventos** · ✅ saldo |
| 09 Parear | QR/código no device | ❌ **falta fluxo de pareamento pelo device (decisão)** |
| 10 Config | apelido / porquinho / cor / salvar | ❌ **falta `GET`+`PUT /device/config`** |

---

## Endpoints a criar (prioridade)

### 🔴 P1 — desbloqueiam telas inteiras

**1. Perfil/preferências do device**
- `GET /device/config` → `{ nome, apelido, porquinhoId, corTema, volume?, brilho? }`
  - Powers: saudação "Olá, {nome}" (00/01/03/05), mascote+cor (00/10), tela Config.
- `PUT /device/config` body `{ apelido?, porquinhoId?, corTema? }` → salva as preferências
  - Powers: botão "Salvar" da tela Config (10).
- **Banco:** expor `nome` da criança ao device; novos campos `porquinhoId` (avatar) e `corTema`.
- Obs: hoje `PUT /dispositivos/{id}` (JWT) salva apelido/volume/brilho — falta a versão **device** e os campos de avatar/cor.

**2. Tarefas no device (feature inteira sem suporte hoje)**
- `GET /device/tarefas` → `[{ id, descricao, valorCentavos, status }]` (pendentes/hoje)
  - Powers: contador "N novas" (menu 01) + tela Tarefa (02).
- `POST /device/tarefas/{id}/concluir` body `{ idempotencyKey }` → `{ recompensada, valorCentavos, transacao? }`
  - Powers: botão "Já fiz!" (02) + tela Tarefa concluída (03).
  - **Idempotência obrigatória** (mesma regra do quiz): rede instável → reenvio não pode creditar 2×.
  - Já existe `PATCH /tarefas/{id}/concluir` (JWT); falta a versão **device** com idempotência.

**3. Extrato/resumo do device**
- `GET /device/extrato?limite=N` → `[{ tipo, valorCentavos, descricao, criadoEm }]` (mais recentes)
  - Powers: "Mesada recebida +R$ X" (08).
- (Ideal) `GET /device/resumo` → `{ saldoCentavos, deltaSemanaCentavos, serie:[{data, saldoCentavos}] }`
  - Powers: badge "+R$ na semana" (00/01) e o **sparkline** (00) — já mastigado, o ESP32 não processa histórico.
- Já existe `GET /criancas/{id}/extrato` (JWT); falta a versão **device**.

### 🟡 P2 — decisão de produto

**4. Pareamento pelo device (tela 09) — precisa de DECISÃO**
- Modelo atual: o **responsável** cria em `POST /criancas/{id}/dispositivos` (JWT) e o token é transferido pro device. Aí a tela "Parear" do device (mostrar QR/código) **não se aplica**.
- Se quiser a tela do design (device mostra código, responsável confirma no app), é um fluxo novo:
  - `POST /device/pairing/iniciar` (público, sem token) → `{ pairingId, codigo, qrData }`
  - `GET /device/pairing/status?pairingId=…` → `{ status, token? }` (device faz polling)
  - + rota no app pro responsável **reivindicar** o código e vincular à criança.
- **Decisão:** manter o modelo atual e descartar a tela Parear, OU construir esse fluxo.

### 🟢 P3 — opcionais (melhoram fidelidade, não bloqueiam)

**5.** `GET /device/quiz/proxima`: incluir `indice`/`total` → habilita "Pergunta X de Y" (06). Senão a UI omite.
**6.** Quiz: campo `explicacao` na resposta → habilita a mensagem da tela de acerto (07).
**7.** "Selos" (menu 01): definir o conceito. Por ora dá pra **derivar** de `/device/metas` (contar `atingidoEm != null`); se for feature própria, precisa de endpoint.

---

## Já 100% coberto (não precisa mexer)
- Saldo (00/01/03/08) · Metas progresso e atingida (04/05) · Quiz pergunta e resposta (06/07).

## Não é endpoint (resolvo no firmware)
- Relógio/data → NTP · Ícone da meta → via campo `emoji` já existente (questão de fonte/imagem).
