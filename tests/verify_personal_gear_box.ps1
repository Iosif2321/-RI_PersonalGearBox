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

function Assert-NotContains {
    param([string]$Text, [string]$Pattern, [string]$Label)
    if ($Text -match $Pattern) {
        Add-Failure $Label
    }
}

function Assert-FileContains {
    param([string]$Path, [string]$Pattern, [string]$Label)
    $text = Read-Text $Path
    Assert-Contains $text $Pattern $Label
}

function Assert-FileNotContains {
    param([string]$Path, [string]$Pattern, [string]$Label)
    $text = Read-Text $Path
    Assert-NotContains $text $Pattern $Label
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
    "fn_resolveBoxID.sqf",
    "fn_initBox.sqf",
    "fn_ensureStorageProxy.sqf",
    "fn_canShowPlayerAction.sqf",
    "fn_canAccessBox.sqf",
    "fn_claimBox.sqf",
    "fn_snapshotCargo.sqf",
    "fn_restoreCargo.sqf",
    "fn_saveState.sqf",
    "fn_loadState.sqf",
    "fn_saveAll.sqf",
    "fn_saveBoxNow.sqf",
    "fn_monitorBoxes.sqf",
    "fn_isAdmin.sqf",
    "fn_getAdminSteamIDs.sqf",
    "fn_requestOpen.sqf",
    "fn_publishClientActions.sqf"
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
Assert-Contains $config "serverOnly\s*=\s*1" "config.cpp must mark the addon as server-only"
Assert-Contains $config "mode\s*=\s*1" "CfgRemoteExec must use whitelist mode"
Assert-Contains $config "class\s+RIPGB_fnc_requestOpen\s*\{\s*allowedTargets\s*=\s*2" "requestOpen must be server-targeted"
Assert-Contains $config "class\s+RIPGB_fnc_saveBoxNow\s*\{\s*allowedTargets\s*=\s*2" "saveBoxNow must be server-targeted for save-on-close"
Assert-NotContains $config "RIPGB_fnc_(allowOpenClient|notifyClient|setupClientGuards|openBox)" "CfgRemoteExec/CfgFunctions must not depend on RIPGB client functions"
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
Assert-FileContains $settingsPath "RIPGB_MaxCargoLoad" "initSettings must add RIPGB_MaxCargoLoad"
Assert-FileContains $settingsPath "RIPGB_DebugLogging" "initSettings must add RIPGB_DebugLogging"
Assert-FileContains $settingsPath "CBA_fnc_addSetting" "initSettings must use CBA_fnc_addSetting"

$modulePath = Join-Path $functionsRoot "fn_modulePersonalGearBox.sqf"
Assert-FileContains $modulePath "if\s*\(!isServer\)\s*exitWith" "modulePersonalGearBox must be server-only"
Assert-FileContains $modulePath "count\s+_syncedObjects\s*!=\s*1" "modulePersonalGearBox must require exactly one synced object"
Assert-FileContains $modulePath "PersonalBoxID" "modulePersonalGearBox must read PersonalBoxID"
Assert-FileContains $modulePath "OwnerSteamID" "modulePersonalGearBox must read OwnerSteamID"
Assert-FileContains $modulePath "RIPGB_fnc_resolveBoxID" "modulePersonalGearBox must resolve unique box IDs"

$resolveBoxIDPath = Join-Path $functionsRoot "fn_resolveBoxID.sqf"
Assert-FileContains $resolveBoxIDPath "if\s*\(!isServer\)\s*exitWith" "resolveBoxID must be server-only"
Assert-FileContains $resolveBoxIDPath "RIPGB_MODULE_INDEX" "resolveBoxID must count initialized modules"
Assert-FileContains $resolveBoxIDPath "RIPGB_REGISTERED_BOX_IDS" "resolveBoxID must index registered box IDs"
Assert-FileContains $resolveBoxIDPath "Box_1" "resolveBoxID must treat the default Box_1 as auto-indexed"
Assert-FileContains $resolveBoxIDPath "while" "resolveBoxID must avoid duplicate IDs"

$initBoxPath = Join-Path $functionsRoot "fn_initBox.sqf"
Assert-FileContains $initBoxPath "if\s*\(!isServer\)\s*exitWith" "initBox must be server-only"
Assert-FileContains $initBoxPath "RIPGB_Initialized" "initBox must mark initialized boxes"
Assert-FileContains $initBoxPath "RIPGB_fnc_ensureStorageProxy" "initBox must create a storage proxy"
Assert-FileContains $initBoxPath "RIPGB_fnc_publishClientActions" "initBox must publish client actions from the server"
Assert-FileNotContains $initBoxPath "hasInterface" "initBox must not require the addon on clients"
Assert-FileNotContains $initBoxPath "RIPGB_fnc_canShowPlayerAction" "published normal action must not call client RIPGB functions"
Assert-FileNotContains $initBoxPath "RIPGB_fnc_isAdmin" "published admin action must not call client RIPGB functions"

$ensureProxyPath = Join-Path $functionsRoot "fn_ensureStorageProxy.sqf"
Assert-FileContains $ensureProxyPath "if\s*\(!isServer\)\s*exitWith" "ensureStorageProxy must be server-only"
Assert-FileContains $ensureProxyPath "createVehicle" "ensureStorageProxy must create a real inventory proxy"
Assert-FileContains $ensureProxyPath "Box_NATO_Ammo_F" "ensureStorageProxy must use a supply box proxy"
Assert-FileContains $ensureProxyPath "RIPGB_StorageProxy" "ensureStorageProxy must attach the proxy to the physical box"
Assert-FileContains $ensureProxyPath "hideObjectGlobal" "ensureStorageProxy must hide the proxy object"
Assert-FileContains $ensureProxyPath "setMaxLoad" "ensureStorageProxy must expand cargo capacity"
Assert-FileContains $ensureProxyPath "RIPGB_MaxCargoLoad" "ensureStorageProxy must use configured max cargo load"
Assert-FileNotContains $ensureProxyPath "\blockInventory\b" "ensureStorageProxy must not lock the storage proxy because the Gear UI must remain writable"

$canShowPath = Join-Path $functionsRoot "fn_canShowPlayerAction.sqf"
Assert-FileContains $canShowPath "RIPGB_OwnerSteamID" "canShowPlayerAction must inspect owner"
Assert-FileContains $canShowPath "getPlayerUID" "canShowPlayerAction must compare player SteamID"
Assert-FileContains $canShowPath "_owner\s*isEqualTo\s*`"`"" "canShowPlayerAction must show unowned boxes"
Assert-FileContains $canShowPath "_owner\s*isEqualTo\s*_uid" "canShowPlayerAction must show owned boxes to the owner"

$canAccessPath = Join-Path $functionsRoot "fn_canAccessBox.sqf"
Assert-FileContains $canAccessPath "RIPGB_PLAYER_BOX_INDEX" "canAccessBox must enforce one box per SteamID"
Assert-FileContains $canAccessPath "RIPGB_fnc_isAdmin" "canAccessBox must allow whitelist admins"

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
Assert-FileContains $saveAllPath "RIPGB_fnc_ensureStorageProxy" "saveAll must snapshot storage proxies, not physical boxes"
Assert-FileContains $saveAllPath "RIPGB_fnc_saveState" "saveAll must call saveState"

$saveBoxNowPath = Join-Path $functionsRoot "fn_saveBoxNow.sqf"
Assert-FileContains $saveBoxNowPath "if\s*\(!isServer\)\s*exitWith" "saveBoxNow must be server-only"
Assert-FileContains $saveBoxNowPath "RIPGB_fnc_ensureStorageProxy" "saveBoxNow must snapshot the storage proxy"
Assert-FileContains $saveBoxNowPath "RIPGB_fnc_snapshotCargo" "saveBoxNow must snapshot cargo immediately"
Assert-FileContains $saveBoxNowPath "remoteExecutedOwner" "saveBoxNow must validate client cargo submissions against the remote executor"
Assert-FileContains $saveBoxNowPath "RIPGB_fnc_canAccessBox" "saveBoxNow must re-check access before accepting client cargo"
Assert-FileContains $saveBoxNowPath "RIPGB_fnc_restoreCargo" "saveBoxNow must copy accepted client cargo into the server storage proxy"
Assert-FileContains $saveBoxNowPath "RIPGB_OwnerSteamID" "saveBoxNow must choose owner cargo vs seed cargo"
Assert-FileContains $saveBoxNowPath "seedCargo" "saveBoxNow must save seed cargo for unowned boxes"
Assert-FileContains $saveBoxNowPath "`"cargo`"" "saveBoxNow must save owner cargo"
Assert-FileContains $saveBoxNowPath "RIPGB_LastCargoSignature" "saveBoxNow must update the last cargo signature"
Assert-FileContains $saveBoxNowPath "RIPGB_fnc_saveState" "saveBoxNow must persist profileNamespace state"

$monitorPath = Join-Path $functionsRoot "fn_monitorBoxes.sqf"
Assert-FileContains $monitorPath "if\s*\(!isServer\)\s*exitWith" "monitorBoxes must be server-only"
Assert-FileContains $monitorPath "RIPGB_SaveMonitorInterval" "monitorBoxes must use the CBA interval"
Assert-FileContains $monitorPath "RIPGB_fnc_ensureStorageProxy" "monitorBoxes must snapshot storage proxies, not physical boxes"
Assert-FileContains $monitorPath "RIPGB_fnc_snapshotCargo" "monitorBoxes must snapshot cargo"
Assert-FileContains $monitorPath "RIPGB_fnc_saveState" "monitorBoxes must save changed cargo"

$publishPath = Join-Path $functionsRoot "fn_publishClientActions.sqf"
Assert-FileContains $publishPath "if\s*\(!isServer\)\s*exitWith" "publishClientActions must be server-only"
Assert-FileContains $publishPath "remoteExec" "publishClientActions must push action/menu code to clients"
Assert-FileContains $publishPath "addAction" "publishClientActions must add actions on clients"
Assert-FileNotContains $publishPath "\blockInventory\b" "publishClientActions must not lock physical boxes or interfere with other inventory/arsenal actions"
Assert-FileContains $publishPath "RIPGB_fnc_requestOpen" "published action must request server-side validation"
Assert-FileContains $publishPath "RIPGB_AdminSteamIDs" "published action conditions must use synced admin SteamIDs"
Assert-FileContains $publishPath "RIPGB_OwnerSteamID" "published action conditions must use synced owner SteamID"
Assert-FileContains $publishPath "getPlayerUID" "published action conditions must compare player SteamID locally"
Assert-FileNotContains $publishPath "RIPGB_fnc_canShowPlayerAction" "published normal action must not call client RIPGB functions"
Assert-FileNotContains $publishPath "RIPGB_fnc_isAdmin" "published admin action must not call client RIPGB functions"

$requestPath = Join-Path $functionsRoot "fn_requestOpen.sqf"
Assert-FileContains $requestPath "if\s*\(!isServer\)\s*exitWith" "requestOpen must be server-only"
Assert-FileContains $requestPath "RIPGB_fnc_ensureStorageProxy" "requestOpen must open the storage proxy"
Assert-FileContains $requestPath "remoteExec" "requestOpen must command the client from the server"
Assert-FileNotContains $requestPath "\blockInventory\b" "requestOpen must not relock the storage proxy while the Gear UI is open"
Assert-FileContains $requestPath "createVehicleLocal" "requestOpen must open a writable client-local inventory proxy"
Assert-FileContains $requestPath "RIPGB_ClientProxyOffset" "requestOpen must place the temporary client proxy near the player, not inside the physical trigger object"
Assert-FileContains $requestPath "modelToWorld" "requestOpen must derive the temporary proxy position from the player"
Assert-FileContains $requestPath "setPhysicsCollisionFlag\s+false" "requestOpen must disable temporary proxy physics collision"
Assert-FileContains $requestPath "setObjectScale\s+0\.01" "requestOpen must scale the temporary proxy down to avoid visible object conflicts"
Assert-FileContains $requestPath "hideObject\s+true" "requestOpen must hide the temporary proxy immediately after the Gear UI closes"
Assert-FileContains $requestPath "setObjectScale\s+0\.0001" "requestOpen must shrink the temporary proxy before post-close snapshot/delete"
Assert-FileNotContains $requestPath "RIPGB_ClientProxyPosition" "requestOpen must not use a distant proxy position that closes Gear UI"
Assert-FileNotContains $requestPath "\[0,\s*0,\s*10000\]" "requestOpen must not move the temporary proxy far away from the player"
Assert-FileNotContains $requestPath "sleep\s+0\.5" "requestOpen must not leave the temporary proxy visible after the Gear UI closes"
Assert-FileNotContains $requestPath "private\s+_proxyPos\s*=\s*getPosATL\s+_box" "requestOpen must not spawn the temporary client proxy inside the physical trigger object"
Assert-FileNotContains $requestPath "_localProxy\s+setDir\s*\(\s*getDir\s+_box\s*\)" "requestOpen must not align the temporary proxy to the physical trigger object"
Assert-FileContains $requestPath "clearWeaponCargo" "requestOpen must restore cargo into the client-local proxy with local cargo commands"
Assert-FileContains $requestPath "addWeaponCargo" "requestOpen must restore weapons into the client-local proxy"
Assert-FileContains $requestPath "getWeaponCargo" "requestOpen must snapshot client-local cargo after the Gear UI closes"
Assert-FileContains $requestPath "deleteVehicle" "requestOpen must delete the temporary client-local proxy after use"
Assert-FileContains $requestPath "action\s*\[\s*`"Gear`"" "requestOpen must open normal gear inventory on the client"
Assert-FileNotContains $requestPath "action\s*\[\s*`"Gear`"\s*,\s*_storage" "requestOpen must not open Gear directly on the hidden server storage proxy"
Assert-FileContains $requestPath "RIPGB_fnc_saveBoxNow" "requestOpen must request an immediate server save after the inventory closes"
Assert-FileContains $requestPath "systemChat" "requestOpen must send denial messages without client RIPGB functions"
Assert-FileNotContains $requestPath "RIPGB_fnc_allowOpenClient" "requestOpen must not call client RIPGB functions"
Assert-FileNotContains $requestPath "RIPGB_fnc_notifyClient" "requestOpen must not call client RIPGB functions"

$postInitPath = Join-Path $sourceRoot "XEH_postInit.sqf"
Assert-FileContains $postInitPath "RIPGB_fnc_loadState" "postInit must load server state"
Assert-FileContains $postInitPath "RIPGB_fnc_monitorBoxes" "postInit must start monitorBoxes"
Assert-FileContains $postInitPath "addMissionEventHandler\s*\[\s*`"Ended`"" "postInit must save on Ended"
Assert-FileContains $postInitPath "addMissionEventHandler\s*\[\s*`"MPEnded`"" "postInit must save on MPEnded"
Assert-FileNotContains $postInitPath "hasInterface" "postInit must not require the addon on clients"
Assert-FileNotContains $postInitPath "RIPGB_fnc_setupClientGuards" "postInit must not install client RIPGB guards"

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
