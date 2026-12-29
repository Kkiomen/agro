<?php

declare(strict_types=1);

namespace DoctrineMigrations;

use Doctrine\DBAL\Schema\Schema;
use Doctrine\Migrations\AbstractMigration;

/**
 * Katalogi czesci: produkt "zespol kompletny" przy zespole.
 */
final class Version20261220183000 extends AbstractMigration
{
    public function getDescription(): string
    {
        return 'Katalogi czesci: zespol kompletny (app_catalog_assembly.complete_product_id).';
    }

    public function up(Schema $schema): void
    {
        $this->addSql('ALTER TABLE app_catalog_assembly ADD complete_product_id INT DEFAULT NULL');
        $this->addSql('ALTER TABLE app_catalog_assembly ADD CONSTRAINT FK_APP_CATALOG_ASSEMBLY_PRODUCT FOREIGN KEY (complete_product_id) REFERENCES sylius_product (id) ON DELETE SET NULL');
        $this->addSql('CREATE INDEX IDX_BCE0D0B4351AD940 ON app_catalog_assembly (complete_product_id)');
    }

    public function down(Schema $schema): void
    {
        $this->addSql('ALTER TABLE app_catalog_assembly DROP FOREIGN KEY FK_APP_CATALOG_ASSEMBLY_PRODUCT');
        $this->addSql('DROP INDEX IDX_BCE0D0B4351AD940 ON app_catalog_assembly');
        $this->addSql('ALTER TABLE app_catalog_assembly DROP complete_product_id');
    }
}
