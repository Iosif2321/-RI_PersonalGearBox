param(
    [switch]$Quiet
)

$ErrorActionPreference = "Stop"

$modRoot = Split-Path -Parent $PSScriptRoot
$sourceRoot = Join-Path $modRoot "source\RI_PersonalGearBox"
$functionsRoot = Join-Path $sourceRoot "functions"

$failures = New-Object System.Collections.Generic.List[string]

function Add-Failure {
    param([string]$Message)
    $script:failures.Add($Message) | Out-Null
}

function Assert-Exists {
    param([string]$Path, [string]$Label)
    if (-not (Test-Path -LiteralPath $Path)) {
        Add-Failure "$Label missing: $Path"
    }
}

function Read-Text {
    param([string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) {
        return ""
    }
    return Get-Content -LiteralPath $Path -Raw
}

function Assert-Contains {
    param([string]$Text, [string]$Pattern, [string]$Label)
    if ($Text -notmatch $Pattern) {
        Add-Failure $Label
    }
}

function Assert-FileContains {
    param([string]$Path, [string]$Pattern, [string]$Label)
    $text = Read-Text $Path
    Assert-Contains $text $Pattern $Label
}

$requiredFiles = @(
    "build.bat",
    "mod.cpp",
    "source\RI_PersonalGearBox\config.cpp",
    "source\RI_PersonalGearBox\script_component.hpp",
    "source\RI_PersonalGearBox\`$PBOPREFIX`$",
    "source\RI_PersonalGearBox\XEH_preInit.sqf",
    "source\RI_PersonalGearBox\XEH_postInit.sqf"
)

foreach ($file in $requiredFiles) {
    Assert-Exists (Join-Path $modRoot $file) $file
}

$functionFiles = @(
    "fn_initSettings.sqf",
    "fn_modulePersonalGearBox.sqf",
    "fn_initBox.sqf",
    "fn_canShowPlayerAction.sqf",
    "fn_canAccessBox.sqf",
    "fn_openBox.sqf",
    "fn_claimBox.sqf",
    "fn_snapshotCargo.sqf",
    "fn_restoreCargo.sqf",
    "fn_saveState.sqf",
    "fn_loadState.sqf",
    "fn_saveAll.sqf",
    "fn_monitorBoxes.sqf",
    "fn_isAdmin.sqf",
    "fn_requestOpen.sqf",
    "fn_allowOpenClient.sqf",
    "fn_notifyClient.sqf",
    "fn_setupClientGuards.sqf"
)

foreach ($file in $functionFiles) {
    Assert-Exists (Join-Path $functionsRoot $file) $file
}

$configPath = Join-Path $sourceRoot "config.cpp"
$config = Read-Text $configPath

Assert-Contains $config "class\s+CfgPatches" "config.cpp must define CfgPatches"
Assert-Contains $config "class\s+CfgFunctions" "config.cpp must define CfgFunctions"
Assert-Contains $config "class\s+CfgRemoteExec" "config.cpp must define CfgRemoteExec"
Assert-Contains $config "class\s+RIPGB_ModulePersonalGearBox" "config.cpp must define the Eden module"
Assert-Contains $config "requiredAddons\[\]\s*=\s*\{[^}]*cba_main[^}]*cba_settings[^}]*cba_xeh[^}]*A3_Modules_F" "config.cpp must depend on CBA and module support"
Assert-Contains $config "mode\s*=\s*1" "CfgRemoteExec must use whitelist mode"
Assert-Contains $config "class\s+RIPGB_fnc_requestOpen\s*\{\s*allowedTargets\s*=\s*2" "requestOpen must be server-targeted"
Assert-Contains $config "class\s+RIPGB_fnc_allowOpenClient\s*\{\s*allowedTargets\s*=\s*0" "allowOpenClient must be client-callable"
Assert-Contains $config "class\s+RIPGB_fnc_notifyClient\s*\{\s*allowedTargets\s*=\s*0" "notifyClient must be client-callable"
Assert-Contains $config "function\s*=\s*`"RIPGB_fnc_modulePersonalGearBox`"" "Eden module must call modulePersonalGearBox"
Assert-Contains $config "sync\[\]\s*=\s*\{`"AnyVehicle`"\}" "Eden module must sync to an object"
Assert-Contains $config "OwnerSteamID" "Eden module must expose OwnerSteamID"
Assert-Contains $config "PersonalBoxID" "Eden module must expose PersonalBoxID"

foreach ($name in $functionFiles) {
    $className = ($name -replace "^fn_", "") -replace "\.sqf$", ""
    Assert-Contains $config "class\s+$([regex]::Escape($className))\s*\{\s*\}" "CfgFunctions must register $className"
}

$settingsPath = Join-Path $functionsRoot "fn_initSettings.sqf"
Assert-FileContains $settingsPath "RIPGB_AdminSteamIDs" "initSettings must add RIPGB_AdminSteamIDs"
Assert-FileContains $settingsPath "RIPGB_SaveMonitorInterval" "initSettings must add RIPGB_SaveMonitorInterval"
Assert-FileContains $settingsPath "RIPGB_DebugLogging" "initSettings must add RIPGB_DebugLogging"
Assert-FileContains $settingsPath "CBA_fnc_addSetting" "initSettings must use CBA_fnc_addSetting"

$modulePath = Join-Path $functionsRoot "fn_modulePersonalGearBox.sqf"
Assert-FileContains $modulePath "if\s*\(!isServer\)\s*exitWith" "modulePersonalGearBox must be server-only"
Assert-FileContains $modulePath "count\s+_syncedObjects\s*!=\s*1" "modulePersonalGearBox must require exactly one synced object"
Assert-FileContains $modulePath "PersonalBoxID" "modulePersonalGearBox must read PersonalBoxID"
Assert-FileContains $modulePath "OwnerSteamID" "modulePersonalGearBox must read OwnerSteamID"

$initBoxPath = Join-Path $functionsRoot "fn_initBox.sqf"
Assert-FileContains $initBoxPath "RIPGB_Initialized" "initBox must mark initialized boxes"
Assert-FileContains $initBoxPath "addAction" "initBox must add actions"
Assert-FileContains $initBoxPath "RIPGB_fnc_canShowPlayerAction" "normal action must use canShowPlayerAction condition"
Assert-FileContains $initBoxPath "RIPGB_fnc_isAdmin" "admin action must use whitelist admin condition"

$canShowPath = Join-Path $functionsRoot "fn_canShowPlayerAction.sqf"
Assert-FileContains $canShowPath "RIPGB_OwnerSteamID" "canShowPlayerAction must inspect owner"
Assert-FileContains $canShowPath "getPlayerUID" "canShowPlayerAction must compare player SteamID"
Assert-FileContains $canShowPath "_owner\s*isEqualTo\s*`"`"" "canShowPlayerAction must show unowned boxes"
Assert-FileContains $canShowPath "_owner\s*isEqualTo\s*_uid" "canShowPlayerAction must show owned boxes to the owner"

$canAccessPath = Join-Path $functionsRoot "fn_canAccessBox.sqf"
Assert-FileContains $canAccessPath "RIPGB_PLAYER_BOX_INDEX" "canAccessBox must enforce one box per SteamID"
Assert-FileContains $canAccessPath "RIPGB_fnc_isAdmin" "canAccessBox must allow whitelist admins"

$openPath = Join-Path $functionsRoot "fn_openBox.sqf"
Assert-FileContains $openPath "RIPGB_fnc_requestOpen" "openBox must request server-side validation"
Assert-FileContains $openPath "remoteExecCall" "openBox must use remoteExecCall"

$claimPath = Join-Path $functionsRoot "fn_claimBox.sqf"
Assert-FileContains $claimPath "if\s*\(!isServer\)\s*exitWith" "claimBox must be server-only"
Assert-FileContains $claimPath "RIPGB_PLAYER_BOX_INDEX" "claimBox must update player box index"
Assert-FileContains $claimPath "RIPGB_OwnerSteamID" "claimBox must assign owner to the object"

$snapshotPath = Join-Path $functionsRoot "fn_snapshotCargo.sqf"
Assert-FileContains $snapshotPath "getWeaponCargo" "snapshotCargo must include weapons"
Assert-FileContains $snapshotPath "getMagazineCargo" "snapshotCargo must include magazines"
Assert-FileContains $snapshotPath "getItemCargo" "snapshotCargo must include items"
Assert-FileContains $snapshotPath "getBackpackCargo" "snapshotCargo must include backpacks"

$restorePath = Join-Path $functionsRoot "fn_restoreCargo.sqf"
Assert-FileContains $restorePath "clearWeaponCargoGlobal" "restoreCargo must clear weapons"
Assert-FileContains $restorePath "clearMagazineCargoGlobal" "restoreCargo must clear magazines"
Assert-FileContains $restorePath "clearItemCargoGlobal" "restoreCargo must clear items"
Assert-FileContains $restorePath "clearBackpackCargoGlobal" "restoreCargo must clear backpacks"
Assert-FileContains $restorePath "addWeaponCargoGlobal" "restoreCargo must restore weapons"
Assert-FileContains $restorePath "addMagazineCargoGlobal" "restoreCargo must restore magazines"
Assert-FileContains $restorePath "addItemCargoGlobal" "restoreCargo must restore items"
Assert-FileContains $restorePath "addBackpackCargoGlobal" "restoreCargo must restore backpacks"

$saveStatePath = Join-Path $functionsRoot "fn_saveState.sqf"
Assert-FileContains $saveStatePath "if\s*\(!isServer\)\s*exitWith" "saveState must be server-only"
Assert-FileContains $saveStatePath "profileNamespace\s+setVariable" "saveState must write profileNamespace"
Assert-FileContains $saveStatePath "saveProfileNamespace" "saveState must call saveProfileNamespace"

$loadStatePath = Join-Path $functionsRoot "fn_loadState.sqf"
Assert-FileContains $loadStatePath "if\s*\(!isServer\)\s*exitWith" "loadState must be server-only"
Assert-FileContains $loadStatePath "profileNamespace\s+getVariable" "loadState must read profileNamespace"
Assert-FileContains $loadStatePath "RIPGB_PLAYER_BOX_INDEX" "loadState must rebuild player box index"

$saveAllPath = Join-Path $functionsRoot "fn_saveAll.sqf"
Assert-FileContains $saveAllPath "if\s*\(!isServer\)\s*exitWith" "saveAll must be server-only"
Assert-FileContains $saveAllPath "RIPGB_fnc_saveState" "saveAll must call saveState"

$monitorPath = Join-Path $functionsRoot "fn_monitorBoxes.sqf"
Assert-FileContains $monitorPath "if\s*\(!isServer\)\s*exitWith" "monitorBoxes must be server-only"
Assert-FileContains $monitorPath "RIPGB_SaveMonitorInterval" "monitorBoxes must use the CBA interval"
Assert-FileContains $monitorPath "RIPGB_fnc_snapshotCargo" "monitorBoxes must snapshot cargo"
Assert-FileContains $monitorPath "RIPGB_fnc_saveState" "monitorBoxes must save changed cargo"

$guardsPath = Join-Path $functionsRoot "fn_setupClientGuards.sqf"
Assert-FileContains $guardsPath "InventoryOpened" "client guards must block direct inventory opens"
Assert-FileContains $guardsPath "RIPGB_OpenAllowedUntil" "client guards must honor server-approved opens"
Assert-FileContains $guardsPath "true\s*;\s*//\s*override" "client guards must override blocked inventory opens"

$allowPath = Join-Path $functionsRoot "fn_allowOpenClient.sqf"
Assert-FileContains $allowPath "action\s*\[\s*`"Gear`"" "allowOpenClient must open normal gear inventory"
Assert-FileContains $allowPath "RIPGB_OpenAllowedUntil" "allowOpenClient must set an access token"

$postInitPath = Join-Path $sourceRoot "XEH_postInit.sqf"
Assert-FileContains $postInitPath "RIPGB_fnc_loadState" "postInit must load server state"
Assert-FileContains $postInitPath "RIPGB_fnc_monitorBoxes" "postInit must start monitorBoxes"
Assert-FileContains $postInitPath "addMissionEventHandler\s*\[\s*`"Ended`"" "postInit must save on Ended"
Assert-FileContains $postInitPath "addMissionEventHandler\s*\[\s*`"MPEnded`"" "postInit must save on MPEnded"
Assert-FileContains $postInitPath "RIPGB_fnc_setupClientGuards" "postInit must install client guards"

if ($failures.Count -gt 0) {
    if (-not $Quiet) {
        Write-Host "RI Personal Gear Box verification failed:" -ForegroundColor Red
        foreach ($failure in $failures) {
            Write-Host " - $failure" -ForegroundColor Red
        }
    }
    exit 1
}

if (-not $Quiet) {
    Write-Host "RI Personal Gear Box verification passed." -ForegroundColor Green
}
