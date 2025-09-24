# Use the official PHP image with Apache
FROM php:8.2-apache

# Copy application source
COPY index.php /var/www/html/

# Ensure Apache user owns the files
RUN chown -R www-data:www-data /var/www/html

# Expose HTTP port
EXPOSE 80

# Start Apache in the foreground (image provides this script)
CMD ["apache2-foreground"]
