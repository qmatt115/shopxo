FROM phpmyadmin:5.2-apache

RUN a2enmod ssl \
    && sed -i '/^Listen 80$/d' /etc/apache2/ports.conf \
    && a2dissite 000-default

COPY docker/phpmyadmin/ssl.conf /etc/apache2/sites-available/phpmyadmin-ssl.conf

RUN a2ensite phpmyadmin-ssl

EXPOSE 443
