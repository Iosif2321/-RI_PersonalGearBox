if (!isServer) exitWith { "" };

params [["_rawBoxID", "", [""]], ["_box", objNull, [objNull]]];

if (isNil "RIPGB_MODULE_INDEX") then { RIPGB_MODULE_INDEX = 0; };
if (isNil "RIPGB_REGISTERED_BOX_IDS") then { RIPGB_REGISTERED_BOX_IDS = createHashMap; };

RIPGB_MODULE_INDEX = RIPGB_MODULE_INDEX + 1;

private _baseID = _rawBoxID;
if (_baseID isEqualTo "" || {_baseID isEqualTo "Box_1"}) then {
    _baseID = format ["Box_%1", RIPGB_MODULE_INDEX];
};

private _resolvedID = _baseID;
private _suffix = 2;
while { RIPGB_REGISTERED_BOX_IDS getOrDefault [_resolvedID, false] } do {
    _resolvedID = format ["%1_%2", _baseID, _suffix];
    _suffix = _suffix + 1;
};

RIPGB_REGISTERED_BOX_IDS set [_resolvedID, true];

if (missionNamespace getVariable ["RIPGB_DebugLogging", false]) then {
    diag_log format ["[RIPGB] Resolved module %1 PersonalBoxID '%2' to '%3'.", _box, _rawBoxID, _resolvedID];
};

_resolvedID
