-- MySQL dump 10.13  Distrib 8.4.13, for Linux (x86_64)
--
-- Host: localhost    Database: sylius_dev
-- ------------------------------------------------------
-- Server version	8.4.13

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `app_catalog_assembly`
--

DROP TABLE IF EXISTS `app_catalog_assembly`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `app_catalog_assembly` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(160) NOT NULL,
  `slug` varchar(160) NOT NULL,
  `groupNumber` varchar(30) DEFAULT NULL,
  `diagram` varchar(255) NOT NULL,
  `note` longtext,
  `position` int NOT NULL,
  `enabled` tinyint NOT NULL,
  `machine_id` int NOT NULL,
  `complete_product_id` int DEFAULT NULL,
  `drawing_number` varchar(60) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `app_catalog_assembly_slug` (`machine_id`,`slug`),
  KEY `IDX_BCE0D0B4F6B75B26` (`machine_id`),
  KEY `IDX_BCE0D0B4351AD940` (`complete_product_id`),
  CONSTRAINT `FK_APP_CATALOG_ASSEMBLY_PRODUCT` FOREIGN KEY (`complete_product_id`) REFERENCES `sylius_product` (`id`) ON DELETE SET NULL,
  CONSTRAINT `FK_BCE0D0B4F6B75B26` FOREIGN KEY (`machine_id`) REFERENCES `app_catalog_machine` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=23 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `app_catalog_assembly`
--

LOCK TABLES `app_catalog_assembly` WRITE;
/*!40000 ALTER TABLE `app_catalog_assembly` DISABLE KEYS */;
INSERT INTO `app_catalog_assembly` VALUES (16,'Pompa wody','pompa-wody','13','media/catalog/demo/pompa-wodna.svg',NULL,0,1,13,88,NULL),(17,'Układ smarowania – filtr oleju','filtr-oleju','10','media/catalog/demo/filtr-oleju.svg',NULL,1,1,13,NULL,NULL),(18,'Siłownik hydrauliczny podnośnika','silownik-podnosnika','46','media/catalog/demo/silownik.svg','Sprawdź średnicę tłoka i skok przed zamówieniem.',2,1,13,90,NULL),(19,'Układ smarowania – filtr oleju','filtr-oleju','01','media/catalog/demo/filtr-oleju.svg',NULL,0,1,14,NULL,NULL),(20,'Pompa wody','pompa-wody','05','media/catalog/demo/pompa-wodna.svg',NULL,1,1,14,NULL,NULL),(22,'Zawieszenie kpl','zawieszenie','2','media/catalog/demo/kosiarka-zawieszenie.svg',NULL,0,1,18,NULL,'0133-030-500.20');
/*!40000 ALTER TABLE `app_catalog_assembly` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `app_catalog_machine`
--

DROP TABLE IF EXISTS `app_catalog_machine`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `app_catalog_machine` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(120) NOT NULL,
  `slug` varchar(120) NOT NULL,
  `brand` varchar(60) NOT NULL,
  `type` varchar(20) NOT NULL,
  `badge` varchar(12) NOT NULL,
  `subtitle` varchar(255) DEFAULT NULL,
  `description` longtext,
  `position` int NOT NULL,
  `enabled` tinyint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `app_catalog_machine_slug` (`slug`)
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `app_catalog_machine`
--

LOCK TABLES `app_catalog_machine` WRITE;
/*!40000 ALTER TABLE `app_catalog_machine` DISABLE KEYS */;
INSERT INTO `app_catalog_machine` VALUES (13,'MTZ-80 / MTZ-82','mtz-80-82','Belarus','tractor','MTZ','Silnik D-240 / D-243 · napęd 4x2 i 4x4','Katalog pokazowy. Rysunki są schematyczne – numery OEM i dane do uzupełnienia z katalogu producenta.',0,1),(14,'Ursus C-360','ursus-c-360','Ursus','tractor','C-360','Silnik S-4003 · także C-360-3P','Katalog pokazowy. Rysunki są schematyczne – numery i dane do uzupełnienia.',1,1),(15,'Zetor 5211–7745','zetor-5211-7745','Zetor','tractor','Zetor','Seria UR I',NULL,2,1),(16,'Prasa Sipma Z-224','prasa-z-224','Sipma','machine','Z-224','Prasa kostkująca',NULL,3,1),(18,'Kosiarka dyskowa KD 2620','kosiarka-dyskowa-kd-2620','Sipma','machine','KD 2620','Od numeru seryjnego 041200008','Wersja pokazowa. Rysunek jest opracowaniem własnym; numery i nazwy według katalogu części producenta (wydanie II 2022). Sklep nie jest przedstawicielem producenta.',-1,1);
/*!40000 ALTER TABLE `app_catalog_machine` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `app_catalog_position`
--

DROP TABLE IF EXISTS `app_catalog_position`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `app_catalog_position` (
  `id` int NOT NULL AUTO_INCREMENT,
  `number` varchar(10) NOT NULL,
  `x` double NOT NULL,
  `y` double NOT NULL,
  `name` varchar(200) NOT NULL,
  `oemNumber` varchar(120) DEFAULT NULL,
  `quantity` int NOT NULL,
  `note` varchar(255) DEFAULT NULL,
  `sortOrder` int NOT NULL,
  `assembly_id` int NOT NULL,
  `product_id` int DEFAULT NULL,
  `additional_numbers` varchar(255) DEFAULT NULL,
  `standard` varchar(120) DEFAULT NULL,
  `extra_spots` json DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_E0C5DB4ACA2E7D4C` (`assembly_id`),
  KEY `app_catalog_position_product` (`product_id`),
  CONSTRAINT `FK_E0C5DB4A4584665A` FOREIGN KEY (`product_id`) REFERENCES `sylius_product` (`id`) ON DELETE SET NULL,
  CONSTRAINT `FK_E0C5DB4ACA2E7D4C` FOREIGN KEY (`assembly_id`) REFERENCES `app_catalog_assembly` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=416 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `app_catalog_position`
--

LOCK TABLES `app_catalog_position` WRITE;
/*!40000 ALTER TABLE `app_catalog_position` DISABLE KEYS */;
INSERT INTO `app_catalog_position` VALUES (191,'1',9,10.9375,'Koło pasowe pompy wody','240-1307052',1,NULL,0,16,NULL,NULL,NULL,NULL),(192,'2',17.5,78.125,'Nakrętka koła pasowego M16x1,5','240-1307060',1,NULL,1,16,NULL,NULL,NULL,NULL),(193,'3',22,10.9375,'Podkładka','240-1307061',1,NULL,2,16,NULL,NULL,NULL,NULL),(194,'4',29,78.125,'Łożysko kulkowe 6206 2RS','6206-2RS',1,NULL,3,16,93,NULL,NULL,NULL),(195,'5',36.2,10.9375,'Tuleja dystansowa łożysk','240-1307035',1,NULL,4,16,NULL,NULL,NULL,NULL),(196,'6',44,78.125,'Łożysko kulkowe 6304 2RS','6304-2RS',1,NULL,5,16,NULL,NULL,NULL,NULL),(197,'7',58,10.9375,'Korpus pompy wody','240-1307015',1,NULL,6,16,NULL,NULL,NULL,NULL),(198,'8',74,78.125,'Uszczelniacz wałka pompy','240-1307040',1,NULL,7,16,100,NULL,NULL,NULL),(199,'9',81,10.9375,'Wirnik pompy wody','240-1307030',1,NULL,8,16,NULL,NULL,NULL,NULL),(200,'10',88,81.25,'Uszczelka korpusu pompy','240-1307020',1,NULL,9,16,NULL,NULL,NULL,NULL),(201,'11',95.8,10.9375,'Śruba M8x25','M8x25-8.8',6,NULL,10,16,NULL,NULL,NULL,NULL),(202,'12',68,87.5,'Wałek pompy z wpustem','240-1307025',1,NULL,11,16,NULL,NULL,NULL,NULL),(203,'13',59,73.4375,'Króciec odpływowy z uszczelką','240-1307070',1,NULL,12,16,NULL,NULL,NULL,NULL),(204,'1',13,14.375,'Głowica filtra oleju','240-1012010',1,NULL,0,17,NULL,NULL,NULL,NULL),(205,'2',13,26.5625,'Króciec gwintowany filtra','240-1012020',1,NULL,1,17,NULL,NULL,NULL,NULL),(206,'3',13,34.6875,'Uszczelka filtra','240-1012030',1,NULL,2,17,NULL,NULL,NULL,NULL),(207,'4',13,62.5,'Filtr oleju silnika','240-1012005',1,NULL,3,17,NULL,NULL,NULL,NULL),(208,'5',60,6.25,'Przewód olejowy do chłodnicy','240-1013050',1,NULL,4,17,NULL,NULL,NULL,NULL),(209,'6',80,37.1875,'Czujnik ciśnienia oleju','MM-358',1,NULL,5,17,NULL,NULL,NULL,NULL),(210,'7',60.4,87.8125,'Korek spustowy oleju M22x1,5','240-1009090',1,NULL,6,17,NULL,NULL,NULL,NULL),(211,'8',80,70.625,'Podkładka miedziana korka 22x27','CU-22x27',1,NULL,7,17,NULL,NULL,NULL,NULL),(212,'9',87,52.5,'Śruba mocująca głowicy M10x60','M10x60-8.8',2,NULL,8,17,NULL,NULL,NULL,NULL),(213,'1',7,81.25,'Sworzeń z zawleczką Ø25','S50-01',2,NULL,0,18,NULL,NULL,NULL,NULL),(214,'2',30,81.25,'Cylinder z uchem (rura)','S50-02',1,NULL,1,18,NULL,NULL,NULL,NULL),(215,'3',58.5,10.9375,'Pierścień uszczelniający tłoka','S50-03',1,NULL,2,18,NULL,NULL,NULL,NULL),(216,'4',63.8,81.25,'Tłok Ø50','S50-04',1,NULL,3,18,NULL,NULL,NULL,NULL),(217,'5',88,81.25,'Tłoczysko Ø32 z uchem','S50-05',1,NULL,4,18,NULL,NULL,NULL,NULL),(218,'6',78.1,10.9375,'Głowica prowadząca','S50-06',1,NULL,5,18,NULL,NULL,NULL,NULL),(219,'7',84.5,10.9375,'Zgarniacz tłoczyska','S50-07',1,NULL,6,18,NULL,NULL,NULL,NULL),(220,'8',70,81.25,'O-ring głowicy 42x4','OR-42x4',1,NULL,7,18,NULL,NULL,NULL,NULL),(221,'9',37.4,10.9375,'Szybkozłącze ISO-A 1/2\" (wtyczka)','ISO-A-12-M',1,NULL,8,18,102,NULL,NULL,NULL),(222,'10',60,10.9375,'Wąż hydrauliczny 2SN DN10 1000 mm','2SN-DN10-1000',1,NULL,9,18,91,NULL,NULL,NULL),(223,'1',13,14.375,'Głowica filtra oleju','46-1012010',1,NULL,0,19,NULL,NULL,NULL,NULL),(224,'2',13,26.5625,'Króciec gwintowany filtra','46-1012020',1,NULL,1,19,NULL,NULL,NULL,NULL),(225,'3',13,34.6875,'Uszczelka filtra','46-1012030',1,NULL,2,19,NULL,NULL,NULL,NULL),(226,'4',13,62.5,'Filtr oleju silnika','46-1012005',1,NULL,3,19,89,NULL,NULL,NULL),(227,'5',60,6.25,'Przewód olejowy do chłodnicy','46-1013050',1,NULL,4,19,NULL,NULL,NULL,NULL),(228,'6',80,37.1875,'Czujnik ciśnienia oleju','MM-358',1,NULL,5,19,NULL,NULL,NULL,NULL),(229,'7',60.4,87.8125,'Korek spustowy oleju M22x1,5','46-1009090',1,NULL,6,19,NULL,NULL,NULL,NULL),(230,'8',80,70.625,'Podkładka miedziana korka 22x27','CU-22x27',1,NULL,7,19,NULL,NULL,NULL,NULL),(231,'9',87,52.5,'Śruba mocująca głowicy M10x60','M10x60-8.8',2,NULL,8,19,NULL,NULL,NULL,NULL),(232,'1',9,10.9375,'Koło pasowe pompy wody','46-1307052',1,NULL,0,20,NULL,NULL,NULL,NULL),(233,'2',17.5,78.125,'Nakrętka koła pasowego M16x1,5','46-1307060',1,NULL,1,20,NULL,NULL,NULL,NULL),(234,'3',22,10.9375,'Podkładka','46-1307061',1,NULL,2,20,NULL,NULL,NULL,NULL),(235,'4',29,78.125,'Łożysko kulkowe 6206 2RS','6206-2RS',1,NULL,3,20,93,NULL,NULL,NULL),(236,'5',36.2,10.9375,'Tuleja dystansowa łożysk','46-1307035',1,NULL,4,20,NULL,NULL,NULL,NULL),(237,'6',44,78.125,'Łożysko kulkowe 6304 2RS','6304-2RS',1,NULL,5,20,NULL,NULL,NULL,NULL),(238,'7',58,10.9375,'Korpus pompy wody','46-1307015',1,NULL,6,20,NULL,NULL,NULL,NULL),(239,'8',74,78.125,'Uszczelniacz wałka pompy','46-1307040',1,NULL,7,20,NULL,NULL,NULL,NULL),(240,'9',81,10.9375,'Wirnik pompy wody','46-1307030',1,NULL,8,20,NULL,NULL,NULL,NULL),(241,'10',88,81.25,'Uszczelka korpusu pompy','46-1307020',1,NULL,9,20,NULL,NULL,NULL,NULL),(242,'11',95.8,10.9375,'Śruba M8x25','M8x25-8.8',6,NULL,10,20,NULL,NULL,NULL,NULL),(243,'12',68,87.5,'Wałek pompy z wpustem','46-1307025',1,NULL,11,20,NULL,NULL,NULL,NULL),(244,'13',59,73.4375,'Króciec odpływowy z uszczelką','46-1307070',1,NULL,12,20,NULL,NULL,NULL,NULL),(359,'1',7.5,30.6,'Wieszak','0075-010-144.00',1,NULL,0,22,NULL,NULL,NULL,NULL),(360,'2',88.75,7.49,'Sprężyna','0075-020-130.00',1,NULL,1,22,NULL,NULL,NULL,NULL),(361,'3',75,39.06,'Tuleja łożyska','0094-030-127.20',2,NULL,2,22,NULL,NULL,NULL,'[[91.25, 46.88]]'),(362,'4',97.29,56.64,'Dekiel','0094-030-184.00',1,NULL,3,22,NULL,NULL,NULL,NULL),(363,'5',70.83,36.46,'Tuleja ślizgowa','0094-030-192.00',2,NULL,4,22,NULL,NULL,NULL,'[[94.58, 51.43]]'),(364,'6',83.33,71.94,'Tulejka sprężyny','0094-050-111.10',1,NULL,5,22,NULL,NULL,NULL,NULL),(365,'7',87.5,73.24,'Sworzeń z otworem','0094-050-114.10',1,NULL,6,22,NULL,NULL,NULL,NULL),(366,'8',75,93.1,'Czop z gwintem','0094-050-115.10',1,NULL,7,22,NULL,NULL,NULL,NULL),(367,'9',13.75,52.08,'Czop zawieszenia','0133-030-110.00',2,NULL,8,22,NULL,NULL,NULL,'[[44.17, 73.57]]'),(368,'10',44.17,26.69,'Sworzeń','0133-030-134.00',1,NULL,9,22,NULL,NULL,NULL,NULL),(369,'11',26.33,23.57,'Tulejka','0133-030-136.00',1,NULL,10,22,NULL,NULL,NULL,NULL),(370,'12',46.46,3.91,'Sworzeń górny','0133-030-138.11',1,NULL,11,22,NULL,NULL,NULL,NULL),(371,'13',71.67,65.1,'Płaskownik-ucho lewe','0133-030-149.00',1,NULL,12,22,NULL,NULL,NULL,NULL),(372,'14',70.42,70.96,'Podkładka','0133-030-155.00',2,NULL,13,22,NULL,NULL,NULL,NULL),(373,'15',62.5,26.04,'Uszczelka samoprzylepna 20x3 mm L=8','0133-030-156.00',2,NULL,14,22,NULL,NULL,NULL,NULL),(374,'16',37.71,55.99,'Rama zawieszenia','0133-030-510.20',1,NULL,15,22,NULL,NULL,NULL,NULL),(375,'17',55.42,70.96,'Belka zawieszenia','0133-030-520.11',1,NULL,16,22,NULL,NULL,NULL,NULL),(376,'18',61.25,44.92,'Łącznik','0133-030-530.20',1,NULL,17,22,NULL,NULL,NULL,NULL),(377,'19',80.63,5.21,'Blokada postojowa','0133-030-540.00',1,NULL,18,22,NULL,NULL,NULL,NULL),(378,'20',41.04,21.48,'Łącznik krzyżowy','0133-030-550.00',1,NULL,19,22,NULL,NULL,NULL,NULL),(379,'21',60,6.84,'Uchwyt górny','0133-030-570.22',1,NULL,20,22,NULL,NULL,NULL,NULL),(380,'22',62.92,93.1,'Napęd WPM','0133-030-580.00',1,'Tablica 3',21,22,NULL,NULL,NULL,NULL),(381,'23',29.17,94.4,'Podpora spaw','0133-030-610.00',1,NULL,22,22,NULL,NULL,NULL,NULL),(382,'24',28.75,88.54,'Uchwyt spaw','0133-030-620.00',1,NULL,23,22,NULL,NULL,NULL,NULL),(383,'25',97.08,27.34,'Linka kpl','0133-030-630.00',1,NULL,24,22,NULL,NULL,NULL,NULL),(384,'26',93.13,79.75,'Śruba napinacza','0133-050-520.00',1,NULL,25,22,NULL,NULL,NULL,NULL),(385,'27',66.67,16.93,'Pierścień osadczy sprężynujący Z 35 x 2,5','0639-361-040',1,NULL,26,22,NULL,NULL,NULL,NULL),(386,'28',11.88,79.1,'Zawleczka 5 x 40 - St A3L','0651-610-053ZN',4,NULL,27,22,NULL,NULL,NULL,'[[49.38, 29.62], [70.83, 19.53], [70.83, 78.13]]'),(387,'29',41.04,91.15,'Przetyczka 17 x 45 A- St A3L','0651-610-074ZN',1,NULL,28,22,NULL,NULL,NULL,NULL),(388,'30',70.83,5.53,'Śruba M12 x 80 - 8,8 - A3L','0653-135-187ZN',1,NULL,29,22,NULL,NULL,NULL,NULL),(389,'31',30.92,73.24,'Nakrętka samozab. M 8- 8- A3L','0653-156-014ZN',1,NULL,30,22,NULL,NULL,NULL,NULL),(390,'32',16.67,8.79,'Nakrętka samozab. M12-8-A3L','0653-156-015ZN',2,NULL,31,22,NULL,NULL,NULL,'[[83.75, 20.18]]'),(391,'33',27.83,70.96,'Podkładka 8 - A3L','0653-182-061ZN',2,NULL,32,22,NULL,NULL,NULL,NULL),(392,'34',46.46,44.92,'Podkładka okrągła 20 A3L','0653-183-001ZN',4,NULL,33,22,NULL,NULL,NULL,'[[80.21, 27.34]]'),(393,'35',74.58,21.81,'Podkładka 13,5 - A3L (M12)','0653-183-047ZN',1,NULL,34,22,NULL,NULL,NULL,NULL),(394,'36',2.92,64.45,'Podkładka 23 - A3L','0653-184-004ZN',2,NULL,35,22,NULL,NULL,NULL,'[[67.71, 66.73]]'),(395,'37',74.17,72.92,'Podkładka Standard 16 NL A3L','0653-184-005ZN',2,NULL,36,22,NULL,NULL,NULL,NULL),(396,'38',64.38,11.39,'Podkładka okrągła 36 A3L','0653-185-009ZN',1,NULL,37,22,NULL,NULL,NULL,NULL),(397,'39',34.38,83.01,'Śruba M8 x 65 - 8.8 - A3L','0653-312-010ZN',1,NULL,38,22,NULL,NULL,NULL,NULL),(398,'40',79.17,73.24,'Śruba M16 x 50 - 8,8 - A3L','0653-314-006ZN',2,NULL,39,22,NULL,NULL,NULL,NULL),(399,'41',16.67,14,'Nakrętka sześciokątna M12-8-A3L','0653-323-022ZN',1,NULL,40,22,NULL,NULL,NULL,NULL),(400,'42',23.33,13.02,'Kołek sprężysty - 10 x 100 - St','0653-512-004',1,NULL,41,22,NULL,NULL,NULL,NULL),(401,'43',91.46,72.27,'Śruba M6 x 16 - 8,8 - B - A3L','0653-512-032ZN',4,NULL,42,22,NULL,NULL,NULL,NULL),(402,'44',12.5,73.57,'Kołek sprężysty - 8 x 80 - St','0653-512-038',2,NULL,43,22,NULL,NULL,NULL,'[[41.04, 64.13]]'),(403,'45',16.67,73.57,'Kołek sprężysty - 14 x 80 - St','0653-512-049',2,NULL,44,22,NULL,NULL,NULL,'[[36.67, 65.76]]'),(404,'46',29.17,30.92,'Kołek sprężysty - 6 x 40 - St','0653-512-112',1,NULL,45,22,NULL,NULL,NULL,NULL),(405,'47',13.33,97.01,'Kołek sprężysty - 8 x 50 - St','0653-512-115',2,NULL,46,22,NULL,NULL,NULL,'[[50.0, 74.22]]'),(406,'48',29.17,11.39,'Kołek sprężysty - 16 x 100 - St','0653-512-205',1,NULL,47,22,NULL,NULL,NULL,NULL),(407,'49',2.5,77.47,'Sworzeń B-22x75-St','0653-514-126ZN',2,NULL,48,22,NULL,NULL,NULL,'[[68.75, 83.98]]'),(408,'50',63.33,50.13,'Sworzeń B-20x120-St A3L','0653-514-170ZN',2,NULL,49,22,NULL,NULL,NULL,'[[84.58, 32.55]]'),(409,'51',52.5,54.04,'Smarowniczka St M6x1','0659-000-003',4,NULL,50,22,NULL,NULL,NULL,'[[87.5, 41.67]]'),(410,'52',21.67,26.04,'Smarowniczka St M8x1','0659-000-035',1,NULL,51,22,NULL,NULL,NULL,NULL),(411,'53',6.67,47.53,'Zawleczka 12 x 45 A- St A3L','0829-800-274',1,NULL,52,22,NULL,NULL,NULL,NULL),(412,'54',13.75,90.82,'Zawleczka','089-000992-0.091',1,NULL,53,22,NULL,NULL,NULL,NULL),(413,'55',18.75,69.01,'Zaślepka kwadratowa 40x40x5 (czarna)','1362-690-085',1,NULL,54,22,NULL,NULL,NULL,NULL),(414,'56',76.04,78.45,'Sprężyna napinacza','5184-050-110.00',1,NULL,55,22,NULL,NULL,NULL,NULL),(415,'57',13.96,83.98,'Przetyczka','8912-010-102.00',1,NULL,56,22,NULL,NULL,NULL,NULL);
/*!40000 ALTER TABLE `app_catalog_position` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `app_customer_machine`
--

DROP TABLE IF EXISTS `app_customer_machine`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `app_customer_machine` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(120) NOT NULL,
  `label` varchar(120) DEFAULT NULL,
  `year` smallint DEFAULT NULL,
  `serial_number` varchar(60) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `customer_id` int NOT NULL,
  `catalog_machine_id` int DEFAULT NULL,
  `variant_id` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_9DE69A9B9395C3F3` (`customer_id`),
  KEY `IDX_9DE69A9B439DA9FD` (`catalog_machine_id`),
  KEY `IDX_app_cm_variant` (`variant_id`),
  CONSTRAINT `FK_9DE69A9B4E44A3D6` FOREIGN KEY (`catalog_machine_id`) REFERENCES `app_catalog_machine` (`id`) ON DELETE SET NULL,
  CONSTRAINT `FK_9DE69A9B9395C3F3` FOREIGN KEY (`customer_id`) REFERENCES `sylius_customer` (`id`) ON DELETE CASCADE,
  CONSTRAINT `FK_app_cm_variant` FOREIGN KEY (`variant_id`) REFERENCES `app_machine_variant` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `app_customer_machine`
--

LOCK TABLES `app_customer_machine` WRITE;
/*!40000 ALTER TABLE `app_customer_machine` DISABLE KEYS */;
INSERT INTO `app_customer_machine` VALUES (1,'Ursus C-330',NULL,NULL,NULL,'2026-12-29 17:54:12',22,NULL,1),(2,'Ursus C-330M',NULL,NULL,NULL,'2026-12-29 17:54:12',22,NULL,2);
/*!40000 ALTER TABLE `app_customer_machine` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `app_engine`
--

DROP TABLE IF EXISTS `app_engine`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `app_engine` (
  `id` int NOT NULL AUTO_INCREMENT,
  `code` varchar(40) NOT NULL,
  `brand` varchar(60) NOT NULL,
  `cylinders` smallint NOT NULL,
  `hint` varchar(200) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `app_engine_code` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `app_engine`
--

LOCK TABLES `app_engine` WRITE;
/*!40000 ALTER TABLE `app_engine` DISABLE KEYS */;
INSERT INTO `app_engine` VALUES (1,'S-312','Ursus',2,'Dwa wtryskiwacze.'),(2,'S-4003','Ursus',4,'Cztery wtryskiwacze w rzędzie, dłuższa maska.'),(3,'AD3.152','Perkins',3,'Trzy wtryskiwacze, często napis „Perkins” na pokrywie.'),(4,'D-240','MMZ',4,'Oznaczenie D-240 na tabliczce bloku.'),(5,'D-243','MMZ',4,'Oznaczenie D-243 na tabliczce bloku.'),(6,'Z-5201','Zetor',3,'Trzy wtryskiwacze.'),(7,'Z-7201','Zetor',4,'Cztery wtryskiwacze.'),(8,'D-21','WTZ',2,'Silnik chłodzony powietrzem.'),(9,'SW-400','WSK',6,NULL);
/*!40000 ALTER TABLE `app_engine` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `app_fitment`
--

DROP TABLE IF EXISTS `app_fitment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `app_fitment` (
  `id` int NOT NULL AUTO_INCREMENT,
  `place` varchar(40) NOT NULL,
  `year_from` smallint DEFAULT NULL,
  `year_to` smallint DEFAULT NULL,
  `note` varchar(255) DEFAULT NULL,
  `status` varchar(20) NOT NULL,
  `source` varchar(80) DEFAULT NULL,
  `decided_by` varchar(120) DEFAULT NULL,
  `decided_at` datetime DEFAULT NULL,
  `product_id` int NOT NULL,
  `variant_id` int DEFAULT NULL,
  `engine_id` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_app_fit_product` (`product_id`),
  KEY `IDX_app_fit_variant` (`variant_id`),
  KEY `IDX_app_fit_engine` (`engine_id`),
  KEY `app_fitment_status` (`status`),
  CONSTRAINT `FK_app_fit_engine` FOREIGN KEY (`engine_id`) REFERENCES `app_engine` (`id`) ON DELETE CASCADE,
  CONSTRAINT `FK_app_fit_product` FOREIGN KEY (`product_id`) REFERENCES `sylius_product` (`id`) ON DELETE CASCADE,
  CONSTRAINT `FK_app_fit_variant` FOREIGN KEY (`variant_id`) REFERENCES `app_machine_variant` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=203 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `app_fitment`
--

LOCK TABLES `app_fitment` WRITE;
/*!40000 ALTER TABLE `app_fitment` DISABLE KEYS */;
INSERT INTO `app_fitment` VALUES (102,'przewod-gorny',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',112,1,NULL),(103,'przewod-gorny',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',112,2,NULL),(104,'przewod-dolny',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',113,1,NULL),(105,'przewod-dolny',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',113,2,NULL),(106,'przewod-termostatu',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',114,1,NULL),(107,'przewod-termostatu',NULL,NULL,NULL,'proposed','Plik dostawcy (dane pokazowe)',NULL,NULL,114,2,NULL),(108,'przewod-gorny',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',115,3,NULL),(109,'przewod-gorny',NULL,NULL,'Inny silnik i inne króćce. Do 3P zamów przewód AS-3P-G.','rejected','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',115,4,NULL),(110,'przewod-dolny',NULL,NULL,'Najczęściej wymieniany. Sprawdź też opaski.','confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',116,3,NULL),(111,'przewod-dolny',NULL,NULL,'Inny silnik i inne króćce. Do 3P zamów przewód AS-3P-D.','rejected','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',116,4,NULL),(112,'przewod-dolny',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',117,3,NULL),(113,'przewod-termostatu',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',118,3,NULL),(114,'komplet-przewodow',NULL,NULL,'Taniej niż trzy przewody osobno.','confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',119,3,NULL),(115,'pompa-wody',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',120,NULL,2),(116,'pompa-wody',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',121,NULL,2),(117,'pompa-wody',NULL,NULL,'C-360-3P ma silnik Perkins. Właściwa pompa: 41312874.','rejected','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',120,4,NULL),(118,'pompa-wody',NULL,NULL,'C-360-3P ma silnik Perkins. Właściwa pompa: 41312874.','rejected','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',121,4,NULL),(119,'chlodnica',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',122,3,NULL),(120,'chlodnica',NULL,NULL,NULL,'proposed','Plik dostawcy (dane pokazowe)',NULL,NULL,122,4,NULL),(121,'pasek-wentylatora',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',123,NULL,2),(122,'pompa-wody',NULL,NULL,'Koło na jeden pasek. Porównaj ze starą pompą.','confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',124,NULL,3),(123,'pompa-wody',NULL,NULL,'To pompa do wersji 3P (Perkins).','rejected','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',124,3,NULL),(124,'przewod-gorny',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',125,4,NULL),(125,'przewod-dolny',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',126,4,NULL),(126,'przewod-dolny',NULL,NULL,NULL,'proposed','Plik dostawcy (dane pokazowe)',NULL,NULL,126,5,NULL),(127,'termostat',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',127,NULL,3),(128,'przewod-gorny',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',128,6,NULL),(129,'przewod-gorny',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',128,7,NULL),(130,'przewod-dolny',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',129,6,NULL),(131,'przewod-dolny',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',129,7,NULL),(132,'przewod-dolny',NULL,NULL,NULL,'proposed','Plik dostawcy (dane pokazowe)',NULL,NULL,129,11,NULL),(133,'chlodnica',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',131,6,NULL),(134,'chlodnica',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',131,7,NULL),(135,'chlodnica',NULL,NULL,NULL,'proposed','Plik dostawcy (dane pokazowe)',NULL,NULL,131,11,NULL),(136,'przewod-gorny',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',132,8,NULL),(137,'przewod-gorny',NULL,NULL,NULL,'proposed','Plik dostawcy (dane pokazowe)',NULL,NULL,132,9,NULL),(138,'przewod-dolny',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',133,9,NULL),(139,'przewod-dolny',NULL,NULL,NULL,'proposed','Plik dostawcy (dane pokazowe)',NULL,NULL,133,8,NULL),(140,'filtr-oleju',NULL,NULL,'Wymiana co 250 mth.','confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',89,NULL,2),(141,'filtr-oleju',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',111,NULL,2),(142,'filtr-oleju',NULL,NULL,'C-360-3P ma silnik Perkins. Właściwy filtr: AS-FO-3P.','rejected','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',89,4,NULL),(143,'filtr-oleju',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',134,NULL,3),(144,'filtr-paliwa',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',135,NULL,2),(145,'filtr-paliwa',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',135,NULL,1),(146,'filtr-powietrza',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',137,8,NULL),(147,'filtr-powietrza',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',137,9,NULL),(148,'rozrusznik',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',139,NULL,2),(149,'alternator',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',140,NULL,2),(150,'alternator',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',140,NULL,1),(151,'akumulator',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',96,6,NULL),(152,'akumulator',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',96,7,NULL),(153,'akumulator',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',96,3,NULL),(154,'akumulator',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',96,9,NULL),(155,'akumulator',NULL,NULL,NULL,'proposed','Plik dostawcy (dane pokazowe)',NULL,NULL,96,8,NULL),(156,'szczeki-hamulcowe',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',142,3,NULL),(157,'szczeki-hamulcowe',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',142,4,NULL),(158,'tarcza-hamulcowa',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',143,6,NULL),(159,'tarcza-hamulcowa',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',143,7,NULL),(160,'tarcza-hamulcowa',NULL,NULL,NULL,'proposed','Plik dostawcy (dane pokazowe)',NULL,NULL,143,11,NULL),(161,'tarcza-sprzegla',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',144,3,NULL),(162,'tarcza-sprzegla',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',145,6,NULL),(163,'tarcza-sprzegla',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',145,7,NULL),(164,'pompa-hydrauliczna',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',146,1,NULL),(165,'pompa-hydrauliczna',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',146,2,NULL),(166,'pompa-hydrauliczna',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',146,3,NULL),(167,'pompa-hydrauliczna',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',146,4,NULL),(168,'pompa-hydrauliczna',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',147,6,NULL),(169,'pompa-hydrauliczna',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',147,7,NULL),(170,'pasek',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',94,13,NULL),(171,'uszczelniacz',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',100,6,NULL),(172,'uszczelniacz',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',100,12,NULL),(173,'silownik',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',90,NULL,NULL),(174,'waz-hydrauliczny',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',91,NULL,NULL),(175,'szybkozlacze',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',102,NULL,NULL),(176,'olej',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',97,NULL,NULL),(177,'oswietlenie',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',95,NULL,NULL),(178,'wal',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',92,NULL,NULL),(179,'lozysko',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',93,NULL,NULL),(180,'lozysko',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',107,NULL,NULL),(181,'lozysko',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',108,NULL,NULL),(182,'lozysko',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',109,NULL,NULL),(183,'zab',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',99,NULL,NULL),(184,'noz',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',98,NULL,NULL),(185,'pompa-wody',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',88,NULL,4),(186,'pompa-wody',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',104,NULL,4),(187,'pompa-wody',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',105,NULL,4),(188,'termostat',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',130,NULL,4),(189,'filtr-paliwa',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',136,NULL,4),(190,'filtr-powietrza',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',138,NULL,4),(191,'rozrusznik',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',101,NULL,4),(192,'rozrusznik',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',106,NULL,4),(193,'alternator',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',141,NULL,4),(194,'pompa-wody',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',88,NULL,5),(195,'pompa-wody',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',104,NULL,5),(196,'pompa-wody',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',105,NULL,5),(197,'termostat',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',130,NULL,5),(198,'filtr-paliwa',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',136,NULL,5),(199,'filtr-powietrza',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',138,NULL,5),(200,'rozrusznik',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',101,NULL,5),(201,'rozrusznik',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',106,NULL,5),(202,'alternator',NULL,NULL,NULL,'confirmed','Dane pokazowe','Specjalista AgroSello','2026-12-29 17:44:15',141,NULL,5);
/*!40000 ALTER TABLE `app_fitment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `app_machine_variant`
--

DROP TABLE IF EXISTS `app_machine_variant`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `app_machine_variant` (
  `id` int NOT NULL AUTO_INCREMENT,
  `brand` varchar(60) NOT NULL,
  `model` varchar(80) NOT NULL,
  `name` varchar(100) NOT NULL,
  `slug` varchar(120) NOT NULL,
  `year_from` smallint DEFAULT NULL,
  `year_to` smallint DEFAULT NULL,
  `aliases` varchar(255) NOT NULL,
  `color` varchar(20) NOT NULL,
  `position` int NOT NULL,
  `engine_id` int DEFAULT NULL,
  `catalog_machine_id` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `app_machine_variant_slug` (`slug`),
  KEY `IDX_app_mv_engine` (`engine_id`),
  KEY `IDX_app_mv_catalog` (`catalog_machine_id`),
  CONSTRAINT `FK_app_mv_catalog` FOREIGN KEY (`catalog_machine_id`) REFERENCES `app_catalog_machine` (`id`) ON DELETE SET NULL,
  CONSTRAINT `FK_app_mv_engine` FOREIGN KEY (`engine_id`) REFERENCES `app_engine` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `app_machine_variant`
--

LOCK TABLES `app_machine_variant` WRITE;
/*!40000 ALTER TABLE `app_machine_variant` DISABLE KEYS */;
INSERT INTO `app_machine_variant` VALUES (1,'Ursus','C-330','C-330','ursus-c-330',NULL,NULL,'C-330, C330, 330','red',0,1,NULL),(2,'Ursus','C-330M','C-330M','ursus-c-330m',NULL,NULL,'C-330M, C330 M','red',1,1,NULL),(3,'Ursus','C-360','C-360','ursus-c-360',NULL,NULL,'C-360, C360, 360','orange',2,2,14),(4,'Ursus','C-360','C-360-3P','ursus-c-360-3p',NULL,NULL,'C-360-3P, C360 3P, 360 3P, C-360, C360, 360','red-cab',3,3,NULL),(5,'Ursus','2812','2812','ursus-2812',NULL,NULL,'2812','red-cab',4,3,NULL),(6,'MTZ','80 / 82','80/82','mtz-80-82',NULL,NULL,'MTZ-80, MTZ-82, MTZ 80/82','blue-cab',5,4,13),(7,'MTZ','80 / 82','80/82 (D-243)','mtz-80-82-d243',NULL,NULL,'MTZ-80, MTZ-82, MTZ 80/82, D-243','red-cab',6,5,13),(8,'Zetor','5211','5211','zetor-5211',NULL,NULL,'5211','red-cab',7,6,NULL),(9,'Zetor','7211','7211','zetor-7211',NULL,NULL,'7211','red-cab',8,7,NULL),(10,'Massey Ferguson','MF 255','MF 255','massey-ferguson-255',NULL,NULL,'MF 255, MF255','red',9,3,NULL),(11,'Pronar','82A','82A','pronar-82a',NULL,NULL,'82A','red-cab',10,5,NULL),(12,'Władimirec','T-25A','T-25A','wladimirec-t-25a',NULL,NULL,'T-25A, T-25, T25','blue',11,8,NULL),(13,'Bizon','Z056','Z056 Super','bizon-z056',NULL,NULL,'Z056, Z-056','none',12,9,NULL),(14,'Sipma','Z-224','Z-224','sipma-z-224',NULL,NULL,'Z-224, Z224','none',13,NULL,16);
/*!40000 ALTER TABLE `app_machine_variant` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `app_part_inquiry`
--

DROP TABLE IF EXISTS `app_part_inquiry`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `app_part_inquiry` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(120) NOT NULL,
  `phone` varchar(30) NOT NULL,
  `email` varchar(180) DEFAULT NULL,
  `machine` varchar(160) NOT NULL,
  `message` longtext NOT NULL,
  `photos` json NOT NULL,
  `status` varchar(20) NOT NULL,
  `staff_note` longtext,
  `created_at` datetime NOT NULL,
  `customer_id` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_18EBEE7A9395C3F3` (`customer_id`),
  KEY `app_part_inquiry_status` (`status`),
  CONSTRAINT `FK_18EBEE7A9395C3F3` FOREIGN KEY (`customer_id`) REFERENCES `sylius_customer` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `app_part_inquiry`
--

LOCK TABLES `app_part_inquiry` WRITE;
/*!40000 ALTER TABLE `app_part_inquiry` DISABLE KEYS */;
INSERT INTO `app_part_inquiry` VALUES (1,'Adam','600 100 200',NULL,'Zetor 7745 1988','Pompa hydrauliczna cieknie, numer starty','[\"2026/12/3b717e26de1e1de48c72.png\"]','new',NULL,'2026-12-20 19:52:16',NULL);
/*!40000 ALTER TABLE `app_part_inquiry` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `app_part_number`
--

DROP TABLE IF EXISTS `app_part_number`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `app_part_number` (
  `id` int NOT NULL AUTO_INCREMENT,
  `number` varchar(64) NOT NULL,
  `normalized` varchar(64) NOT NULL,
  `type` varchar(20) NOT NULL,
  `brand` varchar(80) DEFAULT NULL,
  `product_id` int NOT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_F6E5F97D4584665A` (`product_id`),
  KEY `app_part_number_normalized` (`normalized`),
  CONSTRAINT `FK_F6E5F97D4584665A` FOREIGN KEY (`product_id`) REFERENCES `sylius_product` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=31 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `app_part_number`
--

LOCK TABLES `app_part_number` WRITE;
/*!40000 ALTER TABLE `app_part_number` DISABLE KEYS */;
INSERT INTO `app_part_number` VALUES (1,'240-1307010-A','2401307010A','oem','MTZ',88),(2,'240-1307010','2401307010','old',NULL,88),(3,'240-1307010-A','2401307010A','oem','MTZ',104),(4,'WP-240P','WP240P','manufacturer',NULL,104),(5,'240-1307010-A','2401307010A','oem','MTZ',105),(6,'WP-240E','WP240E','manufacturer',NULL,105),(7,'24.3708-01','24370801','oem','MTZ',106),(8,'ST-28R-REG','ST28RREG','manufacturer',NULL,106),(9,'6206-2RSH','62062RSH','manufacturer',NULL,107),(10,'6206-2RS','62062RS','replacement',NULL,107),(11,'180206','180206','old',NULL,107),(12,'6205-2RS','62052RS','manufacturer',NULL,108),(13,'180205','180205','old',NULL,108),(14,'6305-2RS','63052RS','manufacturer',NULL,109),(15,'180305','180305','old',NULL,109),(16,'85x110x10','85X110X10','manufacturer',NULL,110),(17,'50-110-111','50110111','oem','Ursus',111),(18,'FO-360E','FO360E','manufacturer',NULL,111),(19,'50-110-111','50110111','oem','Ursus',89),(20,'FO-360','FO360','old',NULL,89),(21,'24.3708-01','24370801','oem','MTZ',101),(22,'ST-28R','ST28R','manufacturer',NULL,101),(23,'6206-2RS','62062RS','manufacturer',NULL,93),(24,'6206 2RS1','62062RS1','replacement',NULL,93),(25,'180206','180206','old',NULL,93),(26,'85x110x12','85X110X12','manufacturer',NULL,100),(27,'17x1600','17X1600','manufacturer',NULL,94),(28,'B63','B63','replacement',NULL,94),(29,'2SN-10-1000-M18','2SN101000M18','manufacturer',NULL,91),(30,'CJ-50/32-200','CJ5032200','manufacturer',NULL,90);
/*!40000 ALTER TABLE `app_part_number` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `app_product_question`
--

DROP TABLE IF EXISTS `app_product_question`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `app_product_question` (
  `id` int NOT NULL AUTO_INCREMENT,
  `author_name` varchar(80) NOT NULL,
  `email` varchar(180) NOT NULL,
  `question` longtext NOT NULL,
  `answer` longtext,
  `published` tinyint NOT NULL DEFAULT '0',
  `created_at` datetime NOT NULL,
  `answered_at` datetime DEFAULT NULL,
  `product_id` int NOT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_E979C2784584665A` (`product_id`),
  KEY `app_product_question_public` (`product_id`,`published`),
  CONSTRAINT `FK_E979C2784584665A` FOREIGN KEY (`product_id`) REFERENCES `sylius_product` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `app_product_question`
--

LOCK TABLES `app_product_question` WRITE;
/*!40000 ALTER TABLE `app_product_question` DISABLE KEYS */;
INSERT INTO `app_product_question` VALUES (1,'Marek','demo@example.com','Czy ta pompa pasuje do MTZ-82 z silnikiem D-243 z 1992 roku?','Tak – pompa pasuje do silników D-240 i D-243 w MTZ-80/82. Przy zamówieniu warto wymienić też pasek klinowy, jeśli ma pęknięcia.',1,'2026-12-20 19:26:28','2026-12-20 19:26:28',88),(2,'Piotr','rolnik@agrosello.test','Czy pasuje do brony Unia 3 m?',NULL,0,'2026-12-20 19:52:41',NULL,99);
/*!40000 ALTER TABLE `app_product_question` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `app_service_kit`
--

DROP TABLE IF EXISTS `app_service_kit`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `app_service_kit` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(160) NOT NULL,
  `slug` varchar(160) NOT NULL,
  `description` longtext,
  `service_interval` varchar(80) DEFAULT NULL,
  `discount_percent` decimal(5,2) NOT NULL DEFAULT '0.00',
  `enabled` tinyint NOT NULL DEFAULT '1',
  `position` int NOT NULL DEFAULT '0',
  `machine_id` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_2321CDD3989D9B62` (`slug`),
  KEY `IDX_2321CDD3F6B75B26` (`machine_id`),
  CONSTRAINT `FK_2321CDD3F6B75B26` FOREIGN KEY (`machine_id`) REFERENCES `app_catalog_machine` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `app_service_kit`
--

LOCK TABLES `app_service_kit` WRITE;
/*!40000 ALTER TABLE `app_service_kit` DISABLE KEYS */;
INSERT INTO `app_service_kit` VALUES (1,'Przegląd Ursus C-360 – co 250 mth','przeglad-c360-250-mth','Filtr oleju, pasek klinowy i olej do uzupełnienia – podstawowy przegląd okresowy.','co 250 mth',5.00,1,0,14),(2,'Zestaw naprawczy pompy wody MTZ-80/82','naprawa-pompy-wody-mtz','Łożyska, simmering i pasek do regeneracji pompy wody zamiast kupowania nowej.','przy wycieku z pompy',7.00,1,1,13);
/*!40000 ALTER TABLE `app_service_kit` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `app_service_kit_item`
--

DROP TABLE IF EXISTS `app_service_kit_item`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `app_service_kit_item` (
  `id` int NOT NULL AUTO_INCREMENT,
  `quantity` int NOT NULL,
  `position` int NOT NULL DEFAULT '0',
  `kit_id` int NOT NULL,
  `product_id` int NOT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_8F6A3DE13A8E60EF` (`kit_id`),
  KEY `IDX_8F6A3DE14584665A` (`product_id`),
  CONSTRAINT `FK_8F6A3DE13A8E60EF` FOREIGN KEY (`kit_id`) REFERENCES `app_service_kit` (`id`) ON DELETE CASCADE,
  CONSTRAINT `FK_8F6A3DE14584665A` FOREIGN KEY (`product_id`) REFERENCES `sylius_product` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `app_service_kit_item`
--

LOCK TABLES `app_service_kit_item` WRITE;
/*!40000 ALTER TABLE `app_service_kit_item` DISABLE KEYS */;
INSERT INTO `app_service_kit_item` VALUES (1,1,0,1,89),(2,1,1,1,94),(3,1,2,1,97),(4,2,0,2,93),(5,1,1,2,100),(6,1,2,2,94);
/*!40000 ALTER TABLE `app_service_kit_item` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `app_shopping_list`
--

DROP TABLE IF EXISTS `app_shopping_list`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `app_shopping_list` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(120) NOT NULL,
  `updated_at` datetime NOT NULL,
  `customer_id` int NOT NULL,
  `client_name` varchar(120) DEFAULT NULL,
  `vehicle` varchar(120) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_A7BC99F59395C3F3` (`customer_id`),
  CONSTRAINT `FK_A7BC99F59395C3F3` FOREIGN KEY (`customer_id`) REFERENCES `sylius_customer` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `app_shopping_list`
--

LOCK TABLES `app_shopping_list` WRITE;
/*!40000 ALTER TABLE `app_shopping_list` DISABLE KEYS */;
INSERT INTO `app_shopping_list` VALUES (1,'Serwis MTZ klienta Kowalski','2026-12-20 19:48:34',22,NULL,NULL),(2,'Przegląd 250 h','2026-12-29 18:06:21',22,'Nowak','MTZ 82, 1995'),(3,'Zieliński – Zetor 7211','2026-12-29 18:32:45',22,'Zieliński','Zetor 7211');
/*!40000 ALTER TABLE `app_shopping_list` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `app_shopping_list_item`
--

DROP TABLE IF EXISTS `app_shopping_list_item`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `app_shopping_list_item` (
  `id` int NOT NULL AUTO_INCREMENT,
  `quantity` int NOT NULL,
  `list_id` int NOT NULL,
  `product_id` int NOT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_2FA0095C3DAE168B` (`list_id`),
  KEY `IDX_2FA0095C4584665A` (`product_id`),
  CONSTRAINT `FK_2FA0095C3DAE168B` FOREIGN KEY (`list_id`) REFERENCES `app_shopping_list` (`id`) ON DELETE CASCADE,
  CONSTRAINT `FK_2FA0095C4584665A` FOREIGN KEY (`product_id`) REFERENCES `sylius_product` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `app_shopping_list_item`
--

LOCK TABLES `app_shopping_list_item` WRITE;
/*!40000 ALTER TABLE `app_shopping_list_item` DISABLE KEYS */;
INSERT INTO `app_shopping_list_item` VALUES (1,2,1,88),(2,4,1,107),(3,2,2,88),(4,1,2,89),(7,9,3,106),(9,1,3,138);
/*!40000 ALTER TABLE `app_shopping_list_item` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `app_similar_part`
--

DROP TABLE IF EXISTS `app_similar_part`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `app_similar_part` (
  `id` int NOT NULL AUTO_INCREMENT,
  `difference` varchar(255) NOT NULL,
  `added_by` varchar(120) NOT NULL,
  `product_id` int NOT NULL,
  `similar_id` int NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `app_similar_part_pair` (`product_id`,`similar_id`),
  KEY `IDX_app_sim_product` (`product_id`),
  KEY `IDX_app_sim_similar` (`similar_id`),
  CONSTRAINT `FK_app_sim_product` FOREIGN KEY (`product_id`) REFERENCES `sylius_product` (`id`) ON DELETE CASCADE,
  CONSTRAINT `FK_app_sim_similar` FOREIGN KEY (`similar_id`) REFERENCES `sylius_product` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=24 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `app_similar_part`
--

LOCK TABLES `app_similar_part` WRITE;
/*!40000 ALTER TABLE `app_similar_part` DISABLE KEYS */;
INSERT INTO `app_similar_part` VALUES (13,'Do wersji C-360-3P z silnikiem Perkins. Inny kształt końcówek.','Specjalista AgroSello',116,126),(14,'Do C-360 z silnikiem S-4003. Inny kształt końcówek.','Specjalista AgroSello',126,116),(15,'Komplet trzech przewodów. Opłaca się, gdy stare są równie zużyte.','Specjalista AgroSello',116,119),(16,'Pompa do silnika Perkins (C-360-3P, MF 255). Nie jest zamiennikiem.','Specjalista AgroSello',120,124),(17,'Pompa do silnika S-4003 (C-360). Nie jest zamiennikiem.','Specjalista AgroSello',124,120),(18,'Te same średnice, węższy o 2 mm (10 zamiast 12 mm).','Specjalista AgroSello',100,110),(19,'Te same średnice, szerszy o 2 mm (12 zamiast 10 mm).','Specjalista AgroSello',110,100),(20,'Mniejsze: otwór 25 mm zamiast 30 mm, średnica 52 mm.','Specjalista AgroSello',93,108),(21,'Ta sama średnica zewnętrzna 62 mm, ale otwór 25 mm.','Specjalista AgroSello',93,109),(22,'Filtr do silnika Perkins (C-360-3P). Inny gwint.','Specjalista AgroSello',89,134),(23,'Przewód do C-360, dłuższy.','Specjalista AgroSello',112,115);
/*!40000 ALTER TABLE `app_similar_part` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `app_stock_alert`
--

DROP TABLE IF EXISTS `app_stock_alert`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `app_stock_alert` (
  `id` int NOT NULL AUTO_INCREMENT,
  `email` varchar(180) NOT NULL,
  `locale_code` varchar(10) NOT NULL,
  `created_at` datetime NOT NULL,
  `notified_at` datetime DEFAULT NULL,
  `product_id` int NOT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_D2087C8C4584665A` (`product_id`),
  KEY `app_stock_alert_pending` (`notified_at`),
  CONSTRAINT `FK_D2087C8C4584665A` FOREIGN KEY (`product_id`) REFERENCES `sylius_product` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `app_stock_alert`
--

LOCK TABLES `app_stock_alert` WRITE;
/*!40000 ALTER TABLE `app_stock_alert` DISABLE KEYS */;
INSERT INTO `app_stock_alert` VALUES (1,'rolnik@agrosello.test','pl_PL','2026-12-20 19:52:40','2026-12-20 19:53:09',99);
/*!40000 ALTER TABLE `app_stock_alert` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `messenger_messages`
--

DROP TABLE IF EXISTS `messenger_messages`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `messenger_messages` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `body` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `headers` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `queue_name` varchar(190) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` datetime NOT NULL COMMENT '(DC2Type:datetime_immutable)',
  `available_at` datetime NOT NULL COMMENT '(DC2Type:datetime_immutable)',
  `delivered_at` datetime DEFAULT NULL COMMENT '(DC2Type:datetime_immutable)',
  PRIMARY KEY (`id`),
  KEY `IDX_75EA56E0FB7336F0` (`queue_name`),
  KEY `IDX_75EA56E0E3BD61CE` (`available_at`),
  KEY `IDX_75EA56E016BA31DB` (`delivered_at`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `messenger_messages`
--

LOCK TABLES `messenger_messages` WRITE;
/*!40000 ALTER TABLE `messenger_messages` DISABLE KEYS */;
INSERT INTO `messenger_messages` VALUES (1,'O:36:\\\"Symfony\\\\Component\\\\Messenger\\\\Envelope\\\":2:{s:44:\\\"\\0Symfony\\\\Component\\\\Messenger\\\\Envelope\\0stamps\\\";a:1:{s:46:\\\"Symfony\\\\Component\\\\Messenger\\\\Stamp\\\\BusNameStamp\\\";a:1:{i:0;O:46:\\\"Symfony\\\\Component\\\\Messenger\\\\Stamp\\\\BusNameStamp\\\":1:{s:55:\\\"\\0Symfony\\\\Component\\\\Messenger\\\\Stamp\\\\BusNameStamp\\0busName\\\";s:18:\\\"sylius.command_bus\\\";}}}s:45:\\\"\\0Symfony\\\\Component\\\\Messenger\\\\Envelope\\0message\\\";O:82:\\\"Sylius\\\\Bundle\\\\CoreBundle\\\\CatalogPromotion\\\\Command\\\\ApplyCatalogPromotionsOnVariants\\\":1:{s:13:\\\"variantsCodes\\\";a:100:{i:0;a:1:{s:4:\\\"code\\\";s:32:\\\"Adventurous_Aurora_Cap-variant-0\\\";}i:1;a:1:{s:4:\\\"code\\\";s:24:\\\"Apollo_T_Shirt-variant-0\\\";}i:2;a:1:{s:4:\\\"code\\\";s:24:\\\"Apollo_T_Shirt-variant-1\\\";}i:3;a:1:{s:4:\\\"code\\\";s:24:\\\"Apollo_T_Shirt-variant-2\\\";}i:4;a:1:{s:4:\\\"code\\\";s:24:\\\"Apollo_T_Shirt-variant-3\\\";}i:5;a:1:{s:4:\\\"code\\\";s:24:\\\"Apollo_T_Shirt-variant-4\\\";}i:6;a:1:{s:4:\\\"code\\\";s:30:\\\"Aurora_Surge_T_Shirt-variant-0\\\";}i:7;a:1:{s:4:\\\"code\\\";s:30:\\\"Aurora_Surge_T_Shirt-variant-1\\\";}i:8;a:1:{s:4:\\\"code\\\";s:30:\\\"Aurora_Surge_T_Shirt-variant-2\\\";}i:9;a:1:{s:4:\\\"code\\\";s:30:\\\"Aurora_Surge_T_Shirt-variant-3\\\";}i:10;a:1:{s:4:\\\"code\\\";s:30:\\\"Aurora_Surge_T_Shirt-variant-4\\\";}i:11;a:1:{s:4:\\\"code\\\";s:27:\\\"Azure_Dream_Jeans-variant-0\\\";}i:12;a:1:{s:4:\\\"code\\\";s:27:\\\"Azure_Dream_Jeans-variant-1\\\";}i:13;a:1:{s:4:\\\"code\\\";s:27:\\\"Azure_Dream_Jeans-variant-2\\\";}i:14;a:1:{s:4:\\\"code\\\";s:27:\\\"Azure_Dream_Jeans-variant-3\\\";}i:15;a:1:{s:4:\\\"code\\\";s:27:\\\"Azure_Dream_Jeans-variant-4\\\";}i:16;a:1:{s:4:\\\"code\\\";s:30:\\\"Beach_Bonfire_Beauty-variant-0\\\";}i:17;a:1:{s:4:\\\"code\\\";s:30:\\\"Beach_Bonfire_Beauty-variant-1\\\";}i:18;a:1:{s:4:\\\"code\\\";s:31:\\\"Beach_Bonfire_Beauty-variant-10\\\";}i:19;a:1:{s:4:\\\"code\\\";s:31:\\\"Beach_Bonfire_Beauty-variant-11\\\";}i:20;a:1:{s:4:\\\"code\\\";s:31:\\\"Beach_Bonfire_Beauty-variant-12\\\";}i:21;a:1:{s:4:\\\"code\\\";s:31:\\\"Beach_Bonfire_Beauty-variant-13\\\";}i:22;a:1:{s:4:\\\"code\\\";s:31:\\\"Beach_Bonfire_Beauty-variant-14\\\";}i:23;a:1:{s:4:\\\"code\\\";s:30:\\\"Beach_Bonfire_Beauty-variant-2\\\";}i:24;a:1:{s:4:\\\"code\\\";s:30:\\\"Beach_Bonfire_Beauty-variant-3\\\";}i:25;a:1:{s:4:\\\"code\\\";s:30:\\\"Beach_Bonfire_Beauty-variant-4\\\";}i:26;a:1:{s:4:\\\"code\\\";s:30:\\\"Beach_Bonfire_Beauty-variant-5\\\";}i:27;a:1:{s:4:\\\"code\\\";s:30:\\\"Beach_Bonfire_Beauty-variant-6\\\";}i:28;a:1:{s:4:\\\"code\\\";s:30:\\\"Beach_Bonfire_Beauty-variant-7\\\";}i:29;a:1:{s:4:\\\"code\\\";s:30:\\\"Beach_Bonfire_Beauty-variant-8\\\";}i:30;a:1:{s:4:\\\"code\\\";s:30:\\\"Beach_Bonfire_Beauty-variant-9\\\";}i:31;a:1:{s:4:\\\"code\\\";s:31:\\\"Beachside_Bliss_Jeans-variant-0\\\";}i:32;a:1:{s:4:\\\"code\\\";s:31:\\\"Beachside_Bliss_Jeans-variant-1\\\";}i:33;a:1:{s:4:\\\"code\\\";s:31:\\\"Beachside_Bliss_Jeans-variant-2\\\";}i:34;a:1:{s:4:\\\"code\\\";s:31:\\\"Beachside_Bliss_Jeans-variant-3\\\";}i:35;a:1:{s:4:\\\"code\\\";s:31:\\\"Beachside_Bliss_Jeans-variant-4\\\";}i:36;a:1:{s:4:\\\"code\\\";s:34:\\\"Beachside_Twilight_Jeans-variant-0\\\";}i:37;a:1:{s:4:\\\"code\\\";s:34:\\\"Beachside_Twilight_Jeans-variant-1\\\";}i:38;a:1:{s:4:\\\"code\\\";s:34:\\\"Beachside_Twilight_Jeans-variant-2\\\";}i:39;a:1:{s:4:\\\"code\\\";s:34:\\\"Beachside_Twilight_Jeans-variant-3\\\";}i:40;a:1:{s:4:\\\"code\\\";s:34:\\\"Beachside_Twilight_Jeans-variant-4\\\";}i:41;a:1:{s:4:\\\"code\\\";s:29:\\\"Blissful_Breeze_Cap-variant-0\\\";}i:42;a:1:{s:4:\\\"code\\\";s:27:\\\"Boho_Beach_Breeze-variant-0\\\";}i:43;a:1:{s:4:\\\"code\\\";s:27:\\\"Boho_Beach_Breeze-variant-1\\\";}i:44;a:1:{s:4:\\\"code\\\";s:28:\\\"Boho_Beach_Breeze-variant-10\\\";}i:45;a:1:{s:4:\\\"code\\\";s:28:\\\"Boho_Beach_Breeze-variant-11\\\";}i:46;a:1:{s:4:\\\"code\\\";s:28:\\\"Boho_Beach_Breeze-variant-12\\\";}i:47;a:1:{s:4:\\\"code\\\";s:28:\\\"Boho_Beach_Breeze-variant-13\\\";}i:48;a:1:{s:4:\\\"code\\\";s:28:\\\"Boho_Beach_Breeze-variant-14\\\";}i:49;a:1:{s:4:\\\"code\\\";s:27:\\\"Boho_Beach_Breeze-variant-2\\\";}i:50;a:1:{s:4:\\\"code\\\";s:27:\\\"Boho_Beach_Breeze-variant-3\\\";}i:51;a:1:{s:4:\\\"code\\\";s:27:\\\"Boho_Beach_Breeze-variant-4\\\";}i:52;a:1:{s:4:\\\"code\\\";s:27:\\\"Boho_Beach_Breeze-variant-5\\\";}i:53;a:1:{s:4:\\\"code\\\";s:27:\\\"Boho_Beach_Breeze-variant-6\\\";}i:54;a:1:{s:4:\\\"code\\\";s:27:\\\"Boho_Beach_Breeze-variant-7\\\";}i:55;a:1:{s:4:\\\"code\\\";s:27:\\\"Boho_Beach_Breeze-variant-8\\\";}i:56;a:1:{s:4:\\\"code\\\";s:27:\\\"Boho_Beach_Breeze-variant-9\\\";}i:57;a:1:{s:4:\\\"code\\\";s:24:\\\"Bold_Beach_Cap-variant-0\\\";}i:58;a:1:{s:4:\\\"code\\\";s:28:\\\"Casual_Coastal_Cap-variant-0\\\";}i:59;a:1:{s:4:\\\"code\\\";s:35:\\\"Celestial_Harmony_T_Shirt-variant-0\\\";}i:60;a:1:{s:4:\\\"code\\\";s:35:\\\"Celestial_Harmony_T_Shirt-variant-1\\\";}i:61;a:1:{s:4:\\\"code\\\";s:35:\\\"Celestial_Harmony_T_Shirt-variant-2\\\";}i:62;a:1:{s:4:\\\"code\\\";s:35:\\\"Celestial_Harmony_T_Shirt-variant-3\\\";}i:63;a:1:{s:4:\\\"code\\\";s:35:\\\"Celestial_Harmony_T_Shirt-variant-4\\\";}i:64;a:1:{s:4:\\\"code\\\";s:29:\\\"Classic_Coastal_Cap-variant-0\\\";}i:65;a:1:{s:4:\\\"code\\\";s:33:\\\"Classic_Summer_Elegance-variant-0\\\";}i:66;a:1:{s:4:\\\"code\\\";s:33:\\\"Classic_Summer_Elegance-variant-1\\\";}i:67;a:1:{s:4:\\\"code\\\";s:34:\\\"Classic_Summer_Elegance-variant-10\\\";}i:68;a:1:{s:4:\\\"code\\\";s:34:\\\"Classic_Summer_Elegance-variant-11\\\";}i:69;a:1:{s:4:\\\"code\\\";s:34:\\\"Classic_Summer_Elegance-variant-12\\\";}i:70;a:1:{s:4:\\\"code\\\";s:34:\\\"Classic_Summer_Elegance-variant-13\\\";}i:71;a:1:{s:4:\\\"code\\\";s:34:\\\"Classic_Summer_Elegance-variant-14\\\";}i:72;a:1:{s:4:\\\"code\\\";s:33:\\\"Classic_Summer_Elegance-variant-2\\\";}i:73;a:1:{s:4:\\\"code\\\";s:33:\\\"Classic_Summer_Elegance-variant-3\\\";}i:74;a:1:{s:4:\\\"code\\\";s:33:\\\"Classic_Summer_Elegance-variant-4\\\";}i:75;a:1:{s:4:\\\"code\\\";s:33:\\\"Classic_Summer_Elegance-variant-5\\\";}i:76;a:1:{s:4:\\\"code\\\";s:33:\\\"Classic_Summer_Elegance-variant-6\\\";}i:77;a:1:{s:4:\\\"code\\\";s:33:\\\"Classic_Summer_Elegance-variant-7\\\";}i:78;a:1:{s:4:\\\"code\\\";s:33:\\\"Classic_Summer_Elegance-variant-8\\\";}i:79;a:1:{s:4:\\\"code\\\";s:33:\\\"Classic_Summer_Elegance-variant-9\\\";}i:80;a:1:{s:4:\\\"code\\\";s:29:\\\"Coastal_Bliss_Jeans-variant-0\\\";}i:81;a:1:{s:4:\\\"code\\\";s:29:\\\"Coastal_Bliss_Jeans-variant-1\\\";}i:82;a:1:{s:4:\\\"code\\\";s:29:\\\"Coastal_Bliss_Jeans-variant-2\\\";}i:83;a:1:{s:4:\\\"code\\\";s:29:\\\"Coastal_Bliss_Jeans-variant-3\\\";}i:84;a:1:{s:4:\\\"code\\\";s:29:\\\"Coastal_Bliss_Jeans-variant-4\\\";}i:85;a:1:{s:4:\\\"code\\\";s:29:\\\"Comet_Pulse_T_Shirt-variant-0\\\";}i:86;a:1:{s:4:\\\"code\\\";s:29:\\\"Comet_Pulse_T_Shirt-variant-1\\\";}i:87;a:1:{s:4:\\\"code\\\";s:29:\\\"Comet_Pulse_T_Shirt-variant-2\\\";}i:88;a:1:{s:4:\\\"code\\\";s:29:\\\"Comet_Pulse_T_Shirt-variant-3\\\";}i:89;a:1:{s:4:\\\"code\\\";s:29:\\\"Comet_Pulse_T_Shirt-variant-4\\\";}i:90;a:1:{s:4:\\\"code\\\";s:27:\\\"Cool_Breeze_Jeans-variant-0\\\";}i:91;a:1:{s:4:\\\"code\\\";s:27:\\\"Cool_Breeze_Jeans-variant-1\\\";}i:92;a:1:{s:4:\\\"code\\\";s:27:\\\"Cool_Breeze_Jeans-variant-2\\\";}i:93;a:1:{s:4:\\\"code\\\";s:27:\\\"Cool_Breeze_Jeans-variant-3\\\";}i:94;a:1:{s:4:\\\"code\\\";s:27:\\\"Cool_Breeze_Jeans-variant-4\\\";}i:95;a:1:{s:4:\\\"code\\\";s:25:\\\"Coral_Reef_Chic-variant-0\\\";}i:96;a:1:{s:4:\\\"code\\\";s:25:\\\"Coral_Reef_Chic-variant-1\\\";}i:97;a:1:{s:4:\\\"code\\\";s:26:\\\"Coral_Reef_Chic-variant-10\\\";}i:98;a:1:{s:4:\\\"code\\\";s:26:\\\"Coral_Reef_Chic-variant-11\\\";}i:99;a:1:{s:4:\\\"code\\\";s:26:\\\"Coral_Reef_Chic-variant-12\\\";}}}}','[]','default','2026-12-20 17:02:08','2026-12-20 17:02:08',NULL),(2,'O:36:\\\"Symfony\\\\Component\\\\Messenger\\\\Envelope\\\":2:{s:44:\\\"\\0Symfony\\\\Component\\\\Messenger\\\\Envelope\\0stamps\\\";a:1:{s:46:\\\"Symfony\\\\Component\\\\Messenger\\\\Stamp\\\\BusNameStamp\\\";a:1:{i:0;O:46:\\\"Symfony\\\\Component\\\\Messenger\\\\Stamp\\\\BusNameStamp\\\":1:{s:55:\\\"\\0Symfony\\\\Component\\\\Messenger\\\\Stamp\\\\BusNameStamp\\0busName\\\";s:18:\\\"sylius.command_bus\\\";}}}s:45:\\\"\\0Symfony\\\\Component\\\\Messenger\\\\Envelope\\0message\\\";O:82:\\\"Sylius\\\\Bundle\\\\CoreBundle\\\\CatalogPromotion\\\\Command\\\\ApplyCatalogPromotionsOnVariants\\\":1:{s:13:\\\"variantsCodes\\\";a:100:{i:0;a:1:{s:4:\\\"code\\\";s:26:\\\"Coral_Reef_Chic-variant-13\\\";}i:1;a:1:{s:4:\\\"code\\\";s:26:\\\"Coral_Reef_Chic-variant-14\\\";}i:2;a:1:{s:4:\\\"code\\\";s:25:\\\"Coral_Reef_Chic-variant-2\\\";}i:3;a:1:{s:4:\\\"code\\\";s:25:\\\"Coral_Reef_Chic-variant-3\\\";}i:4;a:1:{s:4:\\\"code\\\";s:25:\\\"Coral_Reef_Chic-variant-4\\\";}i:5;a:1:{s:4:\\\"code\\\";s:25:\\\"Coral_Reef_Chic-variant-5\\\";}i:6;a:1:{s:4:\\\"code\\\";s:25:\\\"Coral_Reef_Chic-variant-6\\\";}i:7;a:1:{s:4:\\\"code\\\";s:25:\\\"Coral_Reef_Chic-variant-7\\\";}i:8;a:1:{s:4:\\\"code\\\";s:25:\\\"Coral_Reef_Chic-variant-8\\\";}i:9;a:1:{s:4:\\\"code\\\";s:25:\\\"Coral_Reef_Chic-variant-9\\\";}i:10;a:1:{s:4:\\\"code\\\";s:30:\\\"Cosmic_Drift_T_Shirt-variant-0\\\";}i:11;a:1:{s:4:\\\"code\\\";s:30:\\\"Cosmic_Drift_T_Shirt-variant-1\\\";}i:12;a:1:{s:4:\\\"code\\\";s:30:\\\"Cosmic_Drift_T_Shirt-variant-2\\\";}i:13;a:1:{s:4:\\\"code\\\";s:30:\\\"Cosmic_Drift_T_Shirt-variant-3\\\";}i:14;a:1:{s:4:\\\"code\\\";s:30:\\\"Cosmic_Drift_T_Shirt-variant-4\\\";}i:15;a:1:{s:4:\\\"code\\\";s:24:\\\"Denim_Daydream-variant-0\\\";}i:16;a:1:{s:4:\\\"code\\\";s:24:\\\"Denim_Daydream-variant-1\\\";}i:17;a:1:{s:4:\\\"code\\\";s:25:\\\"Denim_Daydream-variant-10\\\";}i:18;a:1:{s:4:\\\"code\\\";s:25:\\\"Denim_Daydream-variant-11\\\";}i:19;a:1:{s:4:\\\"code\\\";s:25:\\\"Denim_Daydream-variant-12\\\";}i:20;a:1:{s:4:\\\"code\\\";s:25:\\\"Denim_Daydream-variant-13\\\";}i:21;a:1:{s:4:\\\"code\\\";s:25:\\\"Denim_Daydream-variant-14\\\";}i:22;a:1:{s:4:\\\"code\\\";s:24:\\\"Denim_Daydream-variant-2\\\";}i:23;a:1:{s:4:\\\"code\\\";s:24:\\\"Denim_Daydream-variant-3\\\";}i:24;a:1:{s:4:\\\"code\\\";s:24:\\\"Denim_Daydream-variant-4\\\";}i:25;a:1:{s:4:\\\"code\\\";s:24:\\\"Denim_Daydream-variant-5\\\";}i:26;a:1:{s:4:\\\"code\\\";s:24:\\\"Denim_Daydream-variant-6\\\";}i:27;a:1:{s:4:\\\"code\\\";s:24:\\\"Denim_Daydream-variant-7\\\";}i:28;a:1:{s:4:\\\"code\\\";s:24:\\\"Denim_Daydream-variant-8\\\";}i:29;a:1:{s:4:\\\"code\\\";s:24:\\\"Denim_Daydream-variant-9\\\";}i:30;a:1:{s:4:\\\"code\\\";s:26:\\\"Dynamic_Dawn_Cap-variant-0\\\";}i:31;a:1:{s:4:\\\"code\\\";s:28:\\\"Elegant_Escape_Cap-variant-0\\\";}i:32;a:1:{s:4:\\\"code\\\";s:32:\\\"Ethereal_Drift_T_Shirt-variant-0\\\";}i:33;a:1:{s:4:\\\"code\\\";s:32:\\\"Ethereal_Drift_T_Shirt-variant-1\\\";}i:34;a:1:{s:4:\\\"code\\\";s:32:\\\"Ethereal_Drift_T_Shirt-variant-2\\\";}i:35;a:1:{s:4:\\\"code\\\";s:32:\\\"Ethereal_Drift_T_Shirt-variant-3\\\";}i:36;a:1:{s:4:\\\"code\\\";s:32:\\\"Ethereal_Drift_T_Shirt-variant-4\\\";}i:37;a:1:{s:4:\\\"code\\\";s:27:\\\"Evening_Star_Gown-variant-0\\\";}i:38;a:1:{s:4:\\\"code\\\";s:27:\\\"Evening_Star_Gown-variant-1\\\";}i:39;a:1:{s:4:\\\"code\\\";s:28:\\\"Evening_Star_Gown-variant-10\\\";}i:40;a:1:{s:4:\\\"code\\\";s:28:\\\"Evening_Star_Gown-variant-11\\\";}i:41;a:1:{s:4:\\\"code\\\";s:28:\\\"Evening_Star_Gown-variant-12\\\";}i:42;a:1:{s:4:\\\"code\\\";s:28:\\\"Evening_Star_Gown-variant-13\\\";}i:43;a:1:{s:4:\\\"code\\\";s:28:\\\"Evening_Star_Gown-variant-14\\\";}i:44;a:1:{s:4:\\\"code\\\";s:27:\\\"Evening_Star_Gown-variant-2\\\";}i:45;a:1:{s:4:\\\"code\\\";s:27:\\\"Evening_Star_Gown-variant-3\\\";}i:46;a:1:{s:4:\\\"code\\\";s:27:\\\"Evening_Star_Gown-variant-4\\\";}i:47;a:1:{s:4:\\\"code\\\";s:27:\\\"Evening_Star_Gown-variant-5\\\";}i:48;a:1:{s:4:\\\"code\\\";s:27:\\\"Evening_Star_Gown-variant-6\\\";}i:49;a:1:{s:4:\\\"code\\\";s:27:\\\"Evening_Star_Gown-variant-7\\\";}i:50;a:1:{s:4:\\\"code\\\";s:27:\\\"Evening_Star_Gown-variant-8\\\";}i:51;a:1:{s:4:\\\"code\\\";s:27:\\\"Evening_Star_Gown-variant-9\\\";}i:52;a:1:{s:4:\\\"code\\\";s:30:\\\"Festival_Ruffle_Wrap-variant-0\\\";}i:53;a:1:{s:4:\\\"code\\\";s:30:\\\"Festival_Ruffle_Wrap-variant-1\\\";}i:54;a:1:{s:4:\\\"code\\\";s:31:\\\"Festival_Ruffle_Wrap-variant-10\\\";}i:55;a:1:{s:4:\\\"code\\\";s:31:\\\"Festival_Ruffle_Wrap-variant-11\\\";}i:56;a:1:{s:4:\\\"code\\\";s:31:\\\"Festival_Ruffle_Wrap-variant-12\\\";}i:57;a:1:{s:4:\\\"code\\\";s:31:\\\"Festival_Ruffle_Wrap-variant-13\\\";}i:58;a:1:{s:4:\\\"code\\\";s:31:\\\"Festival_Ruffle_Wrap-variant-14\\\";}i:59;a:1:{s:4:\\\"code\\\";s:30:\\\"Festival_Ruffle_Wrap-variant-2\\\";}i:60;a:1:{s:4:\\\"code\\\";s:30:\\\"Festival_Ruffle_Wrap-variant-3\\\";}i:61;a:1:{s:4:\\\"code\\\";s:30:\\\"Festival_Ruffle_Wrap-variant-4\\\";}i:62;a:1:{s:4:\\\"code\\\";s:30:\\\"Festival_Ruffle_Wrap-variant-5\\\";}i:63;a:1:{s:4:\\\"code\\\";s:30:\\\"Festival_Ruffle_Wrap-variant-6\\\";}i:64;a:1:{s:4:\\\"code\\\";s:30:\\\"Festival_Ruffle_Wrap-variant-7\\\";}i:65;a:1:{s:4:\\\"code\\\";s:30:\\\"Festival_Ruffle_Wrap-variant-8\\\";}i:66;a:1:{s:4:\\\"code\\\";s:30:\\\"Festival_Ruffle_Wrap-variant-9\\\";}i:67;a:1:{s:4:\\\"code\\\";s:29:\\\"Floral_Garden_Party-variant-0\\\";}i:68;a:1:{s:4:\\\"code\\\";s:29:\\\"Floral_Garden_Party-variant-1\\\";}i:69;a:1:{s:4:\\\"code\\\";s:30:\\\"Floral_Garden_Party-variant-10\\\";}i:70;a:1:{s:4:\\\"code\\\";s:30:\\\"Floral_Garden_Party-variant-11\\\";}i:71;a:1:{s:4:\\\"code\\\";s:30:\\\"Floral_Garden_Party-variant-12\\\";}i:72;a:1:{s:4:\\\"code\\\";s:30:\\\"Floral_Garden_Party-variant-13\\\";}i:73;a:1:{s:4:\\\"code\\\";s:30:\\\"Floral_Garden_Party-variant-14\\\";}i:74;a:1:{s:4:\\\"code\\\";s:29:\\\"Floral_Garden_Party-variant-2\\\";}i:75;a:1:{s:4:\\\"code\\\";s:29:\\\"Floral_Garden_Party-variant-3\\\";}i:76;a:1:{s:4:\\\"code\\\";s:29:\\\"Floral_Garden_Party-variant-4\\\";}i:77;a:1:{s:4:\\\"code\\\";s:29:\\\"Floral_Garden_Party-variant-5\\\";}i:78;a:1:{s:4:\\\"code\\\";s:29:\\\"Floral_Garden_Party-variant-6\\\";}i:79;a:1:{s:4:\\\"code\\\";s:29:\\\"Floral_Garden_Party-variant-7\\\";}i:80;a:1:{s:4:\\\"code\\\";s:29:\\\"Floral_Garden_Party-variant-8\\\";}i:81;a:1:{s:4:\\\"code\\\";s:29:\\\"Floral_Garden_Party-variant-9\\\";}i:82;a:1:{s:4:\\\"code\\\";s:33:\\\"Galactic_Breeze_T_Shirt-variant-0\\\";}i:83;a:1:{s:4:\\\"code\\\";s:33:\\\"Galactic_Breeze_T_Shirt-variant-1\\\";}i:84;a:1:{s:4:\\\"code\\\";s:33:\\\"Galactic_Breeze_T_Shirt-variant-2\\\";}i:85;a:1:{s:4:\\\"code\\\";s:33:\\\"Galactic_Breeze_T_Shirt-variant-3\\\";}i:86;a:1:{s:4:\\\"code\\\";s:33:\\\"Galactic_Breeze_T_Shirt-variant-4\\\";}i:87;a:1:{s:4:\\\"code\\\";s:32:\\\"Galactic_Pulse_T_Shirt-variant-0\\\";}i:88;a:1:{s:4:\\\"code\\\";s:32:\\\"Galactic_Pulse_T_Shirt-variant-1\\\";}i:89;a:1:{s:4:\\\"code\\\";s:32:\\\"Galactic_Pulse_T_Shirt-variant-2\\\";}i:90;a:1:{s:4:\\\"code\\\";s:32:\\\"Galactic_Pulse_T_Shirt-variant-3\\\";}i:91;a:1:{s:4:\\\"code\\\";s:32:\\\"Galactic_Pulse_T_Shirt-variant-4\\\";}i:92;a:1:{s:4:\\\"code\\\";s:30:\\\"Golden_Horizon_Jeans-variant-0\\\";}i:93;a:1:{s:4:\\\"code\\\";s:30:\\\"Golden_Horizon_Jeans-variant-1\\\";}i:94;a:1:{s:4:\\\"code\\\";s:30:\\\"Golden_Horizon_Jeans-variant-2\\\";}i:95;a:1:{s:4:\\\"code\\\";s:30:\\\"Golden_Horizon_Jeans-variant-3\\\";}i:96;a:1:{s:4:\\\"code\\\";s:30:\\\"Golden_Horizon_Jeans-variant-4\\\";}i:97;a:1:{s:4:\\\"code\\\";s:32:\\\"Harmonious_Horizon_Cap-variant-0\\\";}i:98;a:1:{s:4:\\\"code\\\";s:36:\\\"Inspiring_Illumination_Cap-variant-0\\\";}i:99;a:1:{s:4:\\\"code\\\";s:35:\\\"Lemonade_Stand_Sweetheart-variant-0\\\";}}}}','[]','default','2026-12-20 17:02:08','2026-12-20 17:02:08',NULL),(3,'O:36:\\\"Symfony\\\\Component\\\\Messenger\\\\Envelope\\\":2:{s:44:\\\"\\0Symfony\\\\Component\\\\Messenger\\\\Envelope\\0stamps\\\";a:1:{s:46:\\\"Symfony\\\\Component\\\\Messenger\\\\Stamp\\\\BusNameStamp\\\";a:1:{i:0;O:46:\\\"Symfony\\\\Component\\\\Messenger\\\\Stamp\\\\BusNameStamp\\\":1:{s:55:\\\"\\0Symfony\\\\Component\\\\Messenger\\\\Stamp\\\\BusNameStamp\\0busName\\\";s:18:\\\"sylius.command_bus\\\";}}}s:45:\\\"\\0Symfony\\\\Component\\\\Messenger\\\\Envelope\\0message\\\";O:82:\\\"Sylius\\\\Bundle\\\\CoreBundle\\\\CatalogPromotion\\\\Command\\\\ApplyCatalogPromotionsOnVariants\\\":1:{s:13:\\\"variantsCodes\\\";a:100:{i:0;a:1:{s:4:\\\"code\\\";s:35:\\\"Lemonade_Stand_Sweetheart-variant-1\\\";}i:1;a:1:{s:4:\\\"code\\\";s:36:\\\"Lemonade_Stand_Sweetheart-variant-10\\\";}i:2;a:1:{s:4:\\\"code\\\";s:36:\\\"Lemonade_Stand_Sweetheart-variant-11\\\";}i:3;a:1:{s:4:\\\"code\\\";s:36:\\\"Lemonade_Stand_Sweetheart-variant-12\\\";}i:4;a:1:{s:4:\\\"code\\\";s:36:\\\"Lemonade_Stand_Sweetheart-variant-13\\\";}i:5;a:1:{s:4:\\\"code\\\";s:36:\\\"Lemonade_Stand_Sweetheart-variant-14\\\";}i:6;a:1:{s:4:\\\"code\\\";s:35:\\\"Lemonade_Stand_Sweetheart-variant-2\\\";}i:7;a:1:{s:4:\\\"code\\\";s:35:\\\"Lemonade_Stand_Sweetheart-variant-3\\\";}i:8;a:1:{s:4:\\\"code\\\";s:35:\\\"Lemonade_Stand_Sweetheart-variant-4\\\";}i:9;a:1:{s:4:\\\"code\\\";s:35:\\\"Lemonade_Stand_Sweetheart-variant-5\\\";}i:10;a:1:{s:4:\\\"code\\\";s:35:\\\"Lemonade_Stand_Sweetheart-variant-6\\\";}i:11;a:1:{s:4:\\\"code\\\";s:35:\\\"Lemonade_Stand_Sweetheart-variant-7\\\";}i:12;a:1:{s:4:\\\"code\\\";s:35:\\\"Lemonade_Stand_Sweetheart-variant-8\\\";}i:13;a:1:{s:4:\\\"code\\\";s:35:\\\"Lemonade_Stand_Sweetheart-variant-9\\\";}i:14;a:1:{s:4:\\\"code\\\";s:29:\\\"Lively_Luminous_Cap-variant-0\\\";}i:15;a:1:{s:4:\\\"code\\\";s:28:\\\"Lunar_Echo_T_Shirt-variant-0\\\";}i:16;a:1:{s:4:\\\"code\\\";s:28:\\\"Lunar_Echo_T_Shirt-variant-1\\\";}i:17;a:1:{s:4:\\\"code\\\";s:28:\\\"Lunar_Echo_T_Shirt-variant-2\\\";}i:18;a:1:{s:4:\\\"code\\\";s:28:\\\"Lunar_Echo_T_Shirt-variant-3\\\";}i:19;a:1:{s:4:\\\"code\\\";s:28:\\\"Lunar_Echo_T_Shirt-variant-4\\\";}i:20;a:1:{s:4:\\\"code\\\";s:28:\\\"Lunar_Wave_T_Shirt-variant-0\\\";}i:21;a:1:{s:4:\\\"code\\\";s:28:\\\"Lunar_Wave_T_Shirt-variant-1\\\";}i:22;a:1:{s:4:\\\"code\\\";s:28:\\\"Lunar_Wave_T_Shirt-variant-2\\\";}i:23;a:1:{s:4:\\\"code\\\";s:28:\\\"Lunar_Wave_T_Shirt-variant-3\\\";}i:24;a:1:{s:4:\\\"code\\\";s:28:\\\"Lunar_Wave_T_Shirt-variant-4\\\";}i:25;a:1:{s:4:\\\"code\\\";s:29:\\\"Meteor_Echo_T_Shirt-variant-0\\\";}i:26;a:1:{s:4:\\\"code\\\";s:29:\\\"Meteor_Echo_T_Shirt-variant-1\\\";}i:27;a:1:{s:4:\\\"code\\\";s:29:\\\"Meteor_Echo_T_Shirt-variant-2\\\";}i:28;a:1:{s:4:\\\"code\\\";s:29:\\\"Meteor_Echo_T_Shirt-variant-3\\\";}i:29;a:1:{s:4:\\\"code\\\";s:29:\\\"Meteor_Echo_T_Shirt-variant-4\\\";}i:30;a:1:{s:4:\\\"code\\\";s:31:\\\"Meteor_Shower_T_Shirt-variant-0\\\";}i:31;a:1:{s:4:\\\"code\\\";s:31:\\\"Meteor_Shower_T_Shirt-variant-1\\\";}i:32;a:1:{s:4:\\\"code\\\";s:31:\\\"Meteor_Shower_T_Shirt-variant-2\\\";}i:33;a:1:{s:4:\\\"code\\\";s:31:\\\"Meteor_Shower_T_Shirt-variant-3\\\";}i:34;a:1:{s:4:\\\"code\\\";s:31:\\\"Meteor_Shower_T_Shirt-variant-4\\\";}i:35;a:1:{s:4:\\\"code\\\";s:27:\\\"Minty_Fresh_Jeans-variant-0\\\";}i:36;a:1:{s:4:\\\"code\\\";s:27:\\\"Minty_Fresh_Jeans-variant-1\\\";}i:37;a:1:{s:4:\\\"code\\\";s:27:\\\"Minty_Fresh_Jeans-variant-2\\\";}i:38;a:1:{s:4:\\\"code\\\";s:27:\\\"Minty_Fresh_Jeans-variant-3\\\";}i:39;a:1:{s:4:\\\"code\\\";s:27:\\\"Minty_Fresh_Jeans-variant-4\\\";}i:40;a:1:{s:4:\\\"code\\\";s:30:\\\"Nebula_Dream_T_Shirt-variant-0\\\";}i:41;a:1:{s:4:\\\"code\\\";s:30:\\\"Nebula_Dream_T_Shirt-variant-1\\\";}i:42;a:1:{s:4:\\\"code\\\";s:30:\\\"Nebula_Dream_T_Shirt-variant-2\\\";}i:43;a:1:{s:4:\\\"code\\\";s:30:\\\"Nebula_Dream_T_Shirt-variant-3\\\";}i:44;a:1:{s:4:\\\"code\\\";s:30:\\\"Nebula_Dream_T_Shirt-variant-4\\\";}i:45;a:1:{s:4:\\\"code\\\";s:30:\\\"Nebula_Surge_T_Shirt-variant-0\\\";}i:46;a:1:{s:4:\\\"code\\\";s:30:\\\"Nebula_Surge_T_Shirt-variant-1\\\";}i:47;a:1:{s:4:\\\"code\\\";s:30:\\\"Nebula_Surge_T_Shirt-variant-2\\\";}i:48;a:1:{s:4:\\\"code\\\";s:30:\\\"Nebula_Surge_T_Shirt-variant-3\\\";}i:49;a:1:{s:4:\\\"code\\\";s:30:\\\"Nebula_Surge_T_Shirt-variant-4\\\";}i:50;a:1:{s:4:\\\"code\\\";s:29:\\\"Ocean_Breeze_Beauty-variant-0\\\";}i:51;a:1:{s:4:\\\"code\\\";s:29:\\\"Ocean_Breeze_Beauty-variant-1\\\";}i:52;a:1:{s:4:\\\"code\\\";s:30:\\\"Ocean_Breeze_Beauty-variant-10\\\";}i:53;a:1:{s:4:\\\"code\\\";s:30:\\\"Ocean_Breeze_Beauty-variant-11\\\";}i:54;a:1:{s:4:\\\"code\\\";s:30:\\\"Ocean_Breeze_Beauty-variant-12\\\";}i:55;a:1:{s:4:\\\"code\\\";s:30:\\\"Ocean_Breeze_Beauty-variant-13\\\";}i:56;a:1:{s:4:\\\"code\\\";s:30:\\\"Ocean_Breeze_Beauty-variant-14\\\";}i:57;a:1:{s:4:\\\"code\\\";s:29:\\\"Ocean_Breeze_Beauty-variant-2\\\";}i:58;a:1:{s:4:\\\"code\\\";s:29:\\\"Ocean_Breeze_Beauty-variant-3\\\";}i:59;a:1:{s:4:\\\"code\\\";s:29:\\\"Ocean_Breeze_Beauty-variant-4\\\";}i:60;a:1:{s:4:\\\"code\\\";s:29:\\\"Ocean_Breeze_Beauty-variant-5\\\";}i:61;a:1:{s:4:\\\"code\\\";s:29:\\\"Ocean_Breeze_Beauty-variant-6\\\";}i:62;a:1:{s:4:\\\"code\\\";s:29:\\\"Ocean_Breeze_Beauty-variant-7\\\";}i:63;a:1:{s:4:\\\"code\\\";s:29:\\\"Ocean_Breeze_Beauty-variant-8\\\";}i:64;a:1:{s:4:\\\"code\\\";s:29:\\\"Ocean_Breeze_Beauty-variant-9\\\";}i:65;a:1:{s:4:\\\"code\\\";s:26:\\\"Ocean_Wave_Jeans-variant-0\\\";}i:66;a:1:{s:4:\\\"code\\\";s:26:\\\"Ocean_Wave_Jeans-variant-1\\\";}i:67;a:1:{s:4:\\\"code\\\";s:26:\\\"Ocean_Wave_Jeans-variant-2\\\";}i:68;a:1:{s:4:\\\"code\\\";s:26:\\\"Ocean_Wave_Jeans-variant-3\\\";}i:69;a:1:{s:4:\\\"code\\\";s:26:\\\"Ocean_Wave_Jeans-variant-4\\\";}i:70;a:1:{s:4:\\\"code\\\";s:29:\\\"Ocean_Whisper_Jeans-variant-0\\\";}i:71;a:1:{s:4:\\\"code\\\";s:29:\\\"Ocean_Whisper_Jeans-variant-1\\\";}i:72;a:1:{s:4:\\\"code\\\";s:29:\\\"Ocean_Whisper_Jeans-variant-2\\\";}i:73;a:1:{s:4:\\\"code\\\";s:29:\\\"Ocean_Whisper_Jeans-variant-3\\\";}i:74;a:1:{s:4:\\\"code\\\";s:29:\\\"Ocean_Whisper_Jeans-variant-4\\\";}i:75;a:1:{s:4:\\\"code\\\";s:31:\\\"Oceanic_Harmony_Jeans-variant-0\\\";}i:76;a:1:{s:4:\\\"code\\\";s:31:\\\"Oceanic_Harmony_Jeans-variant-1\\\";}i:77;a:1:{s:4:\\\"code\\\";s:31:\\\"Oceanic_Harmony_Jeans-variant-2\\\";}i:78;a:1:{s:4:\\\"code\\\";s:31:\\\"Oceanic_Harmony_Jeans-variant-3\\\";}i:79;a:1:{s:4:\\\"code\\\";s:31:\\\"Oceanic_Harmony_Jeans-variant-4\\\";}i:80;a:1:{s:4:\\\"code\\\";s:29:\\\"Palm_Paradise_Jeans-variant-0\\\";}i:81;a:1:{s:4:\\\"code\\\";s:29:\\\"Palm_Paradise_Jeans-variant-1\\\";}i:82;a:1:{s:4:\\\"code\\\";s:29:\\\"Palm_Paradise_Jeans-variant-2\\\";}i:83;a:1:{s:4:\\\"code\\\";s:29:\\\"Palm_Paradise_Jeans-variant-3\\\";}i:84;a:1:{s:4:\\\"code\\\";s:29:\\\"Palm_Paradise_Jeans-variant-4\\\";}i:85;a:1:{s:4:\\\"code\\\";s:28:\\\"Palm_Tree_Paradise-variant-0\\\";}i:86;a:1:{s:4:\\\"code\\\";s:28:\\\"Palm_Tree_Paradise-variant-1\\\";}i:87;a:1:{s:4:\\\"code\\\";s:29:\\\"Palm_Tree_Paradise-variant-10\\\";}i:88;a:1:{s:4:\\\"code\\\";s:29:\\\"Palm_Tree_Paradise-variant-11\\\";}i:89;a:1:{s:4:\\\"code\\\";s:29:\\\"Palm_Tree_Paradise-variant-12\\\";}i:90;a:1:{s:4:\\\"code\\\";s:29:\\\"Palm_Tree_Paradise-variant-13\\\";}i:91;a:1:{s:4:\\\"code\\\";s:29:\\\"Palm_Tree_Paradise-variant-14\\\";}i:92;a:1:{s:4:\\\"code\\\";s:28:\\\"Palm_Tree_Paradise-variant-2\\\";}i:93;a:1:{s:4:\\\"code\\\";s:28:\\\"Palm_Tree_Paradise-variant-3\\\";}i:94;a:1:{s:4:\\\"code\\\";s:28:\\\"Palm_Tree_Paradise-variant-4\\\";}i:95;a:1:{s:4:\\\"code\\\";s:28:\\\"Palm_Tree_Paradise-variant-5\\\";}i:96;a:1:{s:4:\\\"code\\\";s:28:\\\"Palm_Tree_Paradise-variant-6\\\";}i:97;a:1:{s:4:\\\"code\\\";s:28:\\\"Palm_Tree_Paradise-variant-7\\\";}i:98;a:1:{s:4:\\\"code\\\";s:28:\\\"Palm_Tree_Paradise-variant-8\\\";}i:99;a:1:{s:4:\\\"code\\\";s:28:\\\"Palm_Tree_Paradise-variant-9\\\";}}}}','[]','default','2026-12-20 17:02:08','2026-12-20 17:02:08',NULL),(4,'O:36:\\\"Symfony\\\\Component\\\\Messenger\\\\Envelope\\\":2:{s:44:\\\"\\0Symfony\\\\Component\\\\Messenger\\\\Envelope\\0stamps\\\";a:1:{s:46:\\\"Symfony\\\\Component\\\\Messenger\\\\Stamp\\\\BusNameStamp\\\";a:1:{i:0;O:46:\\\"Symfony\\\\Component\\\\Messenger\\\\Stamp\\\\BusNameStamp\\\":1:{s:55:\\\"\\0Symfony\\\\Component\\\\Messenger\\\\Stamp\\\\BusNameStamp\\0busName\\\";s:18:\\\"sylius.command_bus\\\";}}}s:45:\\\"\\0Symfony\\\\Component\\\\Messenger\\\\Envelope\\0message\\\";O:82:\\\"Sylius\\\\Bundle\\\\CoreBundle\\\\CatalogPromotion\\\\Command\\\\ApplyCatalogPromotionsOnVariants\\\":1:{s:13:\\\"variantsCodes\\\";a:100:{i:0;a:1:{s:4:\\\"code\\\";s:31:\\\"Paradise_Island_Jeans-variant-0\\\";}i:1;a:1:{s:4:\\\"code\\\";s:31:\\\"Paradise_Island_Jeans-variant-1\\\";}i:2;a:1:{s:4:\\\"code\\\";s:31:\\\"Paradise_Island_Jeans-variant-2\\\";}i:3;a:1:{s:4:\\\"code\\\";s:31:\\\"Paradise_Island_Jeans-variant-3\\\";}i:4;a:1:{s:4:\\\"code\\\";s:31:\\\"Paradise_Island_Jeans-variant-4\\\";}i:5;a:1:{s:4:\\\"code\\\";s:30:\\\"Playful_Paradise_Cap-variant-0\\\";}i:6;a:1:{s:4:\\\"code\\\";s:30:\\\"Print_Screen_T_Shirt-variant-0\\\";}i:7;a:1:{s:4:\\\"code\\\";s:30:\\\"Print_Screen_T_Shirt-variant-1\\\";}i:8;a:1:{s:4:\\\"code\\\";s:30:\\\"Print_Screen_T_Shirt-variant-2\\\";}i:9;a:1:{s:4:\\\"code\\\";s:30:\\\"Print_Screen_T_Shirt-variant-3\\\";}i:10;a:1:{s:4:\\\"code\\\";s:30:\\\"Print_Screen_T_Shirt-variant-4\\\";}i:11;a:1:{s:4:\\\"code\\\";s:31:\\\"Quantum_Pulse_T_Shirt-variant-0\\\";}i:12;a:1:{s:4:\\\"code\\\";s:31:\\\"Quantum_Pulse_T_Shirt-variant-1\\\";}i:13;a:1:{s:4:\\\"code\\\";s:31:\\\"Quantum_Pulse_T_Shirt-variant-2\\\";}i:14;a:1:{s:4:\\\"code\\\";s:31:\\\"Quantum_Pulse_T_Shirt-variant-3\\\";}i:15;a:1:{s:4:\\\"code\\\";s:31:\\\"Quantum_Pulse_T_Shirt-variant-4\\\";}i:16;a:1:{s:4:\\\"code\\\";s:26:\\\"Radiant_Rays_Cap-variant-0\\\";}i:17;a:1:{s:4:\\\"code\\\";s:32:\\\"Radiant_Reflection_Cap-variant-0\\\";}i:18;a:1:{s:4:\\\"code\\\";s:32:\\\"Radiant_Sunshine_Jeans-variant-0\\\";}i:19;a:1:{s:4:\\\"code\\\";s:32:\\\"Radiant_Sunshine_Jeans-variant-1\\\";}i:20;a:1:{s:4:\\\"code\\\";s:32:\\\"Radiant_Sunshine_Jeans-variant-2\\\";}i:21;a:1:{s:4:\\\"code\\\";s:32:\\\"Radiant_Sunshine_Jeans-variant-3\\\";}i:22;a:1:{s:4:\\\"code\\\";s:32:\\\"Radiant_Sunshine_Jeans-variant-4\\\";}i:23;a:1:{s:4:\\\"code\\\";s:32:\\\"Seashell_Harmony_Jeans-variant-0\\\";}i:24;a:1:{s:4:\\\"code\\\";s:32:\\\"Seashell_Harmony_Jeans-variant-1\\\";}i:25;a:1:{s:4:\\\"code\\\";s:32:\\\"Seashell_Harmony_Jeans-variant-2\\\";}i:26;a:1:{s:4:\\\"code\\\";s:32:\\\"Seashell_Harmony_Jeans-variant-3\\\";}i:27;a:1:{s:4:\\\"code\\\";s:32:\\\"Seashell_Harmony_Jeans-variant-4\\\";}i:28;a:1:{s:4:\\\"code\\\";s:29:\\\"Seaside_Stroll_Midi-variant-0\\\";}i:29;a:1:{s:4:\\\"code\\\";s:29:\\\"Seaside_Stroll_Midi-variant-1\\\";}i:30;a:1:{s:4:\\\"code\\\";s:30:\\\"Seaside_Stroll_Midi-variant-10\\\";}i:31;a:1:{s:4:\\\"code\\\";s:30:\\\"Seaside_Stroll_Midi-variant-11\\\";}i:32;a:1:{s:4:\\\"code\\\";s:30:\\\"Seaside_Stroll_Midi-variant-12\\\";}i:33;a:1:{s:4:\\\"code\\\";s:30:\\\"Seaside_Stroll_Midi-variant-13\\\";}i:34;a:1:{s:4:\\\"code\\\";s:30:\\\"Seaside_Stroll_Midi-variant-14\\\";}i:35;a:1:{s:4:\\\"code\\\";s:29:\\\"Seaside_Stroll_Midi-variant-2\\\";}i:36;a:1:{s:4:\\\"code\\\";s:29:\\\"Seaside_Stroll_Midi-variant-3\\\";}i:37;a:1:{s:4:\\\"code\\\";s:29:\\\"Seaside_Stroll_Midi-variant-4\\\";}i:38;a:1:{s:4:\\\"code\\\";s:29:\\\"Seaside_Stroll_Midi-variant-5\\\";}i:39;a:1:{s:4:\\\"code\\\";s:29:\\\"Seaside_Stroll_Midi-variant-6\\\";}i:40;a:1:{s:4:\\\"code\\\";s:29:\\\"Seaside_Stroll_Midi-variant-7\\\";}i:41;a:1:{s:4:\\\"code\\\";s:29:\\\"Seaside_Stroll_Midi-variant-8\\\";}i:42;a:1:{s:4:\\\"code\\\";s:29:\\\"Seaside_Stroll_Midi-variant-9\\\";}i:43;a:1:{s:4:\\\"code\\\";s:35:\\\"Seaside_Tranquility_Jeans-variant-0\\\";}i:44;a:1:{s:4:\\\"code\\\";s:35:\\\"Seaside_Tranquility_Jeans-variant-1\\\";}i:45;a:1:{s:4:\\\"code\\\";s:35:\\\"Seaside_Tranquility_Jeans-variant-2\\\";}i:46;a:1:{s:4:\\\"code\\\";s:35:\\\"Seaside_Tranquility_Jeans-variant-3\\\";}i:47;a:1:{s:4:\\\"code\\\";s:35:\\\"Seaside_Tranquility_Jeans-variant-4\\\";}i:48;a:1:{s:4:\\\"code\\\";s:29:\\\"Serene_Sunshine_Cap-variant-0\\\";}i:49;a:1:{s:4:\\\"code\\\";s:34:\\\"Shoreline_Serenity_Jeans-variant-0\\\";}i:50;a:1:{s:4:\\\"code\\\";s:34:\\\"Shoreline_Serenity_Jeans-variant-1\\\";}i:51;a:1:{s:4:\\\"code\\\";s:34:\\\"Shoreline_Serenity_Jeans-variant-2\\\";}i:52;a:1:{s:4:\\\"code\\\";s:34:\\\"Shoreline_Serenity_Jeans-variant-3\\\";}i:53;a:1:{s:4:\\\"code\\\";s:34:\\\"Shoreline_Serenity_Jeans-variant-4\\\";}i:54;a:1:{s:4:\\\"code\\\";s:29:\\\"Skyline_Bliss_Jeans-variant-0\\\";}i:55;a:1:{s:4:\\\"code\\\";s:29:\\\"Skyline_Bliss_Jeans-variant-1\\\";}i:56;a:1:{s:4:\\\"code\\\";s:29:\\\"Skyline_Bliss_Jeans-variant-2\\\";}i:57;a:1:{s:4:\\\"code\\\";s:29:\\\"Skyline_Bliss_Jeans-variant-3\\\";}i:58;a:1:{s:4:\\\"code\\\";s:29:\\\"Skyline_Bliss_Jeans-variant-4\\\";}i:59;a:1:{s:4:\\\"code\\\";s:28:\\\"Solar_Echo_T_Shirt-variant-0\\\";}i:60;a:1:{s:4:\\\"code\\\";s:28:\\\"Solar_Echo_T_Shirt-variant-1\\\";}i:61;a:1:{s:4:\\\"code\\\";s:28:\\\"Solar_Echo_T_Shirt-variant-2\\\";}i:62;a:1:{s:4:\\\"code\\\";s:28:\\\"Solar_Echo_T_Shirt-variant-3\\\";}i:63;a:1:{s:4:\\\"code\\\";s:28:\\\"Solar_Echo_T_Shirt-variant-4\\\";}i:64;a:1:{s:4:\\\"code\\\";s:29:\\\"Solar_Flare_T_Shirt-variant-0\\\";}i:65;a:1:{s:4:\\\"code\\\";s:29:\\\"Solar_Flare_T_Shirt-variant-1\\\";}i:66;a:1:{s:4:\\\"code\\\";s:29:\\\"Solar_Flare_T_Shirt-variant-2\\\";}i:67;a:1:{s:4:\\\"code\\\";s:29:\\\"Solar_Flare_T_Shirt-variant-3\\\";}i:68;a:1:{s:4:\\\"code\\\";s:29:\\\"Solar_Flare_T_Shirt-variant-4\\\";}i:69;a:1:{s:4:\\\"code\\\";s:34:\\\"Sophisticated_Sunset_Cap-variant-0\\\";}i:70;a:1:{s:4:\\\"code\\\";s:32:\\\"Starlight_Echo_T_Shirt-variant-0\\\";}i:71;a:1:{s:4:\\\"code\\\";s:32:\\\"Starlight_Echo_T_Shirt-variant-1\\\";}i:72;a:1:{s:4:\\\"code\\\";s:32:\\\"Starlight_Echo_T_Shirt-variant-2\\\";}i:73;a:1:{s:4:\\\"code\\\";s:32:\\\"Starlight_Echo_T_Shirt-variant-3\\\";}i:74;a:1:{s:4:\\\"code\\\";s:32:\\\"Starlight_Echo_T_Shirt-variant-4\\\";}i:75;a:1:{s:4:\\\"code\\\";s:35:\\\"Starlight_Whisper_T_Shirt-variant-0\\\";}i:76;a:1:{s:4:\\\"code\\\";s:35:\\\"Starlight_Whisper_T_Shirt-variant-1\\\";}i:77;a:1:{s:4:\\\"code\\\";s:35:\\\"Starlight_Whisper_T_Shirt-variant-2\\\";}i:78;a:1:{s:4:\\\"code\\\";s:35:\\\"Starlight_Whisper_T_Shirt-variant-3\\\";}i:79;a:1:{s:4:\\\"code\\\";s:35:\\\"Starlight_Whisper_T_Shirt-variant-4\\\";}i:80;a:1:{s:4:\\\"code\\\";s:31:\\\"Stellar_Drift_T_Shirt-variant-0\\\";}i:81;a:1:{s:4:\\\"code\\\";s:31:\\\"Stellar_Drift_T_Shirt-variant-1\\\";}i:82;a:1:{s:4:\\\"code\\\";s:31:\\\"Stellar_Drift_T_Shirt-variant-2\\\";}i:83;a:1:{s:4:\\\"code\\\";s:31:\\\"Stellar_Drift_T_Shirt-variant-3\\\";}i:84;a:1:{s:4:\\\"code\\\";s:31:\\\"Stellar_Drift_T_Shirt-variant-4\\\";}i:85;a:1:{s:4:\\\"code\\\";s:32:\\\"Stellar_Fusion_T_Shirt-variant-0\\\";}i:86;a:1:{s:4:\\\"code\\\";s:32:\\\"Stellar_Fusion_T_Shirt-variant-1\\\";}i:87;a:1:{s:4:\\\"code\\\";s:32:\\\"Stellar_Fusion_T_Shirt-variant-2\\\";}i:88;a:1:{s:4:\\\"code\\\";s:32:\\\"Stellar_Fusion_T_Shirt-variant-3\\\";}i:89;a:1:{s:4:\\\"code\\\";s:32:\\\"Stellar_Fusion_T_Shirt-variant-4\\\";}i:90;a:1:{s:4:\\\"code\\\";s:28:\\\"Summer_Bloom_Jeans-variant-0\\\";}i:91;a:1:{s:4:\\\"code\\\";s:28:\\\"Summer_Bloom_Jeans-variant-1\\\";}i:92;a:1:{s:4:\\\"code\\\";s:28:\\\"Summer_Bloom_Jeans-variant-2\\\";}i:93;a:1:{s:4:\\\"code\\\";s:28:\\\"Summer_Bloom_Jeans-variant-3\\\";}i:94;a:1:{s:4:\\\"code\\\";s:28:\\\"Summer_Bloom_Jeans-variant-4\\\";}i:95;a:1:{s:4:\\\"code\\\";s:29:\\\"Summer_Picnic_Charm-variant-0\\\";}i:96;a:1:{s:4:\\\"code\\\";s:29:\\\"Summer_Picnic_Charm-variant-1\\\";}i:97;a:1:{s:4:\\\"code\\\";s:30:\\\"Summer_Picnic_Charm-variant-10\\\";}i:98;a:1:{s:4:\\\"code\\\";s:30:\\\"Summer_Picnic_Charm-variant-11\\\";}i:99;a:1:{s:4:\\\"code\\\";s:30:\\\"Summer_Picnic_Charm-variant-12\\\";}}}}','[]','default','2026-12-20 17:02:08','2026-12-20 17:02:08',NULL),(5,'O:36:\\\"Symfony\\\\Component\\\\Messenger\\\\Envelope\\\":2:{s:44:\\\"\\0Symfony\\\\Component\\\\Messenger\\\\Envelope\\0stamps\\\";a:1:{s:46:\\\"Symfony\\\\Component\\\\Messenger\\\\Stamp\\\\BusNameStamp\\\";a:1:{i:0;O:46:\\\"Symfony\\\\Component\\\\Messenger\\\\Stamp\\\\BusNameStamp\\\":1:{s:55:\\\"\\0Symfony\\\\Component\\\\Messenger\\\\Stamp\\\\BusNameStamp\\0busName\\\";s:18:\\\"sylius.command_bus\\\";}}}s:45:\\\"\\0Symfony\\\\Component\\\\Messenger\\\\Envelope\\0message\\\";O:82:\\\"Sylius\\\\Bundle\\\\CoreBundle\\\\CatalogPromotion\\\\Command\\\\ApplyCatalogPromotionsOnVariants\\\":1:{s:13:\\\"variantsCodes\\\";a:100:{i:0;a:1:{s:4:\\\"code\\\";s:30:\\\"Summer_Picnic_Charm-variant-13\\\";}i:1;a:1:{s:4:\\\"code\\\";s:30:\\\"Summer_Picnic_Charm-variant-14\\\";}i:2;a:1:{s:4:\\\"code\\\";s:29:\\\"Summer_Picnic_Charm-variant-2\\\";}i:3;a:1:{s:4:\\\"code\\\";s:29:\\\"Summer_Picnic_Charm-variant-3\\\";}i:4;a:1:{s:4:\\\"code\\\";s:29:\\\"Summer_Picnic_Charm-variant-4\\\";}i:5;a:1:{s:4:\\\"code\\\";s:29:\\\"Summer_Picnic_Charm-variant-5\\\";}i:6;a:1:{s:4:\\\"code\\\";s:29:\\\"Summer_Picnic_Charm-variant-6\\\";}i:7;a:1:{s:4:\\\"code\\\";s:29:\\\"Summer_Picnic_Charm-variant-7\\\";}i:8;a:1:{s:4:\\\"code\\\";s:29:\\\"Summer_Picnic_Charm-variant-8\\\";}i:9;a:1:{s:4:\\\"code\\\";s:29:\\\"Summer_Picnic_Charm-variant-9\\\";}i:10;a:1:{s:4:\\\"code\\\";s:31:\\\"Summer_Solstice_Jeans-variant-0\\\";}i:11;a:1:{s:4:\\\"code\\\";s:31:\\\"Summer_Solstice_Jeans-variant-1\\\";}i:12;a:1:{s:4:\\\"code\\\";s:31:\\\"Summer_Solstice_Jeans-variant-2\\\";}i:13;a:1:{s:4:\\\"code\\\";s:31:\\\"Summer_Solstice_Jeans-variant-3\\\";}i:14;a:1:{s:4:\\\"code\\\";s:31:\\\"Summer_Solstice_Jeans-variant-4\\\";}i:15;a:1:{s:4:\\\"code\\\";s:29:\\\"Summer_Zephyr_Jeans-variant-0\\\";}i:16;a:1:{s:4:\\\"code\\\";s:29:\\\"Summer_Zephyr_Jeans-variant-1\\\";}i:17;a:1:{s:4:\\\"code\\\";s:29:\\\"Summer_Zephyr_Jeans-variant-2\\\";}i:18;a:1:{s:4:\\\"code\\\";s:29:\\\"Summer_Zephyr_Jeans-variant-3\\\";}i:19;a:1:{s:4:\\\"code\\\";s:29:\\\"Summer_Zephyr_Jeans-variant-4\\\";}i:20;a:1:{s:4:\\\"code\\\";s:29:\\\"Sun_Kissed_Sundress-variant-0\\\";}i:21;a:1:{s:4:\\\"code\\\";s:29:\\\"Sun_Kissed_Sundress-variant-1\\\";}i:22;a:1:{s:4:\\\"code\\\";s:30:\\\"Sun_Kissed_Sundress-variant-10\\\";}i:23;a:1:{s:4:\\\"code\\\";s:30:\\\"Sun_Kissed_Sundress-variant-11\\\";}i:24;a:1:{s:4:\\\"code\\\";s:30:\\\"Sun_Kissed_Sundress-variant-12\\\";}i:25;a:1:{s:4:\\\"code\\\";s:30:\\\"Sun_Kissed_Sundress-variant-13\\\";}i:26;a:1:{s:4:\\\"code\\\";s:30:\\\"Sun_Kissed_Sundress-variant-14\\\";}i:27;a:1:{s:4:\\\"code\\\";s:29:\\\"Sun_Kissed_Sundress-variant-2\\\";}i:28;a:1:{s:4:\\\"code\\\";s:29:\\\"Sun_Kissed_Sundress-variant-3\\\";}i:29;a:1:{s:4:\\\"code\\\";s:29:\\\"Sun_Kissed_Sundress-variant-4\\\";}i:30;a:1:{s:4:\\\"code\\\";s:29:\\\"Sun_Kissed_Sundress-variant-5\\\";}i:31;a:1:{s:4:\\\"code\\\";s:29:\\\"Sun_Kissed_Sundress-variant-6\\\";}i:32;a:1:{s:4:\\\"code\\\";s:29:\\\"Sun_Kissed_Sundress-variant-7\\\";}i:33;a:1:{s:4:\\\"code\\\";s:29:\\\"Sun_Kissed_Sundress-variant-8\\\";}i:34;a:1:{s:4:\\\"code\\\";s:29:\\\"Sun_Kissed_Sundress-variant-9\\\";}i:35;a:1:{s:4:\\\"code\\\";s:24:\\\"Sun_Path_Jeans-variant-0\\\";}i:36;a:1:{s:4:\\\"code\\\";s:24:\\\"Sun_Path_Jeans-variant-1\\\";}i:37;a:1:{s:4:\\\"code\\\";s:24:\\\"Sun_Path_Jeans-variant-2\\\";}i:38;a:1:{s:4:\\\"code\\\";s:24:\\\"Sun_Path_Jeans-variant-3\\\";}i:39;a:1:{s:4:\\\"code\\\";s:24:\\\"Sun_Path_Jeans-variant-4\\\";}i:40;a:1:{s:4:\\\"code\\\";s:34:\\\"Sunflower_Fields_Forever-variant-0\\\";}i:41;a:1:{s:4:\\\"code\\\";s:34:\\\"Sunflower_Fields_Forever-variant-1\\\";}i:42;a:1:{s:4:\\\"code\\\";s:35:\\\"Sunflower_Fields_Forever-variant-10\\\";}i:43;a:1:{s:4:\\\"code\\\";s:35:\\\"Sunflower_Fields_Forever-variant-11\\\";}i:44;a:1:{s:4:\\\"code\\\";s:35:\\\"Sunflower_Fields_Forever-variant-12\\\";}i:45;a:1:{s:4:\\\"code\\\";s:35:\\\"Sunflower_Fields_Forever-variant-13\\\";}i:46;a:1:{s:4:\\\"code\\\";s:35:\\\"Sunflower_Fields_Forever-variant-14\\\";}i:47;a:1:{s:4:\\\"code\\\";s:34:\\\"Sunflower_Fields_Forever-variant-2\\\";}i:48;a:1:{s:4:\\\"code\\\";s:34:\\\"Sunflower_Fields_Forever-variant-3\\\";}i:49;a:1:{s:4:\\\"code\\\";s:34:\\\"Sunflower_Fields_Forever-variant-4\\\";}i:50;a:1:{s:4:\\\"code\\\";s:34:\\\"Sunflower_Fields_Forever-variant-5\\\";}i:51;a:1:{s:4:\\\"code\\\";s:34:\\\"Sunflower_Fields_Forever-variant-6\\\";}i:52;a:1:{s:4:\\\"code\\\";s:34:\\\"Sunflower_Fields_Forever-variant-7\\\";}i:53;a:1:{s:4:\\\"code\\\";s:34:\\\"Sunflower_Fields_Forever-variant-8\\\";}i:54;a:1:{s:4:\\\"code\\\";s:34:\\\"Sunflower_Fields_Forever-variant-9\\\";}i:55;a:1:{s:4:\\\"code\\\";s:34:\\\"Sunflower_Radiance_Jeans-variant-0\\\";}i:56;a:1:{s:4:\\\"code\\\";s:34:\\\"Sunflower_Radiance_Jeans-variant-1\\\";}i:57;a:1:{s:4:\\\"code\\\";s:34:\\\"Sunflower_Radiance_Jeans-variant-2\\\";}i:58;a:1:{s:4:\\\"code\\\";s:34:\\\"Sunflower_Radiance_Jeans-variant-3\\\";}i:59;a:1:{s:4:\\\"code\\\";s:34:\\\"Sunflower_Radiance_Jeans-variant-4\\\";}i:60;a:1:{s:4:\\\"code\\\";s:32:\\\"Sunflower_Sunset_Jeans-variant-0\\\";}i:61;a:1:{s:4:\\\"code\\\";s:32:\\\"Sunflower_Sunset_Jeans-variant-1\\\";}i:62;a:1:{s:4:\\\"code\\\";s:32:\\\"Sunflower_Sunset_Jeans-variant-2\\\";}i:63;a:1:{s:4:\\\"code\\\";s:32:\\\"Sunflower_Sunset_Jeans-variant-3\\\";}i:64;a:1:{s:4:\\\"code\\\";s:32:\\\"Sunflower_Sunset_Jeans-variant-4\\\";}i:65;a:1:{s:4:\\\"code\\\";s:30:\\\"Sunlit_Reverie_Jeans-variant-0\\\";}i:66;a:1:{s:4:\\\"code\\\";s:30:\\\"Sunlit_Reverie_Jeans-variant-1\\\";}i:67;a:1:{s:4:\\\"code\\\";s:30:\\\"Sunlit_Reverie_Jeans-variant-2\\\";}i:68;a:1:{s:4:\\\"code\\\";s:30:\\\"Sunlit_Reverie_Jeans-variant-3\\\";}i:69;a:1:{s:4:\\\"code\\\";s:30:\\\"Sunlit_Reverie_Jeans-variant-4\\\";}i:70;a:1:{s:4:\\\"code\\\";s:32:\\\"Sunrise_Splendor_Jeans-variant-0\\\";}i:71;a:1:{s:4:\\\"code\\\";s:32:\\\"Sunrise_Splendor_Jeans-variant-1\\\";}i:72;a:1:{s:4:\\\"code\\\";s:32:\\\"Sunrise_Splendor_Jeans-variant-2\\\";}i:73;a:1:{s:4:\\\"code\\\";s:32:\\\"Sunrise_Splendor_Jeans-variant-3\\\";}i:74;a:1:{s:4:\\\"code\\\";s:32:\\\"Sunrise_Splendor_Jeans-variant-4\\\";}i:75;a:1:{s:4:\\\"code\\\";s:34:\\\"Sunshine_Strappy_Delight-variant-0\\\";}i:76;a:1:{s:4:\\\"code\\\";s:34:\\\"Sunshine_Strappy_Delight-variant-1\\\";}i:77;a:1:{s:4:\\\"code\\\";s:35:\\\"Sunshine_Strappy_Delight-variant-10\\\";}i:78;a:1:{s:4:\\\"code\\\";s:35:\\\"Sunshine_Strappy_Delight-variant-11\\\";}i:79;a:1:{s:4:\\\"code\\\";s:35:\\\"Sunshine_Strappy_Delight-variant-12\\\";}i:80;a:1:{s:4:\\\"code\\\";s:35:\\\"Sunshine_Strappy_Delight-variant-13\\\";}i:81;a:1:{s:4:\\\"code\\\";s:35:\\\"Sunshine_Strappy_Delight-variant-14\\\";}i:82;a:1:{s:4:\\\"code\\\";s:34:\\\"Sunshine_Strappy_Delight-variant-2\\\";}i:83;a:1:{s:4:\\\"code\\\";s:34:\\\"Sunshine_Strappy_Delight-variant-3\\\";}i:84;a:1:{s:4:\\\"code\\\";s:34:\\\"Sunshine_Strappy_Delight-variant-4\\\";}i:85;a:1:{s:4:\\\"code\\\";s:34:\\\"Sunshine_Strappy_Delight-variant-5\\\";}i:86;a:1:{s:4:\\\"code\\\";s:34:\\\"Sunshine_Strappy_Delight-variant-6\\\";}i:87;a:1:{s:4:\\\"code\\\";s:34:\\\"Sunshine_Strappy_Delight-variant-7\\\";}i:88;a:1:{s:4:\\\"code\\\";s:34:\\\"Sunshine_Strappy_Delight-variant-8\\\";}i:89;a:1:{s:4:\\\"code\\\";s:34:\\\"Sunshine_Strappy_Delight-variant-9\\\";}i:90;a:1:{s:4:\\\"code\\\";s:28:\\\"Swantastic_T_Shirt-variant-0\\\";}i:91;a:1:{s:4:\\\"code\\\";s:28:\\\"Swantastic_T_Shirt-variant-1\\\";}i:92;a:1:{s:4:\\\"code\\\";s:28:\\\"Swantastic_T_Shirt-variant-2\\\";}i:93;a:1:{s:4:\\\"code\\\";s:28:\\\"Swantastic_T_Shirt-variant-3\\\";}i:94;a:1:{s:4:\\\"code\\\";s:28:\\\"Swantastic_T_Shirt-variant-4\\\";}i:95;a:1:{s:4:\\\"code\\\";s:31:\\\"Tranquil_Twilight_Cap-variant-0\\\";}i:96;a:1:{s:4:\\\"code\\\";s:31:\\\"Tropical_Breeze_Jeans-variant-0\\\";}i:97;a:1:{s:4:\\\"code\\\";s:31:\\\"Tropical_Breeze_Jeans-variant-1\\\";}i:98;a:1:{s:4:\\\"code\\\";s:31:\\\"Tropical_Breeze_Jeans-variant-2\\\";}i:99;a:1:{s:4:\\\"code\\\";s:31:\\\"Tropical_Breeze_Jeans-variant-3\\\";}}}}','[]','default','2026-12-20 17:02:08','2026-12-20 17:02:08',NULL),(6,'O:36:\\\"Symfony\\\\Component\\\\Messenger\\\\Envelope\\\":2:{s:44:\\\"\\0Symfony\\\\Component\\\\Messenger\\\\Envelope\\0stamps\\\";a:1:{s:46:\\\"Symfony\\\\Component\\\\Messenger\\\\Stamp\\\\BusNameStamp\\\";a:1:{i:0;O:46:\\\"Symfony\\\\Component\\\\Messenger\\\\Stamp\\\\BusNameStamp\\\":1:{s:55:\\\"\\0Symfony\\\\Component\\\\Messenger\\\\Stamp\\\\BusNameStamp\\0busName\\\";s:18:\\\"sylius.command_bus\\\";}}}s:45:\\\"\\0Symfony\\\\Component\\\\Messenger\\\\Envelope\\0message\\\";O:82:\\\"Sylius\\\\Bundle\\\\CoreBundle\\\\CatalogPromotion\\\\Command\\\\ApplyCatalogPromotionsOnVariants\\\":1:{s:13:\\\"variantsCodes\\\";a:37:{i:0;a:1:{s:4:\\\"code\\\";s:31:\\\"Tropical_Breeze_Jeans-variant-4\\\";}i:1;a:1:{s:4:\\\"code\\\";s:29:\\\"Tropical_Dawn_Jeans-variant-0\\\";}i:2;a:1:{s:4:\\\"code\\\";s:29:\\\"Tropical_Dawn_Jeans-variant-1\\\";}i:3;a:1:{s:4:\\\"code\\\";s:29:\\\"Tropical_Dawn_Jeans-variant-2\\\";}i:4;a:1:{s:4:\\\"code\\\";s:29:\\\"Tropical_Dawn_Jeans-variant-3\\\";}i:5;a:1:{s:4:\\\"code\\\";s:29:\\\"Tropical_Dawn_Jeans-variant-4\\\";}i:6;a:1:{s:4:\\\"code\\\";s:31:\\\"Tropical_Sunset_Jeans-variant-0\\\";}i:7;a:1:{s:4:\\\"code\\\";s:31:\\\"Tropical_Sunset_Jeans-variant-1\\\";}i:8;a:1:{s:4:\\\"code\\\";s:31:\\\"Tropical_Sunset_Jeans-variant-2\\\";}i:9;a:1:{s:4:\\\"code\\\";s:31:\\\"Tropical_Sunset_Jeans-variant-3\\\";}i:10;a:1:{s:4:\\\"code\\\";s:31:\\\"Tropical_Sunset_Jeans-variant-4\\\";}i:11;a:1:{s:4:\\\"code\\\";s:30:\\\"Tropical_Sunset_Maxi-variant-0\\\";}i:12;a:1:{s:4:\\\"code\\\";s:30:\\\"Tropical_Sunset_Maxi-variant-1\\\";}i:13;a:1:{s:4:\\\"code\\\";s:31:\\\"Tropical_Sunset_Maxi-variant-10\\\";}i:14;a:1:{s:4:\\\"code\\\";s:31:\\\"Tropical_Sunset_Maxi-variant-11\\\";}i:15;a:1:{s:4:\\\"code\\\";s:31:\\\"Tropical_Sunset_Maxi-variant-12\\\";}i:16;a:1:{s:4:\\\"code\\\";s:31:\\\"Tropical_Sunset_Maxi-variant-13\\\";}i:17;a:1:{s:4:\\\"code\\\";s:31:\\\"Tropical_Sunset_Maxi-variant-14\\\";}i:18;a:1:{s:4:\\\"code\\\";s:30:\\\"Tropical_Sunset_Maxi-variant-2\\\";}i:19;a:1:{s:4:\\\"code\\\";s:30:\\\"Tropical_Sunset_Maxi-variant-3\\\";}i:20;a:1:{s:4:\\\"code\\\";s:30:\\\"Tropical_Sunset_Maxi-variant-4\\\";}i:21;a:1:{s:4:\\\"code\\\";s:30:\\\"Tropical_Sunset_Maxi-variant-5\\\";}i:22;a:1:{s:4:\\\"code\\\";s:30:\\\"Tropical_Sunset_Maxi-variant-6\\\";}i:23;a:1:{s:4:\\\"code\\\";s:30:\\\"Tropical_Sunset_Maxi-variant-7\\\";}i:24;a:1:{s:4:\\\"code\\\";s:30:\\\"Tropical_Sunset_Maxi-variant-8\\\";}i:25;a:1:{s:4:\\\"code\\\";s:30:\\\"Tropical_Sunset_Maxi-variant-9\\\";}i:26;a:1:{s:4:\\\"code\\\";s:29:\\\"Twilight_Glow_Jeans-variant-0\\\";}i:27;a:1:{s:4:\\\"code\\\";s:29:\\\"Twilight_Glow_Jeans-variant-1\\\";}i:28;a:1:{s:4:\\\"code\\\";s:29:\\\"Twilight_Glow_Jeans-variant-2\\\";}i:29;a:1:{s:4:\\\"code\\\";s:29:\\\"Twilight_Glow_Jeans-variant-3\\\";}i:30;a:1:{s:4:\\\"code\\\";s:29:\\\"Twilight_Glow_Jeans-variant-4\\\";}i:31;a:1:{s:4:\\\"code\\\";s:28:\\\"Vibrant_Voyage_Cap-variant-0\\\";}i:32;a:1:{s:4:\\\"code\\\";s:31:\\\"Whispering_Wind_Jeans-variant-0\\\";}i:33;a:1:{s:4:\\\"code\\\";s:31:\\\"Whispering_Wind_Jeans-variant-1\\\";}i:34;a:1:{s:4:\\\"code\\\";s:31:\\\"Whispering_Wind_Jeans-variant-2\\\";}i:35;a:1:{s:4:\\\"code\\\";s:31:\\\"Whispering_Wind_Jeans-variant-3\\\";}i:36;a:1:{s:4:\\\"code\\\";s:31:\\\"Whispering_Wind_Jeans-variant-4\\\";}}}}','[]','default','2026-12-20 17:02:08','2026-12-20 17:02:08',NULL),(7,'O:36:\\\"Symfony\\\\Component\\\\Messenger\\\\Envelope\\\":2:{s:44:\\\"\\0Symfony\\\\Component\\\\Messenger\\\\Envelope\\0stamps\\\";a:1:{s:46:\\\"Symfony\\\\Component\\\\Messenger\\\\Stamp\\\\BusNameStamp\\\";a:1:{i:0;O:46:\\\"Symfony\\\\Component\\\\Messenger\\\\Stamp\\\\BusNameStamp\\\":1:{s:55:\\\"\\0Symfony\\\\Component\\\\Messenger\\\\Stamp\\\\BusNameStamp\\0busName\\\";s:18:\\\"sylius.command_bus\\\";}}}s:45:\\\"\\0Symfony\\\\Component\\\\Messenger\\\\Envelope\\0message\\\";O:82:\\\"Sylius\\\\Bundle\\\\CoreBundle\\\\CatalogPromotion\\\\Command\\\\ApplyCatalogPromotionsOnVariants\\\":1:{s:13:\\\"variantsCodes\\\";a:1:{i:0;s:18:\\\"DEMO-001-variant-0\\\";}}}','[]','default','2026-12-20 18:58:57','2026-12-20 18:58:57',NULL);
/*!40000 ALTER TABLE `messenger_messages` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `mollie_configuration`
--

DROP TABLE IF EXISTS `mollie_configuration`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mollie_configuration` (
  `id` int NOT NULL AUTO_INCREMENT,
  `payment_surcharge_fee` int DEFAULT NULL,
  `amount_limits_id` int DEFAULT NULL,
  `method_image_id` int DEFAULT NULL,
  `default_category_id` int DEFAULT NULL,
  `gateway_id` int DEFAULT NULL,
  `method_id` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `enabled` tinyint(1) NOT NULL,
  `image` longtext COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '(DC2Type:array)',
  `minimum_amount` longtext COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '(DC2Type:array)',
  `maximum_amount` longtext COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '(DC2Type:array)',
  `payment_type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `country` longtext COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '(DC2Type:array)',
  `can_refunded` tinyint(1) NOT NULL,
  `issuers` longtext COLLATE utf8mb4_unicode_ci COMMENT '(DC2Type:array)',
  `country_restriction` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `country_level_excluded` longtext COLLATE utf8mb4_unicode_ci COMMENT '(DC2Type:array)',
  `country_level_allowed` longtext COLLATE utf8mb4_unicode_ci COMMENT '(DC2Type:array)',
  `order_expiration_days` int DEFAULT NULL,
  `apple_pay_direct` tinyint(1) NOT NULL,
  `position` int NOT NULL,
  `qr_code_enabled` tinyint(1) DEFAULT NULL,
  `payment_description` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_EDD60BC5EB71DAB7` (`payment_surcharge_fee`),
  UNIQUE KEY `UNIQ_EDD60BC52306388E` (`amount_limits_id`),
  UNIQUE KEY `UNIQ_EDD60BC5DBC26BFF` (`method_image_id`),
  UNIQUE KEY `UNIQ_EDD60BC5C6B58E54` (`default_category_id`),
  KEY `IDX_EDD60BC5577F8E00` (`gateway_id`),
  CONSTRAINT `FK_EDD60BC52306388E` FOREIGN KEY (`amount_limits_id`) REFERENCES `mollie_configuration_amount_limits` (`id`),
  CONSTRAINT `FK_EDD60BC5577F8E00` FOREIGN KEY (`gateway_id`) REFERENCES `sylius_gateway_config` (`id`),
  CONSTRAINT `FK_EDD60BC5C6B58E54` FOREIGN KEY (`default_category_id`) REFERENCES `mollie_product_type` (`id`),
  CONSTRAINT `FK_EDD60BC5DBC26BFF` FOREIGN KEY (`method_image_id`) REFERENCES `mollie_method_image` (`id`),
  CONSTRAINT `FK_EDD60BC5EB71DAB7` FOREIGN KEY (`payment_surcharge_fee`) REFERENCES `mollie_configuration_surcharge_fee` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mollie_configuration`
--

LOCK TABLES `mollie_configuration` WRITE;
/*!40000 ALTER TABLE `mollie_configuration` DISABLE KEYS */;
/*!40000 ALTER TABLE `mollie_configuration` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `mollie_configuration_amount_limits`
--

DROP TABLE IF EXISTS `mollie_configuration_amount_limits`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mollie_configuration_amount_limits` (
  `id` int NOT NULL AUTO_INCREMENT,
  `min_amount` double DEFAULT NULL,
  `max_amount` double DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mollie_configuration_amount_limits`
--

LOCK TABLES `mollie_configuration_amount_limits` WRITE;
/*!40000 ALTER TABLE `mollie_configuration_amount_limits` DISABLE KEYS */;
/*!40000 ALTER TABLE `mollie_configuration_amount_limits` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `mollie_configuration_surcharge_fee`
--

DROP TABLE IF EXISTS `mollie_configuration_surcharge_fee`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mollie_configuration_surcharge_fee` (
  `id` int NOT NULL AUTO_INCREMENT,
  `type` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `fixed_amount` double DEFAULT NULL,
  `percentage` double DEFAULT NULL,
  `surcharge_limit` double DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mollie_configuration_surcharge_fee`
--

LOCK TABLES `mollie_configuration_surcharge_fee` WRITE;
/*!40000 ALTER TABLE `mollie_configuration_surcharge_fee` DISABLE KEYS */;
/*!40000 ALTER TABLE `mollie_configuration_surcharge_fee` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `mollie_configuration_translation`
--

DROP TABLE IF EXISTS `mollie_configuration_translation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mollie_configuration_translation` (
  `id` int NOT NULL AUTO_INCREMENT,
  `translatable_id` int NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `locale` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `mollie_configuration_translation_uniq_trans` (`translatable_id`,`locale`),
  KEY `IDX_988446672C2AC5D3` (`translatable_id`),
  CONSTRAINT `FK_988446672C2AC5D3` FOREIGN KEY (`translatable_id`) REFERENCES `mollie_configuration` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mollie_configuration_translation`
--

LOCK TABLES `mollie_configuration_translation` WRITE;
/*!40000 ALTER TABLE `mollie_configuration_translation` DISABLE KEYS */;
/*!40000 ALTER TABLE `mollie_configuration_translation` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `mollie_customer`
--

DROP TABLE IF EXISTS `mollie_customer`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mollie_customer` (
  `id` int NOT NULL AUTO_INCREMENT,
  `profile_id` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_credit_card_saved` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_5F1CF5B5CCFA12B8` (`profile_id`),
  UNIQUE KEY `UNIQ_5F1CF5B5E7927C74` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mollie_customer`
--

LOCK TABLES `mollie_customer` WRITE;
/*!40000 ALTER TABLE `mollie_customer` DISABLE KEYS */;
/*!40000 ALTER TABLE `mollie_customer` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `mollie_email_template`
--

DROP TABLE IF EXISTS `mollie_email_template`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mollie_email_template` (
  `id` int NOT NULL AUTO_INCREMENT,
  `type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `style` text COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_6FF7452C8CDE5729` (`type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mollie_email_template`
--

LOCK TABLES `mollie_email_template` WRITE;
/*!40000 ALTER TABLE `mollie_email_template` DISABLE KEYS */;
/*!40000 ALTER TABLE `mollie_email_template` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `mollie_email_template_translation`
--

DROP TABLE IF EXISTS `mollie_email_template_translation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mollie_email_template_translation` (
  `id` int NOT NULL AUTO_INCREMENT,
  `translatable_id` int NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `subject` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `content` text COLLATE utf8mb4_unicode_ci,
  `locale` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `mollie_email_template_translation_uniq_trans` (`translatable_id`,`locale`),
  KEY `IDX_21BA0DD02C2AC5D3` (`translatable_id`),
  CONSTRAINT `FK_21BA0DD02C2AC5D3` FOREIGN KEY (`translatable_id`) REFERENCES `mollie_email_template` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mollie_email_template_translation`
--

LOCK TABLES `mollie_email_template_translation` WRITE;
/*!40000 ALTER TABLE `mollie_email_template_translation` DISABLE KEYS */;
/*!40000 ALTER TABLE `mollie_email_template_translation` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `mollie_logger`
--

DROP TABLE IF EXISTS `mollie_logger`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mollie_logger` (
  `id` int NOT NULL AUTO_INCREMENT,
  `level` int NOT NULL,
  `error_code` int NOT NULL,
  `message` varchar(1000) COLLATE utf8mb4_unicode_ci NOT NULL,
  `date_time` datetime NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mollie_logger`
--

LOCK TABLES `mollie_logger` WRITE;
/*!40000 ALTER TABLE `mollie_logger` DISABLE KEYS */;
/*!40000 ALTER TABLE `mollie_logger` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `mollie_method_image`
--

DROP TABLE IF EXISTS `mollie_method_image`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mollie_method_image` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `path` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mollie_method_image`
--

LOCK TABLES `mollie_method_image` WRITE;
/*!40000 ALTER TABLE `mollie_method_image` DISABLE KEYS */;
/*!40000 ALTER TABLE `mollie_method_image` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `mollie_product_type`
--

DROP TABLE IF EXISTS `mollie_product_type`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mollie_product_type` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_87AE2C2F5E237E06` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mollie_product_type`
--

LOCK TABLES `mollie_product_type` WRITE;
/*!40000 ALTER TABLE `mollie_product_type` DISABLE KEYS */;
/*!40000 ALTER TABLE `mollie_product_type` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `mollie_subscription`
--

DROP TABLE IF EXISTS `mollie_subscription`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mollie_subscription` (
  `id` int NOT NULL AUTO_INCREMENT,
  `subscription_configuration_id` int DEFAULT NULL,
  `customer_id` int DEFAULT NULL,
  `order_item_id` int DEFAULT NULL,
  `state` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` datetime NOT NULL,
  `started_at` datetime DEFAULT NULL,
  `recent_failed_payments_count` int NOT NULL DEFAULT '0',
  `processing_state` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'none',
  `payment_state` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `migrated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_255E3D74B3185C` (`subscription_configuration_id`),
  KEY `IDX_255E3D749395C3F3` (`customer_id`),
  KEY `IDX_255E3D74E415FB15` (`order_item_id`),
  CONSTRAINT `FK_255E3D749395C3F3` FOREIGN KEY (`customer_id`) REFERENCES `sylius_customer` (`id`),
  CONSTRAINT `FK_255E3D74B3185C` FOREIGN KEY (`subscription_configuration_id`) REFERENCES `mollie_subscription_configuration` (`id`),
  CONSTRAINT `FK_255E3D74E415FB15` FOREIGN KEY (`order_item_id`) REFERENCES `sylius_order_item` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mollie_subscription`
--

LOCK TABLES `mollie_subscription` WRITE;
/*!40000 ALTER TABLE `mollie_subscription` DISABLE KEYS */;
/*!40000 ALTER TABLE `mollie_subscription` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `mollie_subscription_configuration`
--

DROP TABLE IF EXISTS `mollie_subscription_configuration`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mollie_subscription_configuration` (
  `id` int NOT NULL AUTO_INCREMENT,
  `host_name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `port` int DEFAULT NULL,
  `subscription_id` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `mandate_id` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `mollie_customer_id` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `number_of_repetitions` int NOT NULL,
  `payment_details_configuration` longtext COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '(DC2Type:array)',
  `interval` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mollie_subscription_configuration`
--

LOCK TABLES `mollie_subscription_configuration` WRITE;
/*!40000 ALTER TABLE `mollie_subscription_configuration` DISABLE KEYS */;
/*!40000 ALTER TABLE `mollie_subscription_configuration` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `mollie_subscription_orders`
--

DROP TABLE IF EXISTS `mollie_subscription_orders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mollie_subscription_orders` (
  `subscription_id` int NOT NULL,
  `order_id` int NOT NULL,
  PRIMARY KEY (`subscription_id`,`order_id`),
  KEY `IDX_AC10D4809A1887DC` (`subscription_id`),
  KEY `IDX_AC10D4808D9F6D38` (`order_id`),
  CONSTRAINT `FK_AC10D4808D9F6D38` FOREIGN KEY (`order_id`) REFERENCES `sylius_order` (`id`),
  CONSTRAINT `FK_AC10D4809A1887DC` FOREIGN KEY (`subscription_id`) REFERENCES `mollie_subscription` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mollie_subscription_orders`
--

LOCK TABLES `mollie_subscription_orders` WRITE;
/*!40000 ALTER TABLE `mollie_subscription_orders` DISABLE KEYS */;
/*!40000 ALTER TABLE `mollie_subscription_orders` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `mollie_subscription_payments`
--

DROP TABLE IF EXISTS `mollie_subscription_payments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mollie_subscription_payments` (
  `subscription_id` int NOT NULL,
  `payment_id` int NOT NULL,
  PRIMARY KEY (`subscription_id`,`payment_id`),
  KEY `IDX_DC1E0C489A1887DC` (`subscription_id`),
  KEY `IDX_DC1E0C484C3A3BB` (`payment_id`),
  CONSTRAINT `FK_DC1E0C484C3A3BB` FOREIGN KEY (`payment_id`) REFERENCES `sylius_payment` (`id`),
  CONSTRAINT `FK_DC1E0C489A1887DC` FOREIGN KEY (`subscription_id`) REFERENCES `mollie_subscription` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mollie_subscription_payments`
--

LOCK TABLES `mollie_subscription_payments` WRITE;
/*!40000 ALTER TABLE `mollie_subscription_payments` DISABLE KEYS */;
/*!40000 ALTER TABLE `mollie_subscription_payments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `mollie_subscription_schedule`
--

DROP TABLE IF EXISTS `mollie_subscription_schedule`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mollie_subscription_schedule` (
  `id` int NOT NULL AUTO_INCREMENT,
  `mollie_subscription_id` int DEFAULT NULL,
  `scheduled_date` datetime NOT NULL,
  `fulfilled_date` datetime DEFAULT NULL,
  `schedule_index` int NOT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_E3F48681D38231D4` (`mollie_subscription_id`),
  CONSTRAINT `FK_E3F48681D38231D4` FOREIGN KEY (`mollie_subscription_id`) REFERENCES `mollie_subscription` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mollie_subscription_schedule`
--

LOCK TABLES `mollie_subscription_schedule` WRITE;
/*!40000 ALTER TABLE `mollie_subscription_schedule` DISABLE KEYS */;
/*!40000 ALTER TABLE `mollie_subscription_schedule` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_address`
--

DROP TABLE IF EXISTS `sylius_address`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_address` (
  `id` int NOT NULL AUTO_INCREMENT,
  `customer_id` int DEFAULT NULL,
  `first_name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `last_name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone_number` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `street` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `company` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `city` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `postcode` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime DEFAULT NULL,
  `country_code` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `province_code` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `province_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_B97FF0589395C3F3` (`customer_id`),
  CONSTRAINT `FK_B97FF0589395C3F3` FOREIGN KEY (`customer_id`) REFERENCES `sylius_customer` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=74 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_address`
--

LOCK TABLES `sylius_address` WRITE;
/*!40000 ALTER TABLE `sylius_address` DISABLE KEYS */;
INSERT INTO `sylius_address` VALUES (71,NULL,'Jan','Testowy',NULL,'Polna 1',NULL,'Lublin','20-001','2026-12-20 19:48:46','2026-12-20 19:48:47','PL',NULL,NULL),(72,NULL,'Jan','Testowy',NULL,'Polna 1',NULL,'Lublin','20-001','2026-12-20 19:48:46','2026-12-20 19:48:47','PL',NULL,NULL),(73,22,'Jan','Testowy',NULL,'Polna 1',NULL,'Lublin','20-001','2026-12-20 19:48:46','2026-12-20 19:48:47','PL',NULL,NULL);
/*!40000 ALTER TABLE `sylius_address` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_address_log_entries`
--

DROP TABLE IF EXISTS `sylius_address_log_entries`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_address_log_entries` (
  `id` int NOT NULL AUTO_INCREMENT,
  `action` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `logged_at` datetime NOT NULL,
  `object_id` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `object_class` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `version` int NOT NULL,
  `data` json DEFAULT NULL,
  `username` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `object_id_index` (`object_id`),
  KEY `object_class_index` (`object_class`)
) ENGINE=InnoDB AUTO_INCREMENT=74 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_address_log_entries`
--

LOCK TABLES `sylius_address_log_entries` WRITE;
/*!40000 ALTER TABLE `sylius_address_log_entries` DISABLE KEYS */;
INSERT INTO `sylius_address_log_entries` VALUES (71,'create','2026-12-20 19:48:47','71','App\\Entity\\Addressing\\Address',1,'{\"city\": \"Lublin\", \"street\": \"Polna 1\", \"company\": null, \"lastName\": \"Testowy\", \"postcode\": \"20-001\", \"firstName\": \"Jan\", \"countryCode\": \"PL\", \"phoneNumber\": null, \"provinceCode\": null, \"provinceName\": null}','warsztat@agrosello.test'),(72,'create','2026-12-20 19:48:47','72','App\\Entity\\Addressing\\Address',1,'{\"city\": \"Lublin\", \"street\": \"Polna 1\", \"company\": null, \"lastName\": \"Testowy\", \"postcode\": \"20-001\", \"firstName\": \"Jan\", \"countryCode\": \"PL\", \"phoneNumber\": null, \"provinceCode\": null, \"provinceName\": null}','warsztat@agrosello.test'),(73,'create','2026-12-20 19:49:30','73','App\\Entity\\Addressing\\Address',1,'{\"city\": \"Lublin\", \"street\": \"Polna 1\", \"company\": null, \"lastName\": \"Testowy\", \"postcode\": \"20-001\", \"firstName\": \"Jan\", \"countryCode\": \"PL\", \"phoneNumber\": null, \"provinceCode\": null, \"provinceName\": null}','warsztat@agrosello.test');
/*!40000 ALTER TABLE `sylius_address_log_entries` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_adjustment`
--

DROP TABLE IF EXISTS `sylius_adjustment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_adjustment` (
  `id` int NOT NULL AUTO_INCREMENT,
  `order_id` int DEFAULT NULL,
  `order_item_id` int DEFAULT NULL,
  `order_item_unit_id` int DEFAULT NULL,
  `shipment_id` int DEFAULT NULL,
  `type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `label` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `amount` int NOT NULL,
  `is_neutral` tinyint(1) NOT NULL,
  `is_locked` tinyint(1) NOT NULL,
  `origin_code` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `details` json NOT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_ACA6E0F28D9F6D38` (`order_id`),
  KEY `IDX_ACA6E0F2E415FB15` (`order_item_id`),
  KEY `IDX_ACA6E0F2F720C233` (`order_item_unit_id`),
  KEY `IDX_ACA6E0F27BE036FC` (`shipment_id`),
  CONSTRAINT `FK_ACA6E0F27BE036FC` FOREIGN KEY (`shipment_id`) REFERENCES `sylius_shipment` (`id`) ON DELETE CASCADE,
  CONSTRAINT `FK_ACA6E0F28D9F6D38` FOREIGN KEY (`order_id`) REFERENCES `sylius_order` (`id`) ON DELETE CASCADE,
  CONSTRAINT `FK_ACA6E0F2E415FB15` FOREIGN KEY (`order_item_id`) REFERENCES `sylius_order_item` (`id`) ON DELETE CASCADE,
  CONSTRAINT `FK_ACA6E0F2F720C233` FOREIGN KEY (`order_item_unit_id`) REFERENCES `sylius_order_item_unit` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=549 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_adjustment`
--

LOCK TABLES `sylius_adjustment` WRITE;
/*!40000 ALTER TABLE `sylius_adjustment` DISABLE KEYS */;
INSERT INTO `sylius_adjustment` VALUES (170,22,NULL,NULL,22,'shipping','Kurier',1999,0,0,NULL,'{\"shippingMethodCode\": \"kurier\", \"shippingMethodName\": \"Kurier\"}','2026-12-20 19:34:41','2026-12-20 19:34:41'),(171,NULL,NULL,237,NULL,'order_promotion','Rabat za zestaw: Zestaw naprawczy pompy wody MTZ-80/82',-132,0,0,'kit_naprawa-pompy-wody-mtz','{\"kit\": \"naprawa-pompy-wody-mtz\"}','2026-12-20 19:34:41','2026-12-20 19:34:41'),(172,NULL,NULL,237,NULL,'tax','VAT 23% (23%)',329,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-20 19:34:41','2026-12-20 19:34:41'),(173,NULL,NULL,238,NULL,'order_promotion','Rabat za zestaw: Zestaw naprawczy pompy wody MTZ-80/82',-132,0,0,'kit_naprawa-pompy-wody-mtz','{\"kit\": \"naprawa-pompy-wody-mtz\"}','2026-12-20 19:34:41','2026-12-20 19:34:41'),(174,NULL,NULL,238,NULL,'tax','VAT 23% (23%)',328,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-20 19:34:41','2026-12-20 19:34:41'),(175,NULL,NULL,239,NULL,'order_promotion','Rabat za zestaw: Zestaw naprawczy pompy wody MTZ-80/82',-104,0,0,'kit_naprawa-pompy-wody-mtz','{\"kit\": \"naprawa-pompy-wody-mtz\"}','2026-12-20 19:34:41','2026-12-20 19:34:41'),(176,NULL,NULL,239,NULL,'tax','VAT 23% (23%)',259,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-20 19:34:41','2026-12-20 19:34:41'),(177,NULL,NULL,240,NULL,'order_promotion','Rabat za zestaw: Zestaw naprawczy pompy wody MTZ-80/82',-230,0,0,'kit_naprawa-pompy-wody-mtz','{\"kit\": \"naprawa-pompy-wody-mtz\"}','2026-12-20 19:34:41','2026-12-20 19:34:41'),(178,NULL,NULL,240,NULL,'tax','VAT 23% (23%)',572,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-20 19:34:41','2026-12-20 19:34:41'),(179,NULL,NULL,241,NULL,'tax','VAT 23% (23%)',8396,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-20 19:34:41','2026-12-20 19:34:41'),(180,NULL,NULL,242,NULL,'tax','VAT 23% (23%)',4096,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-20 19:34:41','2026-12-20 19:34:41'),(181,NULL,NULL,243,NULL,'tax','VAT 23% (23%)',4095,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-20 19:34:41','2026-12-20 19:34:41'),(182,NULL,NULL,244,NULL,'tax','VAT 23% (23%)',4095,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-20 19:34:41','2026-12-20 19:34:41'),(183,NULL,NULL,245,NULL,'tax','VAT 23% (23%)',4095,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-20 19:34:41','2026-12-20 19:34:41'),(184,NULL,NULL,246,NULL,'tax','VAT 23% (23%)',4095,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-20 19:34:41','2026-12-20 19:34:41'),(185,22,NULL,NULL,NULL,'agrosello_core_deposit','Kaucja zwrotna: Rozrusznik 12V 2,8 kW regenerowany (DEMO) × 1',15000,0,0,NULL,'{\"product\": \"DEMO-019\"}','2026-12-20 19:34:41','2026-12-20 19:34:41'),(217,23,NULL,NULL,23,'shipping','Kurier',1999,0,0,NULL,'{\"shippingMethodCode\": \"kurier\", \"shippingMethodName\": \"Kurier\"}','2026-12-20 19:49:30','2026-12-20 19:49:30'),(218,NULL,NULL,247,NULL,'tax','VAT 23% (23%)',6547,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-20 19:49:30','2026-12-20 19:49:30'),(219,NULL,NULL,248,NULL,'tax','VAT 23% (23%)',6546,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-20 19:49:30','2026-12-20 19:49:30'),(220,NULL,NULL,249,NULL,'tax','VAT 23% (23%)',588,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-20 19:49:30','2026-12-20 19:49:30'),(221,NULL,NULL,250,NULL,'tax','VAT 23% (23%)',587,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-20 19:49:30','2026-12-20 19:49:30'),(222,NULL,NULL,251,NULL,'tax','VAT 23% (23%)',587,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-20 19:49:30','2026-12-20 19:49:30'),(223,NULL,NULL,252,NULL,'tax','VAT 23% (23%)',587,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-20 19:49:30','2026-12-20 19:49:30'),(234,21,NULL,NULL,21,'shipping','Kurier',1999,0,0,NULL,'{\"shippingMethodCode\": \"kurier\", \"shippingMethodName\": \"Kurier\"}','2026-12-20 20:18:59','2026-12-20 20:18:59'),(235,NULL,NULL,233,NULL,'tax','VAT 23% (23%)',1681,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-20 20:18:59','2026-12-20 20:18:59'),(236,NULL,NULL,234,NULL,'tax','VAT 23% (23%)',353,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-20 20:18:59','2026-12-20 20:18:59'),(237,NULL,NULL,235,NULL,'tax','VAT 23% (23%)',1288,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-20 20:18:59','2026-12-20 20:18:59'),(238,NULL,NULL,236,NULL,'tax','VAT 23% (23%)',559,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-20 20:18:59','2026-12-20 20:18:59'),(239,NULL,NULL,259,NULL,'tax','VAT 23% (23%)',7274,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-20 20:18:59','2026-12-20 20:18:59'),(247,25,NULL,NULL,25,'shipping','Kurier',1999,0,0,NULL,'{\"shippingMethodCode\": \"kurier\", \"shippingMethodName\": \"Kurier\"}','2026-12-29 17:36:55','2026-12-29 17:36:55'),(248,NULL,NULL,260,NULL,'tax','VAT 23% (23%)',7274,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-29 17:36:55','2026-12-29 17:36:55'),(249,26,NULL,NULL,26,'shipping','Kurier',1999,0,0,NULL,'{\"shippingMethodCode\": \"kurier\", \"shippingMethodName\": \"Kurier\"}','2026-12-29 17:36:57','2026-12-29 17:36:57'),(250,NULL,NULL,261,NULL,'tax','VAT 23% (23%)',7274,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-29 17:36:57','2026-12-29 17:36:57'),(251,27,NULL,NULL,27,'shipping','Kurier',1999,0,0,NULL,'{\"shippingMethodCode\": \"kurier\", \"shippingMethodName\": \"Kurier\"}','2026-12-29 17:37:26','2026-12-29 17:37:26'),(252,NULL,NULL,262,NULL,'tax','VAT 23% (23%)',7274,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-29 17:37:26','2026-12-29 17:37:26'),(253,28,NULL,NULL,28,'shipping','Kurier',1999,0,0,NULL,'{\"shippingMethodCode\": \"kurier\", \"shippingMethodName\": \"Kurier\"}','2026-12-29 17:42:38','2026-12-29 17:42:38'),(254,NULL,NULL,263,NULL,'tax','VAT 23% (23%)',4656,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-29 17:42:38','2026-12-29 17:42:38'),(260,29,NULL,NULL,29,'shipping','Kurier',1999,0,0,NULL,'{\"shippingMethodCode\": \"kurier\", \"shippingMethodName\": \"Kurier\"}','2026-12-29 17:46:16','2026-12-29 17:46:17'),(261,NULL,NULL,264,NULL,'tax','VAT 23% (23%)',5965,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-29 17:46:16','2026-12-29 17:46:17'),(262,NULL,NULL,265,NULL,'tax','VAT 23% (23%)',615,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-29 17:46:16','2026-12-29 17:46:17'),(427,30,NULL,NULL,30,'shipping','Kurier',1999,0,0,NULL,'{\"shippingMethodCode\": \"kurier\", \"shippingMethodName\": \"Kurier\"}','2026-12-29 18:23:47','2026-12-29 18:23:47'),(428,NULL,NULL,275,NULL,'tax','VAT 23% (23%)',7274,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-29 18:23:47','2026-12-29 18:23:47'),(429,31,NULL,NULL,31,'shipping','Kurier',1999,0,0,NULL,'{\"shippingMethodCode\": \"kurier\", \"shippingMethodName\": \"Kurier\"}','2026-12-29 18:24:16','2026-12-29 18:24:16'),(430,NULL,NULL,276,NULL,'tax','VAT 23% (23%)',7274,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-29 18:24:16','2026-12-29 18:24:16'),(463,32,NULL,NULL,32,'shipping','Kurier',1999,0,0,NULL,'{\"shippingMethodCode\": \"kurier\", \"shippingMethodName\": \"Kurier\"}','2026-12-29 18:28:29','2026-12-29 18:28:29'),(464,NULL,NULL,277,NULL,'tax','VAT 23% (23%)',7274,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-29 18:28:29','2026-12-29 18:28:29'),(465,33,NULL,NULL,33,'shipping','Kurier',1999,0,0,NULL,'{\"shippingMethodCode\": \"kurier\", \"shippingMethodName\": \"Kurier\"}','2026-12-29 18:28:31','2026-12-29 18:28:31'),(466,NULL,NULL,278,NULL,'tax','VAT 23% (23%)',7274,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-29 18:28:31','2026-12-29 18:28:31'),(531,34,NULL,NULL,34,'shipping','Kurier',1999,0,0,NULL,'{\"shippingMethodCode\": \"kurier\", \"shippingMethodName\": \"Kurier\"}','2026-12-29 18:31:57','2026-12-29 18:31:57'),(532,NULL,NULL,279,NULL,'tax','VAT 23% (23%)',7274,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-29 18:31:57','2026-12-29 18:31:57'),(533,24,NULL,NULL,24,'shipping','Kurier',1999,0,0,NULL,'{\"shippingMethodCode\": \"kurier\", \"shippingMethodName\": \"Kurier\"}','2026-12-29 18:32:37','2026-12-29 18:32:37'),(534,NULL,NULL,253,NULL,'tax','VAT 23% (23%)',6547,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-29 18:32:37','2026-12-29 18:32:37'),(535,NULL,NULL,254,NULL,'tax','VAT 23% (23%)',6547,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-29 18:32:37','2026-12-29 18:32:37'),(536,NULL,NULL,266,NULL,'tax','VAT 23% (23%)',6547,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-29 18:32:37','2026-12-29 18:32:37'),(537,NULL,NULL,267,NULL,'tax','VAT 23% (23%)',6547,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-29 18:32:37','2026-12-29 18:32:37'),(538,NULL,NULL,268,NULL,'tax','VAT 23% (23%)',6546,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-29 18:32:37','2026-12-29 18:32:37'),(539,NULL,NULL,269,NULL,'tax','VAT 23% (23%)',6546,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-29 18:32:37','2026-12-29 18:32:37'),(540,NULL,NULL,270,NULL,'tax','VAT 23% (23%)',6546,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-29 18:32:37','2026-12-29 18:32:37'),(541,NULL,NULL,255,NULL,'tax','VAT 23% (23%)',588,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-29 18:32:37','2026-12-29 18:32:37'),(542,NULL,NULL,256,NULL,'tax','VAT 23% (23%)',588,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-29 18:32:37','2026-12-29 18:32:37'),(543,NULL,NULL,257,NULL,'tax','VAT 23% (23%)',588,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-29 18:32:37','2026-12-29 18:32:37'),(544,NULL,NULL,258,NULL,'tax','VAT 23% (23%)',587,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-29 18:32:37','2026-12-29 18:32:37'),(545,NULL,NULL,271,NULL,'tax','VAT 23% (23%)',587,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-29 18:32:37','2026-12-29 18:32:37'),(546,NULL,NULL,272,NULL,'tax','VAT 23% (23%)',587,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-29 18:32:37','2026-12-29 18:32:37'),(547,NULL,NULL,273,NULL,'tax','VAT 23% (23%)',587,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-29 18:32:37','2026-12-29 18:32:37'),(548,NULL,NULL,274,NULL,'tax','VAT 23% (23%)',587,1,0,NULL,'{\"taxRateCode\": \"vat23_pl\", \"taxRateName\": \"VAT 23%\", \"taxRateAmount\": 0.23}','2026-12-29 18:32:37','2026-12-29 18:32:37');
/*!40000 ALTER TABLE `sylius_adjustment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_admin_user`
--

DROP TABLE IF EXISTS `sylius_admin_user`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_admin_user` (
  `id` int NOT NULL AUTO_INCREMENT,
  `username` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `username_canonical` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `enabled` tinyint(1) NOT NULL,
  `password` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `last_login` datetime DEFAULT NULL,
  `password_reset_token` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `password_requested_at` datetime DEFAULT NULL,
  `email_verification_token` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `verified_at` datetime DEFAULT NULL,
  `roles` json NOT NULL,
  `email` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `email_canonical` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime DEFAULT NULL,
  `first_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `last_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `locale_code` varchar(12) COLLATE utf8mb4_unicode_ci NOT NULL,
  `mollie_onboarding_completed` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_88D5CC4D6B7BA4B6` (`password_reset_token`),
  UNIQUE KEY `UNIQ_88D5CC4DC4995C67` (`email_verification_token`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_admin_user`
--

LOCK TABLES `sylius_admin_user` WRITE;
/*!40000 ALTER TABLE `sylius_admin_user` DISABLE KEYS */;
INSERT INTO `sylius_admin_user` VALUES (3,'sylius','sylius',1,'$argon2i$v=19$m=65536,t=4,p=1$SVZKRVhMOVRua3p1VS5Dcg$VH62J1mgCIN+Bv2hYJpWVdGQvzgQZERL1/tfBKbUtyo','2026-12-29 17:53:33',NULL,NULL,NULL,NULL,'[\"ROLE_ADMINISTRATION_ACCESS\"]','admin@agrosello.pl','admin@agrosello.pl','2026-12-20 17:17:37','2026-12-29 17:53:33','Admin','AgroSello','pl_PL',0);
/*!40000 ALTER TABLE `sylius_admin_user` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_adyen_log`
--

DROP TABLE IF EXISTS `sylius_adyen_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_adyen_log` (
  `id` int NOT NULL AUTO_INCREMENT,
  `level` int NOT NULL,
  `error_code` int NOT NULL,
  `message` varchar(5000) COLLATE utf8mb4_unicode_ci NOT NULL,
  `date_time` datetime NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_adyen_log`
--

LOCK TABLES `sylius_adyen_log` WRITE;
/*!40000 ALTER TABLE `sylius_adyen_log` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_adyen_log` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_adyen_payment_detail`
--

DROP TABLE IF EXISTS `sylius_adyen_payment_detail`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_adyen_payment_detail` (
  `id` int NOT NULL AUTO_INCREMENT,
  `payment_id` int DEFAULT NULL,
  `amount` int NOT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime DEFAULT NULL,
  `capture_mode` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'automatic',
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_36E28B124C3A3BB` (`payment_id`),
  CONSTRAINT `FK_36E28B124C3A3BB` FOREIGN KEY (`payment_id`) REFERENCES `sylius_payment` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_adyen_payment_detail`
--

LOCK TABLES `sylius_adyen_payment_detail` WRITE;
/*!40000 ALTER TABLE `sylius_adyen_payment_detail` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_adyen_payment_detail` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_adyen_payment_link`
--

DROP TABLE IF EXISTS `sylius_adyen_payment_link`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_adyen_payment_link` (
  `id` int NOT NULL AUTO_INCREMENT,
  `payment_id` int DEFAULT NULL,
  `payment_link_id` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `payment_link_url` varchar(1000) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_36C97E03B4ED0C9B` (`payment_link_id`),
  KEY `IDX_36C97E034C3A3BB` (`payment_id`),
  CONSTRAINT `FK_36C97E034C3A3BB` FOREIGN KEY (`payment_id`) REFERENCES `sylius_payment` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_adyen_payment_link`
--

LOCK TABLES `sylius_adyen_payment_link` WRITE;
/*!40000 ALTER TABLE `sylius_adyen_payment_link` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_adyen_payment_link` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_adyen_reference`
--

DROP TABLE IF EXISTS `sylius_adyen_reference`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_adyen_reference` (
  `id` int NOT NULL AUTO_INCREMENT,
  `refund_payment_id` int DEFAULT NULL,
  `payment_id` int DEFAULT NULL,
  `psp_reference` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_1C53DCD218C3BB89` (`psp_reference`),
  UNIQUE KEY `UNIQ_1C53DCD2E739D017` (`refund_payment_id`),
  KEY `IDX_1C53DCD24C3A3BB` (`payment_id`),
  CONSTRAINT `FK_7FD033A84C3A3BB` FOREIGN KEY (`payment_id`) REFERENCES `sylius_payment` (`id`) ON DELETE CASCADE,
  CONSTRAINT `FK_7FD033A8E739D017` FOREIGN KEY (`refund_payment_id`) REFERENCES `sylius_refund_refund_payment` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_adyen_reference`
--

LOCK TABLES `sylius_adyen_reference` WRITE;
/*!40000 ALTER TABLE `sylius_adyen_reference` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_adyen_reference` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_adyen_shopper_reference`
--

DROP TABLE IF EXISTS `sylius_adyen_shopper_reference`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_adyen_shopper_reference` (
  `id` int NOT NULL AUTO_INCREMENT,
  `customer_id` int DEFAULT NULL,
  `payment_method_id` int DEFAULT NULL,
  `identifier` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_90DD1330772E836A` (`identifier`),
  KEY `IDX_90DD13309395C3F3` (`customer_id`),
  KEY `IDX_90DD13305AA1164F` (`payment_method_id`),
  CONSTRAINT `FK_681C2E9A5AA1164F` FOREIGN KEY (`payment_method_id`) REFERENCES `sylius_payment_method` (`id`),
  CONSTRAINT `FK_681C2E9A9395C3F3` FOREIGN KEY (`customer_id`) REFERENCES `sylius_customer` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_adyen_shopper_reference`
--

LOCK TABLES `sylius_adyen_shopper_reference` WRITE;
/*!40000 ALTER TABLE `sylius_adyen_shopper_reference` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_adyen_shopper_reference` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_avatar_image`
--

DROP TABLE IF EXISTS `sylius_avatar_image`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_avatar_image` (
  `id` int NOT NULL AUTO_INCREMENT,
  `owner_id` int NOT NULL,
  `type` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `path` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_1068A3A97E3C61F9` (`owner_id`),
  CONSTRAINT `FK_1068A3A97E3C61F9` FOREIGN KEY (`owner_id`) REFERENCES `sylius_admin_user` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_avatar_image`
--

LOCK TABLES `sylius_avatar_image` WRITE;
/*!40000 ALTER TABLE `sylius_avatar_image` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_avatar_image` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_catalog_promotion`
--

DROP TABLE IF EXISTS `sylius_catalog_promotion`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_catalog_promotion` (
  `id` int NOT NULL AUTO_INCREMENT,
  `code` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `start_date` datetime DEFAULT NULL,
  `end_date` datetime DEFAULT NULL,
  `enabled` tinyint(1) NOT NULL,
  `priority` int NOT NULL DEFAULT '0',
  `exclusive` tinyint(1) NOT NULL DEFAULT '0',
  `state` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_1055865077153098` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_catalog_promotion`
--

LOCK TABLES `sylius_catalog_promotion` WRITE;
/*!40000 ALTER TABLE `sylius_catalog_promotion` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_catalog_promotion` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_catalog_promotion_action`
--

DROP TABLE IF EXISTS `sylius_catalog_promotion_action`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_catalog_promotion_action` (
  `id` int NOT NULL AUTO_INCREMENT,
  `catalog_promotion_id` int DEFAULT NULL,
  `type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `configuration` json NOT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_F529624722E2CB5A` (`catalog_promotion_id`),
  CONSTRAINT `FK_F529624722E2CB5A` FOREIGN KEY (`catalog_promotion_id`) REFERENCES `sylius_catalog_promotion` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_catalog_promotion_action`
--

LOCK TABLES `sylius_catalog_promotion_action` WRITE;
/*!40000 ALTER TABLE `sylius_catalog_promotion_action` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_catalog_promotion_action` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_catalog_promotion_channels`
--

DROP TABLE IF EXISTS `sylius_catalog_promotion_channels`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_catalog_promotion_channels` (
  `catalog_promotion_id` int NOT NULL,
  `channel_id` int NOT NULL,
  PRIMARY KEY (`catalog_promotion_id`,`channel_id`),
  KEY `IDX_48E9AE7622E2CB5A` (`catalog_promotion_id`),
  KEY `IDX_48E9AE7672F5A1AA` (`channel_id`),
  CONSTRAINT `FK_48E9AE7622E2CB5A` FOREIGN KEY (`catalog_promotion_id`) REFERENCES `sylius_catalog_promotion` (`id`) ON DELETE CASCADE,
  CONSTRAINT `FK_48E9AE7672F5A1AA` FOREIGN KEY (`channel_id`) REFERENCES `sylius_channel` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_catalog_promotion_channels`
--

LOCK TABLES `sylius_catalog_promotion_channels` WRITE;
/*!40000 ALTER TABLE `sylius_catalog_promotion_channels` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_catalog_promotion_channels` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_catalog_promotion_scope`
--

DROP TABLE IF EXISTS `sylius_catalog_promotion_scope`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_catalog_promotion_scope` (
  `id` int NOT NULL AUTO_INCREMENT,
  `promotion_id` int DEFAULT NULL,
  `type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `configuration` json NOT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_584AA86A139DF194` (`promotion_id`),
  CONSTRAINT `FK_584AA86A139DF194` FOREIGN KEY (`promotion_id`) REFERENCES `sylius_catalog_promotion` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_catalog_promotion_scope`
--

LOCK TABLES `sylius_catalog_promotion_scope` WRITE;
/*!40000 ALTER TABLE `sylius_catalog_promotion_scope` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_catalog_promotion_scope` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_catalog_promotion_translation`
--

DROP TABLE IF EXISTS `sylius_catalog_promotion_translation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_catalog_promotion_translation` (
  `id` int NOT NULL AUTO_INCREMENT,
  `translatable_id` int NOT NULL,
  `label` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `description` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `locale` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `sylius_catalog_promotion_translation_uniq_trans` (`translatable_id`,`locale`),
  KEY `IDX_BA065D3C2C2AC5D3` (`translatable_id`),
  CONSTRAINT `FK_BA065D3C2C2AC5D3` FOREIGN KEY (`translatable_id`) REFERENCES `sylius_catalog_promotion` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=33 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_catalog_promotion_translation`
--

LOCK TABLES `sylius_catalog_promotion_translation` WRITE;
/*!40000 ALTER TABLE `sylius_catalog_promotion_translation` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_catalog_promotion_translation` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_channel`
--

DROP TABLE IF EXISTS `sylius_channel`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_channel` (
  `id` int NOT NULL AUTO_INCREMENT,
  `shop_billing_data_id` int DEFAULT NULL,
  `channel_price_history_config_id` int DEFAULT NULL,
  `default_locale_id` int NOT NULL,
  `base_currency_id` int NOT NULL,
  `default_tax_zone_id` int DEFAULT NULL,
  `menu_taxon_id` int DEFAULT NULL,
  `code` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `color` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `description` longtext COLLATE utf8mb4_unicode_ci,
  `enabled` tinyint(1) NOT NULL,
  `hostname` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime DEFAULT NULL,
  `theme_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `tax_calculation_strategy` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `contact_email` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `contact_phone_number` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `skipping_shipping_step_allowed` tinyint(1) NOT NULL,
  `skipping_payment_step_allowed` tinyint(1) NOT NULL,
  `account_verification_required` tinyint(1) NOT NULL,
  `shipping_address_in_checkout_required` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_16C8119E77153098` (`code`),
  UNIQUE KEY `UNIQ_16C8119EB5282EDF` (`shop_billing_data_id`),
  UNIQUE KEY `UNIQ_16C8119E75F20EAE` (`channel_price_history_config_id`),
  KEY `IDX_16C8119E743BF776` (`default_locale_id`),
  KEY `IDX_16C8119E3101778E` (`base_currency_id`),
  KEY `IDX_16C8119EA978C17` (`default_tax_zone_id`),
  KEY `IDX_16C8119EF242B1E6` (`menu_taxon_id`),
  KEY `IDX_16C8119EE551C011` (`hostname`),
  CONSTRAINT `FK_16C8119E3101778E` FOREIGN KEY (`base_currency_id`) REFERENCES `sylius_currency` (`id`),
  CONSTRAINT `FK_16C8119E743BF776` FOREIGN KEY (`default_locale_id`) REFERENCES `sylius_locale` (`id`),
  CONSTRAINT `FK_16C8119E75F20EAE` FOREIGN KEY (`channel_price_history_config_id`) REFERENCES `sylius_channel_price_history_config` (`id`) ON DELETE CASCADE,
  CONSTRAINT `FK_16C8119EA978C17` FOREIGN KEY (`default_tax_zone_id`) REFERENCES `sylius_zone` (`id`) ON DELETE SET NULL,
  CONSTRAINT `FK_16C8119EB5282EDF` FOREIGN KEY (`shop_billing_data_id`) REFERENCES `sylius_shop_billing_data` (`id`) ON DELETE CASCADE,
  CONSTRAINT `FK_16C8119EF242B1E6` FOREIGN KEY (`menu_taxon_id`) REFERENCES `sylius_taxon` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_channel`
--

LOCK TABLES `sylius_channel` WRITE;
/*!40000 ALTER TABLE `sylius_channel` DISABLE KEYS */;
INSERT INTO `sylius_channel` VALUES (3,3,3,9,10,4,12,'AGROSELLO','AgroSello','#f6a741',NULL,1,'localhost','2026-12-20 17:17:37','2026-12-20 17:17:37',NULL,'order_items_based','sklep@agrosello.pl','+48 000 000 000',0,0,1,0);
/*!40000 ALTER TABLE `sylius_channel` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_channel_countries`
--

DROP TABLE IF EXISTS `sylius_channel_countries`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_channel_countries` (
  `channel_id` int NOT NULL,
  `country_id` int NOT NULL,
  PRIMARY KEY (`channel_id`,`country_id`),
  KEY `IDX_D96E51AE72F5A1AA` (`channel_id`),
  KEY `IDX_D96E51AEF92F3E70` (`country_id`),
  CONSTRAINT `FK_D96E51AE72F5A1AA` FOREIGN KEY (`channel_id`) REFERENCES `sylius_channel` (`id`) ON DELETE CASCADE,
  CONSTRAINT `FK_D96E51AEF92F3E70` FOREIGN KEY (`country_id`) REFERENCES `sylius_country` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_channel_countries`
--

LOCK TABLES `sylius_channel_countries` WRITE;
/*!40000 ALTER TABLE `sylius_channel_countries` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_channel_countries` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_channel_currencies`
--

DROP TABLE IF EXISTS `sylius_channel_currencies`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_channel_currencies` (
  `channel_id` int NOT NULL,
  `currency_id` int NOT NULL,
  PRIMARY KEY (`channel_id`,`currency_id`),
  KEY `IDX_AE491F9372F5A1AA` (`channel_id`),
  KEY `IDX_AE491F9338248176` (`currency_id`),
  CONSTRAINT `FK_AE491F9338248176` FOREIGN KEY (`currency_id`) REFERENCES `sylius_currency` (`id`) ON DELETE CASCADE,
  CONSTRAINT `FK_AE491F9372F5A1AA` FOREIGN KEY (`channel_id`) REFERENCES `sylius_channel` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_channel_currencies`
--

LOCK TABLES `sylius_channel_currencies` WRITE;
/*!40000 ALTER TABLE `sylius_channel_currencies` DISABLE KEYS */;
INSERT INTO `sylius_channel_currencies` VALUES (3,10);
/*!40000 ALTER TABLE `sylius_channel_currencies` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_channel_locales`
--

DROP TABLE IF EXISTS `sylius_channel_locales`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_channel_locales` (
  `channel_id` int NOT NULL,
  `locale_id` int NOT NULL,
  PRIMARY KEY (`channel_id`,`locale_id`),
  KEY `IDX_786B7A8472F5A1AA` (`channel_id`),
  KEY `IDX_786B7A84E559DFD1` (`locale_id`),
  CONSTRAINT `FK_786B7A8472F5A1AA` FOREIGN KEY (`channel_id`) REFERENCES `sylius_channel` (`id`) ON DELETE CASCADE,
  CONSTRAINT `FK_786B7A84E559DFD1` FOREIGN KEY (`locale_id`) REFERENCES `sylius_locale` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_channel_locales`
--

LOCK TABLES `sylius_channel_locales` WRITE;
/*!40000 ALTER TABLE `sylius_channel_locales` DISABLE KEYS */;
INSERT INTO `sylius_channel_locales` VALUES (3,9);
/*!40000 ALTER TABLE `sylius_channel_locales` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_channel_price_history_config`
--

DROP TABLE IF EXISTS `sylius_channel_price_history_config`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_channel_price_history_config` (
  `id` int NOT NULL AUTO_INCREMENT,
  `lowest_price_for_discounted_products_checking_period` int NOT NULL DEFAULT '30',
  `lowest_price_for_discounted_products_visible` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_channel_price_history_config`
--

LOCK TABLES `sylius_channel_price_history_config` WRITE;
/*!40000 ALTER TABLE `sylius_channel_price_history_config` DISABLE KEYS */;
INSERT INTO `sylius_channel_price_history_config` VALUES (3,30,1);
/*!40000 ALTER TABLE `sylius_channel_price_history_config` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_channel_price_history_config_excluded_taxons`
--

DROP TABLE IF EXISTS `sylius_channel_price_history_config_excluded_taxons`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_channel_price_history_config_excluded_taxons` (
  `channel_id` int NOT NULL,
  `taxon_id` int NOT NULL,
  PRIMARY KEY (`channel_id`,`taxon_id`),
  KEY `IDX_77FD02A72F5A1AA` (`channel_id`),
  KEY `IDX_77FD02ADE13F470` (`taxon_id`),
  CONSTRAINT `FK_77FD02A72F5A1AA` FOREIGN KEY (`channel_id`) REFERENCES `sylius_channel_price_history_config` (`id`) ON DELETE CASCADE,
  CONSTRAINT `FK_77FD02ADE13F470` FOREIGN KEY (`taxon_id`) REFERENCES `sylius_taxon` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_channel_price_history_config_excluded_taxons`
--

LOCK TABLES `sylius_channel_price_history_config_excluded_taxons` WRITE;
/*!40000 ALTER TABLE `sylius_channel_price_history_config_excluded_taxons` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_channel_price_history_config_excluded_taxons` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_channel_pricing`
--

DROP TABLE IF EXISTS `sylius_channel_pricing`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_channel_pricing` (
  `id` int NOT NULL AUTO_INCREMENT,
  `product_variant_id` int NOT NULL,
  `price` int DEFAULT NULL,
  `original_price` int DEFAULT NULL,
  `minimum_price` int DEFAULT '0',
  `lowest_price_before_discount` int DEFAULT NULL,
  `channel_code` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `product_variant_channel_idx` (`product_variant_id`,`channel_code`),
  KEY `IDX_7801820CA80EF684` (`product_variant_id`),
  CONSTRAINT `FK_7801820CA80EF684` FOREIGN KEY (`product_variant_id`) REFERENCES `sylius_product_variant` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=1135 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_channel_pricing`
--

LOCK TABLES `sylius_channel_pricing` WRITE;
/*!40000 ALTER TABLE `sylius_channel_pricing` DISABLE KEYS */;
INSERT INTO `sylius_channel_pricing` VALUES (1075,538,38900,44900,0,NULL,'AGROSELLO'),(1076,539,2450,NULL,0,NULL,'AGROSELLO'),(1077,540,41900,NULL,0,NULL,'AGROSELLO'),(1078,541,6890,NULL,0,NULL,'AGROSELLO'),(1079,542,54900,NULL,0,NULL,'AGROSELLO'),(1080,543,1890,NULL,0,NULL,'AGROSELLO'),(1081,544,3290,NULL,0,NULL,'AGROSELLO'),(1082,545,8990,11990,0,NULL,'AGROSELLO'),(1083,546,64900,NULL,0,NULL,'AGROSELLO'),(1084,547,27900,31900,0,NULL,'AGROSELLO'),(1085,548,290,NULL,0,NULL,'AGROSELLO'),(1086,549,2190,NULL,0,NULL,'AGROSELLO'),(1087,550,1490,NULL,0,NULL,'AGROSELLO'),(1088,551,79900,89900,0,NULL,'AGROSELLO'),(1089,552,2990,NULL,0,NULL,'AGROSELLO'),(1090,553,5490,NULL,0,NULL,'AGROSELLO'),(1091,554,28900,28900,0,NULL,'AGROSELLO'),(1092,555,21900,21900,0,NULL,'AGROSELLO'),(1093,556,44900,44900,0,NULL,'AGROSELLO'),(1094,557,3490,3490,0,NULL,'AGROSELLO'),(1095,558,1590,1590,0,NULL,'AGROSELLO'),(1096,559,2290,2290,0,NULL,'AGROSELLO'),(1097,560,1390,1390,0,NULL,'AGROSELLO'),(1098,561,1690,1690,0,NULL,'AGROSELLO'),(1099,562,1490,1490,0,NULL,'AGROSELLO'),(1100,563,1790,1790,0,NULL,'AGROSELLO'),(1101,564,990,990,0,NULL,'AGROSELLO'),(1102,565,1690,1690,0,NULL,'AGROSELLO'),(1103,566,1990,1990,0,NULL,'AGROSELLO'),(1104,567,4990,5900,0,NULL,'AGROSELLO'),(1105,568,1190,1190,0,NULL,'AGROSELLO'),(1106,569,4490,4870,0,NULL,'AGROSELLO'),(1107,570,18900,18900,0,NULL,'AGROSELLO'),(1108,571,12900,12900,0,NULL,'AGROSELLO'),(1109,572,64900,69900,0,NULL,'AGROSELLO'),(1110,573,1890,1890,0,NULL,'AGROSELLO'),(1111,574,24900,24900,0,NULL,'AGROSELLO'),(1112,575,1890,1890,0,NULL,'AGROSELLO'),(1113,576,2190,2190,0,NULL,'AGROSELLO'),(1114,577,3490,3490,0,NULL,'AGROSELLO'),(1115,578,2290,2290,0,NULL,'AGROSELLO'),(1116,579,2490,2490,0,NULL,'AGROSELLO'),(1117,580,2990,2990,0,NULL,'AGROSELLO'),(1118,581,89900,89900,0,NULL,'AGROSELLO'),(1119,582,2690,2690,0,NULL,'AGROSELLO'),(1120,583,2890,2890,0,NULL,'AGROSELLO'),(1121,584,2990,2990,0,NULL,'AGROSELLO'),(1122,585,1290,1290,0,NULL,'AGROSELLO'),(1123,586,1590,1590,0,NULL,'AGROSELLO'),(1124,587,7900,7900,0,NULL,'AGROSELLO'),(1125,588,6900,7900,0,NULL,'AGROSELLO'),(1126,589,52900,52900,0,NULL,'AGROSELLO'),(1127,590,31900,34900,0,NULL,'AGROSELLO'),(1128,591,36900,36900,0,NULL,'AGROSELLO'),(1129,592,15900,15900,0,NULL,'AGROSELLO'),(1130,593,8900,8900,0,NULL,'AGROSELLO'),(1131,594,21900,21900,0,NULL,'AGROSELLO'),(1132,595,24900,24900,0,NULL,'AGROSELLO'),(1133,596,34900,34900,0,NULL,'AGROSELLO'),(1134,597,28900,28900,0,NULL,'AGROSELLO');
/*!40000 ALTER TABLE `sylius_channel_pricing` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_channel_pricing_catalog_promotions`
--

DROP TABLE IF EXISTS `sylius_channel_pricing_catalog_promotions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_channel_pricing_catalog_promotions` (
  `channel_pricing_id` int NOT NULL,
  `catalog_promotion_id` int NOT NULL,
  PRIMARY KEY (`channel_pricing_id`,`catalog_promotion_id`),
  KEY `IDX_9F52FF513EADFFE5` (`channel_pricing_id`),
  KEY `IDX_9F52FF5122E2CB5A` (`catalog_promotion_id`),
  CONSTRAINT `FK_9F52FF5122E2CB5A` FOREIGN KEY (`catalog_promotion_id`) REFERENCES `sylius_catalog_promotion` (`id`),
  CONSTRAINT `FK_9F52FF513EADFFE5` FOREIGN KEY (`channel_pricing_id`) REFERENCES `sylius_channel_pricing` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_channel_pricing_catalog_promotions`
--

LOCK TABLES `sylius_channel_pricing_catalog_promotions` WRITE;
/*!40000 ALTER TABLE `sylius_channel_pricing_catalog_promotions` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_channel_pricing_catalog_promotions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_channel_pricing_log_entry`
--

DROP TABLE IF EXISTS `sylius_channel_pricing_log_entry`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_channel_pricing_log_entry` (
  `id` int NOT NULL AUTO_INCREMENT,
  `channel_pricing_id` int NOT NULL,
  `price` int NOT NULL,
  `original_price` int DEFAULT NULL,
  `logged_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_77181A53EADFFE5` (`channel_pricing_id`),
  CONSTRAINT `FK_77181A53EADFFE5` FOREIGN KEY (`channel_pricing_id`) REFERENCES `sylius_channel_pricing` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=1135 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_channel_pricing_log_entry`
--

LOCK TABLES `sylius_channel_pricing_log_entry` WRITE;
/*!40000 ALTER TABLE `sylius_channel_pricing_log_entry` DISABLE KEYS */;
INSERT INTO `sylius_channel_pricing_log_entry` VALUES (1075,1075,810,NULL,'2026-12-20 17:17:38'),(1076,1076,5164,NULL,'2026-12-20 17:17:38'),(1077,1077,1252,NULL,'2026-12-20 17:17:38'),(1078,1078,2429,NULL,'2026-12-20 17:17:38'),(1079,1079,7514,NULL,'2026-12-20 17:17:38'),(1080,1080,6295,NULL,'2026-12-20 17:17:38'),(1081,1081,4736,NULL,'2026-12-20 17:17:38'),(1082,1082,3219,NULL,'2026-12-20 17:17:38'),(1083,1083,8855,NULL,'2026-12-20 17:17:38'),(1084,1084,8768,NULL,'2026-12-20 17:17:38'),(1085,1085,258,NULL,'2026-12-20 17:17:38'),(1086,1086,6523,NULL,'2026-12-20 17:17:38'),(1087,1087,9944,NULL,'2026-12-20 17:17:38'),(1088,1088,7645,NULL,'2026-12-20 17:17:38'),(1089,1089,1755,NULL,'2026-12-20 17:17:38'),(1090,1090,9627,NULL,'2026-12-20 17:17:38'),(1091,1091,28900,28900,'2026-12-20 19:01:51'),(1092,1092,21900,21900,'2026-12-20 19:01:51'),(1093,1093,44900,44900,'2026-12-20 19:01:51'),(1094,1094,3490,3490,'2026-12-20 19:01:51'),(1095,1095,1590,1590,'2026-12-20 19:01:51'),(1096,1096,2290,2290,'2026-12-20 19:01:51'),(1097,1097,1390,1390,'2026-12-20 19:01:51'),(1098,1098,1690,1690,'2026-12-20 19:01:51'),(1099,1099,1490,1490,'2026-12-29 17:27:11'),(1100,1100,1790,1790,'2026-12-29 17:27:11'),(1101,1101,990,990,'2026-12-29 17:27:11'),(1102,1102,1690,1690,'2026-12-29 17:27:11'),(1103,1103,1990,1990,'2026-12-29 17:27:11'),(1104,1104,4990,5900,'2026-12-29 17:27:11'),(1105,1105,1190,1190,'2026-12-29 17:27:11'),(1106,1106,4490,4870,'2026-12-29 17:27:11'),(1107,1107,18900,18900,'2026-12-29 17:27:11'),(1108,1108,12900,12900,'2026-12-29 17:27:11'),(1109,1109,64900,69900,'2026-12-29 17:27:11'),(1110,1110,1890,1890,'2026-12-29 17:27:11'),(1111,1111,24900,24900,'2026-12-29 17:27:11'),(1112,1112,1890,1890,'2026-12-29 17:27:11'),(1113,1113,2190,2190,'2026-12-29 17:27:11'),(1114,1114,3490,3490,'2026-12-29 17:27:12'),(1115,1115,2290,2290,'2026-12-29 17:27:12'),(1116,1116,2490,2490,'2026-12-29 17:27:12'),(1117,1117,2990,2990,'2026-12-29 17:27:12'),(1118,1118,89900,89900,'2026-12-29 17:27:12'),(1119,1119,2690,2690,'2026-12-29 17:27:12'),(1120,1120,2890,2890,'2026-12-29 17:27:12'),(1121,1121,2990,2990,'2026-12-29 17:27:12'),(1122,1122,1290,1290,'2026-12-29 17:27:12'),(1123,1123,1590,1590,'2026-12-29 17:27:12'),(1124,1124,7900,7900,'2026-12-29 17:27:12'),(1125,1125,6900,7900,'2026-12-29 17:27:12'),(1126,1126,52900,52900,'2026-12-29 17:27:12'),(1127,1127,31900,34900,'2026-12-29 17:27:12'),(1128,1128,36900,36900,'2026-12-29 17:27:12'),(1129,1129,15900,15900,'2026-12-29 17:27:12'),(1130,1130,8900,8900,'2026-12-29 17:27:12'),(1131,1131,21900,21900,'2026-12-29 17:27:12'),(1132,1132,24900,24900,'2026-12-29 17:27:13'),(1133,1133,34900,34900,'2026-12-29 17:27:13'),(1134,1134,28900,28900,'2026-12-29 17:27:13');
/*!40000 ALTER TABLE `sylius_channel_pricing_log_entry` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_country`
--

DROP TABLE IF EXISTS `sylius_country`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_country` (
  `id` int NOT NULL AUTO_INCREMENT,
  `code` varchar(2) COLLATE utf8mb4_unicode_ci NOT NULL,
  `enabled` tinyint(1) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_E74256BF77153098` (`code`),
  KEY `IDX_E74256BF77153098` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_country`
--

LOCK TABLES `sylius_country` WRITE;
/*!40000 ALTER TABLE `sylius_country` DISABLE KEYS */;
INSERT INTO `sylius_country` VALUES (21,'PL',1);
/*!40000 ALTER TABLE `sylius_country` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_currency`
--

DROP TABLE IF EXISTS `sylius_currency`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_currency` (
  `id` int NOT NULL AUTO_INCREMENT,
  `code` varchar(3) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_96EDD3D077153098` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_currency`
--

LOCK TABLES `sylius_currency` WRITE;
/*!40000 ALTER TABLE `sylius_currency` DISABLE KEYS */;
INSERT INTO `sylius_currency` VALUES (10,'PLN','2026-12-20 17:17:37','2026-12-20 17:17:37');
/*!40000 ALTER TABLE `sylius_currency` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_customer`
--

DROP TABLE IF EXISTS `sylius_customer`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_customer` (
  `id` int NOT NULL AUTO_INCREMENT,
  `customer_group_id` int DEFAULT NULL,
  `default_address_id` int DEFAULT NULL,
  `email` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email_canonical` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `first_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `last_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `birthday` datetime DEFAULT NULL,
  `gender` varchar(1) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'u',
  `created_at` datetime NOT NULL,
  `updated_at` datetime DEFAULT NULL,
  `phone_number` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `subscribed_to_newsletter` tinyint(1) NOT NULL,
  `company_nip` varchar(10) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `company_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `b2b_requested_at` datetime DEFAULT NULL,
  `payment_term_days` smallint DEFAULT NULL,
  `credit_limit` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_7E82D5E6E7927C74` (`email`),
  UNIQUE KEY `UNIQ_7E82D5E6A0D96FBF` (`email_canonical`),
  UNIQUE KEY `UNIQ_7E82D5E6BD94FB16` (`default_address_id`),
  KEY `IDX_7E82D5E6D2919A68` (`customer_group_id`),
  KEY `created_at_index` (`created_at`),
  CONSTRAINT `FK_7E82D5E6BD94FB16` FOREIGN KEY (`default_address_id`) REFERENCES `sylius_address` (`id`) ON DELETE SET NULL,
  CONSTRAINT `FK_7E82D5E6D2919A68` FOREIGN KEY (`customer_group_id`) REFERENCES `sylius_customer_group` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=23 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_customer`
--

LOCK TABLES `sylius_customer` WRITE;
/*!40000 ALTER TABLE `sylius_customer` DISABLE KEYS */;
INSERT INTO `sylius_customer` VALUES (22,4,NULL,'warsztat@agrosello.test','warsztat@agrosello.test','Jan','Testowy',NULL,'u','2026-12-20 19:44:33','2026-12-20 19:44:59',NULL,0,'7740001454','Warsztat Testowy','2026-12-20 19:44:41',14,500000);
/*!40000 ALTER TABLE `sylius_customer` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_customer_group`
--

DROP TABLE IF EXISTS `sylius_customer_group`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_customer_group` (
  `id` int NOT NULL AUTO_INCREMENT,
  `code` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `discount_percent` decimal(5,2) DEFAULT NULL,
  `show_net_prices` tinyint NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_7FCF9B0577153098` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_customer_group`
--

LOCK TABLES `sylius_customer_group` WRITE;
/*!40000 ALTER TABLE `sylius_customer_group` DISABLE KEYS */;
INSERT INTO `sylius_customer_group` VALUES (3,'detal','Klient detaliczny',NULL,0),(4,'firma','Firma / gospodarstwo',10.00,0),(5,'hurt','Hurt',NULL,0);
/*!40000 ALTER TABLE `sylius_customer_group` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_exchange_rate`
--

DROP TABLE IF EXISTS `sylius_exchange_rate`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_exchange_rate` (
  `id` int NOT NULL AUTO_INCREMENT,
  `source_currency` int NOT NULL,
  `target_currency` int NOT NULL,
  `ratio` decimal(10,5) NOT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_5F52B852A76BEEDB3FD5856` (`source_currency`,`target_currency`),
  KEY `IDX_5F52B852A76BEED` (`source_currency`),
  KEY `IDX_5F52B85B3FD5856` (`target_currency`),
  CONSTRAINT `FK_5F52B852A76BEED` FOREIGN KEY (`source_currency`) REFERENCES `sylius_currency` (`id`) ON DELETE CASCADE,
  CONSTRAINT `FK_5F52B85B3FD5856` FOREIGN KEY (`target_currency`) REFERENCES `sylius_currency` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_exchange_rate`
--

LOCK TABLES `sylius_exchange_rate` WRITE;
/*!40000 ALTER TABLE `sylius_exchange_rate` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_exchange_rate` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_gateway_config`
--

DROP TABLE IF EXISTS `sylius_gateway_config`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_gateway_config` (
  `id` int NOT NULL AUTO_INCREMENT,
  `gateway_name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `factory_name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `config` json NOT NULL,
  `use_payum` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_gateway_config`
--

LOCK TABLES `sylius_gateway_config` WRITE;
/*!40000 ALTER TABLE `sylius_gateway_config` DISABLE KEYS */;
INSERT INTO `sylius_gateway_config` VALUES (3,'Offline','offline','[]',1),(4,'Offline','offline','[]',1),(5,'Offline','offline','[]',1);
/*!40000 ALTER TABLE `sylius_gateway_config` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_locale`
--

DROP TABLE IF EXISTS `sylius_locale`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_locale` (
  `id` int NOT NULL AUTO_INCREMENT,
  `code` varchar(12) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_7BA1286477153098` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_locale`
--

LOCK TABLES `sylius_locale` WRITE;
/*!40000 ALTER TABLE `sylius_locale` DISABLE KEYS */;
INSERT INTO `sylius_locale` VALUES (9,'pl_PL','2026-12-20 17:17:37','2026-12-20 17:17:37');
/*!40000 ALTER TABLE `sylius_locale` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_migrations`
--

DROP TABLE IF EXISTS `sylius_migrations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_migrations` (
  `version` varchar(191) NOT NULL,
  `executed_at` datetime DEFAULT NULL,
  `execution_time` int DEFAULT NULL,
  PRIMARY KEY (`version`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_migrations`
--

LOCK TABLES `sylius_migrations` WRITE;
/*!40000 ALTER TABLE `sylius_migrations` DISABLE KEYS */;
INSERT INTO `sylius_migrations` VALUES ('DoctrineMigrations\\Version20261220181352','2026-12-20 18:14:06',208),('DoctrineMigrations\\Version20261220183000','2026-12-20 18:16:37',123),('DoctrineMigrations\\Version20261221000000','2026-12-20 18:54:07',901),('DoctrineMigrations\\Version20261221010000','2026-12-20 19:26:26',20),('DoctrineMigrations\\Version20261229180000','2026-12-29 17:21:22',422),('DoctrineMigrations\\Version20261229190500',NULL,NULL),('DoctrineMigrations\\Version20261229200000','2026-12-29 18:02:35',20),('Sylius\\AdyenPlugin\\Migrations\\Version20220426141106','2026-12-20 17:01:43',444),('Sylius\\AdyenPlugin\\Migrations\\Version20250811121231','2026-12-20 17:01:43',61),('Sylius\\AdyenPlugin\\Migrations\\Version20250820131406','2026-12-20 17:01:43',80),('Sylius\\AdyenPlugin\\Migrations\\Version20250822093614','2026-12-20 17:01:44',94),('Sylius\\AdyenPlugin\\Migrations\\Version20250825063005','2026-12-20 17:01:44',74),('Sylius\\AdyenPlugin\\Migrations\\Version20250827075851','2026-12-20 17:01:44',177),('Sylius\\AdyenPlugin\\Migrations\\Version20250901091624','2026-12-20 17:01:44',48),('Sylius\\AdyenPlugin\\Migrations\\Version20250901134539','2026-12-20 17:01:44',8),('Sylius\\AdyenPlugin\\Migrations\\Version20250903190544','2026-12-20 17:01:44',67),('Sylius\\AdyenPlugin\\Migrations\\Version20250924125900','2026-12-20 17:01:44',NULL),('Sylius\\AdyenPlugin\\Migrations\\Version20260105150445','2026-12-20 17:01:44',15),('Sylius\\Bundle\\CoreBundle\\Migrations\\Version20160101084139','2026-12-20 17:01:34',NULL),('Sylius\\Bundle\\CoreBundle\\Migrations\\Version20160101092155','2026-12-20 17:01:34',6655),('Sylius\\Bundle\\CoreBundle\\Migrations\\Version20241010135921','2026-12-20 17:01:41',30),('Sylius\\Bundle\\CoreBundle\\Migrations\\Version20241020131407','2026-12-20 17:01:41',85),('Sylius\\Bundle\\CoreBundle\\Migrations\\Version20241020131432','2026-12-20 17:01:41',NULL),('Sylius\\Bundle\\CoreBundle\\Migrations\\Version20241020131444','2026-12-20 17:01:41',57),('Sylius\\Bundle\\CoreBundle\\Migrations\\Version20241020131504','2026-12-20 17:01:41',NULL),('Sylius\\Bundle\\CoreBundle\\Migrations\\Version20241020131510','2026-12-20 17:01:41',30),('Sylius\\Bundle\\CoreBundle\\Migrations\\Version20241020131533','2026-12-20 17:01:41',NULL),('Sylius\\Bundle\\CoreBundle\\Migrations\\Version20241020131539','2026-12-20 17:01:41',NULL),('Sylius\\Bundle\\CoreBundle\\Migrations\\Version20241020131553','2026-12-20 17:01:41',92),('Sylius\\Bundle\\CoreBundle\\Migrations\\Version20241020131604','2026-12-20 17:01:41',68),('Sylius\\Bundle\\CoreBundle\\Migrations\\Version20241020131614','2026-12-20 17:01:41',NULL),('Sylius\\Bundle\\CoreBundle\\Migrations\\Version20241024174728','2026-12-20 17:01:41',28),('Sylius\\Bundle\\CoreBundle\\Migrations\\Version20241024174729','2026-12-20 17:01:41',NULL),('Sylius\\Bundle\\CoreBundle\\Migrations\\Version20241126095850','2026-12-20 17:01:41',NULL),('Sylius\\Bundle\\CoreBundle\\Migrations\\Version20251113054740','2026-12-20 17:01:41',40),('Sylius\\Bundle\\CoreBundle\\Migrations\\Version20251113054741','2026-12-20 17:01:41',NULL),('Sylius\\Bundle\\CoreBundle\\Migrations\\Version20251126120000','2026-12-20 17:01:41',287),('Sylius\\Bundle\\CoreBundle\\Migrations\\Version20251126120001','2026-12-20 17:01:41',NULL),('Sylius\\Bundle\\CoreBundle\\Migrations\\Version20260216120000','2026-12-20 17:01:41',59),('Sylius\\Bundle\\CoreBundle\\Migrations\\Version20260216120001','2026-12-20 17:01:42',NULL),('Sylius\\Bundle\\CoreBundle\\Migrations\\Version20260407120000','2026-12-20 17:01:42',56),('Sylius\\Bundle\\CoreBundle\\Migrations\\Version20260407120001','2026-12-20 17:01:42',NULL),('Sylius\\Bundle\\CoreBundle\\Migrations\\Version20260616120000','2026-12-20 17:01:42',29),('Sylius\\Bundle\\CoreBundle\\Migrations\\Version20260616120001','2026-12-20 17:01:42',NULL),('Sylius\\MolliePlugin\\Migrations\\Version20250509135902','2026-12-20 17:01:44',1818),('Sylius\\MolliePlugin\\Migrations\\Version20250509141720','2026-12-20 17:01:46',NULL),('Sylius\\MolliePlugin\\Migrations\\Version20260630000000','2026-12-20 17:01:46',29),('Sylius\\MolliePlugin\\Migrations\\Version20260630000001','2026-12-20 17:01:46',NULL),('Sylius\\PayPalPlugin\\Migrations\\Version20200907102535','2026-12-20 17:01:46',67),('Sylius\\PayPalPlugin\\Migrations\\Version20240319121423','2026-12-20 17:01:46',NULL),('Sylius\\PayPalPlugin\\Migrations\\Version20241206094355','2026-12-20 17:01:46',4),('Sylius\\PayPalPlugin\\Migrations\\Version20241206094356','2026-12-20 17:01:46',NULL),('Sylius\\PayPalPlugin\\Migrations\\Version20260909120000','2026-12-20 17:01:46',54),('Sylius\\PayPalPlugin\\Migrations\\Version20260909120001','2026-12-20 17:01:46',NULL),('Sylius\\RefundPlugin\\Migrations\\Version20180703112314','2026-12-20 17:01:42',1330),('Sylius\\RefundPlugin\\Migrations\\Version20241121143542','2026-12-20 17:01:43',NULL);
/*!40000 ALTER TABLE `sylius_migrations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_order`
--

DROP TABLE IF EXISTS `sylius_order`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_order` (
  `id` int NOT NULL AUTO_INCREMENT,
  `shipping_address_id` int DEFAULT NULL,
  `billing_address_id` int DEFAULT NULL,
  `channel_id` int DEFAULT NULL,
  `promotion_coupon_id` int DEFAULT NULL,
  `customer_id` int DEFAULT NULL,
  `number` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `notes` longtext COLLATE utf8mb4_unicode_ci,
  `state` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `checkout_completed_at` datetime DEFAULT NULL,
  `items_total` int NOT NULL,
  `adjustments_total` int NOT NULL,
  `total` int NOT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime DEFAULT NULL,
  `currency_code` varchar(3) COLLATE utf8mb4_unicode_ci NOT NULL,
  `locale_code` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `checkout_state` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `payment_state` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `shipping_state` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_by_guest` tinyint(1) NOT NULL DEFAULT '1',
  `token_value` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `customer_ip` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `abandoned_email` tinyint(1) NOT NULL,
  `recurring_sequence_index` int DEFAULT NULL,
  `qr_code` text COLLATE utf8mb4_unicode_ci,
  `mollie_payment_id` text COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_6196A1F996901F54` (`number`),
  UNIQUE KEY `UNIQ_6196A1F9BEA95C75` (`token_value`),
  UNIQUE KEY `UNIQ_6196A1F94D4CFF2B` (`shipping_address_id`),
  UNIQUE KEY `UNIQ_6196A1F979D0C0E4` (`billing_address_id`),
  KEY `IDX_6196A1F972F5A1AA` (`channel_id`),
  KEY `IDX_6196A1F917B24436` (`promotion_coupon_id`),
  KEY `IDX_6196A1F99395C3F3` (`customer_id`),
  KEY `IDX_6196A1F9A393D2FB43625D9F` (`state`,`updated_at`),
  KEY `IDX_TELEMETRY_ORDER_STATS` (`checkout_completed_at`,`checkout_state`,`payment_state`),
  CONSTRAINT `FK_6196A1F917B24436` FOREIGN KEY (`promotion_coupon_id`) REFERENCES `sylius_promotion_coupon` (`id`),
  CONSTRAINT `FK_6196A1F94D4CFF2B` FOREIGN KEY (`shipping_address_id`) REFERENCES `sylius_address` (`id`),
  CONSTRAINT `FK_6196A1F972F5A1AA` FOREIGN KEY (`channel_id`) REFERENCES `sylius_channel` (`id`),
  CONSTRAINT `FK_6196A1F979D0C0E4` FOREIGN KEY (`billing_address_id`) REFERENCES `sylius_address` (`id`),
  CONSTRAINT `FK_6196A1F99395C3F3` FOREIGN KEY (`customer_id`) REFERENCES `sylius_customer` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=35 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_order`
--

LOCK TABLES `sylius_order` WRITE;
/*!40000 ALTER TABLE `sylius_order` DISABLE KEYS */;
INSERT INTO `sylius_order` VALUES (21,NULL,NULL,3,NULL,NULL,NULL,NULL,'cart',NULL,59660,1999,61659,'2026-12-20 17:45:22','2026-12-20 20:18:59','PLN','pl_PL','cart','cart','cart',1,NULL,NULL,0,NULL,NULL,NULL),(22,NULL,NULL,3,NULL,NULL,NULL,NULL,'cart',NULL,162362,16999,179361,'2026-12-20 19:34:35','2026-12-20 19:34:41','PLN','pl_PL','cart','cart','cart',1,NULL,NULL,0,NULL,NULL,NULL),(23,71,72,3,NULL,22,'000000001','test','new','2026-12-20 19:49:30',82584,1999,84583,'2026-12-20 19:48:31','2026-12-20 19:49:30','PLN','pl_PL','completed','awaiting_payment','ready',0,'~ajVNh5u0BKnu6NGTJ5Ko-qHoK2XlKlLCg2siMYFnHEUrwJWBpx6E1d4b1675lqm','127.0.0.1',0,NULL,NULL,NULL),(24,NULL,NULL,3,NULL,22,NULL,NULL,'cart',NULL,270198,1999,272197,'2026-12-20 19:52:04','2026-12-29 18:11:47','PLN','pl_PL','cart','cart','cart',0,NULL,NULL,0,NULL,NULL,NULL),(25,NULL,NULL,3,NULL,NULL,NULL,NULL,'cart',NULL,38900,1999,40899,'2026-12-29 17:36:55','2026-12-29 17:36:55','PLN','pl_PL','cart','cart','cart',1,NULL,NULL,0,NULL,NULL,NULL),(26,NULL,NULL,3,NULL,NULL,NULL,NULL,'cart',NULL,38900,1999,40899,'2026-12-29 17:36:56','2026-12-29 17:36:57','PLN','pl_PL','cart','cart','cart',1,NULL,NULL,0,NULL,NULL,NULL),(27,NULL,NULL,3,NULL,NULL,NULL,NULL,'cart',NULL,38900,1999,40899,'2026-12-29 17:37:26','2026-12-29 17:37:26','PLN','pl_PL','cart','cart','cart',1,NULL,NULL,0,NULL,NULL,NULL),(28,NULL,NULL,3,NULL,NULL,NULL,NULL,'cart',NULL,24900,1999,26899,'2026-12-29 17:42:38','2026-12-29 17:42:38','PLN','pl_PL','cart','cart','cart',1,NULL,NULL,0,NULL,NULL,NULL),(29,NULL,NULL,3,NULL,NULL,NULL,NULL,'cart',NULL,35190,1999,37189,'2026-12-29 17:45:43','2026-12-29 17:46:11','PLN','pl_PL','cart','cart','cart',1,NULL,NULL,0,NULL,NULL,NULL),(30,NULL,NULL,3,NULL,NULL,NULL,NULL,'cart',NULL,38900,1999,40899,'2026-12-29 18:23:47','2026-12-29 18:23:47','PLN','pl_PL','cart','cart','cart',1,NULL,NULL,0,NULL,NULL,NULL),(31,NULL,NULL,3,NULL,NULL,NULL,NULL,'cart',NULL,38900,1999,40899,'2026-12-29 18:24:15','2026-12-29 18:24:16','PLN','pl_PL','cart','cart','cart',1,NULL,NULL,0,NULL,NULL,NULL),(32,NULL,NULL,3,NULL,NULL,NULL,NULL,'cart',NULL,38900,1999,40899,'2026-12-29 18:28:28','2026-12-29 18:28:29','PLN','pl_PL','cart','cart','cart',1,NULL,NULL,0,NULL,NULL,NULL),(33,NULL,NULL,3,NULL,NULL,NULL,NULL,'cart',NULL,38900,1999,40899,'2026-12-29 18:28:31','2026-12-29 18:28:31','PLN','pl_PL','cart','cart','cart',1,NULL,NULL,0,NULL,NULL,NULL),(34,NULL,NULL,3,NULL,NULL,NULL,NULL,'cart',NULL,38900,1999,40899,'2026-12-29 18:31:57','2026-12-29 18:31:57','PLN','pl_PL','cart','cart','cart',1,NULL,NULL,0,NULL,NULL,NULL);
/*!40000 ALTER TABLE `sylius_order` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_order_item`
--

DROP TABLE IF EXISTS `sylius_order_item`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_order_item` (
  `id` int NOT NULL AUTO_INCREMENT,
  `order_id` int NOT NULL,
  `variant_id` int NOT NULL,
  `quantity` int NOT NULL,
  `unit_price` int NOT NULL,
  `original_unit_price` int DEFAULT NULL,
  `units_total` int NOT NULL,
  `adjustments_total` int NOT NULL,
  `total` int NOT NULL,
  `is_immutable` tinyint(1) NOT NULL,
  `product_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `variant_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `version` int NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  KEY `IDX_77B587ED8D9F6D38` (`order_id`),
  KEY `IDX_77B587ED3B69A9AF` (`variant_id`),
  CONSTRAINT `FK_77B587ED3B69A9AF` FOREIGN KEY (`variant_id`) REFERENCES `sylius_product_variant` (`id`),
  CONSTRAINT `FK_77B587ED8D9F6D38` FOREIGN KEY (`order_id`) REFERENCES `sylius_order` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=96 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_order_item`
--

LOCK TABLES `sylius_order_item` WRITE;
/*!40000 ALTER TABLE `sylius_order_item` DISABLE KEYS */;
INSERT INTO `sylius_order_item` VALUES (71,21,545,1,8990,11990,8990,0,8990,0,NULL,NULL,1),(72,21,543,1,1890,1890,1890,0,1890,0,NULL,NULL,1),(73,21,541,1,6890,6890,6890,0,6890,0,NULL,NULL,1),(74,21,552,1,2990,2990,2990,0,2990,0,NULL,NULL,1),(75,22,543,2,1890,1890,3516,0,3516,0,NULL,NULL,2),(76,22,550,1,1490,1490,1386,0,1386,0,NULL,NULL,2),(77,22,544,1,3290,3290,3060,0,3060,0,NULL,NULL,1),(78,22,556,1,44900,44900,44900,0,44900,0,NULL,NULL,1),(79,22,555,5,21900,21900,109500,0,109500,0,NULL,NULL,1),(80,23,538,2,35010,44900,70020,0,70020,0,'Pompa wodna MTZ 80/82 (DEMO)',NULL,2),(81,23,557,4,3141,3490,12564,0,12564,0,'Łożysko kulkowe 6206 2RS – markowe (DEMO)','Łożysko kulkowe 6206 2RS – markowe (DEMO)',2),(82,24,538,7,35010,44900,245070,0,245070,0,NULL,NULL,4),(83,24,557,8,3141,3490,25128,0,25128,0,NULL,NULL,2),(84,21,538,1,38900,44900,38900,0,38900,0,NULL,NULL,1),(85,25,538,1,38900,44900,38900,0,38900,0,NULL,NULL,1),(86,26,538,1,38900,44900,38900,0,38900,0,NULL,NULL,1),(87,27,538,1,38900,44900,38900,0,38900,0,NULL,NULL,1),(88,28,574,1,24900,24900,24900,0,24900,0,NULL,NULL,1),(89,29,590,1,31900,34900,31900,0,31900,0,NULL,NULL,1),(90,29,544,1,3290,3290,3290,0,3290,0,NULL,NULL,1),(91,30,538,1,38900,44900,38900,0,38900,0,NULL,NULL,1),(92,31,538,1,38900,44900,38900,0,38900,0,NULL,NULL,1),(93,32,538,1,38900,44900,38900,0,38900,0,NULL,NULL,1),(94,33,538,1,38900,44900,38900,0,38900,0,NULL,NULL,1),(95,34,538,1,38900,44900,38900,0,38900,0,NULL,NULL,1);
/*!40000 ALTER TABLE `sylius_order_item` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_order_item_unit`
--

DROP TABLE IF EXISTS `sylius_order_item_unit`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_order_item_unit` (
  `id` int NOT NULL AUTO_INCREMENT,
  `order_item_id` int NOT NULL,
  `shipment_id` int DEFAULT NULL,
  `adjustments_total` int NOT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_82BF226EE415FB15` (`order_item_id`),
  KEY `IDX_82BF226E7BE036FC` (`shipment_id`),
  CONSTRAINT `FK_82BF226E7BE036FC` FOREIGN KEY (`shipment_id`) REFERENCES `sylius_shipment` (`id`) ON DELETE SET NULL,
  CONSTRAINT `FK_82BF226EE415FB15` FOREIGN KEY (`order_item_id`) REFERENCES `sylius_order_item` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=280 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_order_item_unit`
--

LOCK TABLES `sylius_order_item_unit` WRITE;
/*!40000 ALTER TABLE `sylius_order_item_unit` DISABLE KEYS */;
INSERT INTO `sylius_order_item_unit` VALUES (233,71,21,0,'2026-12-20 17:45:22','2026-12-20 17:45:22'),(234,72,21,0,'2026-12-20 18:28:41','2026-12-20 18:28:41'),(235,73,21,0,'2026-12-20 18:29:29','2026-12-20 18:29:29'),(236,74,21,0,'2026-12-20 18:29:46','2026-12-20 18:29:46'),(237,75,22,-132,'2026-12-20 19:34:35','2026-12-20 19:34:36'),(238,75,22,-132,'2026-12-20 19:34:35','2026-12-20 19:34:36'),(239,76,22,-104,'2026-12-20 19:34:36','2026-12-20 19:34:36'),(240,77,22,-230,'2026-12-20 19:34:36','2026-12-20 19:34:36'),(241,78,22,0,'2026-12-20 19:34:39','2026-12-20 19:34:39'),(242,79,22,0,'2026-12-20 19:34:41','2026-12-20 19:34:41'),(243,79,22,0,'2026-12-20 19:34:41','2026-12-20 19:34:41'),(244,79,22,0,'2026-12-20 19:34:41','2026-12-20 19:34:41'),(245,79,22,0,'2026-12-20 19:34:41','2026-12-20 19:34:41'),(246,79,22,0,'2026-12-20 19:34:41','2026-12-20 19:34:41'),(247,80,23,0,'2026-12-20 19:48:31','2026-12-20 19:48:31'),(248,80,23,0,'2026-12-20 19:48:31','2026-12-20 19:48:31'),(249,81,23,0,'2026-12-20 19:48:31','2026-12-20 19:48:31'),(250,81,23,0,'2026-12-20 19:48:31','2026-12-20 19:48:31'),(251,81,23,0,'2026-12-20 19:48:31','2026-12-20 19:48:31'),(252,81,23,0,'2026-12-20 19:48:31','2026-12-20 19:48:31'),(253,82,24,0,'2026-12-20 19:52:04','2026-12-20 19:52:04'),(254,82,24,0,'2026-12-20 19:52:04','2026-12-20 19:52:04'),(255,83,24,0,'2026-12-20 19:52:04','2026-12-20 19:52:04'),(256,83,24,0,'2026-12-20 19:52:04','2026-12-20 19:52:04'),(257,83,24,0,'2026-12-20 19:52:04','2026-12-20 19:52:04'),(258,83,24,0,'2026-12-20 19:52:04','2026-12-20 19:52:04'),(259,84,21,0,'2026-12-20 20:18:59','2026-12-20 20:18:59'),(260,85,25,0,'2026-12-29 17:36:55','2026-12-29 17:36:55'),(261,86,26,0,'2026-12-29 17:36:57','2026-12-29 17:36:57'),(262,87,27,0,'2026-12-29 17:37:26','2026-12-29 17:37:26'),(263,88,28,0,'2026-12-29 17:42:38','2026-12-29 17:42:38'),(264,89,29,0,'2026-12-29 17:45:43','2026-12-29 17:45:43'),(265,90,29,0,'2026-12-29 17:46:10','2026-12-29 17:46:11'),(266,82,24,0,'2026-12-29 18:06:32','2026-12-29 18:06:32'),(267,82,24,0,'2026-12-29 18:10:55','2026-12-29 18:10:55'),(268,82,24,0,'2026-12-29 18:11:47','2026-12-29 18:11:47'),(269,82,24,0,'2026-12-29 18:11:47','2026-12-29 18:11:47'),(270,82,24,0,'2026-12-29 18:11:47','2026-12-29 18:11:47'),(271,83,24,0,'2026-12-29 18:11:47','2026-12-29 18:11:47'),(272,83,24,0,'2026-12-29 18:11:47','2026-12-29 18:11:47'),(273,83,24,0,'2026-12-29 18:11:47','2026-12-29 18:11:47'),(274,83,24,0,'2026-12-29 18:11:47','2026-12-29 18:11:47'),(275,91,30,0,'2026-12-29 18:23:47','2026-12-29 18:23:47'),(276,92,31,0,'2026-12-29 18:24:15','2026-12-29 18:24:16'),(277,93,32,0,'2026-12-29 18:28:28','2026-12-29 18:28:29'),(278,94,33,0,'2026-12-29 18:28:31','2026-12-29 18:28:31'),(279,95,34,0,'2026-12-29 18:31:57','2026-12-29 18:31:57');
/*!40000 ALTER TABLE `sylius_order_item_unit` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_order_sequence`
--

DROP TABLE IF EXISTS `sylius_order_sequence`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_order_sequence` (
  `id` int NOT NULL AUTO_INCREMENT,
  `idx` int NOT NULL,
  `version` int NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_order_sequence`
--

LOCK TABLES `sylius_order_sequence` WRITE;
/*!40000 ALTER TABLE `sylius_order_sequence` DISABLE KEYS */;
INSERT INTO `sylius_order_sequence` VALUES (2,1,1);
/*!40000 ALTER TABLE `sylius_order_sequence` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_payment`
--

DROP TABLE IF EXISTS `sylius_payment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_payment` (
  `id` int NOT NULL AUTO_INCREMENT,
  `method_id` int DEFAULT NULL,
  `order_id` int NOT NULL,
  `currency_code` varchar(3) COLLATE utf8mb4_unicode_ci NOT NULL,
  `amount` int NOT NULL,
  `state` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `details` json NOT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_D9191BD419883967` (`method_id`),
  KEY `IDX_D9191BD48D9F6D38` (`order_id`),
  CONSTRAINT `FK_D9191BD419883967` FOREIGN KEY (`method_id`) REFERENCES `sylius_payment_method` (`id`),
  CONSTRAINT `FK_D9191BD48D9F6D38` FOREIGN KEY (`order_id`) REFERENCES `sylius_order` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=35 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_payment`
--

LOCK TABLES `sylius_payment` WRITE;
/*!40000 ALTER TABLE `sylius_payment` DISABLE KEYS */;
INSERT INTO `sylius_payment` VALUES (21,3,21,'PLN',61659,'cart','[]','2026-12-20 17:45:22','2026-12-20 20:18:59'),(22,3,22,'PLN',179361,'cart','[]','2026-12-20 19:34:36','2026-12-20 19:34:41'),(23,5,23,'PLN',84583,'new','[]','2026-12-20 19:48:31','2026-12-20 19:49:30'),(24,3,24,'PLN',272197,'cart','[]','2026-12-20 19:52:04','2026-12-29 18:11:47'),(25,3,25,'PLN',40899,'cart','[]','2026-12-29 17:36:55','2026-12-29 17:36:55'),(26,3,26,'PLN',40899,'cart','[]','2026-12-29 17:36:57','2026-12-29 17:36:57'),(27,3,27,'PLN',40899,'cart','[]','2026-12-29 17:37:26','2026-12-29 17:37:26'),(28,3,28,'PLN',26899,'cart','[]','2026-12-29 17:42:38','2026-12-29 17:42:38'),(29,3,29,'PLN',37189,'cart','[]','2026-12-29 17:45:43','2026-12-29 17:46:11'),(30,3,30,'PLN',40899,'cart','[]','2026-12-29 18:23:47','2026-12-29 18:23:47'),(31,3,31,'PLN',40899,'cart','[]','2026-12-29 18:24:16','2026-12-29 18:24:16'),(32,3,32,'PLN',40899,'cart','[]','2026-12-29 18:28:29','2026-12-29 18:28:29'),(33,3,33,'PLN',40899,'cart','[]','2026-12-29 18:28:31','2026-12-29 18:28:31'),(34,3,34,'PLN',40899,'cart','[]','2026-12-29 18:31:57','2026-12-29 18:31:57');
/*!40000 ALTER TABLE `sylius_payment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_payment_method`
--

DROP TABLE IF EXISTS `sylius_payment_method`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_payment_method` (
  `id` int NOT NULL AUTO_INCREMENT,
  `gateway_config_id` int DEFAULT NULL,
  `code` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `environment` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_enabled` tinyint(1) NOT NULL,
  `position` int NOT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_A75B0B0D77153098` (`code`),
  KEY `IDX_A75B0B0DF23D6140` (`gateway_config_id`),
  CONSTRAINT `FK_A75B0B0DF23D6140` FOREIGN KEY (`gateway_config_id`) REFERENCES `sylius_gateway_config` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_payment_method`
--

LOCK TABLES `sylius_payment_method` WRITE;
/*!40000 ALTER TABLE `sylius_payment_method` DISABLE KEYS */;
INSERT INTO `sylius_payment_method` VALUES (3,3,'bank_transfer',NULL,1,0,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(4,4,'cash_on_delivery',NULL,1,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(5,5,'deferred_transfer',NULL,1,5,'2026-12-20 19:39:08','2026-12-20 19:39:08');
/*!40000 ALTER TABLE `sylius_payment_method` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_payment_method_channels`
--

DROP TABLE IF EXISTS `sylius_payment_method_channels`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_payment_method_channels` (
  `payment_method_id` int NOT NULL,
  `channel_id` int NOT NULL,
  PRIMARY KEY (`payment_method_id`,`channel_id`),
  KEY `IDX_543AC0CC5AA1164F` (`payment_method_id`),
  KEY `IDX_543AC0CC72F5A1AA` (`channel_id`),
  CONSTRAINT `FK_543AC0CC5AA1164F` FOREIGN KEY (`payment_method_id`) REFERENCES `sylius_payment_method` (`id`) ON DELETE CASCADE,
  CONSTRAINT `FK_543AC0CC72F5A1AA` FOREIGN KEY (`channel_id`) REFERENCES `sylius_channel` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_payment_method_channels`
--

LOCK TABLES `sylius_payment_method_channels` WRITE;
/*!40000 ALTER TABLE `sylius_payment_method_channels` DISABLE KEYS */;
INSERT INTO `sylius_payment_method_channels` VALUES (3,3),(4,3),(5,3);
/*!40000 ALTER TABLE `sylius_payment_method_channels` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_payment_method_translation`
--

DROP TABLE IF EXISTS `sylius_payment_method_translation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_payment_method_translation` (
  `id` int NOT NULL AUTO_INCREMENT,
  `translatable_id` int NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` longtext COLLATE utf8mb4_unicode_ci,
  `instructions` longtext COLLATE utf8mb4_unicode_ci,
  `locale` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `sylius_payment_method_translation_uniq_trans` (`translatable_id`,`locale`),
  KEY `IDX_966BE3A12C2AC5D3` (`translatable_id`),
  CONSTRAINT `FK_966BE3A12C2AC5D3` FOREIGN KEY (`translatable_id`) REFERENCES `sylius_payment_method` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=20 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_payment_method_translation`
--

LOCK TABLES `sylius_payment_method_translation` WRITE;
/*!40000 ALTER TABLE `sylius_payment_method_translation` DISABLE KEYS */;
INSERT INTO `sylius_payment_method_translation` VALUES (17,3,'Przelew tradycyjny','Est ex dolores qui voluptates.','Dane do przelewu otrzymasz w e-mailu z potwierdzeniem zamówienia.','pl_PL'),(18,4,'Płatność przy odbiorze','Eos in earum itaque ut.',NULL,'pl_PL'),(19,5,'Przelew z odroczonym terminem (konto firmowe)','Zapłacisz przelewem w terminie przyznanym Twojej firmie – numer konta i termin znajdziesz na fakturze.','Termin płatności liczymy od daty wystawienia faktury.','pl_PL');
/*!40000 ALTER TABLE `sylius_payment_method_translation` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_payment_request`
--

DROP TABLE IF EXISTS `sylius_payment_request`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_payment_request` (
  `hash` binary(16) NOT NULL COMMENT '(DC2Type:uuid)',
  `method_id` int NOT NULL,
  `payment_id` int NOT NULL,
  `state` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `action` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `payload` longtext COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '(DC2Type:object)',
  `response_data` json NOT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`hash`),
  KEY `IDX_86D904B19883967` (`method_id`),
  KEY `IDX_86D904B4C3A3BB` (`payment_id`),
  CONSTRAINT `FK_86D904B19883967` FOREIGN KEY (`method_id`) REFERENCES `sylius_payment_method` (`id`) ON DELETE CASCADE,
  CONSTRAINT `FK_86D904B4C3A3BB` FOREIGN KEY (`payment_id`) REFERENCES `sylius_payment` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_payment_request`
--

LOCK TABLES `sylius_payment_request` WRITE;
/*!40000 ALTER TABLE `sylius_payment_request` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_payment_request` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_payment_security_token`
--

DROP TABLE IF EXISTS `sylius_payment_security_token`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_payment_security_token` (
  `hash` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `details` longtext COLLATE utf8mb4_unicode_ci COMMENT '(DC2Type:object)',
  `after_url` longtext COLLATE utf8mb4_unicode_ci,
  `target_url` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `gateway_name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`hash`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_payment_security_token`
--

LOCK TABLES `sylius_payment_security_token` WRITE;
/*!40000 ALTER TABLE `sylius_payment_security_token` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_payment_security_token` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_paypal_plugin_pay_pal_credentials`
--

DROP TABLE IF EXISTS `sylius_paypal_plugin_pay_pal_credentials`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_paypal_plugin_pay_pal_credentials` (
  `id` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `payment_method_id` int DEFAULT NULL,
  `access_token` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `creation_time` datetime NOT NULL,
  `expiration_time` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_C56F54AD5AA1164F` (`payment_method_id`),
  CONSTRAINT `FK_C56F54AD5AA1164F` FOREIGN KEY (`payment_method_id`) REFERENCES `sylius_payment_method` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_paypal_plugin_pay_pal_credentials`
--

LOCK TABLES `sylius_paypal_plugin_pay_pal_credentials` WRITE;
/*!40000 ALTER TABLE `sylius_paypal_plugin_pay_pal_credentials` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_paypal_plugin_pay_pal_credentials` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_paypal_plugin_shipment_tracking`
--

DROP TABLE IF EXISTS `sylius_paypal_plugin_shipment_tracking`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_paypal_plugin_shipment_tracking` (
  `id` int NOT NULL AUTO_INCREMENT,
  `shipment_id` int NOT NULL,
  `carrier` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `carrier_name_other` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `paypal_tracker_id` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `state` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL,
  `attempts` int NOT NULL DEFAULT '0',
  `last_error` longtext COLLATE utf8mb4_unicode_ci,
  `created_at` datetime NOT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_D2A2F8D67BE036FC` (`shipment_id`),
  CONSTRAINT `FK_D2A2F8D67BE036FC` FOREIGN KEY (`shipment_id`) REFERENCES `sylius_shipment` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_paypal_plugin_shipment_tracking`
--

LOCK TABLES `sylius_paypal_plugin_shipment_tracking` WRITE;
/*!40000 ALTER TABLE `sylius_paypal_plugin_shipment_tracking` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_paypal_plugin_shipment_tracking` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_product`
--

DROP TABLE IF EXISTS `sylius_product`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_product` (
  `id` int NOT NULL AUTO_INCREMENT,
  `main_taxon_id` int DEFAULT NULL,
  `code` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime DEFAULT NULL,
  `enabled` tinyint(1) NOT NULL,
  `variant_selection_method` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `average_rating` double NOT NULL DEFAULT '0',
  `product_type_id` int DEFAULT NULL,
  `part_quality` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `interchange_group` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `core_deposit` int DEFAULT NULL,
  `dim_inner` double DEFAULT NULL,
  `dim_outer` double DEFAULT NULL,
  `dim_width` double DEFAULT NULL,
  `dim_length` double DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_677B9B7477153098` (`code`),
  KEY `IDX_677B9B74731E505` (`main_taxon_id`),
  KEY `IDX_677B9B7414959723` (`product_type_id`),
  KEY `app_product_interchange_group` (`interchange_group`),
  CONSTRAINT `FK_677B9B7414959723` FOREIGN KEY (`product_type_id`) REFERENCES `mollie_product_type` (`id`) ON DELETE SET NULL,
  CONSTRAINT `FK_677B9B74731E505` FOREIGN KEY (`main_taxon_id`) REFERENCES `sylius_taxon` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=148 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_product`
--

LOCK TABLES `sylius_product` WRITE;
/*!40000 ALTER TABLE `sylius_product` DISABLE KEYS */;
INSERT INTO `sylius_product` VALUES (88,14,'DEMO-001','2026-12-19 16:29:55','2026-12-20 18:58:57',1,'match',0,NULL,'original','pompa-wody-mtz',NULL,NULL,NULL,NULL,NULL),(89,55,'DEMO-002','2026-12-15 06:36:36','2026-12-20 19:01:51',1,'match',0,NULL,'original','filtr-oleju-c360',NULL,NULL,NULL,NULL,NULL),(90,34,'DEMO-003','2026-12-17 17:35:54','2026-12-20 19:01:51',1,'match',0,NULL,'economy',NULL,NULL,50,NULL,NULL,200),(91,33,'DEMO-004','2026-12-14 15:04:31','2026-12-20 19:01:51',1,'match',0,NULL,'economy',NULL,NULL,10,NULL,NULL,1000),(92,39,'DEMO-005','2026-12-14 11:16:25','2026-12-20 17:17:38',1,'match',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),(93,40,'DEMO-006','2026-12-15 08:45:55','2026-12-20 19:01:51',1,'match',0,NULL,'economy','lozysko-6206-2rs',NULL,30,62,16,NULL),(94,41,'DEMO-007','2026-12-14 22:38:21','2026-12-20 19:01:51',1,'match',0,NULL,'economy',NULL,NULL,NULL,NULL,17,1600),(95,51,'DEMO-008','2026-12-20 04:46:34','2026-12-20 17:17:38',1,'match',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),(96,50,'DEMO-009','2026-12-18 04:47:57','2026-12-20 17:17:38',1,'match',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),(97,61,'DEMO-010','2026-12-17 22:29:09','2026-12-20 17:17:38',1,'match',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),(98,24,'DEMO-011','2026-12-18 01:53:32','2026-12-20 17:17:38',1,'match',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),(99,29,'DEMO-012','2026-12-19 22:56:22','2026-12-20 17:17:38',1,'match',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),(100,46,'DEMO-013','2026-12-18 05:17:32','2026-12-20 19:01:51',1,'match',0,NULL,'economy',NULL,NULL,85,110,12,NULL),(101,52,'DEMO-014','2026-12-14 15:39:09','2026-12-20 19:01:51',1,'match',0,NULL,'premium','rozrusznik-mtz',NULL,NULL,NULL,NULL,NULL),(102,37,'DEMO-015','2026-12-18 02:36:52','2026-12-20 17:17:38',1,'match',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),(103,81,'DEMO-016','2026-12-20 01:55:02','2026-12-20 17:17:38',1,'match',0,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),(104,14,'DEMO-017','2026-12-20 19:01:50','2026-12-20 19:01:51',1,'choice',0,NULL,'premium','pompa-wody-mtz',NULL,NULL,NULL,NULL,NULL),(105,14,'DEMO-018','2026-12-20 19:01:50','2026-12-20 19:01:51',1,'choice',0,NULL,'economy','pompa-wody-mtz',NULL,NULL,NULL,NULL,NULL),(106,14,'DEMO-019','2026-12-20 19:01:50','2026-12-20 19:01:51',1,'choice',0,NULL,'regenerated','rozrusznik-mtz',15000,NULL,NULL,NULL,NULL),(107,40,'DEMO-020','2026-12-20 19:01:50','2026-12-20 19:01:51',1,'choice',0,NULL,'premium','lozysko-6206-2rs',NULL,30,62,16,NULL),(108,40,'DEMO-021','2026-12-20 19:01:50','2026-12-20 19:01:51',1,'choice',0,NULL,'economy','lozysko-6205-2rs',NULL,25,52,15,NULL),(109,40,'DEMO-022','2026-12-20 19:01:51','2026-12-20 19:01:51',1,'choice',0,NULL,'economy','lozysko-6305-2rs',NULL,25,62,17,NULL),(110,46,'DEMO-023','2026-12-20 19:01:51','2026-12-20 19:01:51',1,'choice',0,NULL,'economy',NULL,NULL,85,110,10,NULL),(111,55,'DEMO-024','2026-12-20 19:01:51','2026-12-20 19:01:51',1,'choice',0,NULL,'economy','filtr-oleju-c360',NULL,NULL,NULL,NULL,NULL),(112,15,'AS-1001','2026-12-29 17:27:11','2026-12-29 17:27:11',1,'choice',0,NULL,'premium',NULL,NULL,NULL,NULL,NULL,NULL),(113,15,'AS-1002','2026-12-29 17:27:11','2026-12-29 17:27:11',1,'choice',0,NULL,'premium',NULL,NULL,NULL,NULL,NULL,NULL),(114,15,'AS-1003','2026-12-29 17:27:11','2026-12-29 17:27:11',1,'choice',0,NULL,'premium',NULL,NULL,NULL,NULL,NULL,NULL),(115,15,'AS-1011','2026-12-29 17:27:11','2026-12-29 17:27:11',1,'choice',0,NULL,'premium',NULL,NULL,NULL,NULL,NULL,NULL),(116,15,'AS-1012','2026-12-29 17:27:11','2026-12-29 17:27:11',1,'choice',0,NULL,'premium','przewod-dolny-c360',NULL,NULL,NULL,NULL,NULL),(117,15,'AS-1013','2026-12-29 17:27:11','2026-12-29 17:27:11',1,'choice',0,NULL,'premium','przewod-dolny-c360',NULL,NULL,NULL,NULL,NULL),(118,15,'AS-1014','2026-12-29 17:27:11','2026-12-29 17:27:11',1,'choice',0,NULL,'economy',NULL,NULL,NULL,NULL,NULL,NULL),(119,15,'AS-1015','2026-12-29 17:27:11','2026-12-29 17:27:11',1,'choice',0,NULL,'premium',NULL,NULL,NULL,NULL,NULL,NULL),(120,15,'AS-1016','2026-12-29 17:27:11','2026-12-29 17:27:11',1,'choice',0,NULL,'premium','pompa-wody-s4003',NULL,NULL,NULL,NULL,NULL),(121,15,'AS-1017','2026-12-29 17:27:11','2026-12-29 17:27:11',1,'choice',0,NULL,'economy','pompa-wody-s4003',NULL,NULL,NULL,NULL,NULL),(122,15,'AS-1018','2026-12-29 17:27:11','2026-12-29 17:27:11',1,'choice',0,NULL,'premium',NULL,NULL,NULL,NULL,NULL,NULL),(123,41,'AS-1019','2026-12-29 17:27:11','2026-12-29 17:27:11',1,'choice',0,NULL,'premium',NULL,NULL,NULL,NULL,NULL,NULL),(124,16,'AS-1021','2026-12-29 17:27:11','2026-12-29 17:27:11',1,'choice',0,NULL,'premium',NULL,NULL,NULL,NULL,NULL,NULL),(125,16,'AS-1022','2026-12-29 17:27:11','2026-12-29 17:27:11',1,'choice',0,NULL,'premium',NULL,NULL,NULL,NULL,NULL,NULL),(126,16,'AS-1023','2026-12-29 17:27:11','2026-12-29 17:27:11',1,'choice',0,NULL,'premium',NULL,NULL,NULL,NULL,NULL,NULL),(127,16,'AS-1024','2026-12-29 17:27:12','2026-12-29 17:27:12',1,'choice',0,NULL,'premium',NULL,NULL,NULL,NULL,NULL,NULL),(128,14,'AS-1031','2026-12-29 17:27:12','2026-12-29 17:27:12',1,'choice',0,NULL,'premium',NULL,NULL,NULL,NULL,NULL,NULL),(129,14,'AS-1032','2026-12-29 17:27:12','2026-12-29 17:27:12',1,'choice',0,NULL,'premium',NULL,NULL,NULL,NULL,NULL,NULL),(130,14,'AS-1033','2026-12-29 17:27:12','2026-12-29 17:27:12',1,'choice',0,NULL,'premium',NULL,NULL,NULL,NULL,NULL,NULL),(131,14,'AS-1034','2026-12-29 17:27:12','2026-12-29 17:27:12',1,'choice',0,NULL,'premium',NULL,NULL,NULL,NULL,NULL,NULL),(132,18,'AS-1041','2026-12-29 17:27:12','2026-12-29 17:27:12',1,'choice',0,NULL,'premium',NULL,NULL,NULL,NULL,NULL,NULL),(133,18,'AS-1042','2026-12-29 17:27:12','2026-12-29 17:27:12',1,'choice',0,NULL,'premium',NULL,NULL,NULL,NULL,NULL,NULL),(134,55,'AS-2001','2026-12-29 17:27:12','2026-12-29 17:27:12',1,'choice',0,NULL,'premium',NULL,NULL,NULL,NULL,NULL,NULL),(135,56,'AS-2002','2026-12-29 17:27:12','2026-12-29 17:27:12',1,'choice',0,NULL,'premium',NULL,NULL,NULL,NULL,NULL,NULL),(136,56,'AS-2003','2026-12-29 17:27:12','2026-12-29 17:27:12',1,'choice',0,NULL,'premium',NULL,NULL,NULL,NULL,NULL,NULL),(137,57,'AS-2004','2026-12-29 17:27:12','2026-12-29 17:27:12',1,'choice',0,NULL,'premium',NULL,NULL,NULL,NULL,NULL,NULL),(138,57,'AS-2005','2026-12-29 17:27:12','2026-12-29 17:27:12',1,'choice',0,NULL,'premium',NULL,NULL,NULL,NULL,NULL,NULL),(139,52,'AS-3001','2026-12-29 17:27:12','2026-12-29 17:27:12',1,'choice',0,NULL,'premium',NULL,NULL,NULL,NULL,NULL,NULL),(140,52,'AS-3002','2026-12-29 17:27:12','2026-12-29 17:27:12',1,'choice',0,NULL,'premium',NULL,NULL,NULL,NULL,NULL,NULL),(141,52,'AS-3003','2026-12-29 17:27:12','2026-12-29 17:27:12',1,'choice',0,NULL,'premium',NULL,NULL,NULL,NULL,NULL,NULL),(142,15,'AS-4001','2026-12-29 17:27:12','2026-12-29 17:27:12',1,'choice',0,NULL,'premium',NULL,NULL,NULL,NULL,NULL,NULL),(143,14,'AS-4002','2026-12-29 17:27:12','2026-12-29 17:27:12',1,'choice',0,NULL,'premium',NULL,NULL,NULL,NULL,NULL,NULL),(144,15,'AS-4003','2026-12-29 17:27:12','2026-12-29 17:27:12',1,'choice',0,NULL,'premium',NULL,NULL,NULL,NULL,NULL,NULL),(145,14,'AS-4004','2026-12-29 17:27:12','2026-12-29 17:27:13',1,'choice',0,NULL,'premium',NULL,NULL,NULL,NULL,NULL,NULL),(146,35,'AS-5001','2026-12-29 17:27:13','2026-12-29 17:27:13',1,'choice',0,NULL,'premium',NULL,NULL,NULL,NULL,NULL,NULL),(147,35,'AS-5002','2026-12-29 17:27:13','2026-12-29 17:27:13',1,'choice',0,NULL,'premium',NULL,NULL,NULL,NULL,NULL,NULL);
/*!40000 ALTER TABLE `sylius_product` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_product_association`
--

DROP TABLE IF EXISTS `sylius_product_association`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_product_association` (
  `id` int NOT NULL AUTO_INCREMENT,
  `association_type_id` int NOT NULL,
  `product_id` int NOT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `product_association_idx` (`product_id`,`association_type_id`),
  KEY `IDX_48E9CDABB1E1C39` (`association_type_id`),
  KEY `IDX_48E9CDAB4584665A` (`product_id`),
  CONSTRAINT `FK_48E9CDAB4584665A` FOREIGN KEY (`product_id`) REFERENCES `sylius_product` (`id`) ON DELETE CASCADE,
  CONSTRAINT `FK_48E9CDABB1E1C39` FOREIGN KEY (`association_type_id`) REFERENCES `sylius_product_association_type` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_product_association`
--

LOCK TABLES `sylius_product_association` WRITE;
/*!40000 ALTER TABLE `sylius_product_association` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_product_association` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_product_association_product`
--

DROP TABLE IF EXISTS `sylius_product_association_product`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_product_association_product` (
  `association_id` int NOT NULL,
  `product_id` int NOT NULL,
  PRIMARY KEY (`association_id`,`product_id`),
  KEY `IDX_A427B983EFB9C8A5` (`association_id`),
  KEY `IDX_A427B9834584665A` (`product_id`),
  CONSTRAINT `FK_A427B9834584665A` FOREIGN KEY (`product_id`) REFERENCES `sylius_product` (`id`) ON DELETE CASCADE,
  CONSTRAINT `FK_A427B983EFB9C8A5` FOREIGN KEY (`association_id`) REFERENCES `sylius_product_association` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_product_association_product`
--

LOCK TABLES `sylius_product_association_product` WRITE;
/*!40000 ALTER TABLE `sylius_product_association_product` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_product_association_product` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_product_association_type`
--

DROP TABLE IF EXISTS `sylius_product_association_type`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_product_association_type` (
  `id` int NOT NULL AUTO_INCREMENT,
  `code` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_CCB8914C77153098` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_product_association_type`
--

LOCK TABLES `sylius_product_association_type` WRITE;
/*!40000 ALTER TABLE `sylius_product_association_type` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_product_association_type` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_product_association_type_translation`
--

DROP TABLE IF EXISTS `sylius_product_association_type_translation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_product_association_type_translation` (
  `id` int NOT NULL AUTO_INCREMENT,
  `translatable_id` int NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `locale` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `sylius_product_association_type_translation_uniq_trans` (`translatable_id`,`locale`),
  KEY `IDX_4F618E52C2AC5D3` (`translatable_id`),
  CONSTRAINT `FK_4F618E52C2AC5D3` FOREIGN KEY (`translatable_id`) REFERENCES `sylius_product_association_type` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_product_association_type_translation`
--

LOCK TABLES `sylius_product_association_type_translation` WRITE;
/*!40000 ALTER TABLE `sylius_product_association_type_translation` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_product_association_type_translation` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_product_attribute`
--

DROP TABLE IF EXISTS `sylius_product_attribute`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_product_attribute` (
  `id` int NOT NULL AUTO_INCREMENT,
  `code` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `storage_type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `configuration` json NOT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime DEFAULT NULL,
  `position` int NOT NULL,
  `translatable` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_BFAF484A77153098` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=21 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_product_attribute`
--

LOCK TABLES `sylius_product_attribute` WRITE;
/*!40000 ALTER TABLE `sylius_product_attribute` DISABLE KEYS */;
INSERT INTO `sylius_product_attribute` VALUES (15,'nr_katalogowy','text','text','[]','2026-12-20 17:17:38','2026-12-20 17:17:38',0,0),(16,'nr_oem','text','text','[]','2026-12-20 17:17:38','2026-12-20 17:17:38',1,0),(17,'pasuje_do','text','text','[]','2026-12-20 17:17:38','2026-12-20 17:17:38',2,0),(18,'producent','text','text','[]','2026-12-20 17:17:38','2026-12-20 17:17:38',3,0),(19,'waga','text','text','[]','2026-12-20 17:17:38','2026-12-20 17:17:38',4,0),(20,'wymiary','text','text','[]','2026-12-20 17:17:38','2026-12-20 17:17:38',5,0);
/*!40000 ALTER TABLE `sylius_product_attribute` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_product_attribute_translation`
--

DROP TABLE IF EXISTS `sylius_product_attribute_translation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_product_attribute_translation` (
  `id` int NOT NULL AUTO_INCREMENT,
  `translatable_id` int NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `locale` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `sylius_product_attribute_translation_uniq_trans` (`translatable_id`,`locale`),
  KEY `IDX_93850EBA2C2AC5D3` (`translatable_id`),
  CONSTRAINT `FK_93850EBA2C2AC5D3` FOREIGN KEY (`translatable_id`) REFERENCES `sylius_product_attribute` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=119 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_product_attribute_translation`
--

LOCK TABLES `sylius_product_attribute_translation` WRITE;
/*!40000 ALTER TABLE `sylius_product_attribute_translation` DISABLE KEYS */;
INSERT INTO `sylius_product_attribute_translation` VALUES (113,15,'Nr katalogowy','pl_PL'),(114,16,'Numery zamienne / OEM','pl_PL'),(115,17,'Pasuje do','pl_PL'),(116,18,'Producent','pl_PL'),(117,19,'Waga','pl_PL'),(118,20,'Wymiary','pl_PL');
/*!40000 ALTER TABLE `sylius_product_attribute_translation` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_product_attribute_value`
--

DROP TABLE IF EXISTS `sylius_product_attribute_value`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_product_attribute_value` (
  `id` int NOT NULL AUTO_INCREMENT,
  `product_id` int NOT NULL,
  `attribute_id` int NOT NULL,
  `locale_code` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `text_value` longtext COLLATE utf8mb4_unicode_ci,
  `boolean_value` tinyint(1) DEFAULT NULL,
  `integer_value` int DEFAULT NULL,
  `float_value` double DEFAULT NULL,
  `datetime_value` datetime DEFAULT NULL,
  `date_value` date DEFAULT NULL,
  `json_value` json DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_8A053E544584665A` (`product_id`),
  KEY `IDX_8A053E54B6E62EFA` (`attribute_id`),
  CONSTRAINT `FK_8A053E544584665A` FOREIGN KEY (`product_id`) REFERENCES `sylius_product` (`id`) ON DELETE CASCADE,
  CONSTRAINT `FK_8A053E54B6E62EFA` FOREIGN KEY (`attribute_id`) REFERENCES `sylius_product_attribute` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2293 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_product_attribute_value`
--

LOCK TABLES `sylius_product_attribute_value` WRITE;
/*!40000 ALTER TABLE `sylius_product_attribute_value` DISABLE KEYS */;
INSERT INTO `sylius_product_attribute_value` VALUES (2091,88,15,NULL,'240-1307010-A',NULL,NULL,NULL,NULL,NULL,NULL),(2092,88,16,NULL,'240-1307010, 240-1307010-A1',NULL,NULL,NULL,NULL,NULL,NULL),(2093,88,17,NULL,'MTZ 80/82, MTZ 80/82 (D-243), Pronar 82A',NULL,NULL,NULL,NULL,NULL,NULL),(2094,88,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2095,88,19,NULL,'6,2 kg',NULL,NULL,NULL,NULL,NULL,NULL),(2096,89,15,NULL,'FO-360-D',NULL,NULL,NULL,NULL,NULL,NULL),(2097,89,16,NULL,'50-110-111',NULL,NULL,NULL,NULL,NULL,NULL),(2098,89,17,NULL,'Ursus C-360',NULL,NULL,NULL,NULL,NULL,NULL),(2099,89,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2100,89,19,NULL,'0,4 kg',NULL,NULL,NULL,NULL,NULL,NULL),(2101,90,15,NULL,'CJ2F-50/32x200',NULL,NULL,NULL,NULL,NULL,NULL),(2102,90,17,NULL,'Uniwersalny',NULL,NULL,NULL,NULL,NULL,NULL),(2103,90,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2104,90,19,NULL,'7,8 kg',NULL,NULL,NULL,NULL,NULL,NULL),(2105,90,20,NULL,'skok 200 mm, długość zamknięta 405 mm',NULL,NULL,NULL,NULL,NULL,NULL),(2106,91,15,NULL,'2SN10-1000-M18',NULL,NULL,NULL,NULL,NULL,NULL),(2107,91,17,NULL,'Uniwersalny',NULL,NULL,NULL,NULL,NULL,NULL),(2108,91,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2109,91,19,NULL,'0,9 kg',NULL,NULL,NULL,NULL,NULL,NULL),(2110,91,20,NULL,'DN10, długość 1000 mm',NULL,NULL,NULL,NULL,NULL,NULL),(2111,92,15,NULL,'WPT-1010-540',NULL,NULL,NULL,NULL,NULL,NULL),(2112,92,17,NULL,'Kosiarki, glebogryzarki, rozsiewacze',NULL,NULL,NULL,NULL,NULL,NULL),(2113,92,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2114,92,19,NULL,'14 kg',NULL,NULL,NULL,NULL,NULL,NULL),(2115,92,20,NULL,'długość zsunięta 1010 mm',NULL,NULL,NULL,NULL,NULL,NULL),(2116,93,15,NULL,'6206-2RS',NULL,NULL,NULL,NULL,NULL,NULL),(2117,93,16,NULL,'180206',NULL,NULL,NULL,NULL,NULL,NULL),(2118,93,17,NULL,'Uniwersalne',NULL,NULL,NULL,NULL,NULL,NULL),(2119,93,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2120,93,19,NULL,'0,2 kg',NULL,NULL,NULL,NULL,NULL,NULL),(2121,93,20,NULL,'30 x 62 x 16 mm',NULL,NULL,NULL,NULL,NULL,NULL),(2122,94,15,NULL,'B-1600',NULL,NULL,NULL,NULL,NULL,NULL),(2123,94,17,NULL,'Bizon Z056 Super',NULL,NULL,NULL,NULL,NULL,NULL),(2124,94,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2125,94,19,NULL,'0,3 kg',NULL,NULL,NULL,NULL,NULL,NULL),(2126,94,20,NULL,'17 x 1600 Li',NULL,NULL,NULL,NULL,NULL,NULL),(2127,95,15,NULL,'LED-48-R',NULL,NULL,NULL,NULL,NULL,NULL),(2128,95,17,NULL,'Ciągniki, kombajny, ładowarki',NULL,NULL,NULL,NULL,NULL,NULL),(2129,95,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2130,95,19,NULL,'0,8 kg',NULL,NULL,NULL,NULL,NULL,NULL),(2131,96,15,NULL,'AKU-140-800',NULL,NULL,NULL,NULL,NULL,NULL),(2132,96,17,NULL,'MTZ 80/82, MTZ 80/82 (D-243), Ursus C-360, Zetor 7211',NULL,NULL,NULL,NULL,NULL,NULL),(2133,96,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2134,96,19,NULL,'32 kg',NULL,NULL,NULL,NULL,NULL,NULL),(2135,96,20,NULL,'513 x 189 x 223 mm',NULL,NULL,NULL,NULL,NULL,NULL),(2136,97,15,NULL,'UTTO-20',NULL,NULL,NULL,NULL,NULL,NULL),(2137,97,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2138,97,19,NULL,'18 kg',NULL,NULL,NULL,NULL,NULL,NULL),(2139,98,15,NULL,'NK-L-107',NULL,NULL,NULL,NULL,NULL,NULL),(2140,98,17,NULL,'Kosiarki rotacyjne 1,35 / 1,65 m',NULL,NULL,NULL,NULL,NULL,NULL),(2141,98,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2142,98,19,NULL,'0,15 kg',NULL,NULL,NULL,NULL,NULL,NULL),(2143,98,20,NULL,'107 x 48 x 4 mm',NULL,NULL,NULL,NULL,NULL,NULL),(2144,99,15,NULL,'ZS-32x10',NULL,NULL,NULL,NULL,NULL,NULL),(2145,99,17,NULL,'Agregaty uprawowe',NULL,NULL,NULL,NULL,NULL,NULL),(2146,99,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2147,99,19,NULL,'1,1 kg',NULL,NULL,NULL,NULL,NULL,NULL),(2148,100,15,NULL,'S-85x110x12',NULL,NULL,NULL,NULL,NULL,NULL),(2149,100,17,NULL,'MTZ 80/82, Władimirec T-25A',NULL,NULL,NULL,NULL,NULL,NULL),(2150,100,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2151,100,19,NULL,'0,05 kg',NULL,NULL,NULL,NULL,NULL,NULL),(2152,100,20,NULL,'85 x 110 x 12 mm',NULL,NULL,NULL,NULL,NULL,NULL),(2153,101,15,NULL,'RR-12-28',NULL,NULL,NULL,NULL,NULL,NULL),(2154,101,16,NULL,'24.3708-01',NULL,NULL,NULL,NULL,NULL,NULL),(2155,101,17,NULL,'MTZ 80/82, MTZ 80/82 (D-243), Pronar 82A',NULL,NULL,NULL,NULL,NULL,NULL),(2156,101,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2157,101,19,NULL,'5,4 kg',NULL,NULL,NULL,NULL,NULL,NULL),(2158,102,15,NULL,'SZ-ISOA-12-W',NULL,NULL,NULL,NULL,NULL,NULL),(2159,102,17,NULL,'Uniwersalne',NULL,NULL,NULL,NULL,NULL,NULL),(2160,102,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2161,102,19,NULL,'0,25 kg',NULL,NULL,NULL,NULL,NULL,NULL),(2162,103,15,NULL,'RK-NIT-10',NULL,NULL,NULL,NULL,NULL,NULL),(2163,103,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2164,103,19,NULL,'0,9 kg',NULL,NULL,NULL,NULL,NULL,NULL),(2165,112,15,NULL,'50017031',NULL,NULL,NULL,NULL,NULL,NULL),(2166,112,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2167,113,15,NULL,'50017062',NULL,NULL,NULL,NULL,NULL,NULL),(2168,113,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2169,114,15,NULL,'50007400',NULL,NULL,NULL,NULL,NULL,NULL),(2170,114,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2171,115,15,NULL,'AS-360-G',NULL,NULL,NULL,NULL,NULL,NULL),(2172,115,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2173,116,15,NULL,'AS-360-D',NULL,NULL,NULL,NULL,NULL,NULL),(2174,116,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2175,117,15,NULL,'AS-360-DS',NULL,NULL,NULL,NULL,NULL,NULL),(2176,117,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2177,118,15,NULL,'AS-360-T',NULL,NULL,NULL,NULL,NULL,NULL),(2178,118,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2179,119,15,NULL,'AS-360-KPL',NULL,NULL,NULL,NULL,NULL,NULL),(2180,119,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2181,120,15,NULL,'AS-PW-4003',NULL,NULL,NULL,NULL,NULL,NULL),(2182,120,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2183,121,15,NULL,'AS-PW-4003E',NULL,NULL,NULL,NULL,NULL,NULL),(2184,121,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2185,122,15,NULL,'AS-CH-360',NULL,NULL,NULL,NULL,NULL,NULL),(2186,122,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2187,123,15,NULL,'AS-PK-360',NULL,NULL,NULL,NULL,NULL,NULL),(2188,123,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2189,124,15,NULL,'41312874',NULL,NULL,NULL,NULL,NULL,NULL),(2190,124,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2191,125,15,NULL,'AS-3P-G',NULL,NULL,NULL,NULL,NULL,NULL),(2192,125,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2193,126,15,NULL,'AS-3P-D',NULL,NULL,NULL,NULL,NULL,NULL),(2194,126,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2195,127,15,NULL,'AS-TH-3P',NULL,NULL,NULL,NULL,NULL,NULL),(2196,127,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2197,128,15,NULL,'AS-MTZ-G',NULL,NULL,NULL,NULL,NULL,NULL),(2198,128,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2199,129,15,NULL,'AS-MTZ-D',NULL,NULL,NULL,NULL,NULL,NULL),(2200,129,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2201,130,15,NULL,'AS-TH-240',NULL,NULL,NULL,NULL,NULL,NULL),(2202,130,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2203,131,15,NULL,'AS-CH-MTZ',NULL,NULL,NULL,NULL,NULL,NULL),(2204,131,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2205,132,15,NULL,'AS-Z52-G',NULL,NULL,NULL,NULL,NULL,NULL),(2206,132,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2207,133,15,NULL,'AS-Z72-D',NULL,NULL,NULL,NULL,NULL,NULL),(2208,133,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2209,134,15,NULL,'AS-FO-3P',NULL,NULL,NULL,NULL,NULL,NULL),(2210,134,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2211,135,15,NULL,'AS-FP-360',NULL,NULL,NULL,NULL,NULL,NULL),(2212,135,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2213,136,15,NULL,'AS-FP-240',NULL,NULL,NULL,NULL,NULL,NULL),(2214,136,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2215,137,15,NULL,'AS-FA-Z',NULL,NULL,NULL,NULL,NULL,NULL),(2216,137,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2217,138,15,NULL,'AS-FA-240',NULL,NULL,NULL,NULL,NULL,NULL),(2218,138,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2219,139,15,NULL,'AS-RR-4003',NULL,NULL,NULL,NULL,NULL,NULL),(2220,139,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2221,140,15,NULL,'AS-AL-55',NULL,NULL,NULL,NULL,NULL,NULL),(2222,140,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2223,141,15,NULL,'AS-AL-240',NULL,NULL,NULL,NULL,NULL,NULL),(2224,141,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2225,142,15,NULL,'AS-SH-360',NULL,NULL,NULL,NULL,NULL,NULL),(2226,142,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2227,143,15,NULL,'AS-TH-80',NULL,NULL,NULL,NULL,NULL,NULL),(2228,143,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2229,144,15,NULL,'AS-TS-360',NULL,NULL,NULL,NULL,NULL,NULL),(2230,144,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2231,145,15,NULL,'AS-TS-80',NULL,NULL,NULL,NULL,NULL,NULL),(2232,145,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2233,146,15,NULL,'AS-PH-360',NULL,NULL,NULL,NULL,NULL,NULL),(2234,146,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2235,147,15,NULL,'AS-PH-32',NULL,NULL,NULL,NULL,NULL,NULL),(2236,147,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2237,104,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2238,104,15,NULL,'WP-240P',NULL,NULL,NULL,NULL,NULL,NULL),(2239,105,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2240,105,15,NULL,'WP-240E',NULL,NULL,NULL,NULL,NULL,NULL),(2241,106,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2242,106,15,NULL,'ST-28R-REG',NULL,NULL,NULL,NULL,NULL,NULL),(2243,107,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2244,107,15,NULL,'6206-2RSH',NULL,NULL,NULL,NULL,NULL,NULL),(2245,108,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2246,108,15,NULL,'6205-2RS',NULL,NULL,NULL,NULL,NULL,NULL),(2247,109,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2248,109,15,NULL,'6305-2RS',NULL,NULL,NULL,NULL,NULL,NULL),(2249,110,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2250,110,15,NULL,'85x110x10',NULL,NULL,NULL,NULL,NULL,NULL),(2251,111,18,NULL,'AgroSello',NULL,NULL,NULL,NULL,NULL,NULL),(2252,111,15,NULL,'FO-360E',NULL,NULL,NULL,NULL,NULL,NULL),(2253,112,17,NULL,'Ursus C-330, Ursus C-330M',NULL,NULL,NULL,NULL,NULL,NULL),(2254,113,17,NULL,'Ursus C-330, Ursus C-330M',NULL,NULL,NULL,NULL,NULL,NULL),(2255,114,17,NULL,'Ursus C-330',NULL,NULL,NULL,NULL,NULL,NULL),(2256,115,17,NULL,'Ursus C-360',NULL,NULL,NULL,NULL,NULL,NULL),(2257,116,17,NULL,'Ursus C-360',NULL,NULL,NULL,NULL,NULL,NULL),(2258,117,17,NULL,'Ursus C-360',NULL,NULL,NULL,NULL,NULL,NULL),(2259,118,17,NULL,'Ursus C-360',NULL,NULL,NULL,NULL,NULL,NULL),(2260,119,17,NULL,'Ursus C-360',NULL,NULL,NULL,NULL,NULL,NULL),(2261,120,17,NULL,'Ursus C-360',NULL,NULL,NULL,NULL,NULL,NULL),(2262,121,17,NULL,'Ursus C-360',NULL,NULL,NULL,NULL,NULL,NULL),(2263,122,17,NULL,'Ursus C-360',NULL,NULL,NULL,NULL,NULL,NULL),(2264,123,17,NULL,'Ursus C-360',NULL,NULL,NULL,NULL,NULL,NULL),(2265,124,17,NULL,'Ursus C-360-3P, Ursus 2812, Massey Ferguson MF 255',NULL,NULL,NULL,NULL,NULL,NULL),(2266,125,17,NULL,'Ursus C-360-3P',NULL,NULL,NULL,NULL,NULL,NULL),(2267,126,17,NULL,'Ursus C-360-3P',NULL,NULL,NULL,NULL,NULL,NULL),(2268,127,17,NULL,'Ursus C-360-3P, Ursus 2812, Massey Ferguson MF 255',NULL,NULL,NULL,NULL,NULL,NULL),(2269,128,17,NULL,'MTZ 80/82, MTZ 80/82 (D-243)',NULL,NULL,NULL,NULL,NULL,NULL),(2270,129,17,NULL,'MTZ 80/82, MTZ 80/82 (D-243)',NULL,NULL,NULL,NULL,NULL,NULL),(2271,130,17,NULL,'MTZ 80/82, MTZ 80/82 (D-243), Pronar 82A',NULL,NULL,NULL,NULL,NULL,NULL),(2272,131,17,NULL,'MTZ 80/82, MTZ 80/82 (D-243)',NULL,NULL,NULL,NULL,NULL,NULL),(2273,132,17,NULL,'Zetor 5211',NULL,NULL,NULL,NULL,NULL,NULL),(2274,133,17,NULL,'Zetor 7211',NULL,NULL,NULL,NULL,NULL,NULL),(2275,134,17,NULL,'Ursus C-360-3P, Ursus 2812, Massey Ferguson MF 255',NULL,NULL,NULL,NULL,NULL,NULL),(2276,135,17,NULL,'Ursus C-360, Ursus C-330, Ursus C-330M',NULL,NULL,NULL,NULL,NULL,NULL),(2277,136,17,NULL,'MTZ 80/82, MTZ 80/82 (D-243), Pronar 82A',NULL,NULL,NULL,NULL,NULL,NULL),(2278,137,17,NULL,'Zetor 5211, Zetor 7211',NULL,NULL,NULL,NULL,NULL,NULL),(2279,138,17,NULL,'MTZ 80/82, MTZ 80/82 (D-243), Pronar 82A',NULL,NULL,NULL,NULL,NULL,NULL),(2280,139,17,NULL,'Ursus C-360',NULL,NULL,NULL,NULL,NULL,NULL),(2281,140,17,NULL,'Ursus C-360, Ursus C-330, Ursus C-330M',NULL,NULL,NULL,NULL,NULL,NULL),(2282,141,17,NULL,'MTZ 80/82, MTZ 80/82 (D-243), Pronar 82A',NULL,NULL,NULL,NULL,NULL,NULL),(2283,142,17,NULL,'Ursus C-360, Ursus C-360-3P',NULL,NULL,NULL,NULL,NULL,NULL),(2284,143,17,NULL,'MTZ 80/82, MTZ 80/82 (D-243)',NULL,NULL,NULL,NULL,NULL,NULL),(2285,144,17,NULL,'Ursus C-360',NULL,NULL,NULL,NULL,NULL,NULL),(2286,145,17,NULL,'MTZ 80/82, MTZ 80/82 (D-243)',NULL,NULL,NULL,NULL,NULL,NULL),(2287,146,17,NULL,'Ursus C-330, Ursus C-330M, Ursus C-360, Ursus C-360-3P',NULL,NULL,NULL,NULL,NULL,NULL),(2288,147,17,NULL,'MTZ 80/82, MTZ 80/82 (D-243)',NULL,NULL,NULL,NULL,NULL,NULL),(2289,104,17,NULL,'MTZ 80/82, MTZ 80/82 (D-243), Pronar 82A',NULL,NULL,NULL,NULL,NULL,NULL),(2290,105,17,NULL,'MTZ 80/82, MTZ 80/82 (D-243), Pronar 82A',NULL,NULL,NULL,NULL,NULL,NULL),(2291,106,17,NULL,'MTZ 80/82, MTZ 80/82 (D-243), Pronar 82A',NULL,NULL,NULL,NULL,NULL,NULL),(2292,111,17,NULL,'Ursus C-360',NULL,NULL,NULL,NULL,NULL,NULL);
/*!40000 ALTER TABLE `sylius_product_attribute_value` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_product_channels`
--

DROP TABLE IF EXISTS `sylius_product_channels`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_product_channels` (
  `product_id` int NOT NULL,
  `channel_id` int NOT NULL,
  PRIMARY KEY (`product_id`,`channel_id`),
  KEY `IDX_F9EF269B4584665A` (`product_id`),
  KEY `IDX_F9EF269B72F5A1AA` (`channel_id`),
  CONSTRAINT `FK_F9EF269B4584665A` FOREIGN KEY (`product_id`) REFERENCES `sylius_product` (`id`) ON DELETE CASCADE,
  CONSTRAINT `FK_F9EF269B72F5A1AA` FOREIGN KEY (`channel_id`) REFERENCES `sylius_channel` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_product_channels`
--

LOCK TABLES `sylius_product_channels` WRITE;
/*!40000 ALTER TABLE `sylius_product_channels` DISABLE KEYS */;
INSERT INTO `sylius_product_channels` VALUES (88,3),(89,3),(90,3),(91,3),(92,3),(93,3),(94,3),(95,3),(96,3),(97,3),(98,3),(99,3),(100,3),(101,3),(102,3),(103,3),(104,3),(105,3),(106,3),(107,3),(108,3),(109,3),(110,3),(111,3),(112,3),(113,3),(114,3),(115,3),(116,3),(117,3),(118,3),(119,3),(120,3),(121,3),(122,3),(123,3),(124,3),(125,3),(126,3),(127,3),(128,3),(129,3),(130,3),(131,3),(132,3),(133,3),(134,3),(135,3),(136,3),(137,3),(138,3),(139,3),(140,3),(141,3),(142,3),(143,3),(144,3),(145,3),(146,3),(147,3);
/*!40000 ALTER TABLE `sylius_product_channels` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_product_image`
--

DROP TABLE IF EXISTS `sylius_product_image`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_product_image` (
  `id` int NOT NULL AUTO_INCREMENT,
  `owner_id` int NOT NULL,
  `type` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `path` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `position` int NOT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_88C64B2D7E3C61F9` (`owner_id`),
  CONSTRAINT `FK_88C64B2D7E3C61F9` FOREIGN KEY (`owner_id`) REFERENCES `sylius_product` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=270 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_product_image`
--

LOCK TABLES `sylius_product_image` WRITE;
/*!40000 ALTER TABLE `sylius_product_image` DISABLE KEYS */;
INSERT INTO `sylius_product_image` VALUES (207,112,'main','69/11/1ccdf40a15ccab3f7ffdb5d3755a.webp',0),(208,113,'main','06/7b/930783f6bb24d3463d4be6839d6e.webp',0),(209,114,'main','36/c8/24924191894001697c06ee6dbd85.webp',0),(210,115,'main','b8/04/4485955a3691d58e2c7cafdc1666.webp',0),(211,116,'main','d9/5e/2810dbedaba1bf019b13e52c3d5f.webp',0),(212,117,'main','2d/40/1109c89b1d2d2d5fa1a744d8b1fd.webp',0),(213,118,'main','bd/e1/c42d98dd2270a197001ac9f7d2b0.webp',0),(214,119,'main','cc/ff/c64941a5dbf57e0b2ce09e0c638f.webp',0),(215,120,'main','e7/d8/897002cc64713a4a8796569dde03.webp',0),(216,121,'main','06/9f/430479233982486c52606ceea458.webp',0),(217,122,'main','84/e4/45dacac3c64d8403303ba1ba5f39.webp',0),(218,123,'main','2a/65/4a54e68b9e52a6ea9256348d35dc.webp',0),(219,124,'main','fe/73/b776117f97513906e86201068aff.webp',0),(220,125,'main','20/54/33f5db737942cf0ee187656c2a74.webp',0),(221,126,'main','b0/30/9a63d5523d1f54cd84ae9406fa8f.webp',0),(222,127,'main','a5/bf/59be0a5e553a1e4112705ce1426d.webp',0),(223,128,'main','c8/9d/b07b4ccfcf995e0af34f60befe1d.webp',0),(224,129,'main','65/ce/e4820ede3c9d262c683efc6348a9.webp',0),(225,130,'main','c3/f8/afdc2856fe6e24fd6704b84ff3a1.webp',0),(226,131,'main','b8/52/9f113b334a33e4e282594fd23459.webp',0),(227,132,'main','c8/1c/b5241dc4894ebb5d3c64437280f1.webp',0),(228,133,'main','17/4f/c70927cf0378a962fc4775a2818c.webp',0),(229,134,'main','4f/a2/a3d017aff54db79c11d070a0e397.webp',0),(230,135,'main','c4/f3/66a7d184d4a7c3406c3065385a27.webp',0),(231,136,'main','03/a1/73df107022f4688468ed81f02b92.webp',0),(232,137,'main','ce/50/10d0531a15397c8bd5276c573c6d.webp',0),(233,138,'main','cc/16/5875d3d2be7089e37538e2c30d20.webp',0),(234,139,'main','72/ca/ccc2eb3b949191178f26947442c0.webp',0),(235,140,'main','48/3b/a3a200098045b759b46dbc9b57a4.webp',0),(236,141,'main','90/46/92fed399b496a81c39f57634221f.webp',0),(237,142,'main','70/a6/b0c9e8dcb0505ffcccc636c78ce5.webp',0),(238,143,'main','20/52/739928be372ffc7ba96fee0ca2ae.webp',0),(239,144,'main','59/54/d31c8af14cd8567dcb32fd48e807.webp',0),(240,145,'main','09/6c/95da984f6388a3c2c6104aed416f.webp',0),(241,146,'main','82/43/8d16738b13833e54f951dc6ef640.webp',0),(242,147,'main','97/a0/71ae8b25e4e04ed7b1a9cd1e1c6a.webp',0),(243,88,'main','a9/63/8197ffb2f3913df7a521dc21d7d8.webp',0),(244,89,'main','2e/82/198ccb08e25c2d43f8300fa41af3.webp',0),(245,90,'main','89/74/2372b048528cd69c1cb6438a492e.webp',0),(246,91,'main','b3/52/21e95cf806c2eefa385236d6f8d0.webp',0),(247,92,'main','62/28/aeb29fd21179b4a35337620069a2.webp',0),(248,93,'main','9c/7d/a45cd82843ceed3fd6b7a932e037.webp',0),(249,94,'main','0b/f8/813d72bf4f00887f2a9df497c306.webp',0),(250,95,'main','6a/b0/db33f9a342fb90ddbd3bf23663b7.webp',0),(251,96,'main','ff/b5/f3465be5c2d42377637a135b6d0e.webp',0),(252,97,'main','72/3b/f10fa929d92abe1c10588aaae3de.webp',0),(253,98,'main','dd/0c/c504e1950c2b19facbcb24052d18.webp',0),(254,99,'main','ec/8c/ea72c558de797ded6906c693ba42.webp',0),(255,100,'main','4c/a9/fa08380832d58663eec2f5e6e1c9.webp',0),(256,101,'main','ab/5a/68d0f7126a2d4a56f1548ccbe321.webp',0),(257,102,'main','90/9a/fc1047575d04e892cdc2a31b153f.webp',0),(258,103,'main','9a/b3/8997ea915c7497fdfaa2c1c60d76.webp',0),(259,104,'main','03/8a/962a23c69087fdb5f06ced939e73.webp',0),(260,105,'main','20/45/0336977fa69bfdb474ca4e469712.webp',0),(261,106,'main','0b/bd/130c101cc0922b203035911ba918.webp',0),(262,107,'main','a8/f8/60a110d083ab14c5d8fc842c785b.webp',0),(263,108,'main','91/7d/cb96826ac3876ca63b17724eef6b.webp',0),(264,109,'main','b7/40/2150ae171befa8f3f9a133cc375c.webp',0),(265,110,'main','ed/85/b2e77e225a1958d2f17c745edb5a.webp',0),(266,111,'main','14/76/3252197ba78cf24bf48fb6ed7fa4.webp',0),(267,88,'detail','demo-galeria/pompa-1.webp',1),(268,88,'detail','demo-galeria/pompa-2.webp',2),(269,88,'detail','demo-galeria/pompa-3.webp',3);
/*!40000 ALTER TABLE `sylius_product_image` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_product_image_product_variants`
--

DROP TABLE IF EXISTS `sylius_product_image_product_variants`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_product_image_product_variants` (
  `image_id` int NOT NULL,
  `variant_id` int NOT NULL,
  PRIMARY KEY (`image_id`,`variant_id`),
  KEY `IDX_8FFDAE8D3DA5256D` (`image_id`),
  KEY `IDX_8FFDAE8D3B69A9AF` (`variant_id`),
  CONSTRAINT `FK_8FFDAE8D3B69A9AF` FOREIGN KEY (`variant_id`) REFERENCES `sylius_product_variant` (`id`) ON DELETE CASCADE,
  CONSTRAINT `FK_8FFDAE8D3DA5256D` FOREIGN KEY (`image_id`) REFERENCES `sylius_product_image` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_product_image_product_variants`
--

LOCK TABLES `sylius_product_image_product_variants` WRITE;
/*!40000 ALTER TABLE `sylius_product_image_product_variants` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_product_image_product_variants` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_product_option`
--

DROP TABLE IF EXISTS `sylius_product_option`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_product_option` (
  `id` int NOT NULL AUTO_INCREMENT,
  `code` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `position` int NOT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_E4C0EBEF77153098` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_product_option`
--

LOCK TABLES `sylius_product_option` WRITE;
/*!40000 ALTER TABLE `sylius_product_option` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_product_option` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_product_option_translation`
--

DROP TABLE IF EXISTS `sylius_product_option_translation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_product_option_translation` (
  `id` int NOT NULL AUTO_INCREMENT,
  `translatable_id` int NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `locale` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `sylius_product_option_translation_uniq_trans` (`translatable_id`,`locale`),
  KEY `IDX_CBA491AD2C2AC5D3` (`translatable_id`),
  CONSTRAINT `FK_CBA491AD2C2AC5D3` FOREIGN KEY (`translatable_id`) REFERENCES `sylius_product_option` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=33 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_product_option_translation`
--

LOCK TABLES `sylius_product_option_translation` WRITE;
/*!40000 ALTER TABLE `sylius_product_option_translation` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_product_option_translation` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_product_option_value`
--

DROP TABLE IF EXISTS `sylius_product_option_value`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_product_option_value` (
  `id` int NOT NULL AUTO_INCREMENT,
  `option_id` int NOT NULL,
  `code` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_F7FF7D4B77153098` (`code`),
  KEY `IDX_F7FF7D4BA7C41D6F` (`option_id`),
  CONSTRAINT `FK_F7FF7D4BA7C41D6F` FOREIGN KEY (`option_id`) REFERENCES `sylius_product_option` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_product_option_value`
--

LOCK TABLES `sylius_product_option_value` WRITE;
/*!40000 ALTER TABLE `sylius_product_option_value` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_product_option_value` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_product_option_value_translation`
--

DROP TABLE IF EXISTS `sylius_product_option_value_translation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_product_option_value_translation` (
  `id` int NOT NULL AUTO_INCREMENT,
  `translatable_id` int NOT NULL,
  `value` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `locale` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `sylius_product_option_value_translation_uniq_trans` (`translatable_id`,`locale`),
  KEY `IDX_8D4382DC2C2AC5D3` (`translatable_id`),
  CONSTRAINT `FK_8D4382DC2C2AC5D3` FOREIGN KEY (`translatable_id`) REFERENCES `sylius_product_option_value` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=145 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_product_option_value_translation`
--

LOCK TABLES `sylius_product_option_value_translation` WRITE;
/*!40000 ALTER TABLE `sylius_product_option_value_translation` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_product_option_value_translation` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_product_options`
--

DROP TABLE IF EXISTS `sylius_product_options`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_product_options` (
  `product_id` int NOT NULL,
  `option_id` int NOT NULL,
  PRIMARY KEY (`product_id`,`option_id`),
  KEY `IDX_2B5FF0094584665A` (`product_id`),
  KEY `IDX_2B5FF009A7C41D6F` (`option_id`),
  CONSTRAINT `FK_2B5FF0094584665A` FOREIGN KEY (`product_id`) REFERENCES `sylius_product` (`id`) ON DELETE CASCADE,
  CONSTRAINT `FK_2B5FF009A7C41D6F` FOREIGN KEY (`option_id`) REFERENCES `sylius_product_option` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_product_options`
--

LOCK TABLES `sylius_product_options` WRITE;
/*!40000 ALTER TABLE `sylius_product_options` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_product_options` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_product_review`
--

DROP TABLE IF EXISTS `sylius_product_review`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_product_review` (
  `id` int NOT NULL AUTO_INCREMENT,
  `product_id` int NOT NULL,
  `author_id` int NOT NULL,
  `title` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `rating` int NOT NULL,
  `comment` longtext COLLATE utf8mb4_unicode_ci,
  `status` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_C7056A994584665A` (`product_id`),
  KEY `IDX_C7056A99F675F31B` (`author_id`),
  CONSTRAINT `FK_C7056A994584665A` FOREIGN KEY (`product_id`) REFERENCES `sylius_product` (`id`) ON DELETE CASCADE,
  CONSTRAINT `FK_C7056A99F675F31B` FOREIGN KEY (`author_id`) REFERENCES `sylius_customer` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=41 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_product_review`
--

LOCK TABLES `sylius_product_review` WRITE;
/*!40000 ALTER TABLE `sylius_product_review` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_product_review` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_product_taxon`
--

DROP TABLE IF EXISTS `sylius_product_taxon`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_product_taxon` (
  `id` int NOT NULL AUTO_INCREMENT,
  `product_id` int NOT NULL,
  `taxon_id` int NOT NULL,
  `position` int NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `product_taxon_idx` (`product_id`,`taxon_id`),
  KEY `IDX_169C6CD94584665A` (`product_id`),
  KEY `IDX_169C6CD9DE13F470` (`taxon_id`),
  CONSTRAINT `FK_169C6CD94584665A` FOREIGN KEY (`product_id`) REFERENCES `sylius_product` (`id`) ON DELETE CASCADE,
  CONSTRAINT `FK_169C6CD9DE13F470` FOREIGN KEY (`taxon_id`) REFERENCES `sylius_taxon` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=274 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_product_taxon`
--

LOCK TABLES `sylius_product_taxon` WRITE;
/*!40000 ALTER TABLE `sylius_product_taxon` DISABLE KEYS */;
INSERT INTO `sylius_product_taxon` VALUES (158,88,13,0),(159,88,14,0),(160,89,54,0),(161,89,55,0),(162,89,15,0),(163,90,32,0),(164,90,34,0),(165,91,32,1),(166,91,33,0),(167,92,38,0),(168,92,39,0),(169,93,38,1),(170,93,40,0),(171,94,38,2),(172,94,41,0),(173,94,31,0),(174,95,49,0),(175,95,51,0),(176,96,49,1),(177,96,50,0),(178,97,59,0),(179,97,61,0),(180,98,22,0),(181,98,24,0),(182,99,22,1),(183,99,29,0),(184,100,44,0),(185,100,46,0),(186,100,17,0),(187,101,49,2),(188,101,52,0),(189,101,14,1),(190,102,32,2),(191,102,37,0),(192,103,78,0),(193,103,81,0),(194,104,14,2),(195,105,14,3),(196,106,14,4),(197,107,40,1),(198,108,40,2),(199,109,40,3),(200,110,46,1),(201,111,55,1),(202,112,15,1),(203,112,13,1),(204,113,15,2),(205,113,13,2),(206,114,15,3),(207,114,13,3),(208,115,15,4),(209,115,13,4),(210,116,15,5),(211,116,13,5),(212,117,15,6),(213,117,13,6),(214,118,15,7),(215,118,13,7),(216,119,15,8),(217,119,13,8),(218,120,15,9),(219,120,13,9),(220,121,15,10),(221,121,13,10),(222,122,15,11),(223,122,13,11),(224,123,41,1),(225,123,38,3),(226,124,16,0),(227,124,13,12),(228,125,16,1),(229,125,13,13),(230,126,16,2),(231,126,13,14),(232,127,16,3),(233,127,13,15),(234,128,14,5),(235,128,13,16),(236,129,14,6),(237,129,13,17),(238,130,14,7),(239,130,13,18),(240,131,14,8),(241,131,13,19),(242,132,18,0),(243,132,13,20),(244,133,18,1),(245,133,13,21),(246,134,55,2),(247,134,54,1),(248,135,56,0),(249,135,54,2),(250,136,56,1),(251,136,54,3),(252,137,57,0),(253,137,54,4),(254,138,57,1),(255,138,54,5),(256,139,52,1),(257,139,49,3),(258,140,52,2),(259,140,49,4),(260,141,52,3),(261,141,49,5),(262,142,15,12),(263,142,13,22),(264,143,14,9),(265,143,13,23),(266,144,15,13),(267,144,13,24),(268,145,14,10),(269,145,13,25),(270,146,35,0),(271,146,32,3),(272,147,35,1),(273,147,32,4);
/*!40000 ALTER TABLE `sylius_product_taxon` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_product_translation`
--

DROP TABLE IF EXISTS `sylius_product_translation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_product_translation` (
  `id` int NOT NULL AUTO_INCREMENT,
  `translatable_id` int NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `slug` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` longtext COLLATE utf8mb4_unicode_ci,
  `meta_keywords` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `meta_description` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `short_description` longtext COLLATE utf8mb4_unicode_ci,
  `locale` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_105A9084180C698989D9B62` (`locale`,`slug`),
  UNIQUE KEY `sylius_product_translation_uniq_trans` (`translatable_id`,`locale`),
  KEY `IDX_105A9082C2AC5D3` (`translatable_id`),
  CONSTRAINT `FK_105A9082C2AC5D3` FOREIGN KEY (`translatable_id`) REFERENCES `sylius_product` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=757 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_product_translation`
--

LOCK TABLES `sylius_product_translation` WRITE;
/*!40000 ALTER TABLE `sylius_product_translation` DISABLE KEYS */;
INSERT INTO `sylius_product_translation` VALUES (697,88,'Pompa wodna MTZ 80/82','pompa-wodna-mtz-80-82-demo','Pompa wodna do ciągników MTZ 80/82 z silnikami D-240, D-243. Korpus żeliwny, łożyskowanie dwurzędowe.',NULL,NULL,'Kompletna pompa wody z kołem pasowym, do silników D-240 / D-243.','pl_PL'),(698,89,'Filtr oleju silnika C-360','filtr-oleju-silnika-c-360-demo','Filtr oleju do silników S-4003 / S-4002.',NULL,NULL,'Wkład filtra oleju silnika, wymiana co 250 mth.','pl_PL'),(699,90,'Siłownik hydrauliczny 50/32 skok 200 mm','silownik-hydrauliczny-50-32-skok-200-mm-demo','Siłownik dwustronnego działania, ciśnienie robocze 20 MPa.',NULL,NULL,'Siłownik dwustronnego działania, ucha fi 25.','pl_PL'),(700,91,'Wąż hydrauliczny 2SN DN10 L-1000 M18x1,5','waz-hydrauliczny-2sn-dn10-l-1000-m18x1-5-demo','Przewód 2SN, ciśnienie robocze 330 bar.',NULL,NULL,'Zakuty przewód wysokociśnieniowy, końcówki proste.','pl_PL'),(701,92,'Wał przegubowy 1010 mm 540 obr/min','wal-przegubowy-1010-mm-540-obr-min-demo','Wał przegubowo-teleskopowy do maszyn zawieszanych.',NULL,NULL,'Wał z osłoną, końcówki 1 3/8\" z 6 wypustami.','pl_PL'),(702,93,'Łożysko kulkowe 6206 2RS','lozysko-kulkowe-6206-2rs-demo','Produkt demonstracyjny.',NULL,NULL,'Łożysko jednorzędowe, uszczelnione obustronnie.','pl_PL'),(703,94,'Pasek klinowy 17x1600','pasek-klinowy-17x1600-demo','Produkt demonstracyjny.',NULL,NULL,'Pasek klinowy klasyczny, profil B.','pl_PL'),(704,95,'Lampa robocza LED 48W prostokątna','lampa-robocza-led-48w-prostokatna-demo','Produkt demonstracyjny.',NULL,NULL,'Halogen roboczy 12/24 V, 16 diod, IP67.','pl_PL'),(705,96,'Akumulator 12V 140Ah 800A','akumulator-12v-140ah-800a-demo','Produkt demonstracyjny.',NULL,NULL,'Akumulator rozruchowy do ciągników i maszyn.','pl_PL'),(706,97,'Olej hydrauliczno-przekładniowy UTTO 20 l','olej-hydrauliczno-przekladniowy-utto-20-l-demo','Produkt demonstracyjny.',NULL,NULL,'Olej uniwersalny do układów hydraulicznych i przekładni.','pl_PL'),(707,98,'Nóż kosiarki rotacyjnej lewy','noz-kosiarki-rotacyjnej-lewy-demo','Produkt demonstracyjny.',NULL,NULL,'Nożyk do kosiarek rotacyjnych bębnowych.','pl_PL'),(708,99,'Ząb sprężynowy brony 32x10','zab-sprezynowy-brony-32x10-demo','Produkt demonstracyjny.',NULL,NULL,'Ząb sprężynowy do agregatów uprawowych.','pl_PL'),(709,100,'Simmering 85x110x12','simmering-85x110x12-demo','Produkt demonstracyjny.',NULL,NULL,'Pierścień uszczelniający wału, guma NBR.','pl_PL'),(710,101,'Rozrusznik 12V 2,8 kW z reduktorem','rozrusznik-12v-2-8-kw-z-reduktorem-demo','Produkt demonstracyjny.',NULL,NULL,'Rozrusznik z przekładnią planetarną, lżejszy od oryginału.','pl_PL'),(711,102,'Szybkozłącze hydrauliczne ISO-A 1/2\" wtyczka','szybkozlacze-hydrauliczne-iso-a-1-2-wtyczka-demo','Produkt demonstracyjny.',NULL,NULL,'Wtyczka szybkozłącza, gwint M22x1,5.','pl_PL'),(712,103,'Rękawice robocze powlekane nitrylem, 12 par','rekawice-robocze-powlekane-nitrylem-12-par-demo','Produkt demonstracyjny.',NULL,NULL,'Rękawice warsztatowe, rozmiar 10.','pl_PL'),(713,104,'Pompa wodna MTZ 80/82 – zamiennik premium','pompa-wodna-mtz-80-82-zamiennik-premium-demo','Zamiennik wysokiej jakości, uszczelnienie ceramiczne, 24 mies. gwarancji.',NULL,NULL,'Zamiennik wysokiej jakości, uszczelnienie ceramiczne, 24 mies. gwarancji.','pl_PL'),(714,105,'Pompa wodna MTZ 80/82 – zamiennik ekonomiczny','pompa-wodna-mtz-80-82-zamiennik-ekonomiczny-demo','Tańsza alternatywa do maszyn o mniejszym obciążeniu.',NULL,NULL,'Tańsza alternatywa do maszyn o mniejszym obciążeniu.','pl_PL'),(715,106,'Rozrusznik 12V 2,8 kW regenerowany','rozrusznik-12v-2-8-kw-regenerowany-demo','Regenerowany fabrycznie, nowe szczotki i bendiks. Kaucja zwracana po odesłaniu starego rozrusznika.',NULL,NULL,'Regenerowany fabrycznie, nowe szczotki i bendiks. Kaucja zwracana po odesłaniu starego rozrusznika.','pl_PL'),(716,107,'Łożysko kulkowe 6206 2RS – markowe','lozysko-kulkowe-6206-2rs-markowe-demo','Łożysko renomowanego producenta, smar wysokotemperaturowy.',NULL,NULL,'Łożysko renomowanego producenta, smar wysokotemperaturowy.','pl_PL'),(717,108,'Łożysko kulkowe 6205 2RS','lozysko-kulkowe-6205-2rs-demo','Łożysko jednorzędowe, uszczelnione obustronnie.',NULL,NULL,'Łożysko jednorzędowe, uszczelnione obustronnie.','pl_PL'),(718,109,'Łożysko kulkowe 6305 2RS','lozysko-kulkowe-6305-2rs-demo','Łożysko jednorzędowe, seria ciężka.',NULL,NULL,'Łożysko jednorzędowe, seria ciężka.','pl_PL'),(719,110,'Simmering 85x110x10','simmering-85x110x10-demo','Pierścień uszczelniający wału, guma NBR.',NULL,NULL,'Pierścień uszczelniający wału, guma NBR.','pl_PL'),(720,111,'Filtr oleju silnika C-360 – zamiennik ekonomiczny','filtr-oleju-silnika-c-360-zamiennik-ekonomiczny-demo','Tańszy wkład filtra oleju do S-4003.',NULL,NULL,'Tańszy wkład filtra oleju do S-4003.','pl_PL'),(721,112,'Przewód chłodnicy górny Ursus C-330, wzmocniony','przewod-chlodnicy-gorny-ursus-c-330-wzmocniony','Gumowy przewód układu chłodzenia ze zbrojeniem tkaniną. Przed montażem porównaj część ze starą i sprawdź numer.',NULL,NULL,'Gumowy przewód układu chłodzenia ze zbrojeniem tkaniną.','pl_PL'),(722,113,'Przewód chłodnicy dolny Ursus C-330, wzmocniony','przewod-chlodnicy-dolny-ursus-c-330-wzmocniony','Gumowy przewód układu chłodzenia ze zbrojeniem tkaniną. Przed montażem porównaj część ze starą i sprawdź numer.',NULL,NULL,'Gumowy przewód układu chłodzenia ze zbrojeniem tkaniną.','pl_PL'),(723,114,'Przewód termostatu Ursus C-330','przewod-termostatu-ursus-c-330','Krótki przewód elastyczny między termostatem a pompą wody, układ chłodzenia. Przed montażem porównaj część ze starą i sprawdź numer.',NULL,NULL,'Krótki przewód elastyczny między termostatem a pompą wody, układ chłodzenia.','pl_PL'),(724,115,'Przewód chłodnicy górny Ursus C-360','przewod-chlodnicy-gorny-ursus-c-360','Górny przewód układu chłodzenia: od termostatu do chłodnicy. Przed montażem porównaj część ze starą i sprawdź numer.',NULL,NULL,'Górny przewód układu chłodzenia: od termostatu do chłodnicy.','pl_PL'),(725,116,'Przewód chłodnicy dolny Ursus C-360, zbrojony','przewod-chlodnicy-dolny-ursus-c-360-zbrojony','Dolny przewód układu chłodzenia: od chłodnicy do pompy wody. Przed montażem porównaj część ze starą i sprawdź numer.',NULL,NULL,'Dolny przewód układu chłodzenia: od chłodnicy do pompy wody.','pl_PL'),(726,117,'Przewód chłodnicy dolny Ursus C-360, silikonowy','przewod-chlodnicy-dolny-ursus-c-360-silikonowy','Silikon czterowarstwowy, odporny na starzenie i wysoką temperaturę. Układ chłodzenia. Przed montażem porównaj część ze starą i sprawdź numer.',NULL,NULL,'Silikon czterowarstwowy, odporny na starzenie i wysoką temperaturę. Układ chłodzenia.','pl_PL'),(727,118,'Przewód termostatu Ursus C-360','przewod-termostatu-ursus-c-360','Krótki przewód elastyczny termostatu, układ chłodzenia. Przed montażem porównaj część ze starą i sprawdź numer.',NULL,NULL,'Krótki przewód elastyczny termostatu, układ chłodzenia.','pl_PL'),(728,119,'Komplet przewodów chłodnicy Ursus C-360','komplet-przewodow-chlodnicy-ursus-c-360','Górny, dolny i przewód termostatu w jednym zestawie, z opaskami. Układ chłodzenia. Przed montażem porównaj część ze starą i sprawdź numer.',NULL,NULL,'Górny, dolny i przewód termostatu w jednym zestawie, z opaskami. Układ chłodzenia.','pl_PL'),(729,120,'Pompa wody Ursus C-360 kompletna','pompa-wody-ursus-c-360-kompletna','Pompa z kołem pasowym do silnika S-4003. Układ chłodzenia. Przed montażem porównaj część ze starą i sprawdź numer.',NULL,NULL,'Pompa z kołem pasowym do silnika S-4003. Układ chłodzenia.','pl_PL'),(730,121,'Pompa wody Ursus C-360, ekonomiczna','pompa-wody-ursus-c-360-ekonomiczna','Tańszy zamiennik do silnika S-4003. Układ chłodzenia. Przed montażem porównaj część ze starą i sprawdź numer.',NULL,NULL,'Tańszy zamiennik do silnika S-4003. Układ chłodzenia.','pl_PL'),(731,122,'Chłodnica wody Ursus C-360, 5-rzędowa','chlodnica-wody-ursus-c-360-5-rzedowa','Rdzeń miedziany, większa wydajność przy pracy w upale. Układ chłodzenia. Przed montażem porównaj część ze starą i sprawdź numer.',NULL,NULL,'Rdzeń miedziany, większa wydajność przy pracy w upale. Układ chłodzenia.','pl_PL'),(732,123,'Pasek klinowy wentylatora Ursus C-360','pasek-klinowy-wentylatora-ursus-c-360','Napęd wentylatora i pompy wody. Układ chłodzenia. Przed montażem porównaj część ze starą i sprawdź numer.',NULL,NULL,'Napęd wentylatora i pompy wody. Układ chłodzenia.','pl_PL'),(733,124,'Pompa wody Ursus C-360-3P / MF 255','pompa-wody-ursus-c-360-3p-mf-255','Pompa z kołem na jeden pasek, do silnika Perkins AD3.152. Układ chłodzenia. Przed montażem porównaj część ze starą i sprawdź numer.',NULL,NULL,'Pompa z kołem na jeden pasek, do silnika Perkins AD3.152. Układ chłodzenia.','pl_PL'),(734,125,'Przewód chłodnicy górny Ursus C-360-3P','przewod-chlodnicy-gorny-ursus-c-360-3p','Górny przewód układu chłodzenia do wersji z silnikiem Perkins. Przed montażem porównaj część ze starą i sprawdź numer.',NULL,NULL,'Górny przewód układu chłodzenia do wersji z silnikiem Perkins.','pl_PL'),(735,126,'Przewód chłodnicy dolny Ursus C-360-3P','przewod-chlodnicy-dolny-ursus-c-360-3p','Dolny przewód układu chłodzenia do wersji z silnikiem Perkins. Przed montażem porównaj część ze starą i sprawdź numer.',NULL,NULL,'Dolny przewód układu chłodzenia do wersji z silnikiem Perkins.','pl_PL'),(736,127,'Termostat 82°C Perkins 3-cylindrowy','termostat-820c-perkins-3-cylindrowy','Termostat z uszczelką, układ chłodzenia. Przed montażem porównaj część ze starą i sprawdź numer.',NULL,NULL,'Termostat z uszczelką, układ chłodzenia.','pl_PL'),(737,128,'Przewód chłodnicy górny MTZ 80/82','przewod-chlodnicy-gorny-mtz-80-82','Górny przewód układu chłodzenia. Przed montażem porównaj część ze starą i sprawdź numer.',NULL,NULL,'Górny przewód układu chłodzenia.','pl_PL'),(738,129,'Przewód chłodnicy dolny MTZ 80/82','przewod-chlodnicy-dolny-mtz-80-82','Dolny przewód układu chłodzenia. Przed montażem porównaj część ze starą i sprawdź numer.',NULL,NULL,'Dolny przewód układu chłodzenia.','pl_PL'),(739,130,'Termostat 80°C MTZ 80/82','termostat-800c-mtz-80-82','Termostat układu chłodzenia do silników D-240 i D-243. Przed montażem porównaj część ze starą i sprawdź numer.',NULL,NULL,'Termostat układu chłodzenia do silników D-240 i D-243.','pl_PL'),(740,131,'Chłodnica wody MTZ 80/82','chlodnica-wody-mtz-80-82','Rdzeń miedziany, zbiorniki stalowe. Układ chłodzenia. Przed montażem porównaj część ze starą i sprawdź numer.',NULL,NULL,'Rdzeń miedziany, zbiorniki stalowe. Układ chłodzenia.','pl_PL'),(741,132,'Przewód chłodnicy górny Zetor 5211','przewod-chlodnicy-gorny-zetor-5211','Górny przewód układu chłodzenia. Przed montażem porównaj część ze starą i sprawdź numer.',NULL,NULL,'Górny przewód układu chłodzenia.','pl_PL'),(742,133,'Przewód chłodnicy dolny Zetor 7211','przewod-chlodnicy-dolny-zetor-7211','Dolny przewód układu chłodzenia. Przed montażem porównaj część ze starą i sprawdź numer.',NULL,NULL,'Dolny przewód układu chłodzenia.','pl_PL'),(743,134,'Filtr oleju Perkins 3-cylindrowy','filtr-oleju-perkins-3-cylindrowy','Filtr puszkowy do C-360-3P, MF 255 i 2812. Przed montażem porównaj część ze starą i sprawdź numer.',NULL,NULL,'Filtr puszkowy do C-360-3P, MF 255 i 2812.','pl_PL'),(744,135,'Filtr paliwa Ursus C-330 / C-360','filtr-paliwa-ursus-c-330-c-360','Wkład filtra paliwa. Przed montażem porównaj część ze starą i sprawdź numer.',NULL,NULL,'Wkład filtra paliwa.','pl_PL'),(745,136,'Filtr paliwa MTZ 80/82','filtr-paliwa-mtz-80-82','Filtr dokładnego oczyszczania paliwa. Przed montażem porównaj część ze starą i sprawdź numer.',NULL,NULL,'Filtr dokładnego oczyszczania paliwa.','pl_PL'),(746,137,'Filtr powietrza Zetor 5211 / 7211','filtr-powietrza-zetor-5211-7211','Suchy wkład filtra powietrza z siatką ochronną. Przed montażem porównaj część ze starą i sprawdź numer.',NULL,NULL,'Suchy wkład filtra powietrza z siatką ochronną.','pl_PL'),(747,138,'Filtr powietrza MTZ 80/82','filtr-powietrza-mtz-80-82','Suchy wkład filtra powietrza z siatką ochronną. Przed montażem porównaj część ze starą i sprawdź numer.',NULL,NULL,'Suchy wkład filtra powietrza z siatką ochronną.','pl_PL'),(748,139,'Rozrusznik Ursus C-360, 12V','rozrusznik-ursus-c-360-12v','Rozrusznik z reduktorem do silnika S-4003. Przed montażem porównaj część ze starą i sprawdź numer.',NULL,NULL,'Rozrusznik z reduktorem do silnika S-4003.','pl_PL'),(749,140,'Alternator 14V 55A Ursus C-360 / C-330','alternator-14v-55a-ursus-c-360-c-330','Alternator z kołem pasowym, zamiast prądnicy. Przed montażem porównaj część ze starą i sprawdź numer.',NULL,NULL,'Alternator z kołem pasowym, zamiast prądnicy.','pl_PL'),(750,141,'Alternator 14V MTZ 80/82','alternator-14v-mtz-80-82','Alternator z kołem pasowym do silników D-240 i D-243. Przed montażem porównaj część ze starą i sprawdź numer.',NULL,NULL,'Alternator z kołem pasowym do silników D-240 i D-243.','pl_PL'),(751,142,'Szczęki hamulcowe Ursus C-360, komplet','szczeki-hamulcowe-ursus-c-360-komplet','Dwie szczęki z nitowaną okładziną. Przed montażem porównaj część ze starą i sprawdź numer.',NULL,NULL,'Dwie szczęki z nitowaną okładziną.','pl_PL'),(752,143,'Tarcza hamulcowa MTZ 80/82','tarcza-hamulcowa-mtz-80-82','Tarcza z okładziną cierną. Przed montażem porównaj część ze starą i sprawdź numer.',NULL,NULL,'Tarcza z okładziną cierną.','pl_PL'),(753,144,'Tarcza sprzęgła Ursus C-360','tarcza-sprzegla-ursus-c-360','Tarcza z tłumikami drgań. Przed montażem porównaj część ze starą i sprawdź numer.',NULL,NULL,'Tarcza z tłumikami drgań.','pl_PL'),(754,145,'Tarcza sprzęgła MTZ 80/82','tarcza-sprzegla-mtz-80-82','Tarcza z tłumikami drgań. Przed montażem porównaj część ze starą i sprawdź numer.',NULL,NULL,'Tarcza z tłumikami drgań.','pl_PL'),(755,146,'Pompa hydrauliczna podnośnika Ursus C-330 / C-360','pompa-hydrauliczna-podnosnika-ursus-c-330-c-360','Pompa zębata podnośnika. Przed montażem porównaj część ze starą i sprawdź numer.',NULL,NULL,'Pompa zębata podnośnika.','pl_PL'),(756,147,'Pompa hydrauliczna MTZ 80/82, 32 cm³','pompa-hydrauliczna-mtz-80-82-32-cm3','Pompa zębata, obroty prawe. Przed montażem porównaj część ze starą i sprawdź numer.',NULL,NULL,'Pompa zębata, obroty prawe.','pl_PL');
/*!40000 ALTER TABLE `sylius_product_translation` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_product_variant`
--

DROP TABLE IF EXISTS `sylius_product_variant`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_product_variant` (
  `id` int NOT NULL AUTO_INCREMENT,
  `product_id` int NOT NULL,
  `tax_category_id` int DEFAULT NULL,
  `shipping_category_id` int DEFAULT NULL,
  `code` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime DEFAULT NULL,
  `position` int NOT NULL,
  `enabled` tinyint(1) NOT NULL,
  `version` int NOT NULL DEFAULT '1',
  `on_hold` int NOT NULL,
  `on_hand` int NOT NULL,
  `tracked` tinyint(1) NOT NULL,
  `width` double DEFAULT NULL,
  `height` double DEFAULT NULL,
  `depth` double DEFAULT NULL,
  `weight` double DEFAULT NULL,
  `shipping_required` tinyint(1) NOT NULL,
  `commodity_code` varchar(12) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `recurring` tinyint(1) NOT NULL DEFAULT '0',
  `recurring_times` int DEFAULT NULL,
  `recurring_interval` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `supplier_on_hand` int DEFAULT NULL,
  `supplier_lead_days` smallint DEFAULT NULL,
  `supplier_updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_A29B52377153098` (`code`),
  KEY `IDX_A29B5234584665A` (`product_id`),
  KEY `IDX_A29B5239DF894ED` (`tax_category_id`),
  KEY `IDX_A29B5239E2D1A41` (`shipping_category_id`),
  CONSTRAINT `FK_A29B5234584665A` FOREIGN KEY (`product_id`) REFERENCES `sylius_product` (`id`) ON DELETE CASCADE,
  CONSTRAINT `FK_A29B5239DF894ED` FOREIGN KEY (`tax_category_id`) REFERENCES `sylius_tax_category` (`id`) ON DELETE SET NULL,
  CONSTRAINT `FK_A29B5239E2D1A41` FOREIGN KEY (`shipping_category_id`) REFERENCES `sylius_shipping_category` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=598 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_product_variant`
--

LOCK TABLES `sylius_product_variant` WRITE;
/*!40000 ALTER TABLE `sylius_product_variant` DISABLE KEYS */;
INSERT INTO `sylius_product_variant` VALUES (538,88,3,NULL,'DEMO-001-variant-0','2026-12-20 17:17:38','2026-12-20 19:49:30',0,1,7,2,25,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,'0 ',40,2,'2026-12-20 19:26:28'),(539,89,3,NULL,'DEMO-002-variant-0','2026-12-20 17:17:38','2026-12-20 19:26:28',0,1,5,0,25,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,200,1,'2026-12-20 19:26:28'),(540,90,3,NULL,'DEMO-003-variant-0','2026-12-20 17:17:38','2026-12-20 19:26:28',0,1,5,0,2,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,10,3,'2026-12-20 19:26:28'),(541,91,3,NULL,'DEMO-004-variant-0','2026-12-20 17:17:38','2026-12-20 19:26:28',0,1,5,0,25,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,25,2,'2026-12-20 19:26:28'),(542,92,3,NULL,'DEMO-005-variant-0','2026-12-20 17:17:38','2026-12-20 19:26:28',0,1,5,0,0,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,6,4,'2026-12-20 19:26:28'),(543,93,3,NULL,'DEMO-006-variant-0','2026-12-20 17:17:38','2026-12-20 19:26:28',0,1,5,0,25,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,300,1,'2026-12-20 19:26:28'),(544,94,3,NULL,'DEMO-007-variant-0','2026-12-20 17:17:38','2026-12-20 19:26:28',0,1,5,0,25,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,80,1,'2026-12-20 19:26:28'),(545,95,3,NULL,'DEMO-008-variant-0','2026-12-20 17:17:38','2026-12-20 17:17:38',0,1,1,0,25,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,NULL,NULL,NULL),(546,96,3,NULL,'DEMO-009-variant-0','2026-12-20 17:17:38','2026-12-20 17:17:38',0,1,1,0,2,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,NULL,NULL,NULL),(547,97,3,NULL,'DEMO-010-variant-0','2026-12-20 17:17:38','2026-12-20 17:17:38',0,1,1,0,25,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,NULL,NULL,NULL),(548,98,3,NULL,'DEMO-011-variant-0','2026-12-20 17:17:38','2026-12-20 17:17:38',0,1,1,0,25,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,NULL,NULL,NULL),(549,99,3,NULL,'DEMO-012-variant-0','2026-12-20 17:17:38','2026-12-20 19:26:28',0,1,5,0,0,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,0,10,'2026-12-20 19:26:28'),(550,100,3,NULL,'DEMO-013-variant-0','2026-12-20 17:17:38','2026-12-20 19:26:28',0,1,5,0,25,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,60,2,'2026-12-20 19:26:28'),(551,101,3,NULL,'DEMO-014-variant-0','2026-12-20 17:17:38','2026-12-20 19:26:28',0,1,5,0,25,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,6,3,'2026-12-20 19:26:28'),(552,102,3,NULL,'DEMO-015-variant-0','2026-12-20 17:17:38','2026-12-20 17:17:38',0,1,1,0,25,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,NULL,NULL,NULL),(553,103,3,NULL,'DEMO-016-variant-0','2026-12-20 17:17:38','2026-12-20 17:17:38',0,1,1,0,25,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,NULL,NULL,NULL),(554,104,3,NULL,'DEMO-017','2026-12-20 19:01:50','2026-12-20 19:26:28',0,1,5,0,12,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,25,2,'2026-12-20 19:26:28'),(555,105,3,NULL,'DEMO-018','2026-12-20 19:01:50','2026-12-20 19:26:28',0,1,5,0,0,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,30,3,'2026-12-20 19:26:28'),(556,106,3,NULL,'DEMO-019','2026-12-20 19:01:50','2026-12-20 19:26:28',0,1,5,0,3,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,4,5,'2026-12-20 19:26:28'),(557,107,3,NULL,'DEMO-020','2026-12-20 19:01:50','2026-12-20 19:49:30',0,1,6,4,40,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,120,2,'2026-12-20 19:26:28'),(558,108,3,NULL,'DEMO-021','2026-12-20 19:01:50','2026-12-20 19:26:28',0,1,5,0,30,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,250,1,'2026-12-20 19:26:28'),(559,109,3,NULL,'DEMO-022','2026-12-20 19:01:51','2026-12-20 19:26:28',0,1,5,0,18,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,90,1,'2026-12-20 19:26:28'),(560,110,3,NULL,'DEMO-023','2026-12-20 19:01:51','2026-12-20 19:26:28',0,1,5,0,20,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,40,2,'2026-12-20 19:26:28'),(561,111,3,NULL,'DEMO-024','2026-12-20 19:01:51','2026-12-20 19:26:28',0,1,5,0,60,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,500,1,'2026-12-20 19:26:28'),(562,112,3,NULL,'AS-1001','2026-12-29 17:27:11','2026-12-29 17:27:11',0,1,1,0,24,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,80,2,'2026-12-29 17:27:11'),(563,113,3,NULL,'AS-1002','2026-12-29 17:27:11','2026-12-29 17:27:11',0,1,1,0,18,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,60,2,'2026-12-29 17:27:11'),(564,114,3,NULL,'AS-1003','2026-12-29 17:27:11','2026-12-29 17:27:11',0,1,1,0,30,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,90,2,'2026-12-29 17:27:11'),(565,115,3,NULL,'AS-1011','2026-12-29 17:27:11','2026-12-29 17:27:11',0,1,1,0,22,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,70,2,'2026-12-29 17:27:11'),(566,116,3,NULL,'AS-1012','2026-12-29 17:27:11','2026-12-29 17:27:11',0,1,1,0,16,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,60,2,'2026-12-29 17:27:11'),(567,117,3,NULL,'AS-1013','2026-12-29 17:27:11','2026-12-29 17:27:11',0,1,1,0,7,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,20,2,'2026-12-29 17:27:11'),(568,118,3,NULL,'AS-1014','2026-12-29 17:27:11','2026-12-29 17:27:11',0,1,1,0,0,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,45,2,'2026-12-29 17:27:11'),(569,119,3,NULL,'AS-1015','2026-12-29 17:27:11','2026-12-29 17:27:11',0,1,1,0,12,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,30,2,'2026-12-29 17:27:11'),(570,120,3,NULL,'AS-1016','2026-12-29 17:27:11','2026-12-29 17:27:11',0,1,1,0,9,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,25,2,'2026-12-29 17:27:11'),(571,121,3,NULL,'AS-1017','2026-12-29 17:27:11','2026-12-29 17:27:11',0,1,1,0,14,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,40,2,'2026-12-29 17:27:11'),(572,122,3,NULL,'AS-1018','2026-12-29 17:27:11','2026-12-29 17:27:11',0,1,1,0,4,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,10,2,'2026-12-29 17:27:11'),(573,123,3,NULL,'AS-1019','2026-12-29 17:27:11','2026-12-29 17:27:11',0,1,1,0,40,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,150,2,'2026-12-29 17:27:11'),(574,124,3,NULL,'AS-1021','2026-12-29 17:27:11','2026-12-29 17:27:11',0,1,1,0,6,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,18,2,'2026-12-29 17:27:11'),(575,125,3,NULL,'AS-1022','2026-12-29 17:27:11','2026-12-29 17:27:11',0,1,1,0,11,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,35,2,'2026-12-29 17:27:11'),(576,126,3,NULL,'AS-1023','2026-12-29 17:27:11','2026-12-29 17:27:11',0,1,1,0,8,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,35,2,'2026-12-29 17:27:11'),(577,127,3,NULL,'AS-1024','2026-12-29 17:27:12','2026-12-29 17:27:12',0,1,1,0,13,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,50,2,'2026-12-29 17:27:12'),(578,128,3,NULL,'AS-1031','2026-12-29 17:27:12','2026-12-29 17:27:12',0,1,1,0,20,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,60,2,'2026-12-29 17:27:12'),(579,129,3,NULL,'AS-1032','2026-12-29 17:27:12','2026-12-29 17:27:12',0,1,1,0,17,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,60,2,'2026-12-29 17:27:12'),(580,130,3,NULL,'AS-1033','2026-12-29 17:27:12','2026-12-29 17:27:12',0,1,1,0,26,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,80,2,'2026-12-29 17:27:12'),(581,131,3,NULL,'AS-1034','2026-12-29 17:27:12','2026-12-29 17:27:12',0,1,1,0,3,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,8,2,'2026-12-29 17:27:12'),(582,132,3,NULL,'AS-1041','2026-12-29 17:27:12','2026-12-29 17:27:12',0,1,1,0,9,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,25,2,'2026-12-29 17:27:12'),(583,133,3,NULL,'AS-1042','2026-12-29 17:27:12','2026-12-29 17:27:12',0,1,1,0,5,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,25,2,'2026-12-29 17:27:12'),(584,134,3,NULL,'AS-2001','2026-12-29 17:27:12','2026-12-29 17:27:12',0,1,1,0,45,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,200,2,'2026-12-29 17:27:12'),(585,135,3,NULL,'AS-2002','2026-12-29 17:27:12','2026-12-29 17:27:12',0,1,1,0,60,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,250,2,'2026-12-29 17:27:12'),(586,136,3,NULL,'AS-2003','2026-12-29 17:27:12','2026-12-29 17:27:12',0,1,1,0,38,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,180,2,'2026-12-29 17:27:12'),(587,137,3,NULL,'AS-2004','2026-12-29 17:27:12','2026-12-29 17:27:12',0,1,1,0,10,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,40,2,'2026-12-29 17:27:12'),(588,138,3,NULL,'AS-2005','2026-12-29 17:27:12','2026-12-29 17:27:12',0,1,1,0,15,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,60,2,'2026-12-29 17:27:12'),(589,139,3,NULL,'AS-3001','2026-12-29 17:27:12','2026-12-29 17:27:12',0,1,1,0,5,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,12,2,'2026-12-29 17:27:12'),(590,140,3,NULL,'AS-3002','2026-12-29 17:27:12','2026-12-29 17:27:12',0,1,1,0,7,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,22,2,'2026-12-29 17:27:12'),(591,141,3,NULL,'AS-3003','2026-12-29 17:27:12','2026-12-29 17:27:12',0,1,1,0,4,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,15,2,'2026-12-29 17:27:12'),(592,142,3,NULL,'AS-4001','2026-12-29 17:27:12','2026-12-29 17:27:12',0,1,1,0,8,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,26,2,'2026-12-29 17:27:12'),(593,143,3,NULL,'AS-4002','2026-12-29 17:27:12','2026-12-29 17:27:12',0,1,1,0,14,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,40,2,'2026-12-29 17:27:12'),(594,144,3,NULL,'AS-4003','2026-12-29 17:27:12','2026-12-29 17:27:12',0,1,1,0,6,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,18,2,'2026-12-29 17:27:12'),(595,145,3,NULL,'AS-4004','2026-12-29 17:27:12','2026-12-29 17:27:13',0,1,1,0,5,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,20,2,'2026-12-29 17:27:13'),(596,146,3,NULL,'AS-5001','2026-12-29 17:27:13','2026-12-29 17:27:13',0,1,1,0,6,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,14,2,'2026-12-29 17:27:13'),(597,147,3,NULL,'AS-5002','2026-12-29 17:27:13','2026-12-29 17:27:13',0,1,1,0,11,1,NULL,NULL,NULL,NULL,1,NULL,0,NULL,NULL,30,2,'2026-12-29 17:27:13');
/*!40000 ALTER TABLE `sylius_product_variant` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_product_variant_option_value`
--

DROP TABLE IF EXISTS `sylius_product_variant_option_value`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_product_variant_option_value` (
  `variant_id` int NOT NULL,
  `option_value_id` int NOT NULL,
  PRIMARY KEY (`variant_id`,`option_value_id`),
  KEY `IDX_76CDAFA13B69A9AF` (`variant_id`),
  KEY `IDX_76CDAFA1D957CA06` (`option_value_id`),
  CONSTRAINT `FK_76CDAFA13B69A9AF` FOREIGN KEY (`variant_id`) REFERENCES `sylius_product_variant` (`id`),
  CONSTRAINT `FK_76CDAFA1D957CA06` FOREIGN KEY (`option_value_id`) REFERENCES `sylius_product_option_value` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_product_variant_option_value`
--

LOCK TABLES `sylius_product_variant_option_value` WRITE;
/*!40000 ALTER TABLE `sylius_product_variant_option_value` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_product_variant_option_value` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_product_variant_translation`
--

DROP TABLE IF EXISTS `sylius_product_variant_translation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_product_variant_translation` (
  `id` int NOT NULL AUTO_INCREMENT,
  `translatable_id` int NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `locale` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `sylius_product_variant_translation_uniq_trans` (`translatable_id`,`locale`),
  KEY `IDX_8DC18EDC2C2AC5D3` (`translatable_id`),
  CONSTRAINT `FK_8DC18EDC2C2AC5D3` FOREIGN KEY (`translatable_id`) REFERENCES `sylius_product_variant` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=598 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_product_variant_translation`
--

LOCK TABLES `sylius_product_variant_translation` WRITE;
/*!40000 ALTER TABLE `sylius_product_variant_translation` DISABLE KEYS */;
INSERT INTO `sylius_product_variant_translation` VALUES (538,538,'','pl_PL'),(539,539,'','pl_PL'),(540,540,'','pl_PL'),(541,541,'','pl_PL'),(542,542,'','pl_PL'),(543,543,'','pl_PL'),(544,544,'','pl_PL'),(545,545,'','pl_PL'),(546,546,'','pl_PL'),(547,547,'','pl_PL'),(548,548,'','pl_PL'),(549,549,'','pl_PL'),(550,550,'','pl_PL'),(551,551,'','pl_PL'),(552,552,'','pl_PL'),(553,553,'','pl_PL'),(554,554,'Pompa wodna MTZ 80/82 – zamiennik premium','pl_PL'),(555,555,'Pompa wodna MTZ 80/82 – zamiennik ekonomiczny','pl_PL'),(556,556,'Rozrusznik 12V 2,8 kW regenerowany','pl_PL'),(557,557,'Łożysko kulkowe 6206 2RS – markowe','pl_PL'),(558,558,'Łożysko kulkowe 6205 2RS','pl_PL'),(559,559,'Łożysko kulkowe 6305 2RS','pl_PL'),(560,560,'Simmering 85x110x10','pl_PL'),(561,561,'Filtr oleju silnika C-360 – zamiennik ekonomiczny','pl_PL'),(562,562,'Przewód chłodnicy górny Ursus C-330, wzmocniony','pl_PL'),(563,563,'Przewód chłodnicy dolny Ursus C-330, wzmocniony','pl_PL'),(564,564,'Przewód termostatu Ursus C-330','pl_PL'),(565,565,'Przewód chłodnicy górny Ursus C-360','pl_PL'),(566,566,'Przewód chłodnicy dolny Ursus C-360, zbrojony','pl_PL'),(567,567,'Przewód chłodnicy dolny Ursus C-360, silikonowy','pl_PL'),(568,568,'Przewód termostatu Ursus C-360','pl_PL'),(569,569,'Komplet przewodów chłodnicy Ursus C-360','pl_PL'),(570,570,'Pompa wody Ursus C-360 kompletna','pl_PL'),(571,571,'Pompa wody Ursus C-360, ekonomiczna','pl_PL'),(572,572,'Chłodnica wody Ursus C-360, 5-rzędowa','pl_PL'),(573,573,'Pasek klinowy wentylatora Ursus C-360','pl_PL'),(574,574,'Pompa wody Ursus C-360-3P / MF 255','pl_PL'),(575,575,'Przewód chłodnicy górny Ursus C-360-3P','pl_PL'),(576,576,'Przewód chłodnicy dolny Ursus C-360-3P','pl_PL'),(577,577,'Termostat 82°C Perkins 3-cylindrowy','pl_PL'),(578,578,'Przewód chłodnicy górny MTZ 80/82','pl_PL'),(579,579,'Przewód chłodnicy dolny MTZ 80/82','pl_PL'),(580,580,'Termostat 80°C MTZ 80/82','pl_PL'),(581,581,'Chłodnica wody MTZ 80/82','pl_PL'),(582,582,'Przewód chłodnicy górny Zetor 5211','pl_PL'),(583,583,'Przewód chłodnicy dolny Zetor 7211','pl_PL'),(584,584,'Filtr oleju Perkins 3-cylindrowy','pl_PL'),(585,585,'Filtr paliwa Ursus C-330 / C-360','pl_PL'),(586,586,'Filtr paliwa MTZ 80/82','pl_PL'),(587,587,'Filtr powietrza Zetor 5211 / 7211','pl_PL'),(588,588,'Filtr powietrza MTZ 80/82','pl_PL'),(589,589,'Rozrusznik Ursus C-360, 12V','pl_PL'),(590,590,'Alternator 14V 55A Ursus C-360 / C-330','pl_PL'),(591,591,'Alternator 14V MTZ 80/82','pl_PL'),(592,592,'Szczęki hamulcowe Ursus C-360, komplet','pl_PL'),(593,593,'Tarcza hamulcowa MTZ 80/82','pl_PL'),(594,594,'Tarcza sprzęgła Ursus C-360','pl_PL'),(595,595,'Tarcza sprzęgła MTZ 80/82','pl_PL'),(596,596,'Pompa hydrauliczna podnośnika Ursus C-330 / C-360','pl_PL'),(597,597,'Pompa hydrauliczna MTZ 80/82, 32 cm³','pl_PL');
/*!40000 ALTER TABLE `sylius_product_variant_translation` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_promotion`
--

DROP TABLE IF EXISTS `sylius_promotion`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_promotion` (
  `id` int NOT NULL AUTO_INCREMENT,
  `code` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `priority` int NOT NULL,
  `exclusive` tinyint(1) NOT NULL,
  `usage_limit` int DEFAULT NULL,
  `used` int NOT NULL,
  `coupon_based` tinyint(1) NOT NULL,
  `starts_at` datetime DEFAULT NULL,
  `ends_at` datetime DEFAULT NULL,
  `applies_to_discounted` tinyint(1) NOT NULL DEFAULT '1',
  `archived_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime DEFAULT NULL,
  `version` int NOT NULL DEFAULT '1',
  `track_usage` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_F157396377153098` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_promotion`
--

LOCK TABLES `sylius_promotion` WRITE;
/*!40000 ALTER TABLE `sylius_promotion` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_promotion` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_promotion_action`
--

DROP TABLE IF EXISTS `sylius_promotion_action`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_promotion_action` (
  `id` int NOT NULL AUTO_INCREMENT,
  `promotion_id` int DEFAULT NULL,
  `type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `configuration` json NOT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_933D0915139DF194` (`promotion_id`),
  CONSTRAINT `FK_933D0915139DF194` FOREIGN KEY (`promotion_id`) REFERENCES `sylius_promotion` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_promotion_action`
--

LOCK TABLES `sylius_promotion_action` WRITE;
/*!40000 ALTER TABLE `sylius_promotion_action` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_promotion_action` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_promotion_channels`
--

DROP TABLE IF EXISTS `sylius_promotion_channels`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_promotion_channels` (
  `promotion_id` int NOT NULL,
  `channel_id` int NOT NULL,
  PRIMARY KEY (`promotion_id`,`channel_id`),
  KEY `IDX_1A044F64139DF194` (`promotion_id`),
  KEY `IDX_1A044F6472F5A1AA` (`channel_id`),
  CONSTRAINT `FK_1A044F64139DF194` FOREIGN KEY (`promotion_id`) REFERENCES `sylius_promotion` (`id`) ON DELETE CASCADE,
  CONSTRAINT `FK_1A044F6472F5A1AA` FOREIGN KEY (`channel_id`) REFERENCES `sylius_channel` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_promotion_channels`
--

LOCK TABLES `sylius_promotion_channels` WRITE;
/*!40000 ALTER TABLE `sylius_promotion_channels` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_promotion_channels` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_promotion_coupon`
--

DROP TABLE IF EXISTS `sylius_promotion_coupon`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_promotion_coupon` (
  `id` int NOT NULL AUTO_INCREMENT,
  `promotion_id` int DEFAULT NULL,
  `code` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `usage_limit` int DEFAULT NULL,
  `used` int NOT NULL,
  `expires_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime DEFAULT NULL,
  `per_customer_usage_limit` int DEFAULT NULL,
  `reusable_from_cancelled_orders` tinyint(1) NOT NULL DEFAULT '1',
  `version` int NOT NULL DEFAULT '1',
  `track_usage` tinyint(1) NOT NULL DEFAULT '1',
  `track_usage_since` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_B04EBA8577153098` (`code`),
  KEY `IDX_B04EBA85139DF194` (`promotion_id`),
  CONSTRAINT `FK_B04EBA85139DF194` FOREIGN KEY (`promotion_id`) REFERENCES `sylius_promotion` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_promotion_coupon`
--

LOCK TABLES `sylius_promotion_coupon` WRITE;
/*!40000 ALTER TABLE `sylius_promotion_coupon` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_promotion_coupon` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_promotion_order`
--

DROP TABLE IF EXISTS `sylius_promotion_order`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_promotion_order` (
  `order_id` int NOT NULL,
  `promotion_id` int NOT NULL,
  PRIMARY KEY (`order_id`,`promotion_id`),
  KEY `IDX_BF9CF6FB8D9F6D38` (`order_id`),
  KEY `IDX_BF9CF6FB139DF194` (`promotion_id`),
  CONSTRAINT `FK_BF9CF6FB139DF194` FOREIGN KEY (`promotion_id`) REFERENCES `sylius_promotion` (`id`),
  CONSTRAINT `FK_BF9CF6FB8D9F6D38` FOREIGN KEY (`order_id`) REFERENCES `sylius_order` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_promotion_order`
--

LOCK TABLES `sylius_promotion_order` WRITE;
/*!40000 ALTER TABLE `sylius_promotion_order` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_promotion_order` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_promotion_rule`
--

DROP TABLE IF EXISTS `sylius_promotion_rule`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_promotion_rule` (
  `id` int NOT NULL AUTO_INCREMENT,
  `promotion_id` int DEFAULT NULL,
  `type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `configuration` json NOT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_2C188EA8139DF194` (`promotion_id`),
  CONSTRAINT `FK_2C188EA8139DF194` FOREIGN KEY (`promotion_id`) REFERENCES `sylius_promotion` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_promotion_rule`
--

LOCK TABLES `sylius_promotion_rule` WRITE;
/*!40000 ALTER TABLE `sylius_promotion_rule` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_promotion_rule` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_promotion_translation`
--

DROP TABLE IF EXISTS `sylius_promotion_translation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_promotion_translation` (
  `id` int NOT NULL AUTO_INCREMENT,
  `translatable_id` int NOT NULL,
  `label` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `locale` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `sylius_promotion_translation_uniq_trans` (`translatable_id`,`locale`),
  KEY `IDX_3C7A76182C2AC5D3` (`translatable_id`),
  CONSTRAINT `FK_3C7A76182C2AC5D3` FOREIGN KEY (`translatable_id`) REFERENCES `sylius_promotion` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=25 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_promotion_translation`
--

LOCK TABLES `sylius_promotion_translation` WRITE;
/*!40000 ALTER TABLE `sylius_promotion_translation` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_promotion_translation` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_province`
--

DROP TABLE IF EXISTS `sylius_province`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_province` (
  `id` int NOT NULL AUTO_INCREMENT,
  `country_id` int NOT NULL,
  `code` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `abbreviation` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_B5618FE477153098` (`code`),
  UNIQUE KEY `UNIQ_B5618FE4F92F3E705E237E06` (`country_id`,`name`),
  KEY `IDX_B5618FE4F92F3E70` (`country_id`),
  CONSTRAINT `FK_B5618FE4F92F3E70` FOREIGN KEY (`country_id`) REFERENCES `sylius_country` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_province`
--

LOCK TABLES `sylius_province` WRITE;
/*!40000 ALTER TABLE `sylius_province` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_province` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_refund_credit_memo`
--

DROP TABLE IF EXISTS `sylius_refund_credit_memo`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_refund_credit_memo` (
  `id` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `from_id` int DEFAULT NULL,
  `to_id` int DEFAULT NULL,
  `channel_id` int DEFAULT NULL,
  `order_id` int DEFAULT NULL,
  `number` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `total` int NOT NULL,
  `currency_code` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `locale_code` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `comment` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `issued_at` datetime NOT NULL COMMENT '(DC2Type:datetime_immutable)',
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_5C4F333196901F54` (`number`),
  UNIQUE KEY `UNIQ_5C4F333178CED90B` (`from_id`),
  UNIQUE KEY `UNIQ_5C4F333130354A65` (`to_id`),
  KEY `IDX_5C4F333172F5A1AA` (`channel_id`),
  KEY `IDX_5C4F33318D9F6D38` (`order_id`),
  CONSTRAINT `FK_5C4F333130354A65` FOREIGN KEY (`to_id`) REFERENCES `sylius_refund_shop_billing_data` (`id`),
  CONSTRAINT `FK_5C4F333172F5A1AA` FOREIGN KEY (`channel_id`) REFERENCES `sylius_channel` (`id`),
  CONSTRAINT `FK_5C4F333178CED90B` FOREIGN KEY (`from_id`) REFERENCES `sylius_refund_customer_billing_data` (`id`),
  CONSTRAINT `FK_5C4F33318D9F6D38` FOREIGN KEY (`order_id`) REFERENCES `sylius_order` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_refund_credit_memo`
--

LOCK TABLES `sylius_refund_credit_memo` WRITE;
/*!40000 ALTER TABLE `sylius_refund_credit_memo` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_refund_credit_memo` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_refund_credit_memo_line_items`
--

DROP TABLE IF EXISTS `sylius_refund_credit_memo_line_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_refund_credit_memo_line_items` (
  `credit_memo_id` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `line_item_id` int NOT NULL,
  PRIMARY KEY (`credit_memo_id`,`line_item_id`),
  UNIQUE KEY `UNIQ_1453B90EA7CBD339` (`line_item_id`),
  KEY `IDX_1453B90E8E574316` (`credit_memo_id`),
  CONSTRAINT `FK_1453B90E8E574316` FOREIGN KEY (`credit_memo_id`) REFERENCES `sylius_refund_credit_memo` (`id`),
  CONSTRAINT `FK_1453B90EA7CBD339` FOREIGN KEY (`line_item_id`) REFERENCES `sylius_refund_line_item` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_refund_credit_memo_line_items`
--

LOCK TABLES `sylius_refund_credit_memo_line_items` WRITE;
/*!40000 ALTER TABLE `sylius_refund_credit_memo_line_items` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_refund_credit_memo_line_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_refund_credit_memo_sequence`
--

DROP TABLE IF EXISTS `sylius_refund_credit_memo_sequence`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_refund_credit_memo_sequence` (
  `id` int NOT NULL AUTO_INCREMENT,
  `idx` int NOT NULL,
  `version` int NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_refund_credit_memo_sequence`
--

LOCK TABLES `sylius_refund_credit_memo_sequence` WRITE;
/*!40000 ALTER TABLE `sylius_refund_credit_memo_sequence` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_refund_credit_memo_sequence` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_refund_credit_memo_tax_items`
--

DROP TABLE IF EXISTS `sylius_refund_credit_memo_tax_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_refund_credit_memo_tax_items` (
  `credit_memo_id` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tax_item_id` int NOT NULL,
  PRIMARY KEY (`credit_memo_id`,`tax_item_id`),
  UNIQUE KEY `UNIQ_9BBDFBE25327F254` (`tax_item_id`),
  KEY `IDX_9BBDFBE28E574316` (`credit_memo_id`),
  CONSTRAINT `FK_9BBDFBE25327F254` FOREIGN KEY (`tax_item_id`) REFERENCES `sylius_refund_tax_item` (`id`),
  CONSTRAINT `FK_9BBDFBE28E574316` FOREIGN KEY (`credit_memo_id`) REFERENCES `sylius_refund_credit_memo` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_refund_credit_memo_tax_items`
--

LOCK TABLES `sylius_refund_credit_memo_tax_items` WRITE;
/*!40000 ALTER TABLE `sylius_refund_credit_memo_tax_items` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_refund_credit_memo_tax_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_refund_customer_billing_data`
--

DROP TABLE IF EXISTS `sylius_refund_customer_billing_data`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_refund_customer_billing_data` (
  `id` int NOT NULL AUTO_INCREMENT,
  `first_name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `last_name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `street` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `postcode` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `country_code` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `city` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `company` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `province_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `province_code` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_refund_customer_billing_data`
--

LOCK TABLES `sylius_refund_customer_billing_data` WRITE;
/*!40000 ALTER TABLE `sylius_refund_customer_billing_data` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_refund_customer_billing_data` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_refund_line_item`
--

DROP TABLE IF EXISTS `sylius_refund_line_item`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_refund_line_item` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `quantity` int NOT NULL,
  `unit_net_price` int NOT NULL,
  `unit_gross_price` int NOT NULL,
  `net_value` int NOT NULL,
  `gross_value` int NOT NULL,
  `tax_amount` int NOT NULL,
  `tax_rate` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_refund_line_item`
--

LOCK TABLES `sylius_refund_line_item` WRITE;
/*!40000 ALTER TABLE `sylius_refund_line_item` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_refund_line_item` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_refund_refund`
--

DROP TABLE IF EXISTS `sylius_refund_refund`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_refund_refund` (
  `id` int NOT NULL AUTO_INCREMENT,
  `order_id` int DEFAULT NULL,
  `amount` int NOT NULL,
  `refunded_unit_id` int DEFAULT NULL,
  `type` varchar(256) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '(DC2Type:sylius_refund_refund_type)',
  PRIMARY KEY (`id`),
  KEY `IDX_DEF86A0E8D9F6D38` (`order_id`),
  CONSTRAINT `FK_DEF86A0E8D9F6D38` FOREIGN KEY (`order_id`) REFERENCES `sylius_order` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_refund_refund`
--

LOCK TABLES `sylius_refund_refund` WRITE;
/*!40000 ALTER TABLE `sylius_refund_refund` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_refund_refund` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_refund_refund_payment`
--

DROP TABLE IF EXISTS `sylius_refund_refund_payment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_refund_refund_payment` (
  `id` int NOT NULL AUTO_INCREMENT,
  `payment_method_id` int DEFAULT NULL,
  `order_id` int DEFAULT NULL,
  `amount` int NOT NULL,
  `currency_code` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `state` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_EC283EA55AA1164F` (`payment_method_id`),
  KEY `IDX_EC283EA58D9F6D38` (`order_id`),
  CONSTRAINT `FK_EC283EA55AA1164F` FOREIGN KEY (`payment_method_id`) REFERENCES `sylius_payment_method` (`id`),
  CONSTRAINT `FK_EC283EA58D9F6D38` FOREIGN KEY (`order_id`) REFERENCES `sylius_order` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_refund_refund_payment`
--

LOCK TABLES `sylius_refund_refund_payment` WRITE;
/*!40000 ALTER TABLE `sylius_refund_refund_payment` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_refund_refund_payment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_refund_shop_billing_data`
--

DROP TABLE IF EXISTS `sylius_refund_shop_billing_data`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_refund_shop_billing_data` (
  `id` int NOT NULL AUTO_INCREMENT,
  `company` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `tax_id` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `country_code` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `street` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `city` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `postcode` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_refund_shop_billing_data`
--

LOCK TABLES `sylius_refund_shop_billing_data` WRITE;
/*!40000 ALTER TABLE `sylius_refund_shop_billing_data` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_refund_shop_billing_data` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_refund_tax_item`
--

DROP TABLE IF EXISTS `sylius_refund_tax_item`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_refund_tax_item` (
  `id` int NOT NULL AUTO_INCREMENT,
  `label` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `amount` int NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_refund_tax_item`
--

LOCK TABLES `sylius_refund_tax_item` WRITE;
/*!40000 ALTER TABLE `sylius_refund_tax_item` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_refund_tax_item` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_shipment`
--

DROP TABLE IF EXISTS `sylius_shipment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_shipment` (
  `id` int NOT NULL AUTO_INCREMENT,
  `method_id` int NOT NULL,
  `order_id` int NOT NULL,
  `state` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tracking` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime DEFAULT NULL,
  `shipped_at` datetime DEFAULT NULL,
  `adjustments_total` int NOT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_FD707B3319883967` (`method_id`),
  KEY `IDX_FD707B338D9F6D38` (`order_id`),
  CONSTRAINT `FK_FD707B3319883967` FOREIGN KEY (`method_id`) REFERENCES `sylius_shipping_method` (`id`),
  CONSTRAINT `FK_FD707B338D9F6D38` FOREIGN KEY (`order_id`) REFERENCES `sylius_order` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=35 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_shipment`
--

LOCK TABLES `sylius_shipment` WRITE;
/*!40000 ALTER TABLE `sylius_shipment` DISABLE KEYS */;
INSERT INTO `sylius_shipment` VALUES (21,5,21,'cart',NULL,'2026-12-20 17:45:22','2026-12-20 17:45:22',NULL,1999),(22,5,22,'cart',NULL,'2026-12-20 19:34:36','2026-12-20 19:34:36',NULL,1999),(23,5,23,'ready',NULL,'2026-12-20 19:48:31','2026-12-20 19:49:30',NULL,1999),(24,5,24,'cart',NULL,'2026-12-20 19:52:04','2026-12-20 19:52:04',NULL,1999),(25,5,25,'cart',NULL,'2026-12-29 17:36:55','2026-12-29 17:36:55',NULL,1999),(26,5,26,'cart',NULL,'2026-12-29 17:36:57','2026-12-29 17:36:57',NULL,1999),(27,5,27,'cart',NULL,'2026-12-29 17:37:26','2026-12-29 17:37:26',NULL,1999),(28,5,28,'cart',NULL,'2026-12-29 17:42:38','2026-12-29 17:42:38',NULL,1999),(29,5,29,'cart',NULL,'2026-12-29 17:45:43','2026-12-29 17:45:43',NULL,1999),(30,5,30,'cart',NULL,'2026-12-29 18:23:47','2026-12-29 18:23:47',NULL,1999),(31,5,31,'cart',NULL,'2026-12-29 18:24:16','2026-12-29 18:24:16',NULL,1999),(32,5,32,'cart',NULL,'2026-12-29 18:28:29','2026-12-29 18:28:29',NULL,1999),(33,5,33,'cart',NULL,'2026-12-29 18:28:31','2026-12-29 18:28:31',NULL,1999),(34,5,34,'cart',NULL,'2026-12-29 18:31:57','2026-12-29 18:31:57',NULL,1999);
/*!40000 ALTER TABLE `sylius_shipment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_shipping_category`
--

DROP TABLE IF EXISTS `sylius_shipping_category`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_shipping_category` (
  `id` int NOT NULL AUTO_INCREMENT,
  `code` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` longtext COLLATE utf8mb4_unicode_ci,
  `created_at` datetime NOT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_B1D6465277153098` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_shipping_category`
--

LOCK TABLES `sylius_shipping_category` WRITE;
/*!40000 ALTER TABLE `sylius_shipping_category` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_shipping_category` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_shipping_method`
--

DROP TABLE IF EXISTS `sylius_shipping_method`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_shipping_method` (
  `id` int NOT NULL AUTO_INCREMENT,
  `category_id` int DEFAULT NULL,
  `zone_id` int NOT NULL,
  `tax_category_id` int DEFAULT NULL,
  `code` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `configuration` json NOT NULL,
  `category_requirement` int NOT NULL,
  `calculator` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_enabled` tinyint(1) NOT NULL,
  `position` int NOT NULL,
  `archived_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime DEFAULT NULL,
  `min_delivery_time_days` int DEFAULT NULL,
  `max_delivery_time_days` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_5FB0EE1177153098` (`code`),
  KEY `IDX_5FB0EE1112469DE2` (`category_id`),
  KEY `IDX_5FB0EE119F2C3FAB` (`zone_id`),
  KEY `IDX_5FB0EE119DF894ED` (`tax_category_id`),
  CONSTRAINT `FK_5FB0EE1112469DE2` FOREIGN KEY (`category_id`) REFERENCES `sylius_shipping_category` (`id`),
  CONSTRAINT `FK_5FB0EE119DF894ED` FOREIGN KEY (`tax_category_id`) REFERENCES `sylius_tax_category` (`id`) ON DELETE SET NULL,
  CONSTRAINT `FK_5FB0EE119F2C3FAB` FOREIGN KEY (`zone_id`) REFERENCES `sylius_zone` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_shipping_method`
--

LOCK TABLES `sylius_shipping_method` WRITE;
/*!40000 ALTER TABLE `sylius_shipping_method` DISABLE KEYS */;
INSERT INTO `sylius_shipping_method` VALUES (5,NULL,4,NULL,'kurier','{\"AGROSELLO\": {\"amount\": 1999}}',1,'flat_rate',1,0,NULL,'2026-12-20 17:17:37','2026-12-20 17:17:37',NULL,NULL),(6,NULL,4,NULL,'paleta','{\"AGROSELLO\": {\"amount\": 14900}}',1,'flat_rate',1,1,NULL,'2026-12-20 17:17:37','2026-12-20 17:17:37',NULL,NULL),(7,NULL,4,NULL,'odbior_osobisty','{\"AGROSELLO\": {\"amount\": 0}}',1,'flat_rate',1,2,NULL,'2026-12-20 17:17:37','2026-12-20 17:17:37',NULL,NULL);
/*!40000 ALTER TABLE `sylius_shipping_method` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_shipping_method_channels`
--

DROP TABLE IF EXISTS `sylius_shipping_method_channels`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_shipping_method_channels` (
  `shipping_method_id` int NOT NULL,
  `channel_id` int NOT NULL,
  PRIMARY KEY (`shipping_method_id`,`channel_id`),
  KEY `IDX_2D9833355F7D6850` (`shipping_method_id`),
  KEY `IDX_2D98333572F5A1AA` (`channel_id`),
  CONSTRAINT `FK_2D9833355F7D6850` FOREIGN KEY (`shipping_method_id`) REFERENCES `sylius_shipping_method` (`id`) ON DELETE CASCADE,
  CONSTRAINT `FK_2D98333572F5A1AA` FOREIGN KEY (`channel_id`) REFERENCES `sylius_channel` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_shipping_method_channels`
--

LOCK TABLES `sylius_shipping_method_channels` WRITE;
/*!40000 ALTER TABLE `sylius_shipping_method_channels` DISABLE KEYS */;
INSERT INTO `sylius_shipping_method_channels` VALUES (5,3),(6,3),(7,3);
/*!40000 ALTER TABLE `sylius_shipping_method_channels` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_shipping_method_rule`
--

DROP TABLE IF EXISTS `sylius_shipping_method_rule`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_shipping_method_rule` (
  `id` int NOT NULL AUTO_INCREMENT,
  `shipping_method_id` int DEFAULT NULL,
  `type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `configuration` json NOT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_88A0EB655F7D6850` (`shipping_method_id`),
  CONSTRAINT `FK_88A0EB655F7D6850` FOREIGN KEY (`shipping_method_id`) REFERENCES `sylius_shipping_method` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_shipping_method_rule`
--

LOCK TABLES `sylius_shipping_method_rule` WRITE;
/*!40000 ALTER TABLE `sylius_shipping_method_rule` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_shipping_method_rule` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_shipping_method_translation`
--

DROP TABLE IF EXISTS `sylius_shipping_method_translation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_shipping_method_translation` (
  `id` int NOT NULL AUTO_INCREMENT,
  `translatable_id` int NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `locale` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `sylius_shipping_method_translation_uniq_trans` (`translatable_id`,`locale`),
  KEY `IDX_2B37DB3D2C2AC5D3` (`translatable_id`),
  CONSTRAINT `FK_2B37DB3D2C2AC5D3` FOREIGN KEY (`translatable_id`) REFERENCES `sylius_shipping_method` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=36 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_shipping_method_translation`
--

LOCK TABLES `sylius_shipping_method_translation` WRITE;
/*!40000 ALTER TABLE `sylius_shipping_method_translation` DISABLE KEYS */;
INSERT INTO `sylius_shipping_method_translation` VALUES (33,5,'Kurier','Impedit omnis error rerum ipsam et odio omnis.','pl_PL'),(34,6,'Przesyłka paletowa','Veniam aspernatur at perspiciatis natus expedita.','pl_PL'),(35,7,'Odbiór osobisty','Reprehenderit nisi cum voluptatem.','pl_PL');
/*!40000 ALTER TABLE `sylius_shipping_method_translation` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_shop_billing_data`
--

DROP TABLE IF EXISTS `sylius_shop_billing_data`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_shop_billing_data` (
  `id` int NOT NULL AUTO_INCREMENT,
  `company` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `tax_id` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `country_code` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `street` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `city` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `postcode` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_shop_billing_data`
--

LOCK TABLES `sylius_shop_billing_data` WRITE;
/*!40000 ALTER TABLE `sylius_shop_billing_data` DISABLE KEYS */;
INSERT INTO `sylius_shop_billing_data` VALUES (3,'AgroSello (dane do uzupełnienia)','0000000000','PL','ul. Przykładowa 1','Miasto','00-000');
/*!40000 ALTER TABLE `sylius_shop_billing_data` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_shop_user`
--

DROP TABLE IF EXISTS `sylius_shop_user`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_shop_user` (
  `id` int NOT NULL AUTO_INCREMENT,
  `customer_id` int NOT NULL,
  `username` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `username_canonical` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `enabled` tinyint(1) NOT NULL,
  `password` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `last_login` datetime DEFAULT NULL,
  `password_reset_token` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `password_requested_at` datetime DEFAULT NULL,
  `email_verification_token` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `verified_at` datetime DEFAULT NULL,
  `roles` json NOT NULL,
  `email` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `email_canonical` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_7C2B74809395C3F3` (`customer_id`),
  UNIQUE KEY `UNIQ_7C2B74806B7BA4B6` (`password_reset_token`),
  UNIQUE KEY `UNIQ_7C2B7480C4995C67` (`email_verification_token`),
  CONSTRAINT `FK_7C2B74809395C3F3` FOREIGN KEY (`customer_id`) REFERENCES `sylius_customer` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=23 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_shop_user`
--

LOCK TABLES `sylius_shop_user` WRITE;
/*!40000 ALTER TABLE `sylius_shop_user` DISABLE KEYS */;
INSERT INTO `sylius_shop_user` VALUES (22,22,'warsztat@agrosello.test','warsztat@agrosello.test',1,'$argon2i$v=19$m=65536,t=4,p=1$V1VLUDJxWGM2UEc4bnQzWQ$/8kk9hMo4PZbBrv5+zmE85dAL5Hy11eHfFpBsnoqwMs','2026-12-29 18:32:37',NULL,NULL,'PrDnhkHr~NQhK0p4QMNcYMEqc9ySPBaoJb-CFqg1C~KarVFkkKoZN-OHcIRujY2A','2026-12-20 19:44:41','[\"ROLE_USER\"]',NULL,NULL,'2026-12-20 19:44:33','2026-12-29 18:32:37');
/*!40000 ALTER TABLE `sylius_shop_user` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_tax_category`
--

DROP TABLE IF EXISTS `sylius_tax_category`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_tax_category` (
  `id` int NOT NULL AUTO_INCREMENT,
  `code` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` longtext COLLATE utf8mb4_unicode_ci,
  `created_at` datetime NOT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_221EB0BE77153098` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_tax_category`
--

LOCK TABLES `sylius_tax_category` WRITE;
/*!40000 ALTER TABLE `sylius_tax_category` DISABLE KEYS */;
INSERT INTO `sylius_tax_category` VALUES (3,'vat23','VAT 23%','Quod quia voluptatem voluptatem non qui et architecto. Suscipit quae sapiente vel quos suscipit nemo voluptatem ea. Asperiores ipsum praesentium vel suscipit voluptatem.','2026-12-20 17:17:37','2026-12-20 17:17:37');
/*!40000 ALTER TABLE `sylius_tax_category` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_tax_rate`
--

DROP TABLE IF EXISTS `sylius_tax_rate`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_tax_rate` (
  `id` int NOT NULL AUTO_INCREMENT,
  `category_id` int NOT NULL,
  `zone_id` int NOT NULL,
  `code` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `amount` decimal(10,5) NOT NULL,
  `included_in_price` tinyint(1) NOT NULL,
  `calculator` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `start_date` datetime DEFAULT NULL,
  `end_date` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_3CD86B2E77153098` (`code`),
  KEY `IDX_3CD86B2E12469DE2` (`category_id`),
  KEY `IDX_3CD86B2E9F2C3FAB` (`zone_id`),
  CONSTRAINT `FK_3CD86B2E12469DE2` FOREIGN KEY (`category_id`) REFERENCES `sylius_tax_category` (`id`),
  CONSTRAINT `FK_3CD86B2E9F2C3FAB` FOREIGN KEY (`zone_id`) REFERENCES `sylius_zone` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_tax_rate`
--

LOCK TABLES `sylius_tax_rate` WRITE;
/*!40000 ALTER TABLE `sylius_tax_rate` DISABLE KEYS */;
INSERT INTO `sylius_tax_rate` VALUES (3,3,4,'vat23_pl','VAT 23%',0.23000,1,'default',NULL,NULL,'2026-12-20 17:17:37','2026-12-20 17:17:37');
/*!40000 ALTER TABLE `sylius_tax_rate` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_taxon`
--

DROP TABLE IF EXISTS `sylius_taxon`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_taxon` (
  `id` int NOT NULL AUTO_INCREMENT,
  `tree_root` int DEFAULT NULL,
  `parent_id` int DEFAULT NULL,
  `code` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tree_left` int NOT NULL,
  `tree_right` int NOT NULL,
  `tree_level` int NOT NULL,
  `position` int NOT NULL,
  `enabled` tinyint(1) NOT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_CFD811CA77153098` (`code`),
  KEY `IDX_CFD811CAA977936C` (`tree_root`),
  KEY `IDX_CFD811CA727ACA70` (`parent_id`),
  CONSTRAINT `FK_CFD811CA727ACA70` FOREIGN KEY (`parent_id`) REFERENCES `sylius_taxon` (`id`) ON DELETE CASCADE,
  CONSTRAINT `FK_CFD811CAA977936C` FOREIGN KEY (`tree_root`) REFERENCES `sylius_taxon` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=82 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_taxon`
--

LOCK TABLES `sylius_taxon` WRITE;
/*!40000 ALTER TABLE `sylius_taxon` DISABLE KEYS */;
INSERT INTO `sylius_taxon` VALUES (12,12,NULL,'kategorie',1,140,0,0,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(13,12,12,'ciagniki',2,19,1,0,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(14,12,13,'ciagniki_mtz',3,4,2,0,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(15,12,13,'ciagniki_ursus_c330',5,6,2,1,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(16,12,13,'ciagniki_ursus_mf',7,8,2,2,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(17,12,13,'ciagniki_t25',9,10,2,3,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(18,12,13,'ciagniki_zetor',11,12,2,4,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(19,12,13,'ciagniki_pronar',13,14,2,5,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(20,12,13,'ciagniki_zachodnie',15,16,2,6,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(21,12,13,'ciagniki_siedzenia',17,18,2,7,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(22,12,12,'maszyny',20,39,1,1,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(23,12,22,'maszyny_prasy',21,22,2,0,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(24,12,22,'maszyny_kosiarki',23,24,2,1,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(25,12,22,'maszyny_plugi',25,26,2,2,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(26,12,22,'maszyny_siewniki',27,28,2,3,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(27,12,22,'maszyny_rozrzutniki',29,30,2,4,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(28,12,22,'maszyny_opryskiwacze',31,32,2,5,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(29,12,22,'maszyny_glebogryzarki',33,34,2,6,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(30,12,22,'maszyny_ladowacze',35,36,2,7,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(31,12,22,'maszyny_kombajny',37,38,2,8,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(32,12,12,'hydraulika',40,51,1,2,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(33,12,32,'hydraulika_weze',41,42,2,0,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(34,12,32,'hydraulika_silowniki',43,44,2,1,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(35,12,32,'hydraulika_pompy',45,46,2,2,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(36,12,32,'hydraulika_rozdzielacze',47,48,2,3,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(37,12,32,'hydraulika_szybkozlacza',49,50,2,4,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(38,12,12,'naped',52,63,1,3,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(39,12,38,'naped_waly',53,54,2,0,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(40,12,38,'naped_lozyska',55,56,2,1,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(41,12,38,'naped_paski',57,58,2,2,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(42,12,38,'naped_kola',59,60,2,3,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(43,12,38,'naped_lancuchy',61,62,2,4,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(44,12,12,'uszczelnienia',64,73,1,4,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(45,12,44,'uszczelnienia_oringi',65,66,2,0,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(46,12,44,'uszczelnienia_simmeringi',67,68,2,1,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(47,12,44,'uszczelnienia_segery',69,70,2,2,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(48,12,44,'uszczelnienia_sruby',71,72,2,3,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(49,12,12,'elektryka',74,83,1,5,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(50,12,49,'elektryka_akumulatory',75,76,2,0,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(51,12,49,'elektryka_oswietlenie',77,78,2,1,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(52,12,49,'elektryka_rozruch',79,80,2,2,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(53,12,49,'elektryka_przewody',81,82,2,3,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(54,12,12,'filtry',84,93,1,6,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(55,12,54,'filtry_oleju',85,86,2,0,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(56,12,54,'filtry_paliwa',87,88,2,1,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(57,12,54,'filtry_powietrza',89,90,2,2,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(58,12,54,'filtry_hydrauliczne',91,92,2,3,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(59,12,12,'oleje',94,105,1,7,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(60,12,59,'oleje_silnikowe',95,96,2,0,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(61,12,59,'oleje_hydrauliczne',97,98,2,1,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(62,12,59,'oleje_smary',99,100,2,2,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(63,12,59,'oleje_chemia',101,102,2,3,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(64,12,59,'oleje_farby',103,104,2,4,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(65,12,12,'opony',106,113,1,8,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(66,12,65,'opony_opony',107,108,2,0,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(67,12,65,'opony_detki',109,110,2,1,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(68,12,65,'opony_felgi',111,112,2,2,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(69,12,12,'narzedzia',114,123,1,9,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(70,12,69,'narzedzia_elektro',115,116,2,0,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(71,12,69,'narzedzia_reczne',117,118,2,1,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(72,12,69,'narzedzia_spawanie',119,120,2,2,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(73,12,69,'narzedzia_pneumatyka',121,122,2,3,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(74,12,12,'ogrod',124,131,1,10,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(75,12,74,'ogrod_pilarki',125,126,2,0,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(76,12,74,'ogrod_kosy',127,128,2,1,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(77,12,74,'ogrod_maszyny',129,130,2,2,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(78,12,12,'bhp',132,139,1,11,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(79,12,78,'bhp_odziez',133,134,2,0,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(80,12,78,'bhp_obuwie',135,136,2,1,1,'2026-12-20 17:17:37','2026-12-20 17:17:37'),(81,12,78,'bhp_rekawice',137,138,2,2,1,'2026-12-20 17:17:37','2026-12-20 17:17:37');
/*!40000 ALTER TABLE `sylius_taxon` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_taxon_image`
--

DROP TABLE IF EXISTS `sylius_taxon_image`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_taxon_image` (
  `id` int NOT NULL AUTO_INCREMENT,
  `owner_id` int NOT NULL,
  `type` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `path` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  KEY `IDX_DBE52B287E3C61F9` (`owner_id`),
  CONSTRAINT `FK_DBE52B287E3C61F9` FOREIGN KEY (`owner_id`) REFERENCES `sylius_taxon` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_taxon_image`
--

LOCK TABLES `sylius_taxon_image` WRITE;
/*!40000 ALTER TABLE `sylius_taxon_image` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_taxon_image` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_taxon_translation`
--

DROP TABLE IF EXISTS `sylius_taxon_translation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_taxon_translation` (
  `id` int NOT NULL AUTO_INCREMENT,
  `translatable_id` int NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `slug` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` longtext COLLATE utf8mb4_unicode_ci,
  `locale` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `slug_uidx` (`locale`,`slug`),
  UNIQUE KEY `sylius_taxon_translation_uniq_trans` (`translatable_id`,`locale`),
  KEY `IDX_1487DFCF2C2AC5D3` (`translatable_id`),
  CONSTRAINT `FK_1487DFCF2C2AC5D3` FOREIGN KEY (`translatable_id`) REFERENCES `sylius_taxon` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=159 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_taxon_translation`
--

LOCK TABLES `sylius_taxon_translation` WRITE;
/*!40000 ALTER TABLE `sylius_taxon_translation` DISABLE KEYS */;
INSERT INTO `sylius_taxon_translation` VALUES (89,12,'Kategorie','kategorie','Quaerat ut accusantium tempore repellendus repellat labore consequatur. Quis ipsa tenetur reiciendis est veritatis. Harum non facilis consequuntur vel praesentium. Laboriosam explicabo cum et doloribus ut et vel corrupti.','pl_PL'),(90,13,'Części do ciągników','czesci-do-ciagnikow','Części zamienne do ciągników MTZ, Ursus, T-25, Zetor, Pronar i maszyn zachodnich: silnik, układ napędowy, hydraulika i kabina.','pl_PL'),(91,14,'MTZ / Belarus','czesci-do-ciagnikow/mtz-belarus',NULL,'pl_PL'),(92,15,'Ursus C-330 / C-360','czesci-do-ciagnikow/ursus-c-330-c-360',NULL,'pl_PL'),(93,16,'Ursus MF 3P / 4P','czesci-do-ciagnikow/ursus-mf-3p-4p',NULL,'pl_PL'),(94,17,'T-25 / Władimirec','czesci-do-ciagnikow/t-25-wladimirec',NULL,'pl_PL'),(95,18,'Zetor','czesci-do-ciagnikow/zetor',NULL,'pl_PL'),(96,19,'Pronar','czesci-do-ciagnikow/pronar',NULL,'pl_PL'),(97,20,'Ciągniki zachodnie','czesci-do-ciagnikow/ciagniki-zachodnie',NULL,'pl_PL'),(98,21,'Siedzenia i kabiny','czesci-do-ciagnikow/siedzenia-i-kabiny',NULL,'pl_PL'),(99,22,'Części do maszyn rolniczych','czesci-do-maszyn','Części do pras, kosiarek, pługów, siewników, rozrzutników, opryskiwaczy, ładowaczy i kombajnów.','pl_PL'),(100,23,'Prasy i owijarki','czesci-do-maszyn/prasy-i-owijarki',NULL,'pl_PL'),(101,24,'Kosiarki','czesci-do-maszyn/kosiarki',NULL,'pl_PL'),(102,25,'Pługi','czesci-do-maszyn/plugi',NULL,'pl_PL'),(103,26,'Siewniki','czesci-do-maszyn/siewniki',NULL,'pl_PL'),(104,27,'Rozrzutniki i rozsiewacze','czesci-do-maszyn/rozrzutniki-i-rozsiewacze',NULL,'pl_PL'),(105,28,'Opryskiwacze','czesci-do-maszyn/opryskiwacze',NULL,'pl_PL'),(106,29,'Glebogryzarki i brony','czesci-do-maszyn/glebogryzarki-i-brony',NULL,'pl_PL'),(107,30,'Ładowacze czołowe','czesci-do-maszyn/ladowacze-czolowe',NULL,'pl_PL'),(108,31,'Kombajny','czesci-do-maszyn/kombajny',NULL,'pl_PL'),(109,32,'Hydraulika siłowa','hydraulika','Węże, siłowniki, pompy, rozdzielacze i szybkozłącza do ciągników i maszyn rolniczych.','pl_PL'),(110,33,'Węże hydrauliczne','hydraulika/weze-hydrauliczne',NULL,'pl_PL'),(111,34,'Siłowniki','hydraulika/silowniki',NULL,'pl_PL'),(112,35,'Pompy hydrauliczne','hydraulika/pompy-hydrauliczne',NULL,'pl_PL'),(113,36,'Rozdzielacze i zawory','hydraulika/rozdzielacze-i-zawory',NULL,'pl_PL'),(114,37,'Szybkozłącza i złączki','hydraulika/szybkozlacza-i-zlaczki',NULL,'pl_PL'),(115,38,'Napęd i łożyska','naped-i-lozyska','Wały przegubowe, łożyska, paski klinowe, koła pasowe i łańcuchy.','pl_PL'),(116,39,'Wały przegubowe','naped-i-lozyska/waly-przegubowe',NULL,'pl_PL'),(117,40,'Łożyska','naped-i-lozyska/lozyska',NULL,'pl_PL'),(118,41,'Paski klinowe','naped-i-lozyska/paski-klinowe',NULL,'pl_PL'),(119,42,'Koła pasowe','naped-i-lozyska/kola-pasowe',NULL,'pl_PL'),(120,43,'Łańcuchy i linki','naped-i-lozyska/lancuchy-i-linki',NULL,'pl_PL'),(121,44,'Uszczelnienia i złączne','uszczelnienia','Oringi, simmeringi, segery, wpusty oraz śruby i nakrętki.','pl_PL'),(122,45,'Oringi','uszczelnienia/oringi',NULL,'pl_PL'),(123,46,'Simmeringi','uszczelnienia/simmeringi',NULL,'pl_PL'),(124,47,'Segery i wpusty','uszczelnienia/segery-i-wpusty',NULL,'pl_PL'),(125,48,'Śruby i nakrętki','uszczelnienia/sruby-i-nakretki',NULL,'pl_PL'),(126,49,'Elektryka i oświetlenie','elektryka','Akumulatory, oświetlenie robocze, rozruszniki, alternatory, przewody i wtyczki.','pl_PL'),(127,50,'Akumulatory','elektryka/akumulatory',NULL,'pl_PL'),(128,51,'Oświetlenie','elektryka/oswietlenie',NULL,'pl_PL'),(129,52,'Rozruszniki i alternatory','elektryka/rozruszniki-i-alternatory',NULL,'pl_PL'),(130,53,'Przewody i wtyczki','elektryka/przewody-i-wtyczki',NULL,'pl_PL'),(131,54,'Filtry','filtry','Filtry oleju, paliwa, powietrza i hydrauliczne na okresowy przegląd maszyn.','pl_PL'),(132,55,'Filtry oleju','filtry/filtry-oleju',NULL,'pl_PL'),(133,56,'Filtry paliwa','filtry/filtry-paliwa',NULL,'pl_PL'),(134,57,'Filtry powietrza','filtry/filtry-powietrza',NULL,'pl_PL'),(135,58,'Filtry hydrauliczne','filtry/filtry-hydrauliczne',NULL,'pl_PL'),(136,59,'Oleje, smary i chemia','oleje-smary-chemia','Oleje silnikowe i przekładniowe, smary, chemia warsztatowa oraz farby.','pl_PL'),(137,60,'Oleje silnikowe','oleje-smary-chemia/oleje-silnikowe',NULL,'pl_PL'),(138,61,'Oleje hydrauliczne i przekładniowe','oleje-smary-chemia/oleje-hydrauliczne-i-przekladniowe',NULL,'pl_PL'),(139,62,'Smary','oleje-smary-chemia/smary',NULL,'pl_PL'),(140,63,'Chemia warsztatowa','oleje-smary-chemia/chemia-warsztatowa',NULL,'pl_PL'),(141,64,'Farby i lakiery','oleje-smary-chemia/farby-i-lakiery',NULL,'pl_PL'),(142,65,'Opony i koła','opony-i-kola','Opony, dętki i felgi do ciągników, przyczep i maszyn.','pl_PL'),(143,66,'Opony','opony-i-kola/opony',NULL,'pl_PL'),(144,67,'Dętki','opony-i-kola/detki',NULL,'pl_PL'),(145,68,'Felgi','opony-i-kola/felgi',NULL,'pl_PL'),(146,69,'Narzędzia i warsztat','narzedzia','Elektronarzędzia, narzędzia ręczne, spawalnictwo i pneumatyka do warsztatu.','pl_PL'),(147,70,'Elektronarzędzia','narzedzia/elektronarzedzia',NULL,'pl_PL'),(148,71,'Narzędzia ręczne','narzedzia/narzedzia-reczne',NULL,'pl_PL'),(149,72,'Spawalnictwo','narzedzia/spawalnictwo',NULL,'pl_PL'),(150,73,'Pneumatyka','narzedzia/pneumatyka',NULL,'pl_PL'),(151,74,'Ogród i las','ogrod-i-las','Pilarki i części, kosy, podkaszarki oraz maszyny ogrodnicze.','pl_PL'),(152,75,'Pilarki i części','ogrod-i-las/pilarki-i-czesci',NULL,'pl_PL'),(153,76,'Kosy i podkaszarki','ogrod-i-las/kosy-i-podkaszarki',NULL,'pl_PL'),(154,77,'Maszyny ogrodnicze','ogrod-i-las/maszyny-ogrodnicze',NULL,'pl_PL'),(155,78,'Odzież robocza i BHP','odziez-i-bhp','Odzież robocza, obuwie, rękawice i akcesoria BHP.','pl_PL'),(156,79,'Odzież robocza','odziez-i-bhp/odziez-robocza',NULL,'pl_PL'),(157,80,'Obuwie','odziez-i-bhp/obuwie',NULL,'pl_PL'),(158,81,'Rękawice i akcesoria','odziez-i-bhp/rekawice-i-akcesoria',NULL,'pl_PL');
/*!40000 ALTER TABLE `sylius_taxon_translation` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_user_oauth`
--

DROP TABLE IF EXISTS `sylius_user_oauth`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_user_oauth` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int DEFAULT NULL,
  `provider` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `identifier` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `access_token` text COLLATE utf8mb4_unicode_ci,
  `refresh_token` text COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`id`),
  UNIQUE KEY `user_provider` (`user_id`,`provider`),
  KEY `IDX_C3471B78A76ED395` (`user_id`),
  CONSTRAINT `FK_C3471B78A76ED395` FOREIGN KEY (`user_id`) REFERENCES `sylius_shop_user` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_user_oauth`
--

LOCK TABLES `sylius_user_oauth` WRITE;
/*!40000 ALTER TABLE `sylius_user_oauth` DISABLE KEYS */;
/*!40000 ALTER TABLE `sylius_user_oauth` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_zone`
--

DROP TABLE IF EXISTS `sylius_zone`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_zone` (
  `id` int NOT NULL AUTO_INCREMENT,
  `code` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `type` varchar(8) COLLATE utf8mb4_unicode_ci NOT NULL,
  `scope` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `priority` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_7BE2258E77153098` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_zone`
--

LOCK TABLES `sylius_zone` WRITE;
/*!40000 ALTER TABLE `sylius_zone` DISABLE KEYS */;
INSERT INTO `sylius_zone` VALUES (4,'PL','Polska','country','all',0);
/*!40000 ALTER TABLE `sylius_zone` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sylius_zone_member`
--

DROP TABLE IF EXISTS `sylius_zone_member`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sylius_zone_member` (
  `id` int NOT NULL AUTO_INCREMENT,
  `belongs_to` int DEFAULT NULL,
  `code` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UNIQ_E8B5ABF34B0E929B77153098` (`belongs_to`,`code`),
  KEY `IDX_E8B5ABF34B0E929B` (`belongs_to`),
  CONSTRAINT `FK_E8B5ABF34B0E929B` FOREIGN KEY (`belongs_to`) REFERENCES `sylius_zone` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=27 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sylius_zone_member`
--

LOCK TABLES `sylius_zone_member` WRITE;
/*!40000 ALTER TABLE `sylius_zone_member` DISABLE KEYS */;
INSERT INTO `sylius_zone_member` VALUES (26,4,'PL');
/*!40000 ALTER TABLE `sylius_zone_member` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping routines for database 'sylius_dev'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed
