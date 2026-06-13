params [["_box", objNull, [objNull]], ["_unit", player, [objNull]]];

if (isNull _box || {isNull _unit}) exitWith { false };
if (!(_box getVariable ["RIPGB_Initialized", false])) exitWith { false };
if ([_unit] call RIPGB_fnc_isAdmin) exitWith { false };

private _owner = _box getVariable ["RIPGB_OwnerSteamID", ""];
private _uid = getPlayerUID _unit;

(_owner isEqualTo "") || {_owner isEqualTo _uid}
