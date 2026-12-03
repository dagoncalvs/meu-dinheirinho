# Meu Dinheirinho

Ecossistema ciberfísico de educação financeira para crianças de 6 a 10 anos,
composto por um dispositivo IoT dedicado, um aplicativo de gestão para o
responsável e uma API que concentra a autoridade sobre saldos e recompensas.

Repositório de apoio ao Trabalho de Conclusão de Curso *Educação Financeira
Infantil Assistida por IoT e Gamificação: Um Ecossistema Integrado com Mediação
Parental* (PUC Minas, Instituto de Ciências Exatas e Informática).

## Princípio arquitetural

O dispositivo infantil é tratado como **território não confiável**. O firmware
apenas exibe dados da API e envia intenções — escolha em quiz ou declaração de
tarefa concluída. Crédito, validação de respostas e cálculo de recompensas
ocorrem no back-end, e a aprovação do responsável faz parte do mecanismo.
Perda ou roubo do dispositivo não afetam o saldo nem o extrato.

## Módulos

| Pasta | Conteúdo | Stack |
|---|---|---|
| `backend/` | API REST, modelagem de dados e implantação | Node.js, TypeScript, Express, Prisma, MySQL 8.4 |
| `firmware/` | Firmware do dispositivo | C++ (Arduino sobre ESP-IDF), PlatformIO, LVGL 8, FreeRTOS |
| `app/` | Aplicativo do responsável | Flutter, Riverpod |

## Configuração

Nenhum segredo é versionado. Cada módulo traz um arquivo de exemplo:

- `backend/.env.example` → copie para `backend/.env`
- `app/.env.example` → copie para `app/.env`
- `firmware/include/secrets.example.h` → copie para `firmware/include/secrets.h`

O certificado e a chave do Cloudflare Origin CA também ficam fora do
repositório, conforme descrito em `backend/arquitetura-backend.md`.

## Documentação

- `backend/arquitetura-backend.md` — arquitetura, modelo de dados e implantação
- `backend/README.md` — execução local da API
- `firmware/ROADMAP_FIRMWARE.md` e `firmware/ESP32_FIRMWARE_GUIA.md`
- `app/DOC_BACKEND.md` — contrato consumido pelo aplicativo
