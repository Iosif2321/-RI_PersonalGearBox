if (!isServer) exitWith { objNull };

params [["_box", objNull, [objNull]], ["_boxID", "", [""]]];

if (isNull _box || {_boxID isEqualTo ""}) exitWith { objNull };

private _proxy = _box getVariable ["RIPGB_StorageProxy", objNull];
if (isNull _proxy) then {
    _proxy = createVehicle ["Box_NATO_Ammo_F", getPosATL _box, [], 0, "CAN_COLLIDE"];
    _proxy setVariable ["RIPGB_ProxyFor", _boxID, true];
    _box setVariable ["RIPGB_StorageProxy", _proxy, true];

    _proxy hideObjectGlobal true;
    _proxy enableSimulationGlobal false;
    _proxy allowDamage false;
    _proxy lockInventory true;

    if (missionNamespace getVariable ["RIPGB_DebugLogging", false]) then {
        diag_log format ["[RIPGB] Created hidden storage proxy %1 for '%2'.", _proxy, _boxID];
    };
};

private _maxLoad = missionNamespace getVariable ["RIPGB_MaxCargoLoad", 1000000];
if !(_maxLoad isEqualType 0) then { _maxLoad = 1000000; };

_proxy setMaxLoad _maxLoad;
_box setMaxLoad _maxLoad;
[_proxy, true] remoteExec ["lockInventory", 0, format ["RIPGB_proxy_lock_%1", _boxID]];

_proxy
