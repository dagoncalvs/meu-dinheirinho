import express from "express";
import cors from "cors";
import helmet from "helmet";
import swaggerUi from "swagger-ui-express";
import { swaggerSpec } from "./config/swagger";
import { authRoutes } from "./routes/auth.routes";
import { criancaRoutes } from "./routes/crianca.routes";
import { tarefaRoutes } from "./routes/tarefa.routes";
import { metaRoutes } from "./routes/meta.routes";
import { transacaoRoutes } from "./routes/transacao.routes";
import { dispositivoRoutes } from "./routes/dispositivo.routes";
import { deviceRoutes } from "./routes/device.routes";
import { pareamentoRoutes } from "./routes/pareamento.routes";
import { quizRoutes } from "./routes/quiz.routes";
import { quizResponsavelRoutes } from "./routes/quizResponsavel.routes";
import { tratarErros } from "./middlewares/tratarErros";

export const app = express();

// Sem autenticação, sem corpo, sem dependência do banco — só pra confirmar
// que algo (ex.: o ESP32 numa rede doméstica) consegue alcançar a API.
app.get("/health", (_req, res) => res.status(200).json({ status: "ok" }));

// Montada antes do helmet: a CSP padrão bloquearia o script inline que o
// swagger-ui-express usa para inicializar a UI (Seção 9).
app.use("/docs", swaggerUi.serve, swaggerUi.setup(swaggerSpec));
app.get("/docs.json", (_req, res) => res.json(swaggerSpec));

app.use(helmet());
app.use(cors());
app.use(express.json());

app.use("/auth", authRoutes);
app.use(criancaRoutes);
app.use(tarefaRoutes);
app.use(metaRoutes);
app.use(transacaoRoutes);
app.use(dispositivoRoutes);
app.use(deviceRoutes);
app.use(pareamentoRoutes);
app.use(quizRoutes);
app.use(quizResponsavelRoutes);

app.use(tratarErros);
