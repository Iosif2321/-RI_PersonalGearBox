params [["_box", objNull, [objNull]]];

private _cargo = createHashMap;
if (isNull _box) exitWith { _cargo };

_cargo set ["weapons", getWeaponCargo _box];
_cargo set ["magazines", getMagazineCargo _box];
_cargo set ["items", getItemCargo _box];
_cargo set ["backpacks", getBackpackCargo _box];

_cargo
