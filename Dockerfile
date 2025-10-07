FROM php:8.1-apache-bullseye

# Install system packages required for common PHP extensions and tools
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y \
    git \
    unzip \
    libzip-dev \
    libxml2-dev \
    libpng-dev \
    libjpeg-dev \
    libfreetype6-dev \
    libonig-dev \
    libicu-dev \
    libssl-dev \
    libcurl4-openssl-dev \
    libc-client2007e-dev \
    libkrb5-dev \
    libldap2-dev \
    && rm -rf /var/lib/apt/lists/*

# Install PHP extensions
RUN docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j$(nproc) gd mbstring pdo_mysql zip xml intl curl

# IMAP requires c-client; configure and enable imap if available
RUN apt-get update && apt-get install -y libc-client2007e-dev libkrb5-dev && \
    docker-php-ext-configure imap --with-kerberos --with-imap-ssl && \
    docker-php-ext-install imap || true

# Enable mysqli (pdo_mysql already enabled by pdo_mysql)
RUN docker-php-ext-install mysqli

# Enable Apache rewrite
RUN a2enmod rewrite

# Install Composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# Copy custom PHP configuration
COPY php.ini /usr/local/etc/php/conf.d/custom.ini

# Set working dir
WORKDIR /var/www/html

# Set recommended permissions
RUN chown -R www-data:www-data /var/www/html

EXPOSE 80
