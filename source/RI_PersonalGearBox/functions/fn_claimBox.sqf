if (!isServer) exitWith { false };

params [["_box", objNull, [objNull]], ["_unit", objNull, [objNull]]];

if (isNull _box || {isNull _unit}) exitWith { false };
if (!(_box getVariable ["RIPGB_Initialized", false])) exitWith { false };

if (isNil "RIPGB_STATE") then { [] call RIPGB_fnc_loadState; };
if (isNil "RIPGB_PLAYER_BOX_INDEX") then { RIPGB_PLAYER_BOX_INDEX = createHashMap; };

private _uid = getPlayerUID _unit;
private _boxID = _box getVariable ["RIPGB_BoxID", ""];
private _owner = _box getVariable ["RIPGB_OwnerSteamID", ""];

if (_uid isEqualTo "" || {_boxID isEqualTo ""}) exitWith { false };
if (!(_owner isEqualTo "") && {!(_owner isEqualTo _uid)}) exitWith { false };

private _existingBoxID = RIPGB_PLAYER_BOX_INDEX getOrDefault [_uid, ""];
if (!(_existingBoxID isEqualTo "") && {!(_existingBoxID isEqualTo _boxID)}) exitWith { false };

private _state = RIPGB_STATE getOrDefault [_boxID, createHashMap];
private _storage = [_box, _boxID] call RIPGB_fnc_ensureStorageProxy;
if (isNull _storage) exitWith { false };
private _cargo = _state getOrDefault ["seedCargo", [_storage] call RIPGB_fnc_snapshotCargo];

_state set ["boxID", _boxID];
_state set ["ownerUID", _uid];
_state set ["cargo", _cargo];
_state set ["seedCargo", _cargo];
_state set ["lastSignature", str _cargo];
RIPGB_STATE set [_boxID, _state];
RIPGB_PLAYER_BOX_INDEX set [_uid, _boxID];

_box setVariable ["RIPGB_OwnerSteamID", _uid, true];
_box setVariable ["RIPGB_LastCargoSignature", str _cargo, false];

[_boxID] call RIPGB_fnc_saveState;
true
