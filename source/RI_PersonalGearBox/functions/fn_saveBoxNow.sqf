if (!isServer) exitWith {};

params [["_box", objNull, [objNull]], ["_reason", "manual", [""]], ["_cargoPacket", [], [[]]], ["_unit", objNull, [objNull]], ["_adminOpen", false, [false]]];

if (isNull _box) exitWith {};
if (!(_box getVariable ["RIPGB_Initialized", false])) exitWith {};

if (isNil "RIPGB_STATE") then { [] call RIPGB_fnc_loadState; };

private _boxID = _box getVariable ["RIPGB_BoxID", ""];
if (_boxID isEqualTo "") exitWith {};

private _storage = [_box, _boxID] call RIPGB_fnc_ensureStorageProxy;
if (isNull _storage) exitWith {};

private _hasCargoPacket = _cargoPacket isEqualType [] && {(count _cargoPacket) >= 4};
if (_hasCargoPacket) then {
    if (isNull _unit) exitWith {
        diag_log format ["[RIPGB] Rejected client cargo save for '%1': unit is null.", _boxID];
    };

    private _requestOwner = remoteExecutedOwner;
    if (_requestOwner != 0 && {owner _unit != _requestOwner}) exitWith {
        diag_log format ["[RIPGB] Rejected client cargo save for '%1': remote owner mismatch.", _boxID];
    };

    private _access = [_box, _unit, _adminOpen] call RIPGB_fnc_canAccessBox;
    if (!(_access param [0, false])) exitWith {
        diag_log format ["[RIPGB] Rejected client cargo save for '%1': %2", _boxID, _access param [1, "access denied"]];
    };
};

private _cargoFromPacket = {
    params [["_packet", [], [[]]]];
    private _cargo = createHashMap;
    _cargo set ["weapons", _packet param [0, [[], []]]];
    _cargo set ["magazines", _packet param [1, [[], []]]];
    _cargo set ["items", _packet param [2, [[], []]]];
    _cargo set ["backpacks", _packet param [3, [[], []]]];
    _cargo
};

private _snapshot = if (_hasCargoPacket) then {
    [_cargoPacket] call _cargoFromPacket
} else {
    [_storage] call RIPGB_fnc_snapshotCargo
};

if (_hasCargoPacket) then {
    [_storage, _snapshot] call RIPGB_fnc_restoreCargo;
};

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
