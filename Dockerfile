FROM ubuntu:22.04

# Evitar diálogos interactivos durante la instalación
ENV DEBIAN_FRONTEND=noninteractive

# 1. Instalar OpenSSH Server, Curl, Wget y herramientas básicas de administración
RUN apt-get update && apt-get install -y \
    openssh-server \
    curl \
    wget \
    sudo \
    net-tools \
    iputils-ping \
    nano \
    && rm -rf /var/lib/apt/lists/*

# 2. Configurar SSH para permitir inicio de sesión como ROOT con contraseña
RUN mkdir /var/run/sshd
# CAMBIA "MiContrasenaSegura123" POR LA CONTRASEÑA QUE TÚ QUIERAS
RUN echo 'root:root' | chpasswd
RUN sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin yes/' /etc/ssh/sshd_config
RUN sed -i 's/#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config
RUN sed -i 's/KbdInteractiveAuthentication no/KbdInteractiveAuthentication yes/' /etc/ssh/sshd_config

# 3. Descargar e instalar Bore (cliente de túnel TCP)
RUN wget https://github.com/ekzhang/bore/releases/download/v0.5.0/bore-v0.5.0-x86_64-unknown-linux-musl.tar.gz \
    && tar -xvzf bore-v0.5.0-x86_64-unknown-linux-musl.tar.gz \
    && mv bore /usr/local/bin/ \
    && rm bore-v0.5.0-x86_64-unknown-linux-musl.tar.gz

EXPOSE 22

# 4. Iniciar el servicio SSH y conectar el puerto 22 a bore.pub
CMD /usr/sbin/sshd -D & sleep 2 && bore local 22 --to bore.pub --port 19367
