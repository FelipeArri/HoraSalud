# HoraSalud · Imagen de la aplicación (Django + Waitress)
# Receta para armar un "computador mínimo" que ya trae Python 3.11 y todas las
# dependencias instaladas. Así el servidor de AWS no necesita instalar nada a mano.

# 1. Base: Linux liviano con Python 3.11 (la misma versión del proyecto)
FROM python:3.11-slim

# No crear archivos .pyc y mostrar los mensajes de Python al instante en los logs
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

# 2. Librerías del sistema que necesita mysqlclient para conectarse a MariaDB
RUN apt-get update \
    && apt-get install -y --no-install-recommends gcc pkg-config default-libmysqlclient-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# 3. Primero solo requirements.txt: si no cambia, Docker reutiliza esta capa y no reinstala todo
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# 4. El código del proyecto (lo que excluye .dockerignore no se copia: .env, venv, etc.)
COPY . .

# 5. Seguridad: la app no corre como administrador (root) del contenedor
RUN useradd --create-home horasalud && chown -R horasalud /app
USER horasalud

EXPOSE 8000

# 6. Arranca en modo producción. Escucha en 0.0.0.0 para que Caddy (otro contenedor) llegue.
CMD ["python", "servidor.py", "--host", "0.0.0.0", "--puerto", "8000"]
