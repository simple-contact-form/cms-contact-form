# Use the official PHP 8.3 FPM image
FROM php:8.5-fpm

# Set working directory
WORKDIR /var/www/html

# Install system dependencies
RUN apt-get update && apt-get install -y \
    git \
    curl \
    unzip \
    zip \
    libpng-dev \
    libonig-dev \
    libxml2-dev \
    libzip-dev \
    libpq-dev \
    && docker-php-ext-install \
        pdo_mysql \
        mbstring \
        exif \
        pcntl \
        bcmath \
        gd \
        zip \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Install Composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# Copy Composer files first (better Docker cache)
COPY composer.json composer.lock ./

# Install PHP dependencies (production)
RUN composer install \
    --no-dev \
    --no-interaction \
    --prefer-dist \
    --optimize-autoloader \
    --no-scripts

# Copy application source
COPY . .

# Remove any cached Laravel bootstrap files
RUN rm -f bootstrap/cache/*.php

# Create .env if it doesn't exist
RUN cp .env.example .env

# Set permissions
RUN chown -R www-data:www-data /var/www/html \
    && chmod -R 775 storage bootstrap/cache

# Switch to www-data user
USER www-data

# Generate application key
RUN php artisan key:generate

# cache yg dibuat hanya berisi provider dari package yg benar2 terinstall di image
RUN php artisan package:discover --ansi

# Expose PHP-FPM port
EXPOSE 2000

# Start PHP-FPM
CMD ["php-fpm"]