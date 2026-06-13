private _rawSteamIDs = missionNamespace getVariable ["RIPGB_AdminSteamIDs", ""];

if (_rawSteamIDs isEqualType "") exitWith {
    _rawSteamIDs splitString ",; " select { !(_x isEqualTo "") }
};

if (_rawSteamIDs isEqualType []) exitWith {
    _rawSteamIDs select { _x isEqualType "" && {!(_x isEqualTo "")} }
};

[]
