params [["_box", objNull, [objNull]], ["_unit", objNull, [objNull]], ["_adminOpen", false, [false]]];

if (isNull _box || {isNull _unit}) exitWith { [false, "Personal gear box is not available.", ""] };
if (!(_box getVariable ["RIPGB_Initialized", false])) exitWith { [false, "This object is not an initialized personal gear box.", ""] };

if (_adminOpen && {[_unit] call RIPGB_fnc_isAdmin}) exitWith { [true, "", "admin"] };
if (_adminOpen) exitWith { [false, "You are not whitelisted for admin gear box access.", ""] };

if (isNil "RIPGB_PLAYER_BOX_INDEX") then { RIPGB_PLAYER_BOX_INDEX = createHashMap; };

private _boxID = _box getVariable ["RIPGB_BoxID", ""];
private _owner = _box getVariable ["RIPGB_OwnerSteamID", ""];
private _uid = getPlayerUID _unit;

if (_uid isEqualTo "") exitWith { [false, "Player SteamID is not available.", ""] };
if (_owner isEqualTo _uid) exitWith { [true, "", "owner"] };

if (_owner isEqualTo "") exitWith {
    private _existingBoxID = RIPGB_PLAYER_BOX_INDEX getOrDefault [_uid, ""];
    if (_existingBoxID isEqualTo "" || {_existingBoxID isEqualTo _boxID}) exitWith { [true, "", "claim"] };
    [false, format ["You already have a personal gear box: %1.", _existingBoxID], ""]
};

[false, "This personal gear box belongs to another player.", ""]
