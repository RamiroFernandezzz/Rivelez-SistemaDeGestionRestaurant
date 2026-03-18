# =============================================
# Diagnóstico de requisitos - Backend RiVelez
# =============================================

$ok  = "[OK] "
$err = "[FALTA] "
$warn= "[AVISO] "
$allGood = $true

Write-Host "`n=== Diagnóstico de requisitos - RiVelez Backend ===" -ForegroundColor Cyan

# --- 1. Java 21+ ---
Write-Host "`n--- Java ---" -ForegroundColor White
try {
    $javaVersion = (java -version 2>&1)[0] -replace '.*"(\d+).*".*','$1'
    $javaNum = [int]($javaVersion -replace '\..*','')
    if ($javaNum -ge 21) {
        Write-Host "$ok Java $javaNum instalado" -ForegroundColor Green
    } else {
        Write-Host "$err Java $javaNum instalado, pero se necesita Java 21 o superior" -ForegroundColor Red
        Write-Host "     Descargá Java 21 en: https://www.oracle.com/java/technologies/downloads/#java21" -ForegroundColor Yellow
        $allGood = $false
    }
} catch {
    Write-Host "$err Java NO encontrado. Descargalo en: https://www.oracle.com/java/technologies/downloads/#java21" -ForegroundColor Red
    $allGood = $false
}

# --- 2. MySQL ---
Write-Host "`n--- MySQL ---" -ForegroundColor White
$mysqlPath = Get-Command mysql -ErrorAction SilentlyContinue
if ($mysqlPath) {
    $mysqlVer = (mysql --version 2>&1)
    Write-Host "$ok MySQL encontrado: $mysqlVer" -ForegroundColor Green

    # Verificar si el servicio está corriendo
    $service = Get-Service -Name "MySQL*" -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq "Running" }
    if ($service) {
        Write-Host "$ok Servicio MySQL corriendo ($($service.Name))" -ForegroundColor Green
    } else {
        Write-Host "$err Servicio MySQL NO está corriendo. Inicialo desde el MySQL Notifier o como administrador: net start MySQL80" -ForegroundColor Red
        $allGood = $false
    }

    # Verificar si existe rivelez_db
    $dbCheck = mysql -u rivelez_user -privelez_pass -e "USE rivelez_db;" 2>&1
    if ($dbCheck -notmatch "ERROR") {
        Write-Host "$ok Base de datos 'rivelez_db' y usuario 'rivelez_user' configurados" -ForegroundColor Green
    } else {
        Write-Host "$err Base de datos 'rivelez_db' o usuario 'rivelez_user' no configurados" -ForegroundColor Red
        Write-Host "     Ejecutá: .\setup_mysql.ps1" -ForegroundColor Yellow
        $allGood = $false
    }
} else {
    Write-Host "$err MySQL NO encontrado. Descargalo en: https://dev.mysql.com/downloads/installer/" -ForegroundColor Red
    Write-Host "     Alternativa: si tenés Docker, ejecutá:" -ForegroundColor Yellow
    Write-Host '     docker run -d --name rivelez-mysql -p 3306:3306 -e MYSQL_ROOT_PASSWORD=root -e MYSQL_DATABASE=rivelez_db -e MYSQL_USER=rivelez_user -e MYSQL_PASSWORD=rivelez_pass mysql:8.0' -ForegroundColor Yellow
    $allGood = $false
}

# --- 3. Variable de entorno DB_USER ---
Write-Host "`n--- Variables de entorno ---" -ForegroundColor White
$dbUserSys  = [System.Environment]::GetEnvironmentVariable("DB_USER", "Machine")
$dbUserUser = [System.Environment]::GetEnvironmentVariable("DB_USER", "User")
if ($dbUserSys -and $dbUserSys -ne "rivelez_user") {
    Write-Host "$warn DB_USER del sistema = '$dbUserSys' (puede causar conflicto, el script de arranque lo sobreescribe)" -ForegroundColor Yellow
} elseif ($dbUserUser -and $dbUserUser -ne "rivelez_user") {
    Write-Host "$warn DB_USER de usuario = '$dbUserUser' (puede causar conflicto, el script de arranque lo sobreescribe)" -ForegroundColor Yellow
} else {
    Write-Host "$ok Sin variables de entorno conflictivas" -ForegroundColor Green
}

# --- 4. Docker (alternativa) ---
Write-Host "`n--- Docker (opcional, alternativa a MySQL local) ---" -ForegroundColor White
$docker = Get-Command docker -ErrorAction SilentlyContinue
if ($docker) {
    Write-Host "$ok Docker disponible" -ForegroundColor Green
} else {
    Write-Host "     Docker no encontrado (no es obligatorio si MySQL está instalado)" -ForegroundColor Gray
}

# --- Resumen ---
Write-Host "`n=============================================" -ForegroundColor Cyan
if ($allGood) {
    Write-Host "Todo OK. Podés ejecutar: .\start_backend.ps1" -ForegroundColor Green
} else {
    Write-Host "Hay problemas a resolver antes de arrancar el backend." -ForegroundColor Red
    Write-Host "Revisá los items marcados con [FALTA] arriba." -ForegroundColor Red
}
Write-Host "=============================================`n" -ForegroundColor Cyan
