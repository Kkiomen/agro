<?php

declare(strict_types=1);

namespace DoctrineMigrations;

use Doctrine\DBAL\Schema\Schema;
use Doctrine\Migrations\AbstractMigration;

/**
 * Katalogi czesci (app_catalog_*). Zawiera tylko tabele katalogu.
 */
final class Version20261220181352 extends AbstractMigration
{
    public function getDescription(): string
    {
        return 'Katalogi czesci: maszyny, zespoly z rysunkami i pozycje.';
    }

    public function up(Schema $schema): void
    {
        
        $this->addSql(<<<'SQL'
            CREATE TABLE app_catalog_assembly (
                id INT AUTO_INCREMENT NOT NULL,
                name VARCHAR(160) NOT NULL,
                slug VARCHAR(160) NOT NULL,
                groupNumber VARCHAR(30) DEFAULT NULL,
                diagram VARCHAR(255) NOT NULL,
                note LONGTEXT DEFAULT NULL,
                position INT NOT NULL,
                enabled TINYINT NOT NULL,
                machine_id INT NOT NULL,
                INDEX IDX_BCE0D0B4F6B75B26 (machine_id),
                UNIQUE INDEX app_catalog_assembly_slug (machine_id, slug),
                PRIMARY KEY (id)
            ) DEFAULT CHARACTER SET utf8mb4
        SQL);
        $this->addSql(<<<'SQL'
            CREATE TABLE app_catalog_machine (
                id INT AUTO_INCREMENT NOT NULL,
                name VARCHAR(120) NOT NULL,
                slug VARCHAR(120) NOT NULL,
                brand VARCHAR(60) NOT NULL,
                type VARCHAR(20) NOT NULL,
                badge VARCHAR(12) NOT NULL,
                subtitle VARCHAR(255) DEFAULT NULL,
                description LONGTEXT DEFAULT NULL,
                position INT NOT NULL,
                enabled TINYINT NOT NULL,
                UNIQUE INDEX app_catalog_machine_slug (slug),
                PRIMARY KEY (id)
            ) DEFAULT CHARACTER SET utf8mb4
        SQL);
        $this->addSql(<<<'SQL'
            CREATE TABLE app_catalog_position (
                id INT AUTO_INCREMENT NOT NULL,
                number VARCHAR(10) NOT NULL,
                x DOUBLE PRECISION NOT NULL,
                y DOUBLE PRECISION NOT NULL,
                name VARCHAR(200) NOT NULL,
                oemNumber VARCHAR(120) DEFAULT NULL,
                quantity INT NOT NULL,
                note VARCHAR(255) DEFAULT NULL,
                sortOrder INT NOT NULL,
                assembly_id INT NOT NULL,
                product_id INT DEFAULT NULL,
                INDEX IDX_E0C5DB4ACA2E7D4C (assembly_id),
                INDEX app_catalog_position_product (product_id),
                PRIMARY KEY (id)
            ) DEFAULT CHARACTER SET utf8mb4
        SQL);
        $this->addSql(<<<'SQL'
            ALTER TABLE
                app_catalog_assembly
            ADD
                CONSTRAINT FK_BCE0D0B4F6B75B26 FOREIGN KEY (machine_id) REFERENCES app_catalog_machine (id) ON DELETE CASCADE
        SQL);
        $this->addSql(<<<'SQL'
            ALTER TABLE
                app_catalog_position
            ADD
                CONSTRAINT FK_E0C5DB4ACA2E7D4C FOREIGN KEY (assembly_id) REFERENCES app_catalog_assembly (id) ON DELETE CASCADE
        SQL);
        $this->addSql(<<<'SQL'
            ALTER TABLE
                app_catalog_position
            ADD
                CONSTRAINT FK_E0C5DB4A4584665A FOREIGN KEY (product_id) REFERENCES sylius_product (id) ON DELETE
            SET
                NULL
        SQL);
    }

    public function down(Schema $schema): void
    {
        $this->addSql('ALTER TABLE app_catalog_position DROP FOREIGN KEY FK_E0C5DB4A4584665A');
        $this->addSql('ALTER TABLE app_catalog_position DROP FOREIGN KEY FK_E0C5DB4ACA2E7D4C');
        $this->addSql('ALTER TABLE app_catalog_assembly DROP FOREIGN KEY FK_BCE0D0B4F6B75B26');
        $this->addSql('DROP TABLE app_catalog_position');
        $this->addSql('DROP TABLE app_catalog_assembly');
        $this->addSql('DROP TABLE app_catalog_machine');
    }
}
