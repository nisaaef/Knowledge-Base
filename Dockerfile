FROM node:22 AS assets
WORKDIR /app
COPY . .
RUN npm install && npm run build

FROM php:8.4-cli
RUN apt-get update && apt-get install -y git unzip libzip-dev && docker-php-ext-install pdo_mysql zip
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer
WORKDIR /var/www/html
COPY . .
COPY --from=assets /app/public/build ./public/build
RUN composer install --no-dev --optimize-autoloader
CMD php artisan migrate --force && php artisan serve --host=0.0.0.0 --port=${PORT:-10000}