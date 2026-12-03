-- AlterTable
ALTER TABLE `crianca` ADD COLUMN `cor_avatar` VARCHAR(191) NULL,
    ADD COLUMN `recompensa_padrao_quiz_centavos` INTEGER NULL;

-- AlterTable
ALTER TABLE `dispositivo` ADD COLUMN `brilho` INTEGER NOT NULL DEFAULT 50,
    ADD COLUMN `ultimo_acesso_em` DATETIME(3) NULL,
    ADD COLUMN `volume` INTEGER NOT NULL DEFAULT 50;

-- AlterTable
ALTER TABLE `meta` ADD COLUMN `emoji` VARCHAR(191) NULL,
    ADD COLUMN `resgatado_em` DATETIME(3) NULL;

-- CreateTable
CREATE TABLE `preferencia_quiz_crianca` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `crianca_id` INTEGER NOT NULL,
    `pergunta_id` INTEGER NOT NULL,
    `habilitada` BOOLEAN NOT NULL DEFAULT true,
    `criado_em` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    UNIQUE INDEX `preferencia_quiz_crianca_crianca_id_pergunta_id_key`(`crianca_id`, `pergunta_id`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- AddForeignKey
ALTER TABLE `preferencia_quiz_crianca` ADD CONSTRAINT `preferencia_quiz_crianca_crianca_id_fkey` FOREIGN KEY (`crianca_id`) REFERENCES `crianca`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `preferencia_quiz_crianca` ADD CONSTRAINT `preferencia_quiz_crianca_pergunta_id_fkey` FOREIGN KEY (`pergunta_id`) REFERENCES `pergunta_quiz`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;
