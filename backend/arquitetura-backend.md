# Backend — Ecossistema de Educação Financeira Infantil

Documento de arquitetura e decisões técnicas da API back-end do TCC.
Serve como fonte única de verdade para o desenvolvimento e como referência
para o firmware do ESP32 e o app Flutter.

**Stack:** Node.js + Express + Prisma (ORM) + MySQL 8
**Autor:** Dã Petronilho Gonçalves
**Orientador:** Ilo Amy Saldanha Rivero

---

## 1. Visão geral

A API é o componente central do ecossistema: tanto o dispositivo IoT (ESP32 +
display DWIN) quanto o app mobile (Flutter) dependem dela. Ela concentra:

- Toda a **lógica de negócio** (créditos de recompensa, regras anti-fraude, validações).
- A **fonte única do saldo** de cada criança.
- A **autenticação** de dois domínios distintos: responsáveis (app) e dispositivos (ESP32).

Princípio norteador: **o dispositivo é território não confiável.** Nenhuma regra
que envolva dinheiro ou concessão de recompensa pode viver no firmware. O ESP32
apenas envia intenções ("a criança acertou o quiz X") e a API decide o que fazer.

---

## 2. Princípios de arquitetura (inegociáveis)

Estas quatro decisões definem se a API será sólida ou uma fonte de bugs. Elas
devem ser respeitadas em todo o código.

### 2.1. Dinheiro é sempre inteiro em centavos — nunca `FLOAT`

Ponto flutuante (`FLOAT`/`DOUBLE`) **não** representa valores decimais com exatidão.
Você veria R$ 9,99 virar R$ 9,98999. Todo valor monetário é armazenado como
**inteiro de centavos** (`Int`), o padrão em sistemas financeiros:

- R$ 42,00 → `4200`
- R$ 0,50 → `50`

A conversão para reais acontece **apenas na camada de apresentação** (app/display),
nunca no banco ou na lógica. Uma função utilitária centraliza isso:

```
centavosParaReais(4200)  → "42,00"
reaisParaCentavos("42,00") → 4200
```

### 2.2. Saldo NÃO é um campo — é a soma das transações

**Esta é a decisão mais importante do modelo de dados.**

Não existe uma coluna `saldo` mutável na tabela da criança. O saldo é sempre
**derivado** somando todas as transações daquela criança:

```sql
SELECT COALESCE(SUM(valor_centavos), 0) AS saldo
FROM transacao
WHERE crianca_id = ?;
```

Motivos:

1. **Auditabilidade** — cada centavo tem uma origem rastreável. Na defesa, você
   consegue explicar exatamente como o saldo chegou naquele valor. Isso é rigor
   de engenharia que a banca valoriza.
2. **Zero condição de corrida** — o app do responsável pode creditar uma tarefa
   no mesmo instante em que o quiz no dispositivo credita uma recompensa. Se
   `saldo` fosse um campo mutável, duas escritas simultâneas se sobrescreveriam
   e o valor ficaria errado. Somando transações imutáveis, isso não acontece.
3. **Histórico gratuito** — o extrato da criança já existe por construção.

**Convenção de sinal:** o campo `valor_centavos` é **positivo para entradas**
(depósito, recompensa) e **negativo para saídas** (gasto). Assim
`SUM(valor_centavos)` = saldo diretamente. A camada de serviço é responsável por
aplicar o sinal correto conforme o tipo — nunca confie no cliente para isso.

> **Otimização futura (opcional):** se o volume de transações crescer muito, dá
> para materializar o saldo em cache e recalcular sob demanda. Para o escopo do
> TCC, somar direto é suficiente e mais simples. Documente como trabalho futuro.

### 2.3. Autenticação tem dois domínios separados

O responsável e o dispositivo **não** compartilham o mesmo tipo de identidade.
Ver Seção 5 para o detalhamento. Resumo:

- **Responsável (app Flutter):** JWT de acesso curto + refresh token.
- **Dispositivo (ESP32):** token de dispositivo opaco, de escopo mínimo e revogável.

### 2.4. Crédito de recompensa precisa ser idempotente

O ESP32 vive numa rede doméstica instável. Se ele enviar "acertei o quiz" e a
resposta se perder por timeout, ele **vai reenviar**. Sem idempotência, você
credita a recompensa duas vezes.

Solução: toda operação de crédito carrega uma **chave de idempotência** única.
Se a mesma chave chegar de novo, a API reconhece a operação como já processada e
responde com sucesso **sem creditar de novo**. Ver Seção 6.3.

---

## 3. Modelo de dados

### 3.1. Entidades

| Entidade         | Papel                                                        |
|------------------|--------------------------------------------------------------|
| `Responsavel`    | Pai/mãe/tutor. Faz login pelo app.                           |
| `Crianca`        | Criança de 6–10 anos, vinculada a um responsável.            |
| `Dispositivo`    | Um ESP32 pareado a uma criança.                              |
| `Tarefa`         | Tarefa doméstica com recompensa, criada pelo responsável.    |
| `Meta`           | Objetivo de poupança de longo prazo da criança.              |
| `Transacao`      | Registro imutável no ledger. Fonte do saldo.                 |
| `PerguntaQuiz`   | Pergunta de educação financeira para os mini-games.          |
| `TentativaQuiz`  | Cada tentativa de resposta de uma criança (para analytics).  |
| `RefreshToken`   | Token de renovação de sessão do responsável.                 |

### 3.2. Relacionamentos

- Um `Responsavel` tem muitas `Crianca`.
- Uma `Crianca` tem muitos `Dispositivo`, `Tarefa`, `Meta`, `Transacao`, `TentativaQuiz`.
- Uma `Transacao` referencia (opcionalmente) sua origem via `origem_tipo` + `origem_id`.
- Uma `TentativaQuiz` liga uma `Crianca` a uma `PerguntaQuiz`.

---

## 4. Schema Prisma completo

Arquivo `prisma/schema.prisma`. Pronto para `npx prisma migrate dev`.

```prisma
generator client {
  provider = "prisma-client-js"
}

datasource db {
  provider = "mysql"
  url      = env("DATABASE_URL")
}

// ─────────────────────────────────────────────
// ENUMS
// ─────────────────────────────────────────────

enum TransacaoTipo {
  DEPOSITO          // entrada mediada pelo responsável (positivo)
  GASTO             // saída / retirada (negativo)
  RECOMPENSA_TAREFA // crédito por tarefa concluída (positivo)
  RECOMPENSA_QUIZ   // crédito por acerto em quiz (positivo)
  AJUSTE            // correção manual do responsável (pos ou neg)
}

enum TarefaStatus {
  PENDENTE     // criada, ainda não concluída
  CONCLUIDA    // marcada como feita pelo responsável
  RECOMPENSADA // recompensa já creditada (transação gerada)
}

// ─────────────────────────────────────────────
// USUÁRIOS
// ─────────────────────────────────────────────

model Responsavel {
  id            Int            @id @default(autoincrement())
  email         String         @unique
  senhaHash     String         @map("senha_hash")
  nome          String?
  criadoEm      DateTime       @default(now()) @map("criado_em")
  atualizadoEm  DateTime       @updatedAt @map("atualizado_em")

  criancas      Crianca[]
  refreshTokens RefreshToken[]

  @@map("responsavel")
}

model RefreshToken {
  id            Int         @id @default(autoincrement())
  responsavelId Int         @map("responsavel_id")
  tokenHash     String      @unique @map("token_hash")
  expiraEm      DateTime    @map("expira_em")
  revogadoEm    DateTime?   @map("revogado_em")
  criadoEm      DateTime    @default(now()) @map("criado_em")

  responsavel   Responsavel @relation(fields: [responsavelId], references: [id], onDelete: Cascade)

  @@index([responsavelId])
  @@map("refresh_token")
}

model Crianca {
  id            Int             @id @default(autoincrement())
  responsavelId Int             @map("responsavel_id")
  nome          String
  dataNasc      DateTime        @map("data_nasc") @db.Date
  criadoEm      DateTime        @default(now()) @map("criado_em")

  responsavel   Responsavel     @relation(fields: [responsavelId], references: [id], onDelete: Cascade)
  dispositivos  Dispositivo[]
  tarefas       Tarefa[]
  metas         Meta[]
  transacoes    Transacao[]
  tentativas    TentativaQuiz[]

  @@index([responsavelId])
  @@map("crianca")
}

// ─────────────────────────────────────────────
// DISPOSITIVO (ESP32)
// ─────────────────────────────────────────────

model Dispositivo {
  id         Int       @id @default(autoincrement())
  criancaId  Int       @map("crianca_id")
  tokenHash  String    @unique @map("token_hash") // hash do token de dispositivo
  apelido    String?
  pareadoEm  DateTime  @default(now()) @map("pareado_em")
  revogadoEm DateTime? @map("revogado_em")         // se preenchido, token inválido

  crianca    Crianca   @relation(fields: [criancaId], references: [id], onDelete: Cascade)

  @@index([criancaId])
  @@map("dispositivo")
}

// ─────────────────────────────────────────────
// TAREFAS E METAS
// ─────────────────────────────────────────────

model Tarefa {
  id            Int          @id @default(autoincrement())
  criancaId     Int          @map("crianca_id")
  descricao     String
  valorCentavos Int          @map("valor_centavos") // recompensa em centavos (>= 0)
  status        TarefaStatus @default(PENDENTE)
  criadoEm      DateTime     @default(now()) @map("criado_em")
  concluidoEm   DateTime?    @map("concluido_em")

  crianca       Crianca      @relation(fields: [criancaId], references: [id], onDelete: Cascade)

  @@index([criancaId])
  @@map("tarefa")
}

model Meta {
  id                 Int       @id @default(autoincrement())
  criancaId          Int       @map("crianca_id")
  descricao          String
  valorAlvoCentavos  Int       @map("valor_alvo_centavos") // objetivo em centavos
  criadoEm           DateTime  @default(now()) @map("criado_em")
  atingidoEm         DateTime? @map("atingido_em")

  crianca            Crianca   @relation(fields: [criancaId], references: [id], onDelete: Cascade)

  @@index([criancaId])
  @@map("meta")
}

// ─────────────────────────────────────────────
// LEDGER — FONTE DO SALDO
// ─────────────────────────────────────────────

model Transacao {
  id             Int           @id @default(autoincrement())
  criancaId      Int           @map("crianca_id")
  tipo           TransacaoTipo
  valorCentavos  Int           @map("valor_centavos") // + entrada, - saída
  descricao      String?
  origemTipo     String?       @map("origem_tipo")    // ex.: "tarefa", "quiz"
  origemId       Int?          @map("origem_id")       // id da tarefa/quiz de origem
  idempotencyKey String?       @unique @map("idempotency_key")
  criadoEm       DateTime      @default(now()) @map("criado_em")

  crianca        Crianca       @relation(fields: [criancaId], references: [id], onDelete: Cascade)

  // Impede creditar a mesma recompensa (mesma origem) duas vezes para a mesma
  // criança. Em MySQL, múltiplos NULL em origem_id são tratados como distintos,
  // então depósitos/gastos sem origem não colidem entre si.
  @@unique([criancaId, origemTipo, origemId], name: "uq_origem_por_crianca")
  @@index([criancaId])
  @@index([criancaId, criadoEm])
  @@map("transacao")
}

// ─────────────────────────────────────────────
// QUIZ / GAMIFICAÇÃO
// ─────────────────────────────────────────────

model PerguntaQuiz {
  id                 Int             @id @default(autoincrement())
  enunciado          String          @db.Text
  alternativas       Json            // ex.: ["Poupar", "Gastar tudo", "Emprestar"]
  correta            Int             // índice da alternativa correta (0-based)
  faixaEtariaMin     Int             @map("faixa_etaria_min") @default(6)
  faixaEtariaMax     Int             @map("faixa_etaria_max") @default(10)
  recompensaCentavos Int             @map("recompensa_centavos") @default(0)
  ativo              Boolean         @default(true)
  criadoEm           DateTime        @default(now()) @map("criado_em")

  tentativas         TentativaQuiz[]

  @@map("pergunta_quiz")
}

model TentativaQuiz {
  id           Int          @id @default(autoincrement())
  criancaId    Int          @map("crianca_id")
  perguntaId   Int          @map("pergunta_id")
  acertou      Boolean
  recompensada Boolean      @default(false) // se gerou transação de recompensa
  criadoEm     DateTime     @default(now()) @map("criado_em")

  crianca      Crianca      @relation(fields: [criancaId], references: [id], onDelete: Cascade)
  pergunta     PerguntaQuiz @relation(fields: [perguntaId], references: [id], onDelete: Cascade)

  @@index([criancaId])
  @@index([perguntaId])
  @@map("tentativa_quiz")
}
```

### 4.1. Nota sobre a regra anti-farm

Guardamos **todas** as tentativas em `TentativaQuiz` (inclusive erros e
repetições) porque isso alimenta a análise quantitativa prevista no cronograma
do TCC. A regra de "recompensa uma vez por pergunta" é garantida em **duas
camadas**:

1. Na `Transacao`, pela restrição `@@unique([criancaId, origemTipo, origemId])` —
   o banco recusa uma segunda `RECOMPENSA_QUIZ` para a mesma pergunta/criança.
2. No serviço, checando `TentativaQuiz.recompensada` antes de creditar.

Isso torna impossível "farmar" a mesma pergunta, mesmo que o firmware seja
adulterado.

---

## 5. Autenticação

### 5.1. Responsável (app Flutter)

Fluxo clássico de JWT com refresh:

1. `POST /auth/registrar` → cria responsável (senha com **bcrypt** ou **argon2**, nunca texto puro).
2. `POST /auth/login` → valida credenciais, retorna:
   - `accessToken` (JWT, expira em 15–30 min) — enviado no header `Authorization: Bearer <token>`.
   - `refreshToken` (opaco, guardado com hash na tabela `RefreshToken`, expira em dias/semanas).
3. `POST /auth/refresh` → troca um refresh token válido por um novo access token.
4. `POST /auth/logout` → marca o refresh token como revogado.

O payload do JWT carrega no mínimo `{ responsavelId, tipo: "responsavel" }`.

### 5.2. Dispositivo (ESP32)

O ESP32 **não faz login como usuário**. Ele recebe um token de dispositivo no
pareamento:

1. Responsável, logado no app, inicia o pareamento de uma criança.
2. A API gera um **token opaco aleatório** (ex.: 32 bytes em base64url).
3. A API guarda **apenas o hash** desse token na tabela `Dispositivo` (`tokenHash`).
4. O token em texto puro é exibido/transferido **uma única vez** ao ESP32
   (via código na tela DWIN, QR, ou provisionamento por app), e o ESP32 o grava
   no **NVS** (armazenamento não volátil).
5. A cada requisição, o ESP32 envia o token; a API faz hash e compara.

**Escopo mínimo do token de dispositivo** — ele só pode:

- ler o próprio saldo da criança;
- buscar perguntas de quiz;
- enviar respostas de quiz;
- ler o progresso das metas.

Ele **não pode**: gerenciar tarefas, criar metas, ver outra criança, nem tocar
em dados de responsável.

**Revogação:** ao desparear, a API preenche `revogadoEm`. Qualquer requisição
com token revogado é rejeitada. Dano de um dispositivo comprometido fica contido.

---

## 6. Camadas e organização do código

### 6.1. Estrutura de pastas sugerida

```
src/
├── app.js                 # configura Express, middlewares globais
├── server.js              # sobe o servidor
├── config/
│   └── env.js             # leitura e validação de variáveis de ambiente
├── middlewares/
│   ├── autenticarResponsavel.js
│   ├── autenticarDispositivo.js
│   └── tratarErros.js
├── routes/
│   ├── auth.routes.js
│   ├── crianca.routes.js
│   ├── tarefa.routes.js
│   ├── meta.routes.js
│   ├── dispositivo.routes.js   # rotas consumidas pelo ESP32
│   └── quiz.routes.js
├── controllers/           # recebem req/res, chamam services
├── services/              # TODA a regra de negócio mora aqui
│   ├── saldo.service.js
│   ├── transacao.service.js
│   ├── tarefa.service.js
│   ├── quiz.service.js
│   └── auth.service.js
├── lib/
│   ├── prisma.js          # instância única do PrismaClient
│   └── dinheiro.js        # centavos <-> reais
└── validators/            # schemas de validação de entrada (Zod/Joi)
```

Fluxo de uma requisição: **rota → middleware de auth → controller → service →
Prisma**. Controllers não contêm regra de negócio; services não conhecem
`req`/`res`.

### 6.2. Toda regra de negócio no servidor

Exemplos que **precisam** viver nos services (nunca no cliente/firmware):

- Aplicar o sinal correto ao `valorCentavos` conforme o tipo de transação.
- Validar que um `GASTO` não deixa o saldo negativo (se essa for a regra).
- Verificar `faixaEtaria` da criança antes de servir uma pergunta de quiz.
- Decidir se um acerto de quiz gera recompensa (regra anti-farm).

### 6.3. Padrão de crédito idempotente (exemplo)

Toda operação que credita valor segue este padrão dentro de uma transação de
banco (`prisma.$transaction`):

```js
// pseudo-código do quiz.service
async function registrarAcertoQuiz({ criancaId, perguntaId, idempotencyKey }) {
  return prisma.$transaction(async (tx) => {
    // 1. Se já processamos essa chave, retorna o resultado anterior (idempotência)
    const existente = await tx.transacao.findUnique({ where: { idempotencyKey } });
    if (existente) return { jaProcessado: true, transacao: existente };

    const pergunta = await tx.perguntaQuiz.findUniqueOrThrow({ where: { id: perguntaId } });

    // 2. Registra a tentativa (para analytics)
    await tx.tentativaQuiz.create({
      data: { criancaId, perguntaId, acertou: true, recompensada: true },
    });

    // 3. Credita a recompensa — a @@unique de origem impede duplicidade
    const transacao = await tx.transacao.create({
      data: {
        criancaId,
        tipo: "RECOMPENSA_QUIZ",
        valorCentavos: pergunta.recompensaCentavos, // positivo
        origemTipo: "quiz",
        origemId: perguntaId,
        idempotencyKey,
      },
    });

    return { jaProcessado: false, transacao };
  });
}
```

Se o ESP32 reenviar com a mesma `idempotencyKey`, o passo 1 devolve o resultado
sem creditar de novo. Se tentar creditar a mesma pergunta com chave diferente, a
restrição `@@unique([criancaId, origemTipo, origemId])` do banco barra.

---

## 7. Endpoints propostos

### 7.1. API do responsável (JWT)

| Método | Rota                          | Descrição                             |
|--------|-------------------------------|---------------------------------------|
| POST   | `/auth/registrar`             | Cria responsável                      |
| POST   | `/auth/login`                 | Login → access + refresh token        |
| POST   | `/auth/refresh`               | Renova access token                   |
| POST   | `/auth/logout`                | Revoga refresh token                  |
| GET    | `/criancas`                   | Lista as crianças do responsável      |
| POST   | `/criancas`                   | Cadastra criança                      |
| GET    | `/criancas/:id/saldo`         | Saldo atual (derivado)                |
| GET    | `/criancas/:id/extrato`       | Lista de transações                   |
| POST   | `/criancas/:id/depositos`     | Registra depósito (mesada, etc.)      |
| POST   | `/criancas/:id/tarefas`       | Cria tarefa                           |
| PATCH  | `/tarefas/:id/concluir`       | Marca tarefa concluída → credita      |
| POST   | `/criancas/:id/metas`         | Cria meta de poupança                 |
| POST   | `/criancas/:id/dispositivos`  | Pareia ESP32 → gera token             |
| DELETE | `/dispositivos/:id`           | Despareia (revoga token)              |

### 7.2. API do dispositivo (token de dispositivo)

| Método | Rota                     | Descrição                                  |
|--------|--------------------------|--------------------------------------------|
| GET    | `/device/saldo`          | Saldo da criança pareada                   |
| GET    | `/device/metas`          | Metas e progresso (para a barra na tela)   |
| GET    | `/device/quiz/proxima`   | Próxima pergunta adequada à faixa etária   |
| POST   | `/device/quiz/responder` | Envia resposta (com `idempotencyKey`)      |

O ESP32 identifica-se sempre pelo token de dispositivo; a criança nunca é
passada como parâmetro — a API a resolve a partir do token.

---

## 8. Segurança (ligação com o referencial teórico)

Estas medidas respondem diretamente ao alerta de Mascheroni e Holloway [8] sobre
a necessidade de protocolos rigorosos de privacidade e segurança em dispositivos
infantis conectados — usado como justificativa para a API robusta no artigo.

- **Senhas** com hash forte (bcrypt/argon2), nunca em texto puro.
- **Tokens de dispositivo** guardados só como hash; escopo mínimo; revogáveis.
- **HTTPS/TLS** obrigatório entre ESP32 e API (CA raiz fixada no firmware).
- **Validação de toda entrada** (Zod/Joi) — o dispositivo é não confiável.
- **Idempotência** em créditos, evitando duplicação por reenvio.
- **Segregação de acesso**: um responsável só enxerga as próprias crianças; um
  dispositivo só acessa a criança à qual está pareado.
- **Variáveis sensíveis** (segredo do JWT, URL do banco) em `.env`, fora do repositório.

---

## 9. Documentação da API (OpenAPI/Swagger)

Gere um contrato **OpenAPI** a partir das rotas (ex.: `swagger-jsdoc` +
`swagger-ui-express`). Retorno duplo:

1. Vira a **referência única** que o firmware do ESP32 e o app Flutter consultam,
   mantendo as três frentes em sincronia.
2. Alimenta a documentação técnica da monografia.

---

## 10. Decisões técnicas registradas

| Decisão                     | Escolha                    | Motivo                                             |
|-----------------------------|----------------------------|----------------------------------------------------|
| Banco                       | MySQL 8                    | Domínio prévio; reduz risco no prazo do TCC        |
| Ambiente do banco           | Docker (Compose)           | Isolado, reproduzível, fácil de recriar no Mac     |
| ORM                         | Prisma                     | Schema = documentação viva; migrations versionadas |
| Framework                   | Express                    | Contato prévio                                     |
| Representação de dinheiro   | Inteiro de centavos        | Exatidão; padrão fintech                           |
| Saldo                       | Derivado (soma do ledger)  | Auditabilidade; sem condição de corrida            |
| Auth responsável            | JWT + refresh token        | Padrão consolidado                                 |
| Auth dispositivo            | Token opaco, escopo mínimo | Contém dano de dispositivo comprometido            |
| Idempotência de crédito     | Chave única + restrição DB | Evita crédito duplo por reenvio                    |
| Linguagem                   | TypeScript (recomendado)   | Contrato tipado com 2 clientes; JS puro é opção    |

> **Sobre TypeScript:** recomendado por tipar o contrato consumido pelo ESP32 e
> pelo Flutter, mas **opcional** — o schema Prisma e toda a arquitetura acima
> funcionam igual em JavaScript puro. Se optar por JS, mantenha validação forte
> na entrada (Zod/Joi) para compensar a ausência de tipos.

---

## 11. Banco de dados com Docker

Rodar o MySQL em Docker é a forma recomendada aqui. Vantagens no contexto do TCC:

- **Ambiente isolado** — o MySQL não é instalado direto no macOS; vive num
  contêiner. Nada de conflito com outras versões ou lixo no sistema.
- **Reproduzível** — o `docker-compose.yml` versionado no repositório documenta
  exatamente qual versão e configuração do banco o projeto usa. Qualquer pessoa
  (ou a banca) sobe o mesmo banco com um comando.
- **Descartável** — dá para derrubar e recriar o banco do zero em segundos,
  útil durante o desenvolvimento e os testes.
- **Compatível com Apple Silicon** — a imagem oficial do MySQL tem build ARM64,
  então roda nativa em Mac M1/M2/M3/M4.

### 11.1. Pré-requisito

Instale o **Docker Desktop para Mac** (inclui Docker Engine e Docker Compose).
Baixe do site oficial da Docker e escolha a versão do seu chip (Apple Silicon ou
Intel). Depois de instalar, confirme no terminal:

```bash
docker --version
docker compose version
```

### 11.2. `docker-compose.yml`

Crie este arquivo na raiz do projeto:

```yaml
services:
  mysql:
    image: mysql:8.4
    container_name: educacao-financeira-db
    restart: unless-stopped
    environment:
      MYSQL_ROOT_PASSWORD: root
      MYSQL_DATABASE: educacao_financeira
      MYSQL_USER: app
      MYSQL_PASSWORD: <MYSQL_PASSWORD>
    ports:
      - "3306:3306"          # host:contêiner — expõe o banco no localhost
    volumes:
      - mysql_data:/var/lib/mysql   # persiste os dados entre reinícios
    healthcheck:
      test: ["CMD", "mysqladmin", "ping", "-h", "localhost", "-uroot", "-proot"]
      interval: 10s
      timeout: 5s
      retries: 5

volumes:
  mysql_data:
```

Pontos importantes:

- O **volume nomeado** `mysql_data` persiste os dados mesmo se o contêiner for
  parado ou recriado. Sem ele, você perderia o banco ao derrubar o contêiner.
- A porta `3306` fica exposta no `localhost`, então o Prisma (rodando no Mac,
  fora do Docker) enxerga o banco normalmente.
- O `healthcheck` deixa o contêiner "saudável" só quando o MySQL de fato aceita
  conexões — evita erro de conexão se você rodar a migration cedo demais.
- **Nunca** versione senhas reais aqui. Para o TCC, credenciais locais simples
  bastam; num cenário real, use variáveis de ambiente / `.env`.

### 11.3. Subir e gerenciar o banco

```bash
docker compose up -d        # sobe o MySQL em segundo plano
docker compose ps           # verifica status (deve ficar "healthy")
docker compose logs mysql   # acompanha os logs do banco
docker compose stop         # para sem apagar dados
docker compose down         # remove o contêiner (dados ficam no volume)
docker compose down -v      # remove TAMBÉM o volume — apaga o banco do zero
```

### 11.4. `DATABASE_URL` para o Prisma

Com o Compose acima, o `.env` do projeto aponta para o contêiner assim:

```
DATABASE_URL="<DATABASE_URL>"
```

O Prisma roda no seu Mac e conecta ao MySQL do Docker via `localhost:3306`.
Depois que o contêiner estiver "healthy", rode `npx prisma migrate dev --name init`
normalmente.

> **Dica:** para inspecionar os dados visualmente, use `npx prisma studio`
> (interface web do Prisma) ou um cliente como TablePlus/DBeaver conectando em
> `localhost:3306` com as mesmas credenciais.

---

## 12. Primeiros passos no desenvolvimento

1. Subir o banco com Docker: criar o `docker-compose.yml` (Seção 11) e rodar
   `docker compose up -d`.
2. `npm init` e instalar dependências: `express`, `@prisma/client`, `prisma` (dev),
   `bcrypt`/`argon2`, `jsonwebtoken`, `zod`, `dotenv`.
3. `npx prisma init` e colar o schema da Seção 4.
4. Configurar `DATABASE_URL` no `.env` apontando para o MySQL do Docker (Seção 11.4).
5. `npx prisma migrate dev --name init` para criar as tabelas.
6. Implementar, nesta ordem (caminho crítico — o firmware e o app dependem disso):
   1. Auth do responsável.
   2. CRUD de criança / tarefa / meta.
   3. Ledger de transações + serviço de saldo.
   4. Pareamento e token de dispositivo.
   5. Endpoints de quiz (com idempotência e regra anti-farm).
7. Só então integrar ESP32 e Flutter contra endpoints reais.
