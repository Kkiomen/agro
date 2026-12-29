<?php

declare(strict_types=1);

namespace DoctrineMigrations;

use Doctrine\DBAL\Schema\Schema;
use Doctrine\Migrations\AbstractMigration;

final class Version20261229180000 extends AbstractMigration
{
    public function getDescription(): string
    {
        return 'AgroSello: silniki, warianty maszyn, dopasowanie czesci potwierdzane przez specjaliste, czesci podobne';
    }

    public function up(Schema $schema): void
    {
        $this->addSql('CREATE TABLE app_engine (id INT AUTO_INCREMENT NOT NULL, code VARCHAR(40) NOT NULL, brand VARCHAR(60) NOT NULL, cylinders SMALLINT NOT NULL, hint VARCHAR(200) DEFAULT NULL, UNIQUE INDEX app_engine_code (code), PRIMARY KEY (id)) DEFAULT CHARACTER SET utf8mb4');
        $this->addSql('CREATE TABLE app_machine_variant (id INT AUTO_INCREMENT NOT NULL, brand VARCHAR(60) NOT NULL, model VARCHAR(80) NOT NULL, name VARCHAR(100) NOT NULL, slug VARCHAR(120) NOT NULL, year_from SMALLINT DEFAULT NULL, year_to SMALLINT DEFAULT NULL, aliases VARCHAR(255) NOT NULL, color VARCHAR(20) NOT NULL, position INT NOT NULL, engine_id INT DEFAULT NULL, catalog_machine_id INT DEFAULT NULL, UNIQUE INDEX app_machine_variant_slug (slug), INDEX IDX_app_mv_engine (engine_id), INDEX IDX_app_mv_catalog (catalog_machine_id), PRIMARY KEY (id)) DEFAULT CHARACTER SET utf8mb4');
        $this->addSql('CREATE TABLE app_fitment (id INT AUTO_INCREMENT NOT NULL, place VARCHAR(40) NOT NULL, year_from SMALLINT DEFAULT NULL, year_to SMALLINT DEFAULT NULL, note VARCHAR(255) DEFAULT NULL, status VARCHAR(20) NOT NULL, source VARCHAR(80) DEFAULT NULL, decided_by VARCHAR(120) DEFAULT NULL, decided_at DATETIME DEFAULT NULL, product_id INT NOT NULL, variant_id INT DEFAULT NULL, engine_id INT DEFAULT NULL, INDEX IDX_app_fit_product (product_id), INDEX IDX_app_fit_variant (variant_id), INDEX IDX_app_fit_engine (engine_id), INDEX app_fitment_status (status), PRIMARY KEY (id)) DEFAULT CHARACTER SET utf8mb4');
        $this->addSql('CREATE TABLE app_similar_part (id INT AUTO_INCREMENT NOT NULL, difference VARCHAR(255) NOT NULL, added_by VARCHAR(120) NOT NULL, product_id INT NOT NULL, similar_id INT NOT NULL, INDEX IDX_app_sim_product (product_id), INDEX IDX_app_sim_similar (similar_id), UNIQUE INDEX app_similar_part_pair (product_id, similar_id), PRIMARY KEY (id)) DEFAULT CHARACTER SET utf8mb4');
        $this->addSql('ALTER TABLE app_machine_variant ADD CONSTRAINT FK_app_mv_engine FOREIGN KEY (engine_id) REFERENCES app_engine (id) ON DELETE SET NULL');
        $this->addSql('ALTER TABLE app_machine_variant ADD CONSTRAINT FK_app_mv_catalog FOREIGN KEY (catalog_machine_id) REFERENCES app_catalog_machine (id) ON DELETE SET NULL');
        $this->addSql('ALTER TABLE app_fitment ADD CONSTRAINT FK_app_fit_product FOREIGN KEY (product_id) REFERENCES sylius_product (id) ON DELETE CASCADE');
        $this->addSql('ALTER TABLE app_fitment ADD CONSTRAINT FK_app_fit_variant FOREIGN KEY (variant_id) REFERENCES app_machine_variant (id) ON DELETE CASCADE');
        $this->addSql('ALTER TABLE app_fitment ADD CONSTRAINT FK_app_fit_engine FOREIGN KEY (engine_id) REFERENCES app_engine (id) ON DELETE CASCADE');
        $this->addSql('ALTER TABLE app_similar_part ADD CONSTRAINT FK_app_sim_product FOREIGN KEY (product_id) REFERENCES sylius_product (id) ON DELETE CASCADE');
        $this->addSql('ALTER TABLE app_similar_part ADD CONSTRAINT FK_app_sim_similar FOREIGN KEY (similar_id) REFERENCES sylius_product (id) ON DELETE CASCADE');
        $this->addSql('ALTER TABLE app_customer_machine ADD variant_id INT DEFAULT NULL');
        $this->addSql('CREATE INDEX IDX_app_cm_variant ON app_customer_machine (variant_id)');
        $this->addSql('ALTER TABLE app_customer_machine ADD CONSTRAINT FK_app_cm_variant FOREIGN KEY (variant_id) REFERENCES app_machine_variant (id) ON DELETE SET NULL');
    }

    public function down(Schema $schema): void
    {
        $this->addSql('ALTER TABLE app_customer_machine DROP FOREIGN KEY FK_app_cm_variant');
        $this->addSql('DROP INDEX IDX_app_cm_variant ON app_customer_machine');
        $this->addSql('ALTER TABLE app_customer_machine DROP variant_id');
        foreach (['app_similar_part', 'app_fitment', 'app_machine_variant', 'app_engine'] as $table) {
            $this->addSql('DROP TABLE ' . $table);
        }
    }
}
