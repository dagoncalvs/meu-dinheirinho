import swaggerJsdoc from "swagger-jsdoc";

const definition = {
  openapi: "3.0.3",
  info: {
    title: "Meu Dinheirinho API",
    version: "1.0.0",
    description:
      "API back-end do ecossistema de educação financeira infantil. Referência única consultada pelo firmware do ESP32 e pelo app Flutter (Seção 9 do arquitetura-backend.md).",
  },
  servers: [{ url: "http://localhost:3000", description: "Desenvolvimento local" }],
  tags: [
    { name: "Auth", description: "Autenticação do responsável (JWT + refresh token)" },
    { name: "Crianças", description: "Cadastro e listagem de crianças" },
    { name: "Tarefas", description: "Tarefas domésticas e crédito de recompensa" },
    { name: "Metas", description: "Metas de poupança de longo prazo" },
    { name: "Transações", description: "Ledger — saldo, extrato e depósitos" },
    { name: "Dispositivos", description: "Pareamento e revogação de dispositivos ESP32 (pelo responsável)" },
    { name: "Dispositivo (ESP32)", description: "Endpoints consumidos pelo próprio ESP32, autenticados por token de dispositivo" },
    { name: "Quiz", description: "Mini-games de educação financeira, com idempotência e regra anti-farm" },
  ],
  components: {
    securitySchemes: {
      responsavelAuth: {
        type: "http",
        scheme: "bearer",
        bearerFormat: "JWT",
        description: "Access token do responsável, obtido em POST /auth/login.",
      },
      dispositivoAuth: {
        type: "http",
        scheme: "bearer",
        description:
          "Token opaco de dispositivo, obtido no pareamento (POST /criancas/{id}/dispositivos) e gravado no NVS do ESP32.",
      },
    },
    schemas: {
      Erro: {
        type: "object",
        properties: {
          erro: { type: "string" },
          detalhes: { type: "object", additionalProperties: true },
        },
      },
      Responsavel: {
        type: "object",
        properties: {
          id: { type: "integer" },
          email: { type: "string", format: "email" },
          nome: { type: "string", nullable: true },
        },
      },
      TokensAcesso: {
        type: "object",
        properties: {
          accessToken: { type: "string" },
          refreshToken: { type: "string" },
        },
      },
      AccessToken: {
        type: "object",
        properties: { accessToken: { type: "string" } },
      },
      Crianca: {
        type: "object",
        properties: {
          id: { type: "integer" },
          responsavelId: { type: "integer" },
          nome: { type: "string" },
          dataNasc: { type: "string", format: "date" },
          corAvatar: { type: "string", nullable: true, example: "#2563EB" },
          recompensaPadraoQuizCentavos: {
            type: "integer",
            nullable: true,
            description: "Se definido, sobrescreve o recompensaCentavos de cada pergunta do catálogo para esta criança",
          },
          quizHabilitado: {
            type: "boolean",
            description: "Interruptor geral da feature de quiz para esta criança",
          },
          criadoEm: { type: "string", format: "date-time" },
        },
      },
      Tarefa: {
        type: "object",
        properties: {
          id: { type: "integer" },
          criancaId: { type: "integer" },
          descricao: { type: "string" },
          valorCentavos: { type: "integer" },
          status: { type: "string", enum: ["PENDENTE", "CONCLUIDA", "RECOMPENSADA"] },
          criadoEm: { type: "string", format: "date-time" },
          concluidoEm: { type: "string", format: "date-time", nullable: true },
        },
      },
      Meta: {
        type: "object",
        properties: {
          id: { type: "integer" },
          criancaId: { type: "integer" },
          descricao: { type: "string" },
          valorAlvoCentavos: { type: "integer" },
          emoji: { type: "string", nullable: true, example: "🎯" },
          criadoEm: { type: "string", format: "date-time" },
          atingidoEm: { type: "string", format: "date-time", nullable: true },
          resgatadoEm: { type: "string", format: "date-time", nullable: true },
        },
      },
      MetaComProgresso: {
        type: "object",
        properties: {
          id: { type: "integer" },
          descricao: { type: "string" },
          valorAlvoCentavos: { type: "integer" },
          emoji: { type: "string", nullable: true },
          percentualAtingido: {
            type: "integer",
            description: "Saldo atual em relação ao valor-alvo (0-100) — não é um pote reservado por meta",
          },
          atingidoEm: { type: "string", format: "date-time", nullable: true },
          resgatadoEm: { type: "string", format: "date-time", nullable: true },
        },
      },
      Transacao: {
        type: "object",
        properties: {
          id: { type: "integer" },
          criancaId: { type: "integer" },
          tipo: {
            type: "string",
            enum: ["DEPOSITO", "GASTO", "RECOMPENSA_TAREFA", "RECOMPENSA_QUIZ", "AJUSTE"],
          },
          valorCentavos: { type: "integer", description: "Positivo para entradas, negativo para saídas" },
          descricao: { type: "string", nullable: true },
          origemTipo: { type: "string", nullable: true },
          origemId: { type: "integer", nullable: true },
          idempotencyKey: { type: "string", nullable: true },
          criadoEm: { type: "string", format: "date-time" },
        },
      },
      Saldo: {
        type: "object",
        properties: {
          criancaId: { type: "integer" },
          saldoCentavos: { type: "integer" },
        },
      },
      ConcluirTarefaResposta: {
        type: "object",
        properties: {
          jaProcessada: { type: "boolean", description: "true se a tarefa já havia sido recompensada antes" },
          tarefa: { $ref: "#/components/schemas/Tarefa" },
          transacao: { $ref: "#/components/schemas/Transacao" },
        },
      },
      DispositivoPareado: {
        type: "object",
        properties: {
          id: { type: "integer" },
          apelido: { type: "string", nullable: true },
          token: {
            type: "string",
            description: "Token em texto puro — devolvido apenas nesta resposta, a API guarda só o hash.",
          },
          qrData: {
            type: "string",
            description: "Mesmo valor de token, pensado para gerar o QR de pareamento — não é um segundo credencial.",
          },
        },
      },
      Dispositivo: {
        type: "object",
        properties: {
          id: { type: "integer" },
          criancaId: { type: "integer" },
          apelido: { type: "string", nullable: true },
          volume: { type: "integer", minimum: 0, maximum: 100 },
          brilho: { type: "integer", minimum: 0, maximum: 100 },
          status: { type: "string", enum: ["online", "offline"] },
          ultimaSincronia: { type: "string", format: "date-time", nullable: true },
        },
      },
      DispositivoListado: {
        allOf: [{ $ref: "#/components/schemas/Dispositivo" }],
        description:
          "bateria e versao (firmware) ainda não existem — nenhum endpoint permite o ESP32 reportá-los.",
      },
      PerguntaQuiz: {
        type: "object",
        properties: {
          id: { type: "integer" },
          enunciado: { type: "string" },
          alternativas: { type: "array", items: { type: "string" } },
          recompensaCentavos: { type: "integer" },
          respondidas: {
            type: "integer",
            description: "Quantas perguntas elegíveis distintas esta criança já tentou pelo menos uma vez",
          },
          total: { type: "integer", description: "Total de perguntas elegíveis para a faixa etária/preferências" },
        },
      },
      PerguntaQuizResponsavel: {
        type: "object",
        properties: {
          id: { type: "integer" },
          enunciado: { type: "string" },
          alternativas: { type: "array", items: { type: "string" } },
          correta: { type: "integer", description: "Índice da alternativa correta (0-based)" },
          faixaEtariaMin: { type: "integer" },
          faixaEtariaMax: { type: "integer" },
          recompensaCentavos: { type: "integer" },
          habilitada: { type: "boolean", description: "Para a criança consultada em GET /criancas/{id}/quiz" },
        },
      },
      ResponderQuizResposta: {
        type: "object",
        properties: {
          acertou: { type: "boolean" },
          recompensada: {
            type: "boolean",
            description: "false se a pergunta já havia sido recompensada antes (regra anti-farm)",
          },
          transacao: { $ref: "#/components/schemas/Transacao" },
          explicacao: { type: "string", nullable: true, description: "Mostrada após responder, acertando ou errando" },
        },
      },
      DeviceConfig: {
        type: "object",
        properties: {
          nome: { type: "string", description: "Nome da criança — somente leitura, não editável pelo device" },
          apelido: { type: "string", nullable: true, description: "Apelido do próprio dispositivo" },
          porquinhoId: { type: "integer", description: "Mascote escolhido — ids fixos definidos no firmware" },
          corTema: { type: "string", nullable: true, example: "#2563EB" },
          volume: { type: "integer", minimum: 0, maximum: 100 },
          brilho: { type: "integer", minimum: 0, maximum: 100 },
        },
      },
      TransacaoDispositivo: {
        type: "object",
        description: "Versão enxuta da Transacao — sem idempotencyKey/origemTipo/origemId, campos internos",
        properties: {
          tipo: {
            type: "string",
            enum: ["DEPOSITO", "GASTO", "RECOMPENSA_TAREFA", "RECOMPENSA_QUIZ", "AJUSTE"],
          },
          valorCentavos: { type: "integer" },
          descricao: { type: "string", nullable: true },
          criadoEm: { type: "string", format: "date-time" },
        },
      },
      ResumoDispositivo: {
        type: "object",
        properties: {
          saldoCentavos: { type: "integer" },
          deltaSemanaCentavos: { type: "integer", description: "Variação do saldo nos últimos 7 dias" },
          serie: {
            type: "array",
            description: "Um ponto de saldo acumulado por dia, últimos 7 dias — pronto para o sparkline",
            items: {
              type: "object",
              properties: {
                data: { type: "string", format: "date" },
                saldoCentavos: { type: "integer" },
              },
            },
          },
        },
      },
    },
  },
};

export const swaggerSpec = swaggerJsdoc({
  definition,
  apis: ["./src/routes/*.ts"],
});
