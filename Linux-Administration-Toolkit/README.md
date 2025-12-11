# Linux Administration Toolkit

The **Linux Administration Toolkit** is a set of Bash scripts for Ubuntu 22.04+ that streamline everyday system administration tasks. It supports user provisioning, workspace creation, backups, reporting, process management, and centralized logging — all accessible through an interactive CLI menu.

## Features

* Provision users and groups from a `users.csv` file
* Create project workspaces with secure `770` permissions
* Generate system reports with hardware, processes, and storage info
* Back up `/home` with timestamped rotation
* Start, stop, and check status of a demo background process
* Centralized logging for actions, backups, and processes
* Easy-to-use CLI menu

## Benefits

* Saves time by automating repetitive admin tasks
* Ensures consistent users, groups, permissions, and directory structure
* Improves system security through controlled workspace access
* Provides clear audit logs for troubleshooting and tracking changes
* Easy to extend with additional scripts

## Setup

Make all scripts executable:

```bash
chmod +x *.sh


## Run the Menu


./menu.sh


## Run Scripts Individually

### User & Group Management


./add_user.sh
sudo ./setup_users.sh users.csv


### System Reporting


sudo ./sys_report.sh


### Backups


sudo ./backup_home.sh


### Process Manager


./processes.sh start
./processes.sh status
./processes.sh stop


## Output Folders


logs/         # Action, backup, and process logs
backups/      # Rotated home directory backups
reports/      # System reports
/project_data # User workspace directories


## Project Structure


Linux-Administration-Toolkit/
├── menu.sh
├── add_user.sh
├── setup_users.sh
├── sys_report.sh
├── backup_home.sh
├── processes.sh
├── users.csv
├── logs/
├── backups/
└── reports/


## Requirements

* Ubuntu 22.04+
* Bash shell
* Sudo/root permissions
```