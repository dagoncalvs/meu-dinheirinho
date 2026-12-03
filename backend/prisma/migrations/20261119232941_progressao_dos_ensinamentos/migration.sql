-- Progressão dos ensinamentos: pré-requisitos, nível derivado e redação literal.
--
-- `requer` é JSON NOT NULL e a tabela JÁ TEM LINHAS (38 em produção). No MySQL,
-- ADD COLUMN ... JSON NOT NULL sem default quebra nesse caso: JSON não tem
-- valor implícito para preencher as linhas existentes. O `@default("[]")` do
-- Prisma é do cliente, não do banco, e não ajuda aqui.
--
-- Por isso três passos em vez de um: cria aceitando nulo, preenche com lista
-- vazia e só então aperta para NOT NULL. O estado final é exatamente o que o
-- schema descreve (JSON NOT NULL, sem default no banco), então não gera drift.
-- Lista vazia significa "raiz, não depende de nada", que é o comportamento
-- anterior: sem pré-requisito, nada muda até o seed escrever o grafo.

-- AlterTable
ALTER TABLE `ensinamento` ADD COLUMN `requer` JSON NULL;
UPDATE `ensinamento` SET `requer` = JSON_ARRAY() WHERE `requer` IS NULL;
ALTER TABLE `ensinamento` MODIFY COLUMN `requer` JSON NOT NULL;

ALTER TABLE `ensinamento` ADD COLUMN `nivel` INTEGER NOT NULL DEFAULT 0,
    ADD COLUMN `paginas_tea` JSON NULL,
    ADD COLUMN `titulo_tea` VARCHAR(60) NULL;

-- CreateIndex
CREATE INDEX `ensinamento_nivel_idx` ON `ensinamento`(`nivel`);
