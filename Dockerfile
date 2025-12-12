FROM ubuntu:latest

# Evite les questions interactives
ENV DEBIAN_FRONTEND=noninteractive

# Mise à jour + installation SSH
RUN apt update && \
    apt install -y openssh-server && \
    mkdir /var/run/sshd

# Option 1 : authentification par mot de passe
RUN echo "root:root" | chpasswd
RUN sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin yes/' /etc/ssh/sshd_config
RUN sed -i 's/#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config

# Fix pour éviter "PAM failure"
RUN sed -i 's@session    required     pam_loginuid.so@session optional pam_loginuid.so@g' /etc/pam.d/sshd

# Expose port SSH
EXPOSE 22

# Lancer SSH automatiquement
CMD ["/usr/sbin/sshd", "-D"]