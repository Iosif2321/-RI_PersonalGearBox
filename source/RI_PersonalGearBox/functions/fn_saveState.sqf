if (!isServer) exitWith {};

params [["_boxID", "", [""]]];

if (isNil "RIPGB_STATE") then { RIPGB_STATE = createHashMap; };

profileNamespace setVariable ["RIPGB_State_v1", RIPGB_STATE];
saveProfileNamespace;

if (missionNamespace getVariable ["RIPGB_DebugLogging", false]) then {
    diag_log format ["[RIPGB] Saved state. Box hint: '%1'. Boxes: %2", _boxID, count RIPGB_STATE];
};
