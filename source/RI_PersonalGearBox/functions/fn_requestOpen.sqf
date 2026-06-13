if (!isServer) exitWith {};

params [["_box", objNull, [objNull]], ["_unit", objNull, [objNull]], ["_adminOpen", false, [false]]];

if (isNull _box || {isNull _unit}) exitWith {};

private _access = [_box, _unit, _adminOpen] call RIPGB_fnc_canAccessBox;
_access params [["_allowed", false], ["_message", ""], ["_mode", ""]];

if (!_allowed) exitWith {
    if (!(_message isEqualTo "")) then {
        [_message, 1] remoteExecCall ["RIPGB_fnc_notifyClient", owner _unit];
    };
};

if (_mode isEqualTo "claim") then {
    private _claimed = [_box, _unit] call RIPGB_fnc_claimBox;
    if (!_claimed) exitWith {
        ["You already have a personal gear box in this mission.", 1] remoteExecCall ["RIPGB_fnc_notifyClient", owner _unit];
    };
};

private _boxID = _box getVariable ["RIPGB_BoxID", ""];
private _state = RIPGB_STATE getOrDefault [_boxID, createHashMap];
private _owner = _state getOrDefault ["ownerUID", _box getVariable ["RIPGB_OwnerSteamID", ""]];
private _cargoToRestore = if (_owner isEqualTo "") then {
    _state getOrDefault ["seedCargo", [_box] call RIPGB_fnc_snapshotCargo]
} else {
    _state getOrDefault ["cargo", [_box] call RIPGB_fnc_snapshotCargo]
};

[_box, _cargoToRestore] call RIPGB_fnc_restoreCargo;
_box setVariable ["RIPGB_LastCargoSignature", str ([_box] call RIPGB_fnc_snapshotCargo), false];

[_box] remoteExecCall ["RIPGB_fnc_allowOpenClient", owner _unit];
