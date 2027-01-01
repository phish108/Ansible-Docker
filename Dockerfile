FROM python:3.15-trixie

# Starting from Ansible Version > 7.1, this will use the dashed number to indicate the image build.
ARG VERSION_TAG=15.1.0-3

LABEL maintainer="phish108 <cpglahn@gmail.com>"

LABEL version=$VERSION_TAG
LABEL org.opencontainers.image.source=https://github.com/phish108/Ansible-Docker

USER root

COPY requirements.txt /tmp/requirements.txt
COPY deb-backports.sources /etc/apt/sources.list.d/deb-backports.sources

# This command installs some system dependencies of ansible
# then all requirements and finally removes the package tools and 
# build instructions altogether. 
# This means that pip and apt are not ovailable in this container AFTER 
# this command.
RUN apt-get update && \
    DEBIAN_FRONTEND=noninteractive \
    apt-get install -y --no-install-recommends \
      openssh-client/trixie-backports \
      less \
      libffi-dev \
    && \
    apt-get clean && \
	apt-get autoremove -y && \
    rm -rf /var/lib/apt/lists/* \
    && \
    mkdir -p /ansible /etc/ansible /tmp/ssh/ && \
    pip --no-cache-dir install -r /tmp/requirements.txt --break-system-packages && \
    rm -f /tmp/requirements.txt && \
    pip uninstall -y pip && \
	apt-get -s -y --allow-remove-essential remove apt debian-archive-keyring libapt-pkg7.0 libseccomp2

COPY docker-entrypoint.sh /usr/local/bin/
COPY ansible.cfg /etc/ansible/ansible.cfg

RUN useradd -m -d /ansible ansible && \
    chown ansible /ansible && \
    chmod 755 /usr/local/bin/docker-entrypoint.sh 

WORKDIR /ansible

USER ansible

ENTRYPOINT ["docker-entrypoint.sh"]

# CMD ["bash"]
