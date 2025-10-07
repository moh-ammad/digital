# vtigercrm — Local development & run instructions

This README explains how to set up, run, start, stop and troubleshoot the vtiger CRM instance in this repository. The project is configured to run inside Docker (Docker Compose). Commands below assume you're on macOS with zsh and working from the project root:

    /Users/mahesh/Desktop/vtigercrm

Ports used by the default setup:
- Web: http://localhost:8080
- MySQL: 3306 (container port exposed)

## Prerequisites

- Docker (desktop) and Docker Compose installed
- Git (optional)
- A minimum of ~2GB RAM available for the containers

## Quick one-command setup

From the project root you can run the included setup script. It will run Composer inside the container (if available) and start the containers.

```zsh
cd /Users/mahesh/Desktop/vtigercrm
./setup.sh
```

If you prefer to perform steps manually see the sections below.

## Manual setup (recommended for debugging)

1. Install PHP dependencies (Composer is included in the Docker image so we'll run it in the `web` container):

```zsh
cd /Users/mahesh/Desktop/vtigercrm
docker-compose build web   # only if Dockerfile changed or first run
docker-compose up -d db web
docker-compose exec web composer install --no-interaction --prefer-dist
```

2. Start the services (if not already running):

```zsh
docker-compose up -d
```

3. Open the web installer in your browser and follow the UI steps:

```
http://localhost:8080/index.php?module=Install&view=Index
```

Use these DB values if you run with the included `docker-compose.yml`:

- Database Type: MySQL
- Host Name: `db`
- Port: `3306`
- User: `vtigeruser`
- Password: `password`
- Database: `vtigercrm`

The installer will initialize the database schema and write the configuration when it completes.

## Start / Stop / Restart

Start containers (background):

```zsh
cd /Users/mahesh/Desktop/vtigercrm
docker-compose up -d
```

Stop containers (preserve volumes/data):

```zsh
docker-compose down
```

Stop only (keeps containers & volumes):

```zsh
docker-compose stop
```

Stop and remove volumes (DESTROYS DB data in the named volume):

```zsh
docker-compose down -v
```

Restart services:

```zsh
docker-compose restart
```

Rebuild and recreate (use if you modified the Dockerfile):

```zsh
docker-compose up -d --build
```

## Helpful container commands

Open a shell inside the web container:

```zsh
docker-compose exec web /bin/bash || docker-compose exec web /bin/sh
```

Run Composer inside the web container:

```zsh
docker-compose exec web composer install --no-interaction --prefer-dist
```

Run a MySQL client against the DB (convenient for quick checks):

```zsh
docker-compose exec db mysql -u vtigeruser -ppassword vtigercrm
# or as root
docker-compose exec db mysql -u root -proot
```

Check the number of tables to verify whether the schema was initialized:

```zsh
docker-compose exec db mysql -u vtigeruser -ppassword -e "SELECT COUNT(*) AS tables_in_db FROM information_schema.tables WHERE table_schema='vtigercrm';"
```

## Logs and debugging

Show logs for a service:

```zsh
docker-compose logs --tail=200 --no-color web
docker-compose logs --tail=200 --no-color db
```

Follow logs in real-time:

```zsh
docker-compose logs -f web
```

If you see HTTP 301 redirects back to a different URL, check the `$site_URL` value in `config.inc.php` — the app will redirect to the configured `site_URL` if it doesn't match the incoming request.

## Reset / Reinstall (destructive)

If you want to wipe the database and re-run the installer:

```zsh
cd /Users/mahesh/Desktop/vtigercrm
docker-compose down
docker volume rm vtigercrm_db_data
docker-compose up -d

# then re-run the installer in the browser
```

Or drop and recreate DB from the container:

```zsh
docker-compose exec db mysql -u root -proot -e "DROP DATABASE IF EXISTS vtigercrm; CREATE DATABASE vtigercrm;"
```

## config.inc.php note (what we changed)

During troubleshooting, `config.inc.php` may be temporarily edited so the installer runs. If you want to restore the copy I created earlier, run:

```zsh
cp config.inc.php.bak config.inc.php
docker-compose restart web
```

## Common troubleshooting tips

- Missing PHP extensions on the preinstall check: add the extension(s) to the Dockerfile and rebuild.
- Database connection errors: verify `db` service is running and reachable by name from the `web` container. Use `docker-compose exec web ping db` or `docker-compose exec web php -r "var_dump(mysqli_connect('db','vtigeruser','password'));"`.
- Permissions errors: ensure web-writable paths (cache, storage, upload folders) are writable by Apache. The Dockerfile sets ownership to `www-data:www-data`.

## Where to go next

- Access the installer: http://localhost:8080/index.php?module=Install&view=Index
- After install: log in at http://localhost:8080 with the admin user you created.

If you want, I can add a simple health-check script or a Makefile with convenience targets (start/stop/status/reset). Tell me which you'd prefer.

---
Generated instructions for the local Docker-based vtigercrm instance on macOS (zsh).
# Vtiger CRM

Vtiger is a PHP based web application that enables businesses to increase sales wins, marketing ROI, and support satisfaction by providing tools for employees and management work more effectively, capture more data, and derive new actionable insights from across the customer lifecycle.

## Quick Setup with Docker

This guide provides simple steps to set up Vtiger CRM using Docker for local development or testing.

### Prerequisites
- Docker and Docker Compose installed on your system.
- At least 2GB of available RAM for the containers.

### One-Command Setup
Run the included setup script:
```bash
./setup.sh
```
This will install dependencies and start the services.

### Manual Steps (Alternative)
1. **Install PHP Dependencies**
   ```bash
   composer install
   ```

2. **Start the Services**
   ```bash
   docker-compose up -d
   ```
   This will build the custom PHP-Apache image and start the MySQL database.

3. **Access the Web Installer**
   - Open your browser and go to `http://localhost:8080`
   - Follow the on-screen installation wizard.

4. **Installation Configuration**
   Use the following details in the installer:
   - **Database Type**: MySQL
   - **Host Name**: `db`
   - **User Name**: `vtigeruser`
   - **Password**: `password`
   - **Database Name**: `vtigercrm`
   - **Create new database**: Unchecked (database is pre-created)
   - **Currency**: Select your preferred currency (e.g., USA, Dollars)
   - **Admin User Information**: Fill in your admin details (username is fixed as "admin")
     - Password (must meet complexity requirements)
     - First Name, Last Name, Email, Date Format, Time Zone

5. **Complete Installation**
   - Click "Next" through the steps.
   - The installer will set up the database schema and initial data.
   - Upon completion, you'll get login credentials for the admin user.

### Stopping and Restarting
- To stop: `docker-compose down`
- To restart: `docker-compose up -d`
- Database data persists in a Docker volume.

### Troubleshooting
- If PHP settings warnings appear, the Docker setup includes optimized PHP configuration.
- Ensure ports 8080 (web) and 3306 (DB) are not in use.
- For issues, check logs: `docker-compose logs`

### Production Notes
- This setup is for development/testing. For production, use proper security measures, backups, and scaling.
- Customize `docker-compose.yml` and `Dockerfile` as needed.

## Get involved

Development on vtiger is done at https://code.vtiger.com

**Note**: Any contributions submitted to Vtiger project should be made available under Vtiger Public License. 
If contribution has any patented code, or commercial code, then please communicate with Vtiger team before making the contribution.

https://www.vtiger.com/vtiger-public-license/

To register for an account, please contact community @ vtiger.com, you will need this to file issues and/or fix the code
Once you have an account, you can [browse the code](https://code.vtiger.com/vtiger/vtigercrm/tree/master),
[see if your issue is already reported](https://code.vtiger.com/vtiger/vtigercrm/issues) and if you have a new problem
to report you can [create an issue](https://code.vtiger.com/vtiger/vtigercrm/issues/new?issue)

If you then want to fix the issue (or another issue) you can create your own fork of vtiger to work on using the
fork button on the vtiger project, this will create a new git repository for you at
    
    https://code.vtiger.com/yourname/vtigercrm.git

on your computer you will need a git client installed and you need to tell git who you are:

    git config --global user.name "YOUR NAME"
    git config --global user.email "YOUR EMAIL ADDRESS"

now clone your fork of vtiger

    git clone https://code.vtiger.com/yourname/vtigercrm.git

this will pull down from the server your copy of the vtiger code and all the history.

You will make a new branch for your changes, you can give it a descriptive name, once the branch is created
you will switch to that branch using the checkout command

    git branch fix_projects_on_calendar
    git checkout fix_projects_on_calendar

Before you install, you need to run ```composer update```

Now you can make your changes and commit all changed files with

    git commit -a

Do reference the issue number in your commit message, e.g. "fix #2 display projects on the calendar" the number will
allow the system to link the commit to the issue.

Now you can push your branch to the server, this creates the branch on the server end and populates it

    git push --set-upstream origin fix_projects_on_calendar

look at the branch on code.vtiger.com and create a merge request from your branch
to the upstream master, this will be reviewed to see if it fixes the 
issue and if all is good will be merged into the upstream code.
You can then switch back to your master branch with

    git checkout master

And you can create additional feature branches from there to fix different things.

If there have been other changes to the central vtiger code that you want in your work area then you can add the central
repository as an upstream remote (only need to do this bit once), then you can fetch changes and merge them

    git remote add upstream https://code.vtiger.com/vtiger/vtigercrm.git
    git fetch upstream
    git merge upstream/master
# opcrm
