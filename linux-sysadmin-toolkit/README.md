# Linux SysAdmin Toolkit

A collection of Bash scripts that automate common Linux system administration tasks. Built while learning **Linux Administration: System Management & Command Line** (Ethans Tech x TIH at IIT Patna).

## Tools

| Script | What it does | Key concepts |
|---|---|---|
| `scripts/backup.sh` | Creates a timestamped `.tar.gz` backup and deletes backups older than N days | variables, conditionals, `tar`, `find`, logging, cron |
| `scripts/log_analyzer.sh` | Summarises a web server access log: top IPs, top URLs, status codes, errors | `grep`, `awk`, `cut`, `sort`, `uniq`, pipes |
| `scripts/user_manager.sh` | Creates users/groups and a shared project directory with correct permissions (`--dry-run` supported) | users & groups, `chmod 2770`, `chgrp`, `sudo`, functions |
| `scripts/health_check.sh` | Reports CPU load, memory, disk usage and top processes with warnings above a threshold | `/proc`, `free`, `df`, `ps`, arithmetic |
| `scripts/network_check.sh` | Shows IP, gateway, DNS result, ping test and listening ports | IPv4, `ip`, `ping`, `getent`, `ss` |
| `toolkit.sh` | Menu to run the tools above | `case`, `while` loop, `read` |

## Usage

```bash
git clone https://github.com/<your-username>/linux-sysadmin-toolkit.git
cd linux-sysadmin-toolkit
chmod +x toolkit.sh scripts/*.sh

./toolkit.sh                                        # interactive menu
./scripts/health_check.sh 80                        # warn above 80%
./scripts/log_analyzer.sh sample/access.log 5       # top 5 report
./scripts/backup.sh ~/projects ~/backups 7          # keep 7 days
sudo ./scripts/user_manager.sh add-user alice devteam
./scripts/user_manager.sh --dry-run shared-dir /srv/project devteam   # preview only
```

## Automate with cron

```bash
crontab -e
# Backup every day at 2:00 AM
0 2 * * * /home/<user>/linux-sysadmin-toolkit/scripts/backup.sh /home/<user>/projects /home/<user>/backups 7
# Health check every hour, saved to a log
0 * * * * /home/<user>/linux-sysadmin-toolkit/scripts/health_check.sh >> /home/<user>/health.log 2>&1
```

## Sample output (`log_analyzer.sh`)

```
Total requests : 60
Unique IPs     : 5
Error (4xx/5xx): 16

--- Top 3 IP addresses ---
     19 172.16.0.9
     13 192.168.1.10
     11 192.168.1.11
```

## Tested on
Ubuntu / Debian-based Linux with Bash 5. Network checks need internet access.

## Future improvements
- Dockerize the toolkit
- Run the health check on an AWS EC2 instance via a Jenkins job
- Send alert emails when thresholds are crossed
