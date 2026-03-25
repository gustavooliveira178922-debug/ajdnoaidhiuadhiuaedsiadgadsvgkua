FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
ENV DISPLAY=:1
ENV VNC_PORT=5901
ENV NOVNC_PORT=6080

# Instala tudo necessário + supervisor (mantém processos vivos)
RUN apt-get update && apt-get install -y \
    xfce4 xfce4-goodies \
    tightvncserver \
    novnc websockify \
    supervisor \
    dbus-x11 \
    sudo \
    wget curl nano \
    && apt-get clean

# Define senha do root
RUN echo "root:root" | chpasswd

# Cria usuário normal (opcional)
RUN useradd -m user && echo "user:user" | chpasswd && adduser user sudo

# Configuração do VNC (como root)
RUN mkdir -p /root/.vnc && \
    echo "123456" | vncpasswd -f > /root/.vnc/passwd && \
    chmod 600 /root/.vnc/passwd

# Script de inicialização do VNC
RUN echo '#!/bin/bash\n\
xrdb $HOME/.Xresources\n\
startxfce4 &\n\
' > /root/.vnc/xstartup && chmod +x /root/.vnc/xstartup

# Config supervisor (mantém tudo rodando)
RUN mkdir -p /etc/supervisor/conf.d

RUN echo "[supervisord]\n\
nodaemon=true\n\
\n\
[program:vnc]\n\
command=vncserver :1 -geometry 1280x720 -depth 24\n\
autorestart=true\n\
\n\
[program:novnc]\n\
command=websockify --web=/usr/share/novnc/ 6080 localhost:5901\n\
autorestart=true\n\
" > /etc/supervisor/conf.d/supervisord.conf

EXPOSE 6080

CMD ["/usr/bin/supervisord"]
