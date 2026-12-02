# Ansible_playground

Create some Azure infra and practice Ansible.

Prosty projekt do nauki Ansible na VM-kach Linux (Ubuntu) w Azure. Zasada: keep it as simple as possible.
Controller Ansible działa w kontenerze Dockera, bo Ansible nie działa natywnie na Windows.

## Struktura

```
.
├── ansible/                          # wszystko, co dotyczy Ansible (w kontenerze: /work)
│   ├── ansible.cfg                   # domyślne inventory i ścieżka do ról
│   ├── collections/requirements.yml  # potrzebne kolekcje
│   ├── inventories/dev/
│   │   ├── hosts.yml                 # hosty i grupy
│   │   └── group_vars/all.yml        # zmienne dla wszystkich hostów
│   ├── playbooks/
│   │   ├── ping.yml                  # test połączenia
│   │   └── site.yml                  # główny playbook
│   └── roles/common/
│       ├── defaults/main.yml         # domyślne wartości zmiennych roli
│       ├── tasks/main.yml            # co rola robi
│       └── templates/motd.j2         # szablon Jinja2
└── docker/                           # wszystko, co dotyczy Dockera
    ├── docker-compose.yml
    └── ansible-controller/
        ├── Dockerfile                # Python + Ansible + Azure CLI + kolekcje
        ├── Dockerfile.dockerignore   # do buildu trafiają tylko potrzebne pliki
        └── entrypoint.sh             # kopiuje klucze SSH z chmod 600
```

Jak to się łączy: `site.yml` uruchamia rolę `common` na hostach z `hosts.yml`. Rola bierze wartości z `defaults`, a `group_vars` je nadpisują (np. strefa czasowa). Nowe VM-ki tworzy `azure_vm.yml`, a ich publiczne IP dopisujesz do `hosts.yml`.

## Użycie (PowerShell, z katalogu `docker/`)

```powershell
cd docker
docker compose build                                          # zbuduj obraz (raz, ok. 5 min)
docker compose run --rm ansible                               # bash w kontenerze
docker compose run --rm ansible az login --use-device-code    # logowanie do Azure (raz)
docker compose run --rm ansible ansible-playbook playbooks/ping.yml
docker compose run --rm ansible ansible-playbook playbooks/site.yml
docker compose run --rm ansible ansible-lint
```

Katalog `ansible/` jest montowany w kontenerze, więc zmiany z Visual Studio widać od razu. Obraz przebudowujesz tylko po zmianie plików w `docker/` albo `collections/requirements.yml`.
