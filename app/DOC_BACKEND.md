# Meu Dinheirinho — API

API back-end do ecossistema de educação financeira infantil (TCC). Ver
[arquitetura-backend.md](./arquitetura-backend.md) para as decisões de
arquitetura completas — este README cobre apenas como rodar o projeto e onde
encontrar a documentação dos endpoints.

**Stack:** Node.js + Express + Prisma + MySQL 8 (Docker) + TypeScript

## Como rodar

1. Suba o banco:
   ```bash
   docker compose up -d
   ```
2. Instale as dependências:
   ```bash
   npm install
   ```
3. Copie o `.env.example` para `.env` (os valores padrão já funcionam com o
   `docker-compose.yml` deste repositório):
   ```bash
   cp .env.example .env
   ```
4. Rode as migrations:
   ```bash
   npx prisma migrate dev
   ```
5. (Opcional) Popule o banco com perguntas de quiz de exemplo:
   ```bash
   npx prisma db seed
   ```
6. Suba a API em modo desenvolvimento (recarrega automaticamente):
   ```bash
   npm run dev
   ```

A API sobe em `http://localhost:3000`.

## Documentação dos endpoints

Com o servidor rodando, a documentação interativa (Swagger UI) fica em:

- **`http://localhost:3000/docs`** — interface interativa, dá para autenticar
  e testar cada endpoint direto no navegador ("Try it out").
- **`http://localhost:3000/docs.json`** — o contrato OpenAPI cru. Importe essa
  URL no Postman/Insomnia, ou use para gerar clients tipados no app Flutter e
  no firmware do ESP32.

Essa documentação é gerada automaticamente a partir dos comentários JSDoc em
`src/routes/*.ts` — ao adicionar ou alterar um endpoint, atualize o bloco
`@openapi` correspondente na rota; não há arquivo de spec separado para manter
sincronizado manualmente.

### Resumo rápido de autenticação

Dois domínios de auth independentes (ver Seção 5 do `arquitetura-backend.md`):

- **Responsável (app Flutter):** `POST /auth/login` devolve um `accessToken`
  (JWT) — envie em `Authorization: Bearer <token>` nos endpoints
  `/criancas`, `/tarefas`, `/metas`, `/dispositivos`.
- **Dispositivo (ESP32):** token opaco obtido em
  `POST /criancas/:id/dispositivos` — envie em `Authorization: Bearer <token>`
  nos endpoints `/device/*`.

## Scripts úteis

| Comando                  | O que faz                                  |
|---------------------------|---------------------------------------------|
| `npm run dev`             | Sobe a API com recarga automática (tsx)     |
| `npm run build`           | Compila TypeScript para `dist/`             |
| `npm start`               | Roda a build compilada (`dist/server.js`)   |
| `npm run prisma:studio`   | Abre o Prisma Studio (navegador nos dados)  |
| `npx prisma db seed`      | Popula perguntas de quiz de exemplo         |
