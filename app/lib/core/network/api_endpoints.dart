/// All backend paths in one place. Paths are relative to `AppConfig.baseUrl`.
///
/// ✓ = existe no backend (conferido contra /docs).
/// ✗ = o backend RECUSOU implementar, com motivo em MISSING_ENDPOINTS.md.
///
/// Os marcadores "✓ (pendente)" saíram: eram da época em que o app foi escrito
/// antes do backend: tudo que estava pendente já foi entregue, e o comentário
/// desatualizado fazia parecer que faltava coisa.
abstract final class ApiEndpoints {
  // ---- Auth (responsible) ----
  static const String login = '/auth/login'; // ✓
  static const String register = '/auth/registrar'; // ✓
  static const String refresh = '/auth/refresh'; // ✓
  static const String logout = '/auth/logout'; // ✓
  static const String me = '/auth/me'; // ✓ GET  perfil do responsável
  // ✗ O backend NÃO tem este endpoint: precisa de provedor de e-mail, que não
  // está configurado no projeto. A constante fica porque o fluxo de UI existe
  // — a chamada vai falhar até o backend passar a suportá-la.
  static const String forgotPassword = '/auth/esqueci-senha';
  static const String changePassword = '/auth/senha'; // ✓ PATCH
  // Chave PIX do responsável: GET (ler) / PUT (cadastrar) / DELETE (remover).
  // Só monta o QR estático exibido no cofrinho — o app nunca movimenta valor.
  static const String pixKey = '/auth/pix'; // ✓

  // ---- Children ----
  static const String children = '/criancas'; // ✓ GET (lista) / POST (criar)
  static String child(String id) => '/criancas/$id'; // ✓ PUT (editar) / DELETE
  static String childBalance(String id) => '/criancas/$id/saldo'; // ✓ GET
  static String childStatement(String id) => '/criancas/$id/extrato'; // ✓ GET

  static String childDeposits(String id) => '/criancas/$id/depositos'; // ✓ POST
  static String childExpenses(String id) => '/criancas/$id/gastos'; // ✓ POST
  static String childTasks(String id) =>
      '/criancas/$id/tarefas'; // ✓ POST (criar) · ✓ GET (listar)
  static String childGoals(String id) =>
      '/criancas/$id/metas'; // ✓ POST (criar) · ✓ GET (listar)
  static String childPairings(String id) =>
      '/criancas/$id/pareamentos'; // ✓ POST  resgata o código de 6 dígitos
  // childDevices (POST /criancas/{id}/dispositivos) gerava um token de
  // dispositivo direto na resposta. Ficou órfão quando o pareamento passou a
  // ser por código: aquele token não tinha como chegar ao cofrinho, que não
  // tem câmera nem teclado. Quem cria o dispositivo hoje é o próprio resgate
  // do código, no servidor.
  static String childQuiz(String id) => '/criancas/$id/quiz'; // ✓ GET
  static String childQuizDefaultReward(String id) =>
      '/criancas/$id/quiz/recompensa-padrao'; // ✓ PUT
  static String childQuizStatus(String id) =>
      '/criancas/$id/quiz/status'; // ✓ PUT  interruptor geral do quiz
  static String childQuizDailyLimit(String id) =>
      '/criancas/$id/quiz/limite-diario'; // ✓ PUT  teto de perguntas por dia
  static String childQuizTeaProfile(String id) =>
      '/criancas/$id/quiz/perfil-tea'; // ✓ PUT  redação literal das perguntas

  // ---- Tasks ----
  static String completeTask(String id) => '/tarefas/$id/concluir'; // ✓ PATCH
  static String reopenTask(String id) => '/tarefas/$id/reabrir'; // ✓ PATCH
  static String task(String id) => '/tarefas/$id'; // ✓ PUT (editar) / DELETE

  // ---- Goals ----
  static String goal(String id) => '/metas/$id'; // ✓ PUT (editar) / DELETE
  static String redeemGoal(String id) => '/metas/$id/resgatar'; // ✓ POST

  // ---- Devices ----
  static const String devices = '/dispositivos'; // ✓ GET (listar)
  static String device(String id) => '/dispositivos/$id'; // ✓ DELETE · ✓ PUT (config)
  // Não existe "sincronizar agora": o ESP32 só faz polling, não há canal de
  // push do servidor pro dispositivo. O backend recusou o endpoint por ser um
  // no-op fingindo funcionar (MISSING_ENDPOINTS.md).

  // ---- Quiz ----
  static String quizQuestion(String id) =>
      '/quiz/perguntas/$id'; // ✓ PATCH (habilitar)
}
