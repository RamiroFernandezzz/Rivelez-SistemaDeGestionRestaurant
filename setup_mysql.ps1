# =============================================
# Setup de MySQL para RiVelez Backend
# =============================================
# Crea la base de datos rivelez_db y el usuario rivelez_user
# Necesita la contraseña de root de MySQL

Write-Host "`n=== Setup de MySQL - RiVelez Backend ===" -ForegroundColor Cyan

$rootPass = Read-Host "Ingresá la contraseña de root de MySQL"

Write-Host "`nConectando a MySQL..." -ForegroundColor Yellow

$sql = @"
CREATE DATABASE IF NOT EXISTS rivelez_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'rivelez_user'@'localhost' IDENTIFIED BY 'rivelez_pass';
GRANT ALL PRIVILEGES ON rivelez_db.* TO 'rivelez_user'@'localhost';
FLUSH PRIVILEGES;
"@

$result = $sql | mysql -u root -p"$rootPass" 2>&1

if ($LASTEXITCODE -eq 0) {
    Write-Host "[OK] Base de datos 'rivelez_db' y usuario 'rivelez_user' creados correctamente" -ForegroundColor Green
    Write-Host "`nAhora podés ejecutar: .\start_backend.ps1`n" -ForegroundColor Cyan
} else {
    Write-Host "[ERROR] No se pudo conectar o ejecutar el SQL:" -ForegroundColor Red
    Write-Host $result -ForegroundColor Red
    Write-Host "`nVerificá que:" -ForegroundColor Yellow
    Write-Host "  - El servicio MySQL esté corriendo" -ForegroundColor Yellow
    Write-Host "  - La contraseña de root sea correcta" -ForegroundColor Yellow
}
