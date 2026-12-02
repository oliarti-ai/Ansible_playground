# Ansible controller w kontenerze. Z katalogu docker/:
#   docker compose build
#   docker compose run --rm ansible ansible-playbook playbooks/site.yml
FROM python:3.12-slim-bookworm

# ansible.cfg wskazany jawnie: katalog z Windowsa jest world-writable i Ansible zignorowałby ./ansible.cfg
ENV ANSIBLE_CONFIG=/work/ansible.cfg \
    PIP_NO_CACHE_DIR=1

# SSH do VM-ek, git dla ansible-galaxy, curl dla instalatora Azure CLI
RUN apt-get update \
 && apt-get install -y --no-install-recommends openssh-client git curl ca-certificates \
 && rm -rf /var/lib/apt/lists/*

# Azure CLI (oficjalny instalator Microsoftu)
RUN curl -sL https://aka.ms/InstallAzureCLIDeb | bash \
 && rm -rf /var/lib/apt/lists/*

# Ansible i linter
RUN pip install "ansible-core>=2.18,<2.21" ansible-lint

# Kolekcje z ansible/collections/requirements.yml + biblioteki Pythona dla azure.azcollection
COPY ansible/collections/requirements.yml /tmp/requirements.yml
RUN ansible-galaxy collection install -r /tmp/requirements.yml -p /usr/share/ansible/collections \
 && pip install -r /usr/share/ansible/collections/ansible_collections/azure/azcollection/requirements.txt

# Użytkownik bez roota
RUN useradd --create-home ansible \
 && mkdir -p /home/ansible/.ssh /home/ansible/.azure \
 && chown -R ansible:ansible /home/ansible

COPY --chmod=0755 docker/ansible-controller/entrypoint.sh /usr/local/bin/entrypoint.sh

USER ansible
WORKDIR /work
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["bash"]
