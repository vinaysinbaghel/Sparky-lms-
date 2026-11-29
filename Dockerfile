FROM php:8.3-fpm-alpine

# Install system dependencies & build tools
RUN apk add --no-cache \
    bash \
    curl \
    git \
    libpng-dev \
    libjpeg-turbo-dev \
    freetype-dev \
    libzip-dev \
    icu-dev \
    libxml2-dev \
    oniguruma-dev \
    linux-headers \
    $PHPIZE_DEPS

# Configure and install PHP extensions required by Chamilo / Sparky LMS
RUN docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j$(nproc) \
        pdo_mysql \
        mysqli \
        gd \
        intl \
        zip \
        opcache \
        mbstring \
        xml \
        fileinfo \
        bcmath \
        soap

# Install Redis PHP extension
RUN pecl install redis \
    && docker-php-ext-enable redis

# Install Composer from official multi-stage image
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# Set working directory
WORKDIR /var/www/sparky-lms

# Configure PHP settings for production
RUN { \
        echo 'upload_max_filesize = 512M'; \
        echo 'post_max_size = 512M'; \
        echo 'memory_limit = 512M'; \
        echo 'max_execution_time = 300'; \
        echo 'max_input_time = 300'; \
        echo 'display_errors = Off'; \
        echo 'display_startup_errors = Off'; \
        echo 'log_errors = On'; \
        echo 'expose_php = Off'; \
        echo 'session.use_strict_mode = 1'; \
        echo 'session.cookie_httponly = 1'; \
        echo 'session.use_only_cookies = 1'; \
    } > /usr/local/etc/php/conf.d/sparky-production.ini

# Copy composer definitions and install dependencies
ENV GIT_TERMINAL_PROMPT=0
COPY composer.json composer.lock ./
RUN composer install \
    --no-dev \
    --no-scripts \
    --no-autoloader \
    --prefer-dist \
    --no-interaction \
    --no-progress

# Copy application source code
COPY . .

# Generate optimized classmap autoloader now that source files are present
RUN composer dump-autoload --optimize --no-scripts \
    && mkdir -p /var/www/sparky-lms/web/css /var/www/sparky-lms/web/assets \
    && cp -rn /var/www/sparky-lms/app/Resources/public/css/* /var/www/sparky-lms/web/css/ 2>/dev/null || true \
    && cp -rn /var/www/sparky-lms/app/Resources/public/assets/* /var/www/sparky-lms/web/assets/ 2>/dev/null || true \
    && mkdir -p /var/www/sparky-lms/web/css/themes/chamilo/images/et \
    && cp -rn /var/www/sparky-lms/assets/*.svg /var/www/sparky-lms/web/css/themes/chamilo/images/et/ 2>/dev/null || true \
    && cp -f /var/www/sparky-lms/app/Resources/public/css/themes/chamilo/images/header-logo.svg /var/www/sparky-lms/web/css/themes/chamilo/images/et/et-logo.svg 2>/dev/null || true

# Copy entrypoint script and configure runtime permissions
# Source code remains strictly read-only to PHP-FPM (owned by root:root)
# Only designated runtime directories (cache, logs, upload, courses) are writable by www-data
COPY docker/entrypoint.sh /usr/local/bin/entrypoint.sh
RUN sed -i 's/\r$//' /usr/local/bin/entrypoint.sh \
    && chmod +x /usr/local/bin/entrypoint.sh \
    && chown -R root:root /var/www/sparky-lms \
    && chmod -R 644 /var/www/sparky-lms \
    && chmod -R a+X /var/www/sparky-lms \
    && chmod 755 /usr/local/bin/entrypoint.sh \
    && mkdir -p /var/www/sparky-lms/app/cache /var/www/sparky-lms/app/logs /var/www/sparky-lms/app/upload /var/www/sparky-lms/app/courses \
    && chown -R www-data:www-data /var/www/sparky-lms/app/cache /var/www/sparky-lms/app/logs /var/www/sparky-lms/app/upload /var/www/sparky-lms/app/courses \
    && chmod -R 775 /var/www/sparky-lms/app/cache /var/www/sparky-lms/app/logs /var/www/sparky-lms/app/upload /var/www/sparky-lms/app/courses

# Expose PHP-FPM port
EXPOSE 9000

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["php-fpm"]
