# Rola `common`

Bazowa konfiguracja każdej VM-ki Linux (Ubuntu) w Azure.

| Zmienna | Domyślnie | Opis |
|---|---|---|
| `common_timezone` | `UTC` | Strefa czasowa |
| `common_extra_packages` | `[]` | Pakiety dodatkowe do bazowych z `vars/main.yml` |
| `common_motd_note` | `""` | Dodatkowa linia w `/etc/motd` |
| `common_ssh_permit_root_login` | `"no"` | `PermitRootLogin` w sshd |
| `common_ssh_password_authentication` | `"no"` | `PasswordAuthentication` w sshd |

Tagi: `packages`, `system`, `ssh`.

Szkielet tej roli można wygenerować poleceniem `ansible-galaxy role init roles/common`.
