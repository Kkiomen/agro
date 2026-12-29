<?php

declare(strict_types=1);

namespace DoctrineMigrations;

use Doctrine\DBAL\Schema\Schema;
use Doctrine\Migrations\AbstractMigration;

final class Version20261221010000 extends AbstractMigration
{
    public function getDescription(): string
    {
        return 'AgroSello: kolumna "interval" (slowo zastrzezone MySQL) -> service_interval';
    }

    public function up(Schema $schema): void
    {
        $this->addSql('ALTER TABLE app_service_kit CHANGE `interval` service_interval VARCHAR(80) DEFAULT NULL');
    }

    public function down(Schema $schema): void
    {
        $this->addSql('ALTER TABLE app_service_kit CHANGE service_interval `interval` VARCHAR(80) DEFAULT NULL');
    }
}
