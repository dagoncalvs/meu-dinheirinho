#pragma once
#include <Arduino.h>
// =============================================================================
// Models.h — structs C++ que espelham os JSON dos endpoints /device/*.
// Fonte da verdade do formato: http://localhost:3000/docs  (Swagger).
// LEMBRE: todo dinheiro é INTEIRO em CENTAVOS (1550 = R$ 15,50).
// A formatação pra reais é responsabilidade do firmware (ver ui/).
// =============================================================================

// GET /device/saldo -> { "criancaId": 1, "saldoCentavos": 4175 }
struct Saldo {
  long criancaId = 0;
  long saldoCentavos = 0;
};

// Item de GET /device/metas (a resposta é um array desses).
struct Meta {
  long id = 0;
  String descricao;
  long valorAlvoCentavos = 0;
  String emoji;
  int  percentualAtingido = 0;   // 0..100, JÁ vem calculado — não recalcular
  bool atingido = false;         // derivado de atingidoEm != null
  bool resgatado = false;        // derivado de resgatadoEm != null
};

// GET /device/quiz/proxima
// A alternativa correta NUNCA vem — o firmware só exibe e coleta a escolha.
struct QuizPergunta {
  long   id = 0;
  String enunciado;
  String alternativas[6];        // catálogo costuma ter poucas; 6 é folga segura
  int    numAlternativas = 0;
  long   recompensaCentavos = 0;
  // "Pergunta X de Y" na tela 06. ATENÇÃO: é progresso no CATÁLOGO, não
  // posição numa sequência — a pergunta sorteada é sempre aleatória.
  // respondidas = quantas elegíveis a criança já tentou ao menos uma vez.
  int    respondidas = 0;
  int    total = 0;

  // ENSINAMENTO: o texto que ensina ANTES de perguntar. Pode vir vazio - ou a
  // habilidade ainda não tem texto escrito, ou a criança já leu este hoje (o
  // back-end decide; o cofrinho não controla isso). Vazio = vai direto à
  // pergunta, exatamente como era antes de existir ensinamento.
  String ensinamentoTitulo;
  String ensinamentoPaginas[4];   // 4 é o teto editorial; o resto é ignorado
  int    numPaginas = 0;

  bool temEnsinamento() const { return numPaginas > 0; }
};

// Resposta de POST /device/quiz/responder
struct QuizResultado {
  bool acertou = false;
  bool recompensada = false;
  // Vem tanto no acerto quanto no erro — é pedagógica, não prêmio. Pode vir
  // vazia (nem toda pergunta tem uma cadastrada): nesse caso não mostre a área.
  String explicacao;
  // (transacao só vem quando recompensada == true; ignorada por enquanto)
};

// Espelha o enum TarefaStatus do backend.
// RECOMPENSADA some de GET /device/tarefas (o responsável já aprovou), mas
// pode voltar no POST .../concluir se a aprovação cair entre o toque e a
// resposta — por isso o valor existe aqui.
enum class TarefaStatus { Pendente, Concluida, Recompensada, Desconhecido };

// Item de GET /device/tarefas (a resposta é um array desses).
// Só os campos que as telas 02/03 usam: criancaId é redundante (o token já
// resolve a criança) e as datas não aparecem em lugar nenhum do design.
struct Tarefa {
  long         id = 0;
  String       descricao;
  long         valorCentavos = 0;     // recompensa PROMETIDA, ainda não creditada
  TarefaStatus status = TarefaStatus::Desconhecido;
};

// Espelha o enum TransacaoTipo do backend.
enum class TransacaoTipo { Deposito, Gasto, RecompensaTarefa, RecompensaQuiz,
                           Ajuste, Outro };

// Item de GET /device/extrato (mais recentes primeiro).
struct TransacaoDispositivo {
  TransacaoTipo tipo = TransacaoTipo::Outro;
  long          valorCentavos = 0;   // + entrada, - saída
  String        descricao;           // anulável no banco -> pode vir vazia
  String        criadoEm;            // ISO-8601 cru; o firmware só exibe
};

// GET /device/config -> { nome, apelido, porquinhoId, corTema, volume, brilho }
// nome/volume/brilho são só leitura (Seção 4 do guia).
struct DeviceConfig {
  String nome;
  String apelido;
  int    porquinhoId = 0;
  String corTema;       // ex.: "#FF5733"
  int    volume = 0;
  int    brilho = 0;
};

// GET /device/pix — BR Code estático do responsável, pronto pra virar QR.
// O payload é montado pelo BACK-END (chave, CRC16 e tudo mais): aqui ele só é
// desenhado. A chave NÃO é persistida no dispositivo — busca ao abrir a tela,
// descarta ao sair.
struct PixBrCode {
  String payload;          // PIX Copia e Cola completo
  String nomeRecebedor;
  String chaveMascarada;   // só pra conferência visual; o QR tem a chave inteira
};

// Corpo do PUT /device/config. O guia manda enviar SÓ o que mudou, e não há
// std::optional aqui — daí um flag por campo. Sem os flags, um "apelido vazio"
// seria indistinguível de "não mexi no apelido".
struct DeviceConfigUpdate {
  bool   temApelido = false;     String apelido;
  bool   temPorquinhoId = false; int    porquinhoId = 0;
  bool   temCorTema = false;     String corTema;    // "#RRGGBB"
};

// Um ponto da série do resumo (um por dia, últimos 7 dias).
struct ResumoPonto {
  String data;            // "2026-07-30"
  long   saldoCentavos = 0;
};

// GET /device/resumo -> { saldoCentavos, deltaSemanaCentavos, serie[7] }
// Já vem mastigado: o firmware só plota a série, não soma histórico.
struct Resumo {
  long        saldoCentavos = 0;
  long        deltaSemanaCentavos = 0;   // variação nos 7 dias (pode ser negativa)
  ResumoPonto serie[7];
  int         numPontos = 0;
};

// --- Pareamento por código (RFC 8628 / Device Authorization Grant) ---------
// O cofrinho não tem câmera nem teclado: ele EXIBE um código curto e o
// responsável digita no app. O código de 6 dígitos é público (vai na tela,
// qualquer um na sala lê) e por isso NÃO é credencial: sozinho ele não busca
// token nenhum. Quem busca é o `codigoDispositivo`, um segredo de 43 caracteres
// que só o cofrinho conhece e que nunca aparece na tela.
enum class PareamentoEstado { Aguardando, Pareado, Expirado };

struct Pareamento {
  PareamentoEstado estado = PareamentoEstado::Aguardando;
  String codigoUsuario;       // 6 dígitos — o que a criança mostra pro adulto
  String codigoDispositivo;   // segredo; só vem na resposta do POST
  String token;               // só quando estado == Pareado, e UMA vez só
  String nomeCrianca;         // confirmação visual de quem foi vinculado
  int    intervaloSegundos = 3;
};

// Resultado genérico de uma chamada, pra decidir o que a UI mostra.
// Mapeia os status da Seção 5 do guia.
enum class ApiStatus {
  Ok,            // 2xx
  SemConteudo,   // 404 — "sem conteúdo agora", tentar mais tarde
  Bloqueado,     // 403 — regra de negócio (ex.: quiz desligado): esconder feature
  LimiteAtingido,// 429 — a cota do dia acabou. NÃO é erro: é "volte amanhã"
  NaoAutorizado, // 401 — token inválido/revogado: PARAR, exigir novo pareamento
  ErroRede       // 5xx / timeout / sem resposta: retry com backoff
};
