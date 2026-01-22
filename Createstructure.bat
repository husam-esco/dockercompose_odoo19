@echo off
REM ============================================================
REM Create Odoo19 Docker Production Project Structure
REM ============================================================

SET ROOT=odoo19-docker-production

:: Create root folder
mkdir "%ROOT%"

:: Top-level files
type nul > "%ROOT%\.gitignore"
type nul > "%ROOT%\README.md"
type nul > "%ROOT%\LICENSE"
type nul > "%ROOT%\CONTRIBUTING.md"
type nul > "%ROOT%\CHANGELOG.md"

:: docs
mkdir "%ROOT%\docs"
type nul > "%ROOT%\docs\DEPLOYMENT.md"
type nul > "%ROOT%\docs\COMMANDS.md"
type nul > "%ROOT%\docs\SECURITY.md"
type nul > "%ROOT%\docs\TROUBLESHOOTING.md"
type nul > "%ROOT%\docs\SSL-TLS.md"
type nul > "%ROOT%\docs\ARCHITECTURE.md"
type nul > "%ROOT%\docs\DEVELOPMENT.md"

:: scripts
mkdir "%ROOT%\scripts"
type nul > "%ROOT%\scripts\run.sh"
type nul > "%ROOT%\scripts\backup.sh"
type nul > "%ROOT%\scripts\restore.sh"
type nul > "%ROOT%\scripts\health-check.sh"

:: docker
mkdir "%ROOT%\docker"
type nul > "%ROOT%\docker\Dockerfile"
type nul > "%ROOT%\docker\docker-compose.yml"

:: nginx
mkdir "%ROOT%\nginx"
type nul > "%ROOT%\nginx\nginx.conf"
mkdir "%ROOT%\nginx\conf.d"
type nul > "%ROOT%\nginx\conf.d\odoo.conf.template"
mkdir "%ROOT%\nginx\ssl"
type nul > "%ROOT%\nginx\ssl\README.md"
type nul > "%ROOT%\nginx\ssl\.gitkeep"

:: etc
mkdir "%ROOT%\etc"
type nul > "%ROOT%\etc\odoo.conf.template"
type nul > "%ROOT%\etc\entrypoint.sh"
type nul > "%ROOT%\etc\requirements.txt"

:: addons
mkdir "%ROOT%\addons"
type nul > "%ROOT%\addons\README.md"
type nul > "%ROOT%\addons\.gitkeep"
mkdir "%ROOT%\addons\example_module"
type nul > "%ROOT%\addons\example_module\__init__.py"
type nul > "%ROOT%\addons\example_module\__manifest__.py"
mkdir "%ROOT%\addons\example_module\models"

:: backup-templates
mkdir "%ROOT%\backup-templates"
type nul > "%ROOT%\backup-templates\backup.sh.example"
type nul > "%ROOT%\backup-templates\restore.sh.example"

:: examples
mkdir "%ROOT%\examples"
type nul > "%ROOT%\examples\.env.example"
type nul > "%ROOT%\examples\docker-compose.override.yml.example"
type nul > "%ROOT%\examples\odoo.conf.example"

:: tests
mkdir "%ROOT%\tests"
type nul > "%ROOT%\tests\test_docker.sh"
type nul > "%ROOT%\tests\test_connectivity.sh"

echo Project structure created successfully!
pause