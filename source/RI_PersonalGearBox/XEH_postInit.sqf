if (isServer) then {
    [] call RIPGB_fnc_loadState;
    [] call RIPGB_fnc_monitorBoxes;

    addMissionEventHandler ["Ended", {
        [] call RIPGB_fnc_saveAll;
    }];

    addMissionEventHandler ["MPEnded", {
        [] call RIPGB_fnc_saveAll;
    }];
};

if (hasInterface) then {
    [] call RIPGB_fnc_setupClientGuards;
};
