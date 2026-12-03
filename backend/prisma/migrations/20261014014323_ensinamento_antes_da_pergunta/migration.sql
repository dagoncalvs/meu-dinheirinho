-- AlterTable
ALTER TABLE `pergunta_quiz` ADD COLUMN `codigo_bcb` VARCHAR(12) NULL;

-- CreateTable
CREATE TABLE `ensinamento` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `codigo_bcb` VARCHAR(12) NOT NULL,
    `eixo` VARCHAR(3) NOT NULL,
    `titulo` VARCHAR(60) NOT NULL,
    `paginas` JSON NOT NULL,
    `criado_em` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    UNIQUE INDEX `ensinamento_codigo_bcb_key`(`codigo_bcb`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateIndex
CREATE INDEX `pergunta_quiz_codigo_bcb_idx` ON `pergunta_quiz`(`codigo_bcb`);
