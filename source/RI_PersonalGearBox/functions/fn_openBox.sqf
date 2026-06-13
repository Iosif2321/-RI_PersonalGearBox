params [["_box", objNull, [objNull]], ["_unit", player, [objNull]], ["_adminOpen", false, [false]]];

if (isNull _box || {isNull _unit}) exitWith {};

[_box, _unit, _adminOpen] remoteExecCall ["RIPGB_fnc_requestOpen", 2];
