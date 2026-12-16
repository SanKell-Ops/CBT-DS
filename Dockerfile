
FROM php:8.2-apache

LABEL maintainer="GarudaCBT Community"
LABEL description="Garuda CBT Application"

# Install system dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    libicu-dev \
    libfreetype6-dev \
    libjpeg62-turbo-dev \
    libpng-dev \
    libzip-dev \
    libxml2-dev \
    libonig-dev \
    pkg-config \
    zip \
    unzip \
    curl \
    mariadb-client \
    && rm -rf /var/lib/apt/lists/*

# Configure GD
RUN docker-php-ext-configure gd \
    --with-freetype \
    --with-jpeg

# Install PHP extensions
RUN docker-php-ext-install -j$(nproc) \
    mysqli \
    pdo_mysql \
    gd \
    zip \
    opcache \
    fileinfo \
    calendar \
    bcmath \
    intl

# Enable Apache modules
RUN a2enmod rewrite headers

# Apache configuration
COPY docker/apache/000-default.conf /etc/apache2/sites-available/000-default.conf

# PHP configuration
COPY docker/php/php.ini $PHP_INI_DIR/conf.d/custom.ini

WORKDIR /var/www/html

# Copy application
COPY . /var/www/html/

# Entrypoint
COPY docker/entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

# Create application directories
RUN mkdir -p \
    /var/www/html/uploads \
    /var/www/html/backups \
    /var/www/html/application/cache \
    /var/www/html/application/logs \
    && chown -R www-data:www-data \
    /var/www/html/uploads \
    /var/www/html/backups \
    /var/www/html/application/cache \
    /var/www/html/application/logs \
    && chmod -R 775 \
    /var/www/html/uploads \
    /var/www/html/backups \
    /var/www/html/application/cache \
    /var/www/html/application/logs

EXPOSE 80

ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]

CMD ["apache2-foreground"]
