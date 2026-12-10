# ====================================================
# Smart Microsoft Office Activation Script
# Target: Auto-detect Office version, apply correct GVLK
# ====================================================

# 1. Check for Administrator privileges
$currentPrincipal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "[X] Please run PowerShell as Administrator!" -ForegroundColor Red
    Pause
    Exit
}

Write-Host "=========================================" -ForegroundColor Cyan
Write-Host " Microsoft Office Smart Activator" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan

# 2. Define public GVLK keys for different Office versions
$keys = @{
    "Office 2021" = "FXYTK-NJJ8C-GB6DW-3DYQT-6F7TH"
    "Office 2019" = "NMMKJ-6RK4F-KM6V6-P9TX6-8FK7P"
    "Office 2016" = "XQNVK-8JYDB-WJ9W3-YJ8YR-WFG99"
    "Office 2013" = "YC7DK-G2NP3-2QQC3-J6H88-GVGXT"
}

## ... (Keep the beginning as is)

# 3. Search for Office installation path and version
$possiblePaths = @(
    "C:\Program Files\Microsoft Office\Office16",
    "C:\Program Files (x86)\Microsoft Office\Office16",
    "C:\Program Files\Microsoft Office\Office15",
    "C:\Program Files (x86)\Microsoft Office\Office15"
)

$osppPath = $null
$officeVersion = $null

foreach ($path in $possiblePaths) {
    if (Test-Path "$path\ospp.vbs") {
        $osppPath = $path
        
        # Read Registry to confirm exact version
        try {
            $regPath = "HKLM:\SOFTWARE\Microsoft\Office\ClickToRun\Configuration"
            $regValue = Get-ItemProperty -Path $regPath -ErrorAction SilentlyContinue
            if ($regValue.VersionToReport) {
                $verNum = $regValue.VersionToReport.Split('.')[0]
                if ($verNum -eq "16") {
                    $product = Get-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Office\ClickToRun\ProductReleaseIDs" -ErrorAction SilentlyContinue
                    if ($product.ReleaseIds -match "2021") { $officeVersion = "Office 2021" }
                    elseif ($product.ReleaseIds -match "2019") { $officeVersion = "Office 2019" }
                    elseif ($product.ReleaseIds -match "365") { $officeVersion = "Office 365" }
                    else { $officeVersion = "Office 2016" }
                } elseif ($verNum -eq "15") {
                    $officeVersion = "Office 2013"
                }
            }
        } catch {
            # Fallback based on folder path if registry fails
            if ($path -match "Office16") { $officeVersion = "Office 2016" }
            elseif ($path -match "Office15") { $officeVersion = "Office 2013" }
        }
        break
    }
}

# ... (Keep the rest as is)

if (-not $osppPath) {
    Write-Host "[-] Could not find Microsoft Office installation (ospp.vbs)." -ForegroundColor Red
    Exit
}

# 4. Execute the activation process
Write-Host "[+] Found Office Path: $osppPath" -ForegroundColor Green
Write-Host "[+] Detected Version: $officeVersion" -ForegroundColor Green

$selectedKey = $keys[$officeVersion]
if (-not $selectedKey) {
    Write-Host "[-] No GVLK found for version: $officeVersion" -ForegroundColor Red
    Exit
}

Write-Host "[*] Selected GVLK Key: $selectedKey" -ForegroundColor Yellow
Set-Location $osppPath

# Uninstall old keys to prevent conflicts
Write-Host "[*] Cleaning old keys..." -ForegroundColor Yellow
cscript.exe //nologo ospp.vbs /unpkey:all | Out-Null

# Install the correct GVLK
Write-Host "[*] Installing new GVLK key..." -ForegroundColor Yellow
cscript.exe //nologo ospp.vbs /inpkey:$selectedKey | Out-Null

# Set KMS Server (You can replace this with your own local vlmcsd server IP)
Write-Host "[*] Setting KMS Server..." -ForegroundColor Yellow
cscript.exe //nologo ospp.vbs /sethst:kms.loli.beer
cscript.exe //nologo ospp.vbs /setprt:1688

# Activate
Write-Host "[*] Activating Office..." -ForegroundColor Yellow
cscript.exe //nologo ospp.vbs /act

# Check final status
Write-Host "[*] Checking activation status..." -ForegroundColor Yellow
cscript.exe //nologo ospp.vbs /dstatus

Write-Host "=========================================" -ForegroundColor Cyan
Write-Host " Process Complete." -ForegroundColor Cyan
Write-Host " If it says 'LICENSED' above, activation was successful!" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Cyan
Pause