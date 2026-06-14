if (!isServer) exitWith {};

params [["_box", objNull, [objNull]], ["_unit", objNull, [objNull]], ["_adminOpen", false, [false]]];

if (isNull _box || {isNull _unit}) exitWith {};

private _clientOwner = owner _unit;
private _sendMessage = {
    params [["_message", "", [""]], ["_targetOwner", 0, [0]]];
    if (_message isEqualTo "" || {_targetOwner isEqualTo 0}) exitWith {};
    _message remoteExecCall ["systemChat", _targetOwner];
    _message remoteExecCall ["hint", _targetOwner];
};

private _access = [_box, _unit, _adminOpen] call RIPGB_fnc_canAccessBox;
_access params [["_allowed", false], ["_message", ""], ["_mode", ""]];

if (!_allowed) exitWith {
    if (!(_message isEqualTo "")) then {
        [_message, _clientOwner] call _sendMessage;
    };
};

if (_mode isEqualTo "claim") then {
    private _claimed = [_box, _unit] call RIPGB_fnc_claimBox;
    if (!_claimed) exitWith {
        ["You already have a personal gear box in this mission.", _clientOwner] call _sendMessage;
    };
};

private _boxID = _box getVariable ["RIPGB_BoxID", ""];
private _storage = [_box, _boxID] call RIPGB_fnc_ensureStorageProxy;
if (isNull _storage) exitWith {
    ["Personal gear box storage proxy is not available.", _clientOwner] call _sendMessage;
};

private _state = RIPGB_STATE getOrDefault [_boxID, createHashMap];
private _owner = _state getOrDefault ["ownerUID", _box getVariable ["RIPGB_OwnerSteamID", ""]];
private _cargoToRestore = if (_owner isEqualTo "") then {
    _state getOrDefault ["seedCargo", [_storage] call RIPGB_fnc_snapshotCargo]
} else {
    _state getOrDefault ["cargo", [_storage] call RIPGB_fnc_snapshotCargo]
};

[_storage, _cargoToRestore] call RIPGB_fnc_restoreCargo;
_box setVariable ["RIPGB_LastCargoSignature", str ([_storage] call RIPGB_fnc_snapshotCargo), false];

[[_box, _storage], {
    params [["_box", objNull, [objNull]], ["_storage", objNull, [objNull]]];
    if (isNull _box || {isNull _storage}) exitWith {};

    _storage lockInventory false;
    player action ["Gear", _storage];

    private _deadline = time + 2;
    waitUntil {
        sleep 0.05;
        !(isNull findDisplay 602) || {time > _deadline}
    };
    waitUntil {
        sleep 0.25;
        isNull findDisplay 602
    };

    sleep 0.5;
    [_box, "clientClose"] remoteExecCall ["RIPGB_fnc_saveBoxNow", 2];
    _storage lockInventory true;
}] remoteExec ["spawn", _clientOwner];
