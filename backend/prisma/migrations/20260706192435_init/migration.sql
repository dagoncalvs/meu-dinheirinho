-- CreateTable
CREATE TABLE `responsavel` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `email` VARCHAR(191) NOT NULL,
    `senha_hash` VARCHAR(191) NOT NULL,
    `nome` VARCHAR(191) NULL,
    `criado_em` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `atualizado_em` DATETIME(3) NOT NULL,

    UNIQUE INDEX `responsavel_email_key`(`email`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `refresh_token` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `responsavel_id` INTEGER NOT NULL,
    `token_hash` VARCHAR(191) NOT NULL,
    `expira_em` DATETIME(3) NOT NULL,
    `revogado_em` DATETIME(3) NULL,
    `criado_em` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    UNIQUE INDEX `refresh_token_token_hash_key`(`token_hash`),
    INDEX `refresh_token_responsavel_id_idx`(`responsavel_id`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `crianca` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `responsavel_id` INTEGER NOT NULL,
    `nome` VARCHAR(191) NOT NULL,
    `data_nasc` DATE NOT NULL,
    `criado_em` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    INDEX `crianca_responsavel_id_idx`(`responsavel_id`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `dispositivo` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `crianca_id` INTEGER NOT NULL,
    `token_hash` VARCHAR(191) NOT NULL,
    `apelido` VARCHAR(191) NULL,
    `pareado_em` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `revogado_em` DATETIME(3) NULL,

    UNIQUE INDEX `dispositivo_token_hash_key`(`token_hash`),
    INDEX `dispositivo_crianca_id_idx`(`crianca_id`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `tarefa` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `crianca_id` INTEGER NOT NULL,
    `descricao` VARCHAR(191) NOT NULL,
    `valor_centavos` INTEGER NOT NULL,
    `status` ENUM('PENDENTE', 'CONCLUIDA', 'RECOMPENSADA') NOT NULL DEFAULT 'PENDENTE',
    `criado_em` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `concluido_em` DATETIME(3) NULL,

    INDEX `tarefa_crianca_id_idx`(`crianca_id`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `meta` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `crianca_id` INTEGER NOT NULL,
    `descricao` VARCHAR(191) NOT NULL,
    `valor_alvo_centavos` INTEGER NOT NULL,
    `criado_em` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `atingido_em` DATETIME(3) NULL,

    INDEX `meta_crianca_id_idx`(`crianca_id`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `transacao` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `crianca_id` INTEGER NOT NULL,
    `tipo` ENUM('DEPOSITO', 'GASTO', 'RECOMPENSA_TAREFA', 'RECOMPENSA_QUIZ', 'AJUSTE') NOT NULL,
    `valor_centavos` INTEGER NOT NULL,
    `descricao` VARCHAR(191) NULL,
    `origem_tipo` VARCHAR(191) NULL,
    `origem_id` INTEGER NULL,
    `idempotency_key` VARCHAR(191) NULL,
    `criado_em` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    UNIQUE INDEX `transacao_idempotency_key_key`(`idempotency_key`),
    INDEX `transacao_crianca_id_idx`(`crianca_id`),
    INDEX `transacao_crianca_id_criado_em_idx`(`crianca_id`, `criado_em`),
    UNIQUE INDEX `transacao_crianca_id_origem_tipo_origem_id_key`(`crianca_id`, `origem_tipo`, `origem_id`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `pergunta_quiz` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `enunciado` TEXT NOT NULL,
    `alternativas` JSON NOT NULL,
    `correta` INTEGER NOT NULL,
    `faixa_etaria_min` INTEGER NOT NULL DEFAULT 6,
    `faixa_etaria_max` INTEGER NOT NULL DEFAULT 10,
    `recompensa_centavos` INTEGER NOT NULL DEFAULT 0,
    `ativo` BOOLEAN NOT NULL DEFAULT true,
    `criado_em` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `tentativa_quiz` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `crianca_id` INTEGER NOT NULL,
    `pergunta_id` INTEGER NOT NULL,
    `acertou` BOOLEAN NOT NULL,
    `recompensada` BOOLEAN NOT NULL DEFAULT false,
    `criado_em` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    INDEX `tentativa_quiz_crianca_id_idx`(`crianca_id`),
    INDEX `tentativa_quiz_pergunta_id_idx`(`pergunta_id`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- AddForeignKey
ALTER TABLE `refresh_token` ADD CONSTRAINT `refresh_token_responsavel_id_fkey` FOREIGN KEY (`responsavel_id`) REFERENCES `responsavel`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `crianca` ADD CONSTRAINT `crianca_responsavel_id_fkey` FOREIGN KEY (`responsavel_id`) REFERENCES `responsavel`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `dispositivo` ADD CONSTRAINT `dispositivo_crianca_id_fkey` FOREIGN KEY (`crianca_id`) REFERENCES `crianca`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `tarefa` ADD CONSTRAINT `tarefa_crianca_id_fkey` FOREIGN KEY (`crianca_id`) REFERENCES `crianca`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `meta` ADD CONSTRAINT `meta_crianca_id_fkey` FOREIGN KEY (`crianca_id`) REFERENCES `crianca`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `transacao` ADD CONSTRAINT `transacao_crianca_id_fkey` FOREIGN KEY (`crianca_id`) REFERENCES `crianca`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `tentativa_quiz` ADD CONSTRAINT `tentativa_quiz_crianca_id_fkey` FOREIGN KEY (`crianca_id`) REFERENCES `crianca`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `tentativa_quiz` ADD CONSTRAINT `tentativa_quiz_pergunta_id_fkey` FOREIGN KEY (`pergunta_id`) REFERENCES `pergunta_quiz`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;
