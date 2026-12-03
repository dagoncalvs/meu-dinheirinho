import { ErrorRequestHandler } from "express";
import { ZodError } from "zod";
import { Prisma } from "@prisma/client";
import { ErroAplicacao } from "../lib/erros";

export const tratarErros: ErrorRequestHandler = (err, _req, res, _next) => {
  if (err instanceof ZodError) {
    res.status(400).json({
      erro: "Dados de entrada inválidos",
      detalhes: err.flatten().fieldErrors,
    });
    return;
  }

  if (err instanceof ErroAplicacao) {
    res.status(err.status).json({ erro: err.message });
    return;
  }

  if (err instanceof Prisma.PrismaClientKnownRequestError && err.code === "P2002") {
    res.status(409).json({ erro: "Registro duplicado" });
    return;
  }

  console.error(err);
  res.status(500).json({ erro: "Erro interno do servidor" });
};
