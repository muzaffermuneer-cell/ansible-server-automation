# ansible-server-automation

Ansible roles that standardize Linux server configuration: baseline packages, time synchronization, required services, and a scheduled health check written in Bash. The code is linted automatically with GitHub Actions on every push.

## What it does

| Role | What it configures |
|---|---|
| `common` | Installs baseline packages, enables time sync (`chrony`) and sets the login message. Works on Debian and RedHat families. |
| `services` | Keeps the services you list in `services_enabled` running and enabled at boot. |
| `health_check` | Installs `health_check.sh` and schedules it hourly with cron, logging to `/var/log/health_check.log`. |

The Bash health check reports disk usage per filesystem, memory use and load average. It exits `1` when a threshold is exceeded, so it can feed a monitoring tool.

## Layout

```
site.yml                         main playbook, applies the three roles
ansible.cfg                      defaults: inventory path, sudo privilege escalation
inventory/hosts.ini              example inventory (documentation IP range, replace with your hosts)
roles/common/                    packages, time sync, motd
roles/services/                  service state management
roles/health_check/              Bash script and cron schedule
.github/workflows/lint.yml       syntax check, ansible-lint and ShellCheck on every push
```

## Usage

```bash
pip install ansible-core ansible-lint

# 1. Edit inventory/hosts.ini with your lab servers
# 2. Dry run, changes nothing
ansible-playbook site.yml --check --diff

# 3. Apply
ansible-playbook site.yml
```

Override defaults with extra variables or `group_vars`, for example:

```yaml
common_packages: [curl, git, htop, rsync, vim, chrony, tmux]
services_enabled: [nginx]
health_check_disk_warn_percent: 85
```

## Quality checks

The workflow in `.github/workflows/lint.yml` runs on every push and pull request:

1. `ansible-playbook --syntax-check site.yml`
2. `ansible-lint`
3. `shellcheck` on the health check script

Run the same checks locally with the commands above.

## Notes

- `ansible.cfg` sets `host_key_checking = False` for lab convenience. Turn it back on for real environments.
- The inventory uses the `192.0.2.0/24` documentation range, so it will not connect to anything until you replace it.

## Status

Tested with: _add your Ansible version and the OS of the servers you ran it against here._
