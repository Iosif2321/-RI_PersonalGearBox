params [["_box", objNull, [objNull]], ["_cargo", createHashMap]];

if (isNull _box) exitWith {};
if !(_cargo isEqualType createHashMap) exitWith {};

clearWeaponCargoGlobal _box;
clearMagazineCargoGlobal _box;
clearItemCargoGlobal _box;
clearBackpackCargoGlobal _box;

private _restoreCargo = {
    params ["_data", "_addCommand"];
    if !(_data isEqualType []) exitWith {};
    if ((count _data) < 2) exitWith {};

    private _classes = _data select 0;
    private _counts = _data select 1;

    {
        private _index = _forEachIndex;
        private _className = _x;
        private _count = _counts param [_index, 0];
        if (_className isEqualType "" && {_count > 0}) then {
            [_box, _className, _count] call _addCommand;
        };
    } forEach _classes;
};

[_cargo getOrDefault ["weapons", [[], []]], { params ["_target", "_className", "_count"]; _target addWeaponCargoGlobal [_className, _count]; }] call _restoreCargo;
[_cargo getOrDefault ["magazines", [[], []]], { params ["_target", "_className", "_count"]; _target addMagazineCargoGlobal [_className, _count]; }] call _restoreCargo;
[_cargo getOrDefault ["items", [[], []]], { params ["_target", "_className", "_count"]; _target addItemCargoGlobal [_className, _count]; }] call _restoreCargo;
[_cargo getOrDefault ["backpacks", [[], []]], { params ["_target", "_className", "_count"]; _target addBackpackCargoGlobal [_className, _count]; }] call _restoreCargo;
