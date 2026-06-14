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

private _cargoPacket = [
    _cargoToRestore getOrDefault ["weapons", [[], []]],
    _cargoToRestore getOrDefault ["magazines", [[], []]],
    _cargoToRestore getOrDefault ["items", [[], []]],
    _cargoToRestore getOrDefault ["backpacks", [[], []]]
];

private _maxLoad = missionNamespace getVariable ["RIPGB_MaxCargoLoad", 1000000];
if !(_maxLoad isEqualType 0) then { _maxLoad = 1000000; };

[[_box, _cargoPacket, _maxLoad, _adminOpen], {
    params [["_box", objNull, [objNull]], ["_cargoPacket", [], [[]]], ["_maxLoad", 1000000, [0]], ["_adminOpen", false, [false]]];
    if (isNull _box) exitWith {};

    private _restoreCargoLocal = {
        params [["_container", objNull, [objNull]], ["_packet", [], [[]]]];
        if (isNull _container) exitWith {};

        clearWeaponCargo _container;
        clearMagazineCargo _container;
        clearItemCargo _container;
        clearBackpackCargo _container;

        private _restoreCargoType = {
            params [["_container", objNull, [objNull]], ["_data", [[], []], [[]]], ["_addCommand", {}, [{}]]];
            if (isNull _container || {(count _data) < 2}) exitWith {};

            private _classes = _data select 0;
            private _counts = _data select 1;

            {
                private _index = _forEachIndex;
                private _className = _x;
                private _count = _counts param [_index, 0];
                if (_className isEqualType "" && {_count > 0}) then {
                    [_container, _className, _count] call _addCommand;
                };
            } forEach _classes;
        };

        [_container, _packet param [0, [[], []]], { params ["_target", "_className", "_count"]; _target addWeaponCargo [_className, _count]; }] call _restoreCargoType;
        [_container, _packet param [1, [[], []]], { params ["_target", "_className", "_count"]; _target addMagazineCargo [_className, _count]; }] call _restoreCargoType;
        [_container, _packet param [2, [[], []]], { params ["_target", "_className", "_count"]; _target addItemCargo [_className, _count]; }] call _restoreCargoType;
        [_container, _packet param [3, [[], []]], { params ["_target", "_className", "_count"]; _target addBackpackCargo [_className, _count]; }] call _restoreCargoType;
    };

    private _snapshotCargoLocal = {
        params [["_container", objNull, [objNull]]];
        if (isNull _container) exitWith { [[[], []], [[], []], [[], []], [[], []]] };
        [getWeaponCargo _container, getMagazineCargo _container, getItemCargo _container, getBackpackCargo _container]
    };

    private _proxyOffset = missionNamespace getVariable ["RIPGB_ClientProxyOffset", [0, 0, -0.75]];
    if !(_proxyOffset isEqualType [] && {(count _proxyOffset) >= 3}) then {
        _proxyOffset = [0, 0, -0.75];
    };

    private _proxyPos = player modelToWorld _proxyOffset;
    private _localProxy = createVehicleLocal ["Box_NATO_Ammo_F", _proxyPos, [], 0, "CAN_COLLIDE"];
    if (isNull _localProxy) exitWith {
        "Personal gear box local inventory proxy is not available." call BIS_fnc_error;
    };

    _localProxy setPosATL _proxyPos;
    _localProxy setPhysicsCollisionFlag false;
    _localProxy setObjectScale 0.01;
    _localProxy allowDamage false;
    _localProxy setMaxLoad _maxLoad;
    [_localProxy, _cargoPacket] call _restoreCargoLocal;

    player action ["Gear", _localProxy];

    private _deadline = time + 2;
    waitUntil {
        sleep 0.05;
        !(isNull findDisplay 602) || {time > _deadline}
    };
    waitUntil {
        _proxyPos = player modelToWorld _proxyOffset;
        _localProxy setPosATL _proxyPos;
        _localProxy setPhysicsCollisionFlag false;
        _localProxy setObjectScale 0.01;
        sleep 0.02;
        isNull findDisplay 602
    };

    _localProxy hideObject true;
    _localProxy setObjectScale 0.0001;
    _localProxy setPhysicsCollisionFlag false;
    private _snapshot = [_localProxy] call _snapshotCargoLocal;
    deleteVehicle _localProxy;
    [_box, "clientClose", _snapshot, player, _adminOpen] remoteExecCall ["RIPGB_fnc_saveBoxNow", 2];
}] remoteExec ["spawn", _clientOwner];
