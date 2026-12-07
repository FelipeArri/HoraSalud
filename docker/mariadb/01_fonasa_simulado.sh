#!/bin/bash
# HoraSalud · Se ejecuta UNA sola vez, cuando el volumen de MariaDB está vacío.
# MariaDB ya creó horasalud_db y el usuario de la app (variables MARIADB_* del docker-compose).
# Aquí se agrega la base del FONASA simulado (sistema externo) y los permisos para las pruebas.
# Equivale a la parte de 01_crear_base_y_usuario.sql que se ejecutaba en phpMyAdmin.
#
# Se usa el cliente "mariadb" directamente (y no la función interna docker_process_sql) porque,
# si el archivo tiene permiso de ejecución (por ejemplo al montarlo desde Windows), MariaDB lo
# ejecuta aparte y esa función no existe: el script fallaba sin crear fonasa_simulado.
set -e

mariadb --protocol=socket -uroot -p"${MARIADB_ROOT_PASSWORD}" <<EOSQL
CREATE DATABASE IF NOT EXISTS \`${FONASA_DB_NAME}\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
GRANT ALL PRIVILEGES ON \`${FONASA_DB_NAME}\`.* TO '${MARIADB_USER}'@'%';
GRANT ALL PRIVILEGES ON \`test_${MARIADB_DATABASE}\`.* TO '${MARIADB_USER}'@'%';
GRANT ALL PRIVILEGES ON \`test_${FONASA_DB_NAME}\`.* TO '${MARIADB_USER}'@'%';
FLUSH PRIVILEGES;
EOSQL

echo "HoraSalud: base ${FONASA_DB_NAME} creada y permisos asignados a ${MARIADB_USER}"
