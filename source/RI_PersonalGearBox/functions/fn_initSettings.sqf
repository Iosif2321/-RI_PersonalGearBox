missionNamespace setVariable ["RIPGB_AdminSteamIDs", ""];
missionNamespace setVariable ["RIPGB_SaveMonitorInterval", 2];
missionNamespace setVariable ["RIPGB_MaxCargoLoad", 1000000];
missionNamespace setVariable ["RIPGB_DebugLogging", false];

if (isNil "CBA_fnc_addSetting") exitWith {
    diag_log "[RIPGB] CBA settings function is not available; using defaults.";
};

[
    "RIPGB_AdminSteamIDs",
    "EDITBOX",
    ["Admin SteamIDs", "Comma, semicolon, or space separated SteamIDs with access to every personal gear box."],
    "RI Personal Gear Box",
    "",
    1,
    {}
] call CBA_fnc_addSetting;

[
    "RIPGB_SaveMonitorInterval",
    "SLIDER",
    ["Save monitor interval", "Seconds between cargo snapshot checks on initialized personal gear boxes."],
    "RI Personal Gear Box",
    [0.5, 60, 2, 1],
    1,
    {}
] call CBA_fnc_addSetting;

[
    "RIPGB_MaxCargoLoad",
    "SLIDER",
    ["Max cargo load", "Maximum load assigned to hidden storage proxies for personal gear boxes."],
    "RI Personal Gear Box",
    [1000, 1000000, 1000000, 0],
    1,
    {}
] call CBA_fnc_addSetting;

[
    "RIPGB_DebugLogging",
    "CHECKBOX",
    ["Debug logging", "Write detailed RIPGB diagnostic messages to the RPT log."],
    "RI Personal Gear Box",
    false,
    1,
    {}
] call CBA_fnc_addSetting;
