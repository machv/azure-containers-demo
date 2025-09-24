# Use the official PHP image with Apache
FROM php:8.2-apache

# Copy application source
COPY index.php /var/www/html/
COPY api /var/www/html/api/
COPY data /var/www/html/data/

# Ensure Apache user owns the files
RUN chown -R www-data:www-data /var/www/html

# Expose HTTP port
#EXPOSE 80

ARG ARG_APACHE_LISTEN_PORT=8000
ENV APACHE_LISTEN_PORT=${ARG_APACHE_LISTEN_PORT}
RUN sed -s -i -e "s/80/${APACHE_LISTEN_PORT}/" /etc/apache2/ports.conf /etc/apache2/sites-available/*.conf
USER www-data
EXPOSE ${APACHE_LISTEN_PORT}

# Start Apache in the foreground (image provides this script)
CMD ["apache2-foreground"]
