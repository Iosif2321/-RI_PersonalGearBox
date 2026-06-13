params [["_message", "", [""]], ["_level", 0, [0]]];

if (!hasInterface || {_message isEqualTo ""}) exitWith {};

systemChat _message;
if (_level > 0) then {
    hint _message;
};
