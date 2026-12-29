<?php

declare(strict_types=1);

namespace DoctrineMigrations;

use Doctrine\DBAL\Schema\Schema;
use Doctrine\Migrations\AbstractMigration;

final class Version20261229200000 extends AbstractMigration
{
    public function getDescription(): string
    {
        return 'AgroSello: listy zakupowe dla klientow warsztatu - klient i auto/maszyna';
    }

    public function up(Schema $schema): void
    {
        $this->addSql('ALTER TABLE app_shopping_list ADD client_name VARCHAR(120) DEFAULT NULL, ADD vehicle VARCHAR(120) DEFAULT NULL');
    }

    public function down(Schema $schema): void
    {
        $this->addSql('ALTER TABLE app_shopping_list DROP client_name, DROP vehicle');
    }
}
