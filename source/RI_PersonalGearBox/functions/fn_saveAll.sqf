if (!isServer) exitWith {};

if (isNil "RIPGB_BOX_OBJECTS") then { RIPGB_BOX_OBJECTS = createHashMap; };
if (isNil "RIPGB_STATE") then { RIPGB_STATE = createHashMap; };

{
    private _boxID = _x;
    private _box = RIPGB_BOX_OBJECTS getOrDefault [_boxID, objNull];

    if (!isNull _box) then {
        private _storage = [_box, _boxID] call RIPGB_fnc_ensureStorageProxy;
        if (!isNull _storage) then {
            private _snapshot = [_storage] call RIPGB_fnc_snapshotCargo;
            private _state = RIPGB_STATE getOrDefault [_boxID, createHashMap];
            private _owner = _state getOrDefault ["ownerUID", _box getVariable ["RIPGB_OwnerSteamID", ""]];

            _state set ["boxID", _boxID];
            _state set ["ownerUID", _owner];
            if (_owner isEqualTo "") then {
                _state set ["seedCargo", _snapshot];
            } else {
                _state set ["cargo", _snapshot];
            };
            _state set ["lastSignature", str _snapshot];
            RIPGB_STATE set [_boxID, _state];
        };
    };
} forEach keys RIPGB_BOX_OBJECTS;

["saveAll"] call RIPGB_fnc_saveState;
