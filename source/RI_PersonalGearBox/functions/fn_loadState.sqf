if (!isServer) exitWith {};

private _loadedState = profileNamespace getVariable ["RIPGB_State_v1", createHashMap];
if !(_loadedState isEqualType createHashMap) then {
    _loadedState = createHashMap;
};

RIPGB_STATE = _loadedState;
RIPGB_PLAYER_BOX_INDEX = createHashMap;
RIPGB_BOX_OBJECTS = createHashMap;

{
    private _state = RIPGB_STATE get _x;
    if (_state isEqualType createHashMap) then {
        private _owner = _state getOrDefault ["ownerUID", ""];
        if (!(_owner isEqualTo "")) then {
            RIPGB_PLAYER_BOX_INDEX set [_owner, _x];
        };
    };
} forEach keys RIPGB_STATE;

if (missionNamespace getVariable ["RIPGB_DebugLogging", false]) then {
    diag_log format ["[RIPGB] Loaded state. Boxes: %1, owner index: %2", count RIPGB_STATE, count RIPGB_PLAYER_BOX_INDEX];
};
