# Ansible_playground

Create some Azure infra and practice Ansible.

Mały, edukacyjny projekt Ansible w układzie zgodnym z dobrymi praktykami. Docelowo zarządza VM-kami Linux (Ubuntu) w Azure.

## Struktura

```
.
├── ansible.cfg                 # konfiguracja projektu (domyślne inventory, roles_path, SSH...)
├── collections/
│   └── requirements.yml        # wymagane kolekcje (azure.azcollection, community.general, ansible.posix)
├── inventories/                # jedno inventory na środowisko
│   ├── dev/
│   │   ├── hosts.yml           # statyczne inventory (grupy webservers, dbservers)
│   │   ├── azure_rm.yml.example# dynamiczne inventory z Azure (do włączenia później)
│   │   ├── group_vars/         # zmienne per grupa (all.yml, webservers.yml)
│   │   └── host_vars/          # zmienne per host (web01.yml)
│   └── prod/                   # szkielet drugiego środowiska
├── playbooks/
│   ├── ping.yml                # test łączności
│   └── site.yml                # główny playbook
└── roles/
    └── common/                 # rola bazowa
        ├── defaults/main.yml   # parametry roli (najniższy priorytet - do nadpisania)
        ├── vars/main.yml       # stałe wewnętrzne roli (wysoki priorytet)
        ├── tasks/main.yml      # co rola robi
        ├── handlers/main.yml   # akcje na zmianę (restart ssh)
        ├── templates/          # szablony Jinja2 (.j2)
        ├── files/              # pliki kopiowane 1:1
        └── meta/main.yml       # metadane i zależności roli
```

### Dlaczego tak?

- **Inventory per środowisko**: `group_vars`/`host_vars` leżą obok inventory, więc dev i prod mają własne wartości, a playbooki i role są wspólne. Zmiana środowiska to tylko `-i inventories/prod/hosts.yml`.
- **Role zamiast długich playbooków**: playbook mówi *gdzie* i *co* (hosty → role), rola mówi *jak*. Role są wielokrotnego użytku.
- **defaults vs vars**: `defaults` to „pokrętła” roli do nadpisania w inventory, `vars` to stałe roli. Pytanie z rozmów rekrutacyjnych: kolejność priorytetów zmiennych (role defaults < inventory group_vars < host_vars < play vars < role vars < `-e`).
- **Kolekcje w requirements.yml**: wersje zależności są zapisane w repo i odtwarzalne jednym poleceniem.
- **Moduły po FQCN** (`ansible.builtin.apt`, `community.general.timezone`): jednoznaczne, wymagane przez ansible-lint.

## Ważne: Ansible nie działa natywnie na Windows

Węzeł sterujący (control node) Ansible wymaga Linuxa/macOS. Na Windows użyj **WSL2** (np. Ubuntu) albo małej VM-ki Linux w Azure jako „jump host”. Windows może być tylko hostem *zarządzanym* (przez WinRM), nie sterującym.

Wskazówka: sklonuj repo w systemie plików WSL (`~/src/...`), a nie pod `/mnt/c/...`. Na `/mnt/c` katalog jest world-writable i Ansible **zignoruje** `ansible.cfg` ze względów bezpieczeństwa.

## Szybki start (w WSL2 / Linux)

```bash
# 1. Ansible w virtualenv
python3 -m venv ~/.venvs/ansible && source ~/.venvs/ansible/bin/activate
pip install ansible-core ansible-lint

# 2. Kolekcje
ansible-galaxy collection install -r collections/requirements.yml
pip install -r collections/ansible_collections/azure/azcollection/requirements.txt  # dla modułów Azure

# 3. Podejrzyj inventory i zmienne
ansible-inventory --graph
ansible-inventory --host web01

# 4. Uruchom (po podmianie IP w inventories/dev/hosts.yml)
ansible-playbook playbooks/ping.yml
ansible-playbook playbooks/site.yml --check --diff   # dry-run
ansible-playbook playbooks/site.yml

# 5. Lint
ansible-lint
```

## Dynamiczne inventory z Azure

Gdy VM-ki będą stały w Azure, zamiast wpisywać IP ręcznie:

1. `az login` (albo zmienne Service Principal `AZURE_*`).
2. Zmień nazwę `inventories/dev/azure_rm.yml.example` na `inventories/dev/dev.azure_rm.yml` (nazwa musi kończyć się na `azure_rm.yml`).
3. Otaguj VM-ki, np. `role=webservers`, `env=dev`; plugin zbuduje z tagów grupy.
4. `ansible-inventory -i inventories/dev/dev.azure_rm.yml --graph`

## Następne kroki (pomysły)

- Playbook tworzący infrastrukturę w Azure modułami `azure.azcollection` (resource group, VNet, NSG, VM).
- Rola `nginx` dla grupy `webservers` z handlerem reload.
- Sekrety w `ansible-vault`.
- Testy roli z Molecule.
