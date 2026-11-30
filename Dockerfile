FROM nvidia/cuda:13.0.3-cudnn-devel-ubuntu24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN sed -i -E 's#https?://(archive|security)\.ubuntu\.com/ubuntu/?#https://mirrors.edge.kernel.org/ubuntu/#g' /etc/apt/sources.list.d/ubuntu.sources \
    && echo 'Acquire::Retries "5";' > /etc/apt/apt.conf.d/80-retries \
    && apt-get update && apt-get install -y --no-install-recommends --fix-missing \
        openssh-server git vim ca-certificates curl python3 python3-pip python3-venv \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /var/run/sshd /root/.ssh \
    && chmod 700 /root/.ssh \
    && sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin prohibit-password/' /etc/ssh/sshd_config \
    && sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication no/' /etc/ssh/sshd_config

WORKDIR /workspace

EXPOSE 22

# RunPod injects the PUBLIC_KEY env var; add it to authorized_keys, then start sshd.
# Env vars are exported to /etc/rp_environment so SSH sessions see them.
CMD ["bash", "-c", "\
if [ -n \"$PUBLIC_KEY\" ]; then echo \"$PUBLIC_KEY\" >> /root/.ssh/authorized_keys && chmod 600 /root/.ssh/authorized_keys; fi; \
printenv | grep -E '^[A-Z_]+=' | sed 's/^\\(.*\\)=\\(.*\\)$/export \\1=\"\\2\"/' > /etc/rp_environment; \
grep -q rp_environment /root/.bashrc || echo 'source /etc/rp_environment' >> /root/.bashrc; \
/usr/sbin/sshd -D"]
