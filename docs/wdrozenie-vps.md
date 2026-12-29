# Uruchomienie na VPS

Baza jest w `database/agrosello.sql`, zdjęcia i schematy w `public/media`. To dane pokazowe.

## Wymagania

- PHP 8.4 (FPM i CLI) z rozszerzeniami: `intl gd exif fileinfo pdo_mysql mbstring xml curl zip sodium bcmath opcache`
- MySQL 8.4, Composer 2, Node 22, nginx

## 1. Kod

```bash
git clone https://github.com/Kkiomen/agro.git /var/www/agro
cd /var/www/agro
```

## 2. Ustawienia serwera

Te dwa pliki tworzysz tylko na serwerze, git je pomija.

`.env.local`:

```
APP_ENV=prod
APP_DEBUG=0
```

`.env.prod.local` (musi być ten plik, bo `.env.prod` nadpisuje `APP_SECRET` z `.env.local`):

```
APP_SECRET=<wynik: openssl rand -hex 32>
DATABASE_URL="mysql://agro:<haslo>@127.0.0.1:3306/agro?serverVersion=8.4&charset=utf8mb4"
DEFAULT_URI=https://<domena>
JWT_PASSPHRASE=<wynik: openssl rand -hex 32>
SYLIUS_PAYMENT_ENCRYPTION_KEY_PATH=%kernel.project_dir%/config/encryption/prod.key
MAILER_DSN=null://null
```

`MAILER_DSN=null://null` oznacza, że sklep nie wysyła maili. Wpisz swój serwer SMTP, gdy mają wychodzić.

## 3. Baza danych

```sql
CREATE DATABASE agro CHARACTER SET utf8mb4;
CREATE USER 'agro'@'localhost' IDENTIFIED BY '<haslo>';
GRANT ALL ON agro.* TO 'agro'@'localhost';
```

```bash
mysql --default-character-set=utf8mb4 -u agro -p agro < database/agrosello.sql
```

Import kasuje i tworzy tabele od nowa. Nie powtarzaj go, gdy w sklepie są już prawdziwe zamówienia.

## 4. Instalacja

Kolejność ma znaczenie: `npm ci` korzysta z katalogu `vendor`.

Limit pamięci PHP w wierszu poleceń musi wynosić co najmniej 1 GB, przy 128 MB `composer install` kończy się błędem. Sprawdzenie: `php -r 'echo ini_get("memory_limit");'` (`-1` oznacza brak limitu). Zmiana: `memory_limit` w `/etc/php/8.4/cli/php.ini`.

```bash
composer install --no-dev --optimize-autoloader
npm ci
npm run build:prod
php bin/console lexik:jwt:generate-keypair --skip-if-exists
php bin/console sylius:payment:generate-key
php bin/console doctrine:migrations:migrate --no-interaction
php bin/console cache:clear
chown -R www-data:www-data var public/media
```

## 5. nginx

```nginx
server {
    listen 80;
    server_name <domena>;
    root /var/www/agro/public;
    client_max_body_size 20m;

    location / { try_files $uri /index.php$is_args$args; }

    location ~ ^/index\.php(/|$) {
        fastcgi_pass unix:/run/php/php8.4-fpm.sock;
        fastcgi_split_path_info ^(.+\.php)(/.*)$;
        include fastcgi_params;
        fastcgi_param SCRIPT_FILENAME $realpath_root$fastcgi_script_name;
        fastcgi_param DOCUMENT_ROOT $realpath_root;
        internal;
    }

    location ~ \.php$ { return 404; }
}
```

Certyfikat HTTPS: `certbot --nginx -d <domena>`.

## 6. Zanim sklep będzie dostępny z internetu

- **Zmień hasło administratora.** W bazie jest konto `sylius` z hasłem `sylius`, a to repozytorium może zobaczyć każdy, kto ma do niego dostęp. Panel: `/admin`, potem Konfiguracja, Administratorzy.
- Usuń konto klienta `warsztat@agrosello.test` albo zmień mu hasło (jest w `docs/konta-testowe.md`).
- W kanale sprzedaży zmień adres sklepu z `localhost` na swoją domenę i uzupełnij dane firmy.
