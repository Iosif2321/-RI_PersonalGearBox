params [["_unit", player, [objNull]]];

if (isNull _unit) exitWith { false };

private _rawSteamIDs = missionNamespace getVariable ["RIPGB_AdminSteamIDs", ""];
private _allowedSteamIDs = [];

if (_rawSteamIDs isEqualType "") then {
    _allowedSteamIDs = _rawSteamIDs splitString ",; " select { !(_x isEqualTo "") };
} else {
    if (_rawSteamIDs isEqualType []) then {
        _allowedSteamIDs = _rawSteamIDs select { _x isEqualType "" && {!(_x isEqualTo "")} };
    };
};

if ((count _allowedSteamIDs) == 0) exitWith { false };

private _uid = getPlayerUID _unit;
_uid in _allowedSteamIDs
