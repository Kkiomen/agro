<?php

declare(strict_types=1);

namespace DoctrineMigrations;

use Doctrine\DBAL\Schema\Schema;
use Doctrine\Migrations\AbstractMigration;

/**
 * AgroSello: numery zastepcze, jakosc/kaucja/wymiary czesci, stan u dostawcy, konta firmowe,
 * garaz klienta, zapytania ze zdjeciem, alerty dostepnosci, pytania o produkt, listy zakupowe i zestawy serwisowe.
 */
final class Version20261221000000 extends AbstractMigration
{
    public function getDescription(): string
    {
        return 'AgroSello: zamienniki, dostepnosc u dostawcy, B2B, garaz, zapytania, alerty, pytania, listy i zestawy';
    }

    public function up(Schema $schema): void
    {
        $this->addSql('CREATE TABLE app_part_number (id INT AUTO_INCREMENT NOT NULL, number VARCHAR(64) NOT NULL, normalized VARCHAR(64) NOT NULL, type VARCHAR(20) NOT NULL, brand VARCHAR(80) DEFAULT NULL, product_id INT NOT NULL, INDEX IDX_F6E5F97D4584665A (product_id), INDEX app_part_number_normalized (normalized), PRIMARY KEY (id)) DEFAULT CHARACTER SET utf8mb4');
        $this->addSql('CREATE TABLE app_customer_machine (id INT AUTO_INCREMENT NOT NULL, name VARCHAR(120) NOT NULL, label VARCHAR(120) DEFAULT NULL, year SMALLINT DEFAULT NULL, serial_number VARCHAR(60) DEFAULT NULL, created_at DATETIME NOT NULL, customer_id INT NOT NULL, catalog_machine_id INT DEFAULT NULL, INDEX IDX_9DE69A9B9395C3F3 (customer_id), INDEX IDX_9DE69A9B439DA9FD (catalog_machine_id), PRIMARY KEY (id)) DEFAULT CHARACTER SET utf8mb4');
        $this->addSql('CREATE TABLE app_part_inquiry (id INT AUTO_INCREMENT NOT NULL, name VARCHAR(120) NOT NULL, phone VARCHAR(30) NOT NULL, email VARCHAR(180) DEFAULT NULL, machine VARCHAR(160) NOT NULL, message LONGTEXT NOT NULL, photos JSON NOT NULL, status VARCHAR(20) NOT NULL, staff_note LONGTEXT DEFAULT NULL, created_at DATETIME NOT NULL, customer_id INT DEFAULT NULL, INDEX IDX_18EBEE7A9395C3F3 (customer_id), INDEX app_part_inquiry_status (status), PRIMARY KEY (id)) DEFAULT CHARACTER SET utf8mb4');
        $this->addSql('CREATE TABLE app_product_question (id INT AUTO_INCREMENT NOT NULL, author_name VARCHAR(80) NOT NULL, email VARCHAR(180) NOT NULL, question LONGTEXT NOT NULL, answer LONGTEXT DEFAULT NULL, published TINYINT DEFAULT 0 NOT NULL, created_at DATETIME NOT NULL, answered_at DATETIME DEFAULT NULL, product_id INT NOT NULL, INDEX IDX_E979C2784584665A (product_id), INDEX app_product_question_public (product_id, published), PRIMARY KEY (id)) DEFAULT CHARACTER SET utf8mb4');
        $this->addSql('CREATE TABLE app_service_kit (id INT AUTO_INCREMENT NOT NULL, name VARCHAR(160) NOT NULL, slug VARCHAR(160) NOT NULL, description LONGTEXT DEFAULT NULL, `interval` VARCHAR(80) DEFAULT NULL, discount_percent NUMERIC(5, 2) DEFAULT 0 NOT NULL, enabled TINYINT DEFAULT 1 NOT NULL, position INT DEFAULT 0 NOT NULL, machine_id INT DEFAULT NULL, UNIQUE INDEX UNIQ_2321CDD3989D9B62 (slug), INDEX IDX_2321CDD3F6B75B26 (machine_id), PRIMARY KEY (id)) DEFAULT CHARACTER SET utf8mb4');
        $this->addSql('CREATE TABLE app_service_kit_item (id INT AUTO_INCREMENT NOT NULL, quantity INT NOT NULL, position INT DEFAULT 0 NOT NULL, kit_id INT NOT NULL, product_id INT NOT NULL, INDEX IDX_8F6A3DE13A8E60EF (kit_id), INDEX IDX_8F6A3DE14584665A (product_id), PRIMARY KEY (id)) DEFAULT CHARACTER SET utf8mb4');
        $this->addSql('CREATE TABLE app_shopping_list (id INT AUTO_INCREMENT NOT NULL, name VARCHAR(120) NOT NULL, updated_at DATETIME NOT NULL, customer_id INT NOT NULL, INDEX IDX_A7BC99F59395C3F3 (customer_id), PRIMARY KEY (id)) DEFAULT CHARACTER SET utf8mb4');
        $this->addSql('CREATE TABLE app_shopping_list_item (id INT AUTO_INCREMENT NOT NULL, quantity INT NOT NULL, list_id INT NOT NULL, product_id INT NOT NULL, INDEX IDX_2FA0095C3DAE168B (list_id), INDEX IDX_2FA0095C4584665A (product_id), PRIMARY KEY (id)) DEFAULT CHARACTER SET utf8mb4');
        $this->addSql('CREATE TABLE app_stock_alert (id INT AUTO_INCREMENT NOT NULL, email VARCHAR(180) NOT NULL, locale_code VARCHAR(10) NOT NULL, created_at DATETIME NOT NULL, notified_at DATETIME DEFAULT NULL, product_id INT NOT NULL, INDEX IDX_D2087C8C4584665A (product_id), INDEX app_stock_alert_pending (notified_at), PRIMARY KEY (id)) DEFAULT CHARACTER SET utf8mb4');
        $this->addSql('ALTER TABLE app_part_number ADD CONSTRAINT FK_F6E5F97D4584665A FOREIGN KEY (product_id) REFERENCES sylius_product (id) ON DELETE CASCADE');
        $this->addSql('ALTER TABLE app_customer_machine ADD CONSTRAINT FK_9DE69A9B9395C3F3 FOREIGN KEY (customer_id) REFERENCES sylius_customer (id) ON DELETE CASCADE');
        $this->addSql('ALTER TABLE app_customer_machine ADD CONSTRAINT FK_9DE69A9B4E44A3D6 FOREIGN KEY (catalog_machine_id) REFERENCES app_catalog_machine (id) ON DELETE SET NULL');
        $this->addSql('ALTER TABLE app_part_inquiry ADD CONSTRAINT FK_18EBEE7A9395C3F3 FOREIGN KEY (customer_id) REFERENCES sylius_customer (id) ON DELETE SET NULL');
        $this->addSql('ALTER TABLE app_product_question ADD CONSTRAINT FK_E979C2784584665A FOREIGN KEY (product_id) REFERENCES sylius_product (id) ON DELETE CASCADE');
        $this->addSql('ALTER TABLE app_service_kit ADD CONSTRAINT FK_2321CDD3F6B75B26 FOREIGN KEY (machine_id) REFERENCES app_catalog_machine (id) ON DELETE SET NULL');
        $this->addSql('ALTER TABLE app_service_kit_item ADD CONSTRAINT FK_8F6A3DE13A8E60EF FOREIGN KEY (kit_id) REFERENCES app_service_kit (id) ON DELETE CASCADE');
        $this->addSql('ALTER TABLE app_service_kit_item ADD CONSTRAINT FK_8F6A3DE14584665A FOREIGN KEY (product_id) REFERENCES sylius_product (id) ON DELETE CASCADE');
        $this->addSql('ALTER TABLE app_shopping_list ADD CONSTRAINT FK_A7BC99F59395C3F3 FOREIGN KEY (customer_id) REFERENCES sylius_customer (id) ON DELETE CASCADE');
        $this->addSql('ALTER TABLE app_shopping_list_item ADD CONSTRAINT FK_2FA0095C3DAE168B FOREIGN KEY (list_id) REFERENCES app_shopping_list (id) ON DELETE CASCADE');
        $this->addSql('ALTER TABLE app_shopping_list_item ADD CONSTRAINT FK_2FA0095C4584665A FOREIGN KEY (product_id) REFERENCES sylius_product (id) ON DELETE CASCADE');
        $this->addSql('ALTER TABLE app_stock_alert ADD CONSTRAINT FK_D2087C8C4584665A FOREIGN KEY (product_id) REFERENCES sylius_product (id) ON DELETE CASCADE');
        $this->addSql('ALTER TABLE sylius_product_variant ADD supplier_on_hand INT DEFAULT NULL, ADD supplier_lead_days SMALLINT DEFAULT NULL, ADD supplier_updated_at DATETIME DEFAULT NULL');
        $this->addSql('ALTER TABLE sylius_product ADD part_quality VARCHAR(20) DEFAULT NULL, ADD interchange_group VARCHAR(64) DEFAULT NULL, ADD core_deposit INT DEFAULT NULL, ADD dim_inner DOUBLE PRECISION DEFAULT NULL, ADD dim_outer DOUBLE PRECISION DEFAULT NULL, ADD dim_width DOUBLE PRECISION DEFAULT NULL, ADD dim_length DOUBLE PRECISION DEFAULT NULL');
        $this->addSql('CREATE INDEX app_product_interchange_group ON sylius_product (interchange_group)');
        $this->addSql('ALTER TABLE sylius_customer ADD company_nip VARCHAR(10) DEFAULT NULL, ADD company_name VARCHAR(255) DEFAULT NULL, ADD b2b_requested_at DATETIME DEFAULT NULL, ADD payment_term_days SMALLINT DEFAULT NULL, ADD credit_limit INT DEFAULT NULL');
        $this->addSql('ALTER TABLE sylius_customer_group ADD discount_percent NUMERIC(5, 2) DEFAULT NULL, ADD show_net_prices TINYINT DEFAULT 0 NOT NULL');
    }

    public function down(Schema $schema): void
    {
        foreach (['app_part_number', 'app_customer_machine', 'app_part_inquiry', 'app_product_question', 'app_service_kit_item', 'app_service_kit', 'app_shopping_list_item', 'app_shopping_list', 'app_stock_alert'] as $table) {
            $this->addSql('DROP TABLE ' . $table);
        }
        $this->addSql('DROP INDEX app_product_interchange_group ON sylius_product');
        $this->addSql('ALTER TABLE sylius_product_variant DROP supplier_on_hand, DROP supplier_lead_days, DROP supplier_updated_at');
        $this->addSql('ALTER TABLE sylius_product DROP part_quality, DROP interchange_group, DROP core_deposit, DROP dim_inner, DROP dim_outer, DROP dim_width, DROP dim_length');
        $this->addSql('ALTER TABLE sylius_customer DROP company_nip, DROP company_name, DROP b2b_requested_at, DROP payment_term_days, DROP credit_limit');
        $this->addSql('ALTER TABLE sylius_customer_group DROP discount_percent, DROP show_net_prices');
    }
}
