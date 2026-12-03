# Controle do Quiz pelo responsável — guia para o app

Este arquivo é o guia de **produto e fluxo** para a tela onde o responsável
gerencia o quiz de educação financeira de cada filho. Para o contrato exato
de cada request/response (schemas, exemplos, códigos de erro completos),
sempre confira **`http://localhost:3000/docs`** (Swagger UI) ou
**`/docs.json`** — este `.md` não substitui isso, só organiza o fluxo.

Convenção de dinheiro: **inteiros em centavos** (`recompensaCentavos`,
`recompensaPadraoCentavos`, etc.).

---

## As três camadas de controle

O responsável controla o quiz em três níveis independentes, do mais amplo ao
mais específico:

1. **Interruptor geral** (`quizHabilitado`, por criança) — liga/desliga a
   feature inteira. Quando desligado, o dispositivo (ESP32) não recebe
   nenhuma pergunta e nenhuma resposta é aceita, mesmo que já tivesse uma
   pergunta em cache.
2. **Habilitar/desabilitar por pergunta** (por criança) — com o quiz geral
   ligado, cada pergunta do catálogo pode ser individualmente escondida
   daquela criança (ex.: uma pergunta que ficou repetitiva ou não fez
   sentido pra idade dela).
3. **Valor da recompensa** — cada pergunta tem seu próprio valor no catálogo
   global, mas o responsável pode definir um **valor padrão por criança**
   que sobrescreve o valor de todas as perguntas para aquele filho
   específico.

Essas três camadas não se excluem — dá pra combinar livremente. Ex.: quiz
ligado, pergunta X desabilitada só pra essa criança, valor padrão de R$0,30
por acerto em vez do valor de cada pergunta.

---

## Endpoints (todos autenticados como responsável, `Authorization: Bearer <accessToken>`)

### 1. Catálogo completo — `GET /criancas/{id}/quiz`

Tela principal de gestão do quiz. Retorna:

```json
{
  "quizHabilitado": true,
  "recompensaPadraoCentavos": null,
  "perguntas": [
    {
      "id": 1,
      "enunciado": "O que significa 'poupar' dinheiro?",
      "alternativas": ["Gastar tudo de uma vez", "Guardar uma parte para usar depois", "Dar todo o dinheiro para um amigo"],
      "correta": 1,
      "faixaEtariaMin": 6,
      "faixaEtariaMax": 10,
      "recompensaCentavos": 20,
      "habilitada": true
    }
  ]
}
```

Diferente do que o ESP32 recebe, aqui **a alternativa correta (`correta`) é
exposta** — o responsável é uma parte confiável, então dá pra mostrar isso
na UI (ex.: "resposta certa: Guardar uma parte para usar depois").

Use este endpoint pra montar tanto o topo da tela (interruptor geral +
recompensa padrão) quanto a lista de perguntas com seus toggles individuais.

### 2. Interruptor geral — `PUT /criancas/{id}/quiz/status`

```json
// request
{ "habilitado": false }

// response 200
{ "criancaId": 1, "quizHabilitado": false }
```

Sugestão de UI: um switch grande no topo da tela ("Quiz de educação
financeira: Ativado/Desativado"). Quando desligado, esconder ou desabilitar
visualmente a lista de perguntas abaixo (ela continua controlável, mas não
tem efeito prático até religar o interruptor geral).

**Efeito no dispositivo:** com o interruptor geral desligado,
`GET /device/quiz/proxima` e `POST /device/quiz/responder` (chamados pelo
ESP32, não pelo app) passam a responder **403** com
`{ "erro": "Quiz desabilitado para esta criança" }`. Isso é diferente do
**404** que o dispositivo recebe quando simplesmente não há nenhuma pergunta
cadastrada pra faixa etária da criança — então, se for exibir algum retorno
do dispositivo na UI (ex.: log de diagnóstico), os dois casos têm significado
diferente: 403 = "desligado de propósito", 404 = "sem conteúdo disponível".

### 3. Habilitar/desabilitar uma pergunta — `PATCH /quiz/perguntas/{id}`

`{id}` na URL é o **id da pergunta**, não da criança.

```json
// request
{ "criancaId": 1, "habilitada": false }

// response 200
{ "perguntaId": 3, "criancaId": 1, "habilitada": false }
```

Sugestão de UI: um toggle por linha na lista de perguntas do catálogo (item
1). Chame este endpoint a cada toggle individual — não precisa reenviar a
lista inteira.

### 4. Recompensa padrão por criança — `PUT /criancas/{id}/quiz/recompensa-padrao`

```json
// request — define um valor fixo pra todo acerto dessa criança
{ "recompensaPadraoCentavos": 30 }

// request — remove o override, volta a usar o valor de cada pergunta
{ "recompensaPadraoCentavos": null }

// response 200
{ "criancaId": 1, "recompensaPadraoCentavos": 30 }
```

Sugestão de UI: um campo numérico opcional ("Valor padrão por acerto"), com
um texto explicando que, se preenchido, vale pra toda pergunta dessa criança
— e um botão/ação pra "usar valor de cada pergunta" (que é o `null`).

---

## Erros comuns

| Código | Quando acontece |
|---|---|
| 401 | Token de responsável ausente/inválido/expirado |
| 404 | A criança (ou a pergunta, no caso do PATCH) não existe **ou não pertence ao responsável autenticado** — os dois casos retornam o mesmo 404, de propósito, pra não revelar a um responsável que existe uma criança de outra família com aquele id |

---

## Fora de escopo por agora

Não existe (e não foi pedido) um endpoint pra o responsável **criar** novas
perguntas de quiz — o catálogo (`PerguntaQuiz`) hoje é populado só via seed
no backend. Se isso for necessário no futuro, é uma frente nova
(CRUD de perguntas), não coberta aqui.
