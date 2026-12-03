export class ErroAplicacao extends Error {
  status: number;

  constructor(status: number, message: string) {
    super(message);
    this.status = status;
    this.name = "ErroAplicacao";
  }
}

export class NaoAutorizadoError extends ErroAplicacao {
  constructor(message = "Não autorizado") {
    super(401, message);
    this.name = "NaoAutorizadoError";
  }
}

export class ProibidoError extends ErroAplicacao {
  constructor(message = "Acesso proibido") {
    super(403, message);
    this.name = "ProibidoError";
  }
}

export class NaoEncontradoError extends ErroAplicacao {
  constructor(message = "Recurso não encontrado") {
    super(404, message);
    this.name = "NaoEncontradoError";
  }
}

// 429: a ação é legítima, mas a criança já usou a cota do dia definida pelo
// responsável. Precisa ser distinto de 403 (quiz desligado) para o cofrinho
// poder dizer "volte amanhã" em vez de "está desligado".
export class LimiteAtingidoError extends ErroAplicacao {
  constructor(message = "Limite atingido") {
    super(429, message);
    this.name = "LimiteAtingidoError";
  }
}

export class ConflitoError extends ErroAplicacao {
  constructor(message = "Conflito de dados") {
    super(409, message);
    this.name = "ConflitoError";
  }
}
