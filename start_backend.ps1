# Script para iniciar SOLO el Backend de RiVelez
# Sobreescribe la variable DB_USER del sistema (puede estar en "postgres" por otros proyectos)

Write-Host "=== Iniciando Backend RiVelez ===" -ForegroundColor Cyan

$env:DB_USER     = "rivelez_user"
$env:DB_PASSWORD = "rivelez_pass"
$env:DB_URL      = "jdbc:mysql://localhost:3306/rivelez_db?useSSL=false&serverTimezone=America/Argentina/Buenos_Aires&allowPublicKeyRetrieval=true"

Write-Host "Base de datos: rivelez_db | Usuario: rivelez_user" -ForegroundColor Yellow
Write-Host "Backend disponible en: http://localhost:8080" -ForegroundColor Green

Set-Location "$PSScriptRoot\backend"
.\mvnw.cmd spring-boot:run
