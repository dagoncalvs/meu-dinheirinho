declare namespace Express {
  export interface Request {
    responsavel?: { id: number };
    dispositivo?: { id: number; criancaId: number };
  }
}
