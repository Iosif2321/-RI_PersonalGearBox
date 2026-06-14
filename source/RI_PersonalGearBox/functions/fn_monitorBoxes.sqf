if (!isServer) exitWith {};
if (missionNamespace getVariable ["RIPGB_MonitorStarted", false]) exitWith {};

missionNamespace setVariable ["RIPGB_MonitorStarted", true];

[] spawn {
    while { true } do {
        private _interval = missionNamespace getVariable ["RIPGB_SaveMonitorInterval", 2];
        if !(_interval isEqualType 0) then { _interval = 2; };
        sleep (_interval max 0.5);

        if (isNil "RIPGB_BOX_OBJECTS") then { RIPGB_BOX_OBJECTS = createHashMap; };
        if (isNil "RIPGB_STATE") then { RIPGB_STATE = createHashMap; };

        private _changed = false;

        {
            private _boxID = _x;
            private _box = RIPGB_BOX_OBJECTS getOrDefault [_boxID, objNull];

            if (!isNull _box) then {
                [_box] call RIPGB_fnc_publishClientActions;

                private _storage = [_box, _boxID] call RIPGB_fnc_ensureStorageProxy;
                if (!isNull _storage) then {
                    private _snapshot = [_storage] call RIPGB_fnc_snapshotCargo;
                    private _signature = str _snapshot;
                    private _lastSignature = _box getVariable ["RIPGB_LastCargoSignature", ""];

                    if (!(_signature isEqualTo _lastSignature)) then {
                        private _state = RIPGB_STATE getOrDefault [_boxID, createHashMap];
                        private _owner = _state getOrDefault ["ownerUID", _box getVariable ["RIPGB_OwnerSteamID", ""]];

                        _state set ["boxID", _boxID];
                        _state set ["ownerUID", _owner];
                        if (_owner isEqualTo "") then {
                            _state set ["seedCargo", _snapshot];
                        } else {
                            _state set ["cargo", _snapshot];
                        };
                        _state set ["lastSignature", _signature];
                        RIPGB_STATE set [_boxID, _state];
                        _box setVariable ["RIPGB_LastCargoSignature", _signature, false];
                        _changed = true;

                        if (missionNamespace getVariable ["RIPGB_DebugLogging", false]) then {
                            diag_log format ["[RIPGB] Cargo changed for '%1'.", _boxID];
                        };
                    };
                };
            };
        } forEach keys RIPGB_BOX_OBJECTS;

        if (_changed) then {
            ["monitorBoxes"] call RIPGB_fnc_saveState;
        };
    };
};
