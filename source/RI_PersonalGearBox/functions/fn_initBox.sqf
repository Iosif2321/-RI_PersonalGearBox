params [["_box", objNull, [objNull]], ["_boxID", "", [""]], ["_ownerSteamID", "", [""]]];

if (!isServer) exitWith {};
if (isNull _box || {_boxID isEqualTo ""}) exitWith {};

_box setVariable ["RIPGB_Initialized", true, true];
_box setVariable ["RIPGB_BoxID", _boxID, true];

if (isNil "RIPGB_STATE") then { [] call RIPGB_fnc_loadState; };
if (isNil "RIPGB_BOX_OBJECTS") then { RIPGB_BOX_OBJECTS = createHashMap; };

RIPGB_BOX_OBJECTS set [_boxID, _box];
private _storage = [_box, _boxID] call RIPGB_fnc_ensureStorageProxy;
if (isNull _storage) exitWith {
    diag_log format ["[RIPGB] Could not create storage proxy for '%1'.", _boxID];
};

private _state = RIPGB_STATE getOrDefault [_boxID, createHashMap];
private _hasSavedState = count _state > 0;
private _seedCargo = [_box] call RIPGB_fnc_snapshotCargo;

if (!_hasSavedState) then {
    _state set ["boxID", _boxID];
    _state set ["ownerUID", _ownerSteamID];
    _state set ["seedCargo", _seedCargo];
    _state set ["cargo", _seedCargo];
    _state set ["lastSignature", str _seedCargo];
    RIPGB_STATE set [_boxID, _state];
};

private _owner = _state getOrDefault ["ownerUID", _ownerSteamID];
_box setVariable ["RIPGB_OwnerSteamID", _owner, true];

if (!(_owner isEqualTo "")) then {
    RIPGB_PLAYER_BOX_INDEX set [_owner, _boxID];
};

private _cargoToRestore = if (_owner isEqualTo "") then {
    _state getOrDefault ["seedCargo", _seedCargo]
} else {
    _state getOrDefault ["cargo", _seedCargo]
};

[_storage, _cargoToRestore] call RIPGB_fnc_restoreCargo;
[_box, createHashMap] call RIPGB_fnc_restoreCargo;
_box setVariable ["RIPGB_LastCargoSignature", str ([_storage] call RIPGB_fnc_snapshotCargo), false];
[_boxID] call RIPGB_fnc_saveState;
[_box] call RIPGB_fnc_publishClientActions;
