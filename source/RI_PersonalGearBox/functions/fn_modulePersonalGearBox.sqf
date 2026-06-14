params ["_logic", "_units", "_activated"];

if (!_activated) exitWith {};
if (!isServer) exitWith {};

private _rawBoxID = _logic getVariable ["PersonalBoxID", ""];
private _ownerSteamID = _logic getVariable ["OwnerSteamID", ""];
private _syncedObjects = synchronizedObjects _logic;

if (count _syncedObjects != 1) exitWith {
    diag_log format ["[RIPGB] Module %1 with PersonalBoxID '%2' must be synchronized with exactly one object. Found: %3", _logic, _rawBoxID, count _syncedObjects];
    deleteVehicle _logic;
};

private _box = _syncedObjects select 0;
if (isNull _box) exitWith {
    diag_log format ["[RIPGB] Module %1 with PersonalBoxID '%2' has a null synchronized object.", _logic, _boxID];
    deleteVehicle _logic;
};

private _boxID = [_rawBoxID, _box] call RIPGB_fnc_resolveBoxID;
if (_boxID isEqualTo "") exitWith {
    diag_log format ["[RIPGB] Module %1 could not resolve a PersonalBoxID.", _logic];
    deleteVehicle _logic;
};

if (missionNamespace getVariable ["RIPGB_DebugLogging", false]) then {
    diag_log format ["[RIPGB] Initializing box %1 with raw PersonalBoxID '%2', resolved ID '%3', and owner '%4'.", _box, _rawBoxID, _boxID, _ownerSteamID];
};

[_box, _boxID, _ownerSteamID] call RIPGB_fnc_initBox;
deleteVehicle _logic;
