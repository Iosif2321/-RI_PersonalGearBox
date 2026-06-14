if (!isServer) exitWith {};

params [["_box", objNull, [objNull]], ["_reason", "manual", [""]]];

if (isNull _box) exitWith {};
if (!(_box getVariable ["RIPGB_Initialized", false])) exitWith {};

if (isNil "RIPGB_STATE") then { [] call RIPGB_fnc_loadState; };

private _boxID = _box getVariable ["RIPGB_BoxID", ""];
if (_boxID isEqualTo "") exitWith {};

private _storage = [_box, _boxID] call RIPGB_fnc_ensureStorageProxy;
if (isNull _storage) exitWith {};

private _snapshot = [_storage] call RIPGB_fnc_snapshotCargo;
private _state = RIPGB_STATE getOrDefault [_boxID, createHashMap];
private _owner = _state getOrDefault ["ownerUID", _box getVariable ["RIPGB_OwnerSteamID", ""]];

_state set ["boxID", _boxID];
_state set ["ownerUID", _owner];
if (_owner isEqualTo "") then {
    _state set ["seedCargo", _snapshot];
} else {
    _state set ["cargo", _snapshot];
};
_state set ["lastSignature", str _snapshot];
RIPGB_STATE set [_boxID, _state];

_box setVariable ["RIPGB_LastCargoSignature", str _snapshot, false];
[_boxID] call RIPGB_fnc_saveState;

if (missionNamespace getVariable ["RIPGB_DebugLogging", false]) then {
    diag_log format ["[RIPGB] Immediate save for '%1' after %2. Owner: '%3'.", _boxID, _reason, _owner];
};
