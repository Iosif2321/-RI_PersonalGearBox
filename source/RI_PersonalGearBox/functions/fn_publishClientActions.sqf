if (!isServer) exitWith {};

params [["_box", objNull, [objNull]]];

if (isNull _box) exitWith {};
if (!(_box getVariable ["RIPGB_Initialized", false])) exitWith {};

private _boxID = _box getVariable ["RIPGB_BoxID", ""];
if (_boxID isEqualTo "") exitWith {};

private _adminSteamIDs = [] call RIPGB_fnc_getAdminSteamIDs;
_box setVariable ["RIPGB_AdminSteamIDs", _adminSteamIDs, true];
[_box, true] remoteExec ["lockInventory", 0, format ["RIPGB_lock_%1", _boxID]];

if (_box getVariable ["RIPGB_ClientActionsPublished", false]) exitWith {};
_box setVariable ["RIPGB_ClientActionsPublished", true, false];

private _normalCondition = "alive _target && {_target getVariable ['RIPGB_Initialized', false]} && {_target distance _this < 5} && {private _uid = getPlayerUID _this; private _owner = _target getVariable ['RIPGB_OwnerSteamID', '']; private _admins = _target getVariable ['RIPGB_AdminSteamIDs', []]; !(_uid in _admins) && {(_owner isEqualTo '') || {_owner isEqualTo _uid}}}";
private _adminCondition = "alive _target && {_target getVariable ['RIPGB_Initialized', false]} && {_target distance _this < 5} && {private _uid = getPlayerUID _this; private _admins = _target getVariable ['RIPGB_AdminSteamIDs', []]; _uid in _admins}";

private _normalAction = [
    "Open Personal Gear Box",
    {
        params ["_target", "_caller"];
        [_target, _caller, false] remoteExecCall ["RIPGB_fnc_requestOpen", 2];
    },
    nil,
    1.5,
    true,
    true,
    "",
    _normalCondition,
    5
];

private _adminAction = [
    "[Admin] Open Personal Gear Box",
    {
        params ["_target", "_caller"];
        [_target, _caller, true] remoteExecCall ["RIPGB_fnc_requestOpen", 2];
    },
    nil,
    1.4,
    true,
    true,
    "",
    _adminCondition,
    5
];

[_box, _normalAction] remoteExec ["addAction", 0, format ["RIPGB_action_%1_normal", _boxID]];
[_box, _adminAction] remoteExec ["addAction", 0, format ["RIPGB_action_%1_admin", _boxID]];
