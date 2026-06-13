if (!hasInterface) exitWith {};

[] spawn {
    waitUntil { !isNull player };

    private _addGuard = {
        params [["_unit", objNull, [objNull]]];
        if (isNull _unit) exitWith {};
        if (_unit getVariable ["RIPGB_InventoryGuardAdded", false]) exitWith {};

        _unit setVariable ["RIPGB_InventoryGuardAdded", true, false];
        _unit addEventHandler ["InventoryOpened", {
            params ["_unit", "_primaryContainer", ["_secondaryContainer", objNull]];

            private _box = objNull;
            {
                if (!isNull _x && {_x getVariable ["RIPGB_Initialized", false]}) exitWith {
                    _box = _x;
                };
            } forEach [_primaryContainer, _secondaryContainer];

            if (isNull _box) exitWith { false };

            private _allowedBox = missionNamespace getVariable ["RIPGB_OpenAllowedBox", objNull];
            private _allowedUntil = missionNamespace getVariable ["RIPGB_OpenAllowedUntil", -1];
            if (_box isEqualTo _allowedBox && {time <= _allowedUntil}) exitWith {
                missionNamespace setVariable ["RIPGB_OpenAllowedUntil", -1, false];
                false
            };

            ["Use the Personal Gear Box action.", 1] call RIPGB_fnc_notifyClient;
            true; // override
        }];

        _unit addEventHandler ["Respawn", {
            [] call RIPGB_fnc_setupClientGuards;
        }];
    };

    [player] call _addGuard;
};
