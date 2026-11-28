FROM php:8.2-apache

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        libfreetype6-dev \
        libicu-dev \
        libjpeg62-turbo-dev \
        libonig-dev \
        libpng-dev \
        libwebp-dev \
        libzip-dev \
        libcurl4-openssl-dev \
        unzip \
        curl \
    && docker-php-ext-configure gd \
        --with-freetype \
        --with-jpeg \
        --with-webp \
    && docker-php-ext-install -j$(nproc) \
        bcmath \
        curl \
        gd \
        intl \
        mbstring \
        mysqli \
        opcache \
        pdo_mysql \
        zip \
    && pecl install redis \
    && docker-php-ext-enable redis \
    && rm -rf /var/lib/apt/lists/* \
    && a2enmod rewrite headers expires ssl

ENV APACHE_DOCUMENT_ROOT=/var/www/html/public

RUN sed -ri -e 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' \
        /etc/apache2/sites-available/*.conf \
        /etc/apache2/apache2.conf

COPY docker/apache/shopxo.conf /etc/apache2/conf-available/shopxo.conf
RUN a2enconf shopxo \
    && sed -i '/^Listen 80$/d' /etc/apache2/ports.conf \
    && a2dissite 000-default

WORKDIR /var/www/html

COPY . /var/www/html

RUN cp public/htaccess-apache public/.htaccess \
    && chown -R www-data:www-data runtime public \
    && find . -type d -exec chmod 755 {} + \
    && find . -type f -exec chmod 644 {} + \
    && chown -R www-data:www-data \
        app/install/config \
        app/index/route \
        app/index/view \
        app/plugins \
        config \
        extend/payment \
    && chmod -R ug+rwX \
        app/install/config \
        app/index/route \
        app/index/view \
        app/plugins \
        config \
        extend/payment

EXPOSE 443

