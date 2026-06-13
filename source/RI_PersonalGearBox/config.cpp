#include "script_component.hpp"

class CfgPatches {
    class RI_PersonalGearBox {
        name = "RI Personal Gear Box";
        author = "RI Team";
        units[] = {"RIPGB_ModulePersonalGearBox"};
        weapons[] = {};
        requiredVersion = 2.00;
        requiredAddons[] = {"cba_main", "cba_settings", "cba_xeh", "A3_Modules_F"};
    };
};

class CfgFactionClasses {
    class NO_CATEGORY;
    class RIPGB_Category: NO_CATEGORY {
        displayName = "RI Personal Gear Box";
    };
};

class CfgRemoteExec {
    class Functions {
        mode = 1;
        jip = 1;
        class RIPGB_fnc_initBox { allowedTargets = 0; };
        class RIPGB_fnc_requestOpen { allowedTargets = 2; };
        class RIPGB_fnc_claimBox { allowedTargets = 2; };
        class RIPGB_fnc_saveState { allowedTargets = 2; };
        class RIPGB_fnc_allowOpenClient { allowedTargets = 0; };
        class RIPGB_fnc_notifyClient { allowedTargets = 0; };
    };
};

class CfgFunctions {
    class RIPGB {
        class PersonalGearBox {
            file = "\RI_PersonalGearBox\functions";
            class initSettings {};
            class modulePersonalGearBox {};
            class initBox {};
            class canShowPlayerAction {};
            class canAccessBox {};
            class openBox {};
            class claimBox {};
            class snapshotCargo {};
            class restoreCargo {};
            class saveState {};
            class loadState {};
            class saveAll {};
            class monitorBoxes {};
            class isAdmin {};
            class requestOpen {};
            class allowOpenClient {};
            class notifyClient {};
            class setupClientGuards {};
        };
    };
};

class Extended_PreInit_EventHandlers {
    class RI_PersonalGearBox {
        init = "call compile preprocessFileLineNumbers '\RI_PersonalGearBox\XEH_preInit.sqf'";
    };
};

class Extended_PostInit_EventHandlers {
    class RI_PersonalGearBox {
        init = "call compile preprocessFileLineNumbers '\RI_PersonalGearBox\XEH_postInit.sqf'";
    };
};

class CfgVehicles {
    class Logic;
    class Module_F: Logic {
        class AttributesBase {
            class Default;
            class Edit;
            class ModuleDescription;
        };
        class ModuleDescription {
            class AnyBrain;
        };
    };

    class RIPGB_ModulePersonalGearBox: Module_F {
        scope = 2;
        displayName = "Personal Gear Box";
        icon = "\A3\ui_f\data\igui\cfg\simpletasks\types\rearm_ca.paa";
        category = "RIPGB_Category";
        function = "RIPGB_fnc_modulePersonalGearBox";
        functionPriority = 1;
        isGlobal = 0;
        isTriggerActivated = 0;
        isDisposable = 1;
        is3DEN = 0;

        class Attributes: AttributesBase {
            class PersonalBoxID: Edit {
                property = "RIPGB_PersonalBoxID";
                displayName = "PersonalBoxID";
                tooltip = "Unique persistent ID for this personal gear box.";
                defaultValue = "'Box_1'";
            };
            class OwnerSteamID: Edit {
                property = "RIPGB_OwnerSteamID";
                displayName = "OwnerSteamID";
                tooltip = "Optional SteamID owner. Leave empty for first-open claim.";
                defaultValue = "''";
            };
            class ModuleDescription: ModuleDescription {};
        };

        class ModuleDescription: ModuleDescription {
            description = "Synchronize this module with exactly one object to turn it into a personal persistent gear box.";
            sync[] = {"AnyVehicle"};
        };
    };
};
