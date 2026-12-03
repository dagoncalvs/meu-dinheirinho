# Endpoints faltantes no backend — Meu Dinheirinho (app do responsável)

> **Status: resolvido.** Este documento foi a lista de entrada; o contrato
> completo e atualizado agora vive em **`http://localhost:3000/docs`**
> (Swagger UI) e **`/docs.json`** (OpenAPI cru, importável no Postman/Insomnia
> ou para gerar clients tipados). Use este arquivo só como changelog de
> decisões — para o formato exato de cada request/response, confie no `/docs`.

Convenção de dinheiro: **inteiros em centavos** (`valorCentavos`,
`saldoCentavos`, etc.).

---

## ✅ Implementados nesta rodada

| Método | Rota | Nota |
|---|---|---|
| GET | `/auth/me` | — |
| PATCH | `/auth/senha` | Revoga todos os refresh tokens ao trocar a senha |
| PUT | `/criancas/{id}` | Inclui `corAvatar` (novo campo) |
| GET | `/criancas/{id}/tarefas` | — |
| PUT | `/tarefas/{id}` | Não afeta transações já creditadas (ledger imutável) |
| DELETE | `/tarefas/{id}` | Seguro mesmo pra tarefa já recompensada |
| GET | `/criancas/{id}/metas` | Retorna `percentualAtingido` — ver nota sobre `valorAtualCentavos` abaixo |
| PUT | `/metas/{id}` | Inclui `emoji` (novo campo) |
| DELETE | `/metas/{id}` | — |
| POST | `/metas/{id}/resgatar` | Gera `GASTO` no valor-alvo; recusa (409) se saldo insuficiente ou já resgatada |
| POST | `/criancas/{id}/gastos` | Recusa (409) se o valor for maior que o saldo |
| GET | `/dispositivos` | Lista todos os cofrinhos do responsável, com `status` online/offline |
| PUT | `/dispositivos/{id}` | `apelido`, `volume` (0-100), `brilho` (0-100) |
| GET | `/criancas/{id}/quiz` | Catálogo + preferência por criança + recompensa padrão |
| PATCH | `/quiz/perguntas/{id}` | Habilita/desabilita uma pergunta **por criança** (não é mais global) |
| PUT | `/criancas/{id}/quiz/recompensa-padrao` | Sobrescreve `recompensaCentavos` de todas as perguntas para aquela criança; envie `null` pra remover |

### Detalhes que mudaram em relação ao pedido original

- **`GET /criancas/{id}/metas`**: em vez de `valorAtualCentavos` por meta,
  devolve `percentualAtingido` (0-100). Motivo na seção "Não implementados"
  abaixo — resumindo, não existe um pote de dinheiro por meta, só um saldo
  único. Calcule "faltam R$X" no app com
  `valorAlvoCentavos - min(saldoCentavos, valorAlvoCentavos)`.
- **`POST /criancas/{id}/dispositivos`** agora também devolve `qrData`
  (mesmo valor de `token`, só pensado pra virar QR na tela de pareamento).
- **`GET /dispositivos`** não tem `bateria` nem `versao` (firmware) — ver
  seção abaixo.
- **`GET /criancas/{id}/quiz`** usa `enunciado`/`faixaEtariaMin`/`faixaEtariaMax`
  (não `texto`/`faixaEtaria`), pra ficar consistente com o resto do catálogo
  de quiz já exposto pelo dispositivo. Não tem `categoria` (não existe no
  schema; precisa de uma taxonomia definida antes de criar o campo).

---

## ⛔ Não implementados — motivo

| Item pedido | Por que não |
|---|---|
| `DELETE /criancas/{id}` | Cascata (`onDelete: Cascade`) apagaria **todo o ledger financeiro** da criança — viola a auditabilidade que é princípio inegociável da arquitetura. Alternativa: soft-delete (campo `arquivadoEm`), a implementar se topar. |
| `valorAtualCentavos` na `Meta` | Implicaria um "pote" de dinheiro por meta. A arquitetura usa **saldo único e global** — um valor desses seria inventado (o mesmo dinheiro "contaria" pra várias metas ao mesmo tempo). Use `percentualAtingido`, já exposto. |
| `POST /dispositivos/{id}/sincronizar` | Não existe canal de push pro ESP32 — ele só faz *polling*. Esse endpoint seria um no-op fingindo funcionar. |
| `bateria` e `versao` (firmware) em Dispositivo | Só o ESP32 sabe esses valores e não existe endpoint pro firmware reportá-los ainda. |
| Código de 6 dígitos no pareamento | Seria um segundo credencial de autenticação **bem mais fraco** que o token opaco atual, sem rate-limiting no projeto pra conter força bruta. Usem `qrData` (mesmo token, sem esse risco). |
| `POST /auth/esqueci-senha` | Precisa de provedor de e-mail (não configurado no projeto) e do endpoint de confirmação (que recebe o token do e-mail e define a nova senha), que nem estava na lista original. |

---

## Próximos passos sugeridos

1. Se quiser mesmo excluir crianças, decidir entre soft-delete (recomendado)
   ou aceitar a perda do histórico — e eu implemento.
2. Decidir provedor de e-mail (SES, SendGrid, etc.) para viabilizar
   "esqueci minha senha" com o endpoint de confirmação incluído.
3. Se "sincronizar agora" for importante, é decisão de arquitetura (MQTT,
   WebSocket, ou polling mais agressivo), não só um endpoint.
