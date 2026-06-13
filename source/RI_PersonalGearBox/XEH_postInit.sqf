if (!isServer) exitWith {};

[] call RIPGB_fnc_loadState;
[] call RIPGB_fnc_monitorBoxes;

addMissionEventHandler ["Ended", {
    [] call RIPGB_fnc_saveAll;
}];

addMissionEventHandler ["MPEnded", {
    [] call RIPGB_fnc_saveAll;
}];
