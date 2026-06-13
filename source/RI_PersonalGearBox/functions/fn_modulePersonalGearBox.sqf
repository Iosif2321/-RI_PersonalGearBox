params ["_logic", "_units", "_activated"];

if (!_activated) exitWith {};
if (!isServer) exitWith {};

private _boxID = _logic getVariable ["PersonalBoxID", ""];
private _ownerSteamID = _logic getVariable ["OwnerSteamID", ""];
private _syncedObjects = synchronizedObjects _logic;

if (count _syncedObjects != 1) exitWith {
    diag_log format ["[RIPGB] Module %1 with PersonalBoxID '%2' must be synchronized with exactly one object. Found: %3", _logic, _boxID, count _syncedObjects];
    deleteVehicle _logic;
};

if (_boxID isEqualTo "") exitWith {
    diag_log format ["[RIPGB] Module %1 has empty PersonalBoxID and was not initialized.", _logic];
    deleteVehicle _logic;
};

private _box = _syncedObjects select 0;
if (isNull _box) exitWith {
    diag_log format ["[RIPGB] Module %1 with PersonalBoxID '%2' has a null synchronized object.", _logic, _boxID];
    deleteVehicle _logic;
};

if (missionNamespace getVariable ["RIPGB_DebugLogging", false]) then {
    diag_log format ["[RIPGB] Initializing box %1 with PersonalBoxID '%2' and owner '%3'.", _box, _boxID, _ownerSteamID];
};

[_box, _boxID, _ownerSteamID] remoteExecCall ["RIPGB_fnc_initBox", 0, format ["RIPGB_init_%1", _boxID]];
deleteVehicle _logic;
