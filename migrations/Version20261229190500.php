<?php

declare(strict_types=1);

namespace DoctrineMigrations;

use Doctrine\DBAL\Schema\Schema;
use Doctrine\Migrations\AbstractMigration;

final class Version20261229190500 extends AbstractMigration
{
    public function getDescription(): string
    {
        return 'AgroSello: katalogi czesci - dodatkowe numery, norma, kilka odnosnikow pozycji, nr rysunku zespolu';
    }

    public function up(Schema $schema): void
    {
        $this->addSql('ALTER TABLE app_catalog_position ADD additional_numbers VARCHAR(255) DEFAULT NULL, ADD standard VARCHAR(120) DEFAULT NULL, ADD extra_spots JSON DEFAULT NULL');
        $this->addSql('ALTER TABLE app_catalog_assembly ADD drawing_number VARCHAR(60) DEFAULT NULL');
    }

    public function down(Schema $schema): void
    {
        $this->addSql('ALTER TABLE app_catalog_position DROP additional_numbers, DROP standard, DROP extra_spots');
        $this->addSql('ALTER TABLE app_catalog_assembly DROP drawing_number');
    }
}
