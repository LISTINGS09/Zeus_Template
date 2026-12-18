
// [] execVM "f\misc\f_teleportPlayer.sqf";
disableSerialization;

// Close map if open
if (visibleMap) then {
    openMap false;
};

// Create display
private _display = findDisplay 46 createDisplay "RscDisplayEmpty";
uiNamespace setVariable ["Z_RscTeleport", _display];

// Player list
private _list = _display ctrlCreate ["RscListbox", 1500];
_list ctrlSetPosition [-0.3, 0.02, 0.48793, 0.744756];
_list ctrlCommit 0;

// Collect connected players
private _units = if (isMultiplayer) then {
    allPlayers
} else {
    playableUnits + switchableUnits
};

// Collect player information
_units = _units apply {
    [
        str side group _x,
        groupId group _x,
        name _x,
        getPlayerUID _x
    ]
};

// Sort by side, group and name
_units sort true;

// Populate list
{
    _x params ["_side", "_group", "_name", "_uid"];

    private _index = _list lbAdd format [
        "%1 | %2 | %3",
        _side,
        _group,
        _name
    ];

    _list lbSetData [_index, _uid];

    switch (_side) do {
        case "WEST": {
            _list lbSetPicture [
                _index,
                "\a3\Ui_f\data\Map\Markers\NATO\b_unknown.paa"
            ];
            _list lbSetPictureColor [_index, [0, 0.3, 0.6, 1]];
        };

        case "EAST": {
            _list lbSetPicture [
                _index,
                "\a3\Ui_f\data\Map\Markers\NATO\o_unknown.paa"
            ];
            _list lbSetPictureColor [_index, [0.5, 0, 0, 1]];
        };

        case "GUER": {
            _list lbSetPicture [
                _index,
                "\a3\Ui_f\data\Map\Markers\NATO\n_unknown.paa"
            ];
            _list lbSetPictureColor [_index, [0, 0.5, 0, 1]];
        };
    };

} forEach _units;

// Teleport to player button
private _buttonTo = _display ctrlCreate ["RscButtonMenu", -1];
_buttonTo ctrlSetPosition [0.625, 0.2, 0.423497, 0.08];
_buttonTo ctrlCommit 0;
_buttonTo ctrlSetText "Teleport to Player";

_buttonTo ctrlAddEventHandler ["ButtonClick", {
    params ["_ctrl"];

    private _display = ctrlParent _ctrl;
    private _list = _display displayCtrl 1500;
    private _selection = lbCurSel _list;

    if (_selection < 0) exitWith {
        hint "Select a player first.";
    };

    private _uid = _list lbData _selection;

    private _target = allPlayers select {
        getPlayerUID _x == _uid
    };

    if (_target isEqualTo []) exitWith {
        hint "Player is no longer connected.";
    };

    private _unit = _target # 0;

    if (_unit isEqualTo player) exitWith {
        hint "You cannot teleport to yourself.";
    };

    if (!alive _unit) exitWith {
        hint "That player is dead.";
    };

    player setPosATL (getPosATL _unit);
    player setDir (getDir _unit);

    _display closeDisplay 2;
}];

// Teleport player to you button
private _buttonHere = _display ctrlCreate ["RscButtonMenu", -1];
_buttonHere ctrlSetPosition [0.625, 0.31, 0.423497, 0.08];
_buttonHere ctrlCommit 0;
_buttonHere ctrlSetText "Teleport Player to You";

_buttonHere ctrlAddEventHandler ["ButtonClick", {
    params ["_ctrl"];

    private _display = ctrlParent _ctrl;
    private _list = _display displayCtrl 1500;
    private _selection = lbCurSel _list;

    if (_selection < 0) exitWith {
        hint "Select a player first.";
    };

    private _uid = _list lbData _selection;

    private _target = allPlayers select {
        getPlayerUID _x == _uid
    };

    if (_target isEqualTo []) exitWith {
        hint "Player is no longer connected.";
    };

    private _unit = _target # 0;

    if (_unit isEqualTo player) exitWith {
        hint "You cannot teleport yourself.";
    };

    if (!alive _unit) exitWith {
        hint "That player is dead.";
    };

    // Teleport selected player on their own client
    [
        _unit,
        getPosATL player,
        getDir player
    ] remoteExec ["setPosATL", owner _unit];

    _display closeDisplay 2;
}];
