-- CreateTable
CREATE TABLE `pareamento_pendente` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `codigo_usuario` VARCHAR(191) NOT NULL,
    `codigo_dispositivo_hash` VARCHAR(191) NOT NULL,
    `crianca_id` INTEGER NULL,
    `expira_em` DATETIME(3) NOT NULL,
    `resgatado_em` DATETIME(3) NULL,
    `criado_em` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    UNIQUE INDEX `pareamento_pendente_codigo_usuario_key`(`codigo_usuario`),
    UNIQUE INDEX `pareamento_pendente_codigo_dispositivo_hash_key`(`codigo_dispositivo_hash`),
    INDEX `pareamento_pendente_crianca_id_idx`(`crianca_id`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- AddForeignKey
ALTER TABLE `pareamento_pendente` ADD CONSTRAINT `pareamento_pendente_crianca_id_fkey` FOREIGN KEY (`crianca_id`) REFERENCES `crianca`(`id`) ON DELETE CASCADE ON UPDATE CASCADE;
