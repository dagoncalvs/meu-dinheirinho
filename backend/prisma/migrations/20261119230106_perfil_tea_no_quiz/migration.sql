-- Perfil de linguagem literal (TEA) no quiz.
--
-- ADITIVA E SEGURA PARA PRODUÇÃO: quatro colunas novas, nenhuma alteração de
-- coluna existente, nenhum DROP, nenhum backfill. Todas nascem com valor que
-- preserva o comportamento atual — `perfil_tea` em false e as três colunas de
-- texto em NULL, que é exatamente "servir o enunciado padrão". Uma API da
-- versão anterior continua funcionando contra este banco sem enxergar nada.
--
-- As colunas vivem na PRÓPRIA pergunta, e não em linhas separadas, porque a
-- regra anti-farm é por `pergunta_quiz.id`: duplicar a pergunta faria a mesma
-- criança ser paga duas vezes pelo mesmo conteúdo ao trocar de perfil.

-- AlterTable
ALTER TABLE `crianca` ADD COLUMN `perfil_tea` BOOLEAN NOT NULL DEFAULT false;

-- AlterTable
ALTER TABLE `pergunta_quiz` ADD COLUMN `alternativas_tea` JSON NULL,
    ADD COLUMN `enunciado_tea` TEXT NULL,
    ADD COLUMN `explicacao_tea` TEXT NULL;
