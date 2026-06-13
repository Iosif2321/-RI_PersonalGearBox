params [["_box", objNull, [objNull]]];

if (!hasInterface || {isNull _box}) exitWith {};

missionNamespace setVariable ["RIPGB_OpenAllowedBox", _box, false];
missionNamespace setVariable ["RIPGB_OpenAllowedUntil", time + 5, false];

player action ["Gear", _box];
