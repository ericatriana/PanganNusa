FROM node:22-bookworm-slim AS assets
WORKDIR /src
COPY webapp/package.json ./
RUN npm install --no-audit --no-fund
COPY webapp/ ./
RUN npm run build

FROM php:8.3-apache-bookworm
RUN apt-get update && apt-get install -y --no-install-recommends git unzip libzip-dev libonig-dev libxml2-dev libcurl4-openssl-dev && docker-php-ext-install mbstring dom xml curl zip && a2enmod rewrite && rm -rf /var/lib/apt/lists/*
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer
ENV APACHE_DOCUMENT_ROOT=/var/www/html/public
RUN sed -ri 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/sites-available/*.conf /etc/apache2/apache2.conf /etc/apache2/conf-available/*.conf && printf '<Directory /var/www/html/public>\nAllowOverride All\nRequire all granted\n</Directory>\n' > /etc/apache2/conf-available/pangan.conf && a2enconf pangan
WORKDIR /var/www/html
COPY webapp/ ./
RUN mkdir -p storage/framework/cache/data storage/framework/sessions storage/framework/views storage/logs bootstrap/cache && composer install --no-dev --no-interaction --prefer-dist --optimize-autoloader && chown -R www-data:www-data storage bootstrap/cache
COPY --from=assets /src/public/build ./public/build
RUN printf 'max_execution_time=200\n' > /usr/local/etc/php/conf.d/pangan.ini
EXPOSE 80
