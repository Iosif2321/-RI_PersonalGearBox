params [["_box", objNull, [objNull]], ["_boxID", "", [""]], ["_ownerSteamID", "", [""]]];

if (isNull _box || {_boxID isEqualTo ""}) exitWith {};

_box setVariable ["RIPGB_Initialized", true, true];
_box setVariable ["RIPGB_BoxID", _boxID, true];

if (isServer) then {
    if (isNil "RIPGB_STATE") then { [] call RIPGB_fnc_loadState; };
    if (isNil "RIPGB_BOX_OBJECTS") then { RIPGB_BOX_OBJECTS = createHashMap; };

    RIPGB_BOX_OBJECTS set [_boxID, _box];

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

    [_box, _cargoToRestore] call RIPGB_fnc_restoreCargo;
    _box setVariable ["RIPGB_LastCargoSignature", str ([_box] call RIPGB_fnc_snapshotCargo), false];
    [_boxID] call RIPGB_fnc_saveState;
} else {
    if (isNil {_box getVariable "RIPGB_OwnerSteamID"}) then {
        _box setVariable ["RIPGB_OwnerSteamID", _ownerSteamID, false];
    };
};

if (hasInterface && {!(_box getVariable ["RIPGB_ActionsAdded", false])}) then {
    _box setVariable ["RIPGB_ActionsAdded", true, false];

    _box addAction [
        "Open Personal Gear Box",
        {
            params ["_target", "_caller"];
            [_target, _caller, false] call RIPGB_fnc_openBox;
        },
        nil,
        1.5,
        true,
        true,
        "",
        "alive _target && {_target getVariable ['RIPGB_Initialized', false]} && {_target distance _this < 5} && {[_target, _this] call RIPGB_fnc_canShowPlayerAction}",
        5
    ];

    _box addAction [
        "[Admin] Open Personal Gear Box",
        {
            params ["_target", "_caller"];
            [_target, _caller, true] call RIPGB_fnc_openBox;
        },
        nil,
        1.4,
        true,
        true,
        "",
        "alive _target && {_target getVariable ['RIPGB_Initialized', false]} && {_target distance _this < 5} && {[_this] call RIPGB_fnc_isAdmin}",
        5
    ];
};
