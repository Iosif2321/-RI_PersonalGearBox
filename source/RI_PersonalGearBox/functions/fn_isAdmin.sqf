params [["_unit", player, [objNull]]];

if (isNull _unit) exitWith { false };

private _allowedSteamIDs = [] call RIPGB_fnc_getAdminSteamIDs;
if ((count _allowedSteamIDs) == 0) exitWith { false };

private _uid = getPlayerUID _unit;
_uid in _allowedSteamIDs
