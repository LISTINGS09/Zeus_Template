FAR_fnc_unitInit = {
	params [["_unit", objNull]];

	if (isNull _unit || {!local _unit}) exitWith { false };

	// Remove previous event handlers from this unit.
	private _hd = _unit getVariable ["FAR_EHID_HandleDamage", -1];
	if (_hd >= 0) then {
		_unit removeEventHandler ["HandleDamage", _hd];
	};

	private _killed = _unit getVariable ["FAR_EHID_HandleDeath", -1];
	if (_killed >= 0) then {
		_unit removeEventHandler ["Killed", _killed];
	};

	// Register event handlers.
	_hd = _unit addEventHandler ["HandleDamage", FAR_fnc_HandleDamage];
	_unit setVariable ["FAR_EHID_HandleDamage", _hd];

	_killed = _unit addEventHandler ["Killed", FAR_fnc_HandleDeath];
	_unit setVariable ["FAR_EHID_HandleDeath", _killed];

	// Initialise medical variables.
	_unit setVariable ["FAR_var_isDragged", false, true];
	_unit setVariable ["FAR_var_isDragging", false, true];
	_unit setVariable ["FAR_var_isStable", false, true];
	//_unit setVariable ["FAR_var_timer", FAR_var_BleedOut];

	_unit setVariable [
		"FAR_var_markerName",
		if (isPlayer _unit) then {profileName} else {name _unit},
		true
	];

	if (isPlayer _unit) then {
		private _marker = format ["FAR_MKR_%1", profileName];
		if (getMarkerType _marker != "") then {
			deleteMarker _marker;
		};
	};

	// Player-specific initialisation.
	if (!isPlayer _unit) exitWith { true };

	FAR_var_timer = FAR_var_BleedOut;

	// Respawn event handler.
	private _respawn = _unit getVariable ["FAR_EHID_Respawn", -1];
	if (_respawn >= 0) then {
		_unit removeEventHandler ["Respawn", _respawn];
	};

	_respawn = _unit addEventHandler [
		"Respawn",
		{
			params ["_unit", "_corpse"];

			[_unit] spawn FAR_fnc_unitInit;

			if (captive player) then {
				player setCaptive false;
			};

			if (FAR_var_SpawnInMedical) then {
				[] spawn FAR_fnc_TeleportNearestVehicle;
			};
		}
	];

	_unit setVariable ["FAR_EHID_Respawn", _respawn];

	// Initialise player actions.
	[_unit] spawn FAR_fnc_PlayerActions;

	true
};

FAR_fnc_Debug = {
    private _text = "";
    private _cursorTarget = cursorTarget; // Can't be passed in addAction arguments!

    // TARGET DEBUG.
    if (!isNull _cursorTarget && {_cursorTarget isKindOf "CAManBase"} && {alive _cursorTarget}) then {
        _text = _text + format ["<br/>TARGET (%1):<br/>", name _cursorTarget];
        _text = _text + format ["Life State: <t color='#00FFFF'>%1</t><br/>", lifeState _cursorTarget];
        _text = _text + format ["Local: %1 | Owner: %2<br/>", local _cursorTarget, owner _cursorTarget];

        _text = _text + format [
            "Dragged: %1 | Dragging: %2<br/>",
            ["<t color='#F00000'>No</t>", "<t color='#00F000'>Yes</t>"] select (_cursorTarget getVariable ["FAR_var_isDragged", false]),
            ["<t color='#F00000'>No</t>", "<t color='#00F000'>Yes</t>"] select (_cursorTarget getVariable ["FAR_var_isDragging", false])
        ];

        _text = _text + format [
            "Stabilised: %1<br/>",
            ["<t color='#F00000'>No</t>", "<t color='#00F000'>Yes</t>"] select (_cursorTarget getVariable ["FAR_var_isStable", false])
        ];

        _text = _text + format [
            "Medkits: <t color='#FF7F00'>%1</t> FAKs: <t color='#FF7F00'>%2</t><br/>",
            count (FAR_var_Medkit arrayIntersect (items _cursorTarget)),
            count (FAR_var_FAK arrayIntersect (items _cursorTarget))
        ];
    };

    // PLAYER DEBUG.
    _text = _text + format ["<br/>PLAYER (%1):<br/>", name player];
    _text = _text + format ["Life State: <t color='#00FFFF'>%1</t><br/>", lifeState player];
    _text = _text + format ["Local: %1 | Owner: %2<br/>", local player, owner player];

    _text = _text + format [
        "Dragging: %1<br/>",
        ["<t color='#F00000'>No</t>", "<t color='#00F000'>Yes</t>"] select (player getVariable ["FAR_var_isDragging", false])
    ];

    _text = _text + format [
        "Is Medic: %1<br/>",
        ["<t color='#F00000'>No</t>", "<t color='#00F000'>Yes</t>"] select (
            player getUnitTrait "Medic" ||
            {getNumber (configFile >> "CfgVehicles" >> typeOf player >> "attendant") == 1}
        )
    ];

    _text = _text + format [
        "Medkits: <t color='#FF7F00'>%1</t> FAKs: <t color='#FF7F00'>%2</t><br/>",
        count (FAR_var_Medkit arrayIntersect (items player)),
        count (FAR_var_FAK arrayIntersect (items player))
    ];

    // ACTION DEBUG.
    private _missingActions = [];

    {
        private _id = missionNamespace getVariable [_x, -1];

        if !(_id isEqualType 0 && {_id >= 0}) then {
            _missingActions pushBack _x;
        };
    } forEach [
        "FAR_act_Revive",
        "FAR_act_Bag",
        "FAR_act_Stabilise",
        "FAR_act_Dragging",
        "FAR_act_Carry",
        "FAR_act_Release",
        "FAR_act_UnitLoad"
    ];

    if !(_missingActions isEqualTo []) then {
        _text = _text + format [
            "Missing Actions: <t color='#F00000'>%1</t><br/>",
            _missingActions joinString ", "
        ];
    };

    hintSilent parseText _text;

    true
};

FAR_fnc_ReviveDebug = {
    if (isNil "FAR_fnc_CheckRevive") exitWith {
        systemChat "[FAR] Missing Revive addAction. Did you respawn? Report to 26K and REJIP";
        false
    };

    if (isNil "FAR_act_Stabilise") exitWith {
        systemChat "[FAR] Missing Stabilise addAction. Did you respawn? Report to 26K and REJIP";
        false
    };

    if (FAR_var_ReviveMode == 0 && !(player getUnitTrait "Medic")) exitWith {
        systemChat "[FAR] You do not have the 'Medic' trait";
        false
    };

    if (
        FAR_var_ReviveMode == 1 &&
        {((items player) arrayIntersect (FAR_var_Medkit + FAR_var_FAK)) isEqualTo []}
    ) exitWith {
        systemChat "[FAR] You have no valid FAKs or Medkit items";
        false
    };

    if (
        FAR_var_ReviveMode == 2 &&
        {((items player) arrayIntersect FAR_var_Medkit) isEqualTo []}
    ) exitWith {
        systemChat "[FAR] You have no valid Medkit items";
        false
    };

    private _nearby = (player nearObjects ["CAManBase", 5]) select {
        _x != player &&
        {alive _x} &&
        {lifeState _x == "INCAPACITATED"}
    };

    if (_nearby isEqualTo []) exitWith {
        systemChat "[FAR] No unconscious units nearby to revive";
        false
    };

    // Check nearby casualties.
    {
        private _target = _x;
        private _issues = [];

        if (_target getVariable ["FAR_var_isDragged", false]) then {
            _issues pushBack "being dragged";
        };

        if (_target getVariable ["FAR_var_isDragging", false]) then {
            _issues pushBack "dragging another unit";
        };

        if !(_target getVariable ["FAR_var_isStable", false]) then {
            _issues pushBack "not stabilised";
        };

        if (!local _target) then {
            _issues pushBack format ["not local (owner: %1)", owner _target];
        };

        if (_issues isEqualTo []) then {
            systemChat format ["[FAR] %1 is a valid nearby casualty", name _target];
        } else {
            systemChat format [
                "[FAR] %1: %2",
                name _target,
                _issues joinString ", "
            ];
        };
    } forEach _nearby;

    systemChat "[FAR] If interaction still fails, try moving — bodies or weapons may block access";
    true
};

FAR_fnc_unitRemove = {
    params [["_unit", player]];

    if (isNull _unit) exitWith { false };

    // Remove Actions.
    {
        private _actionID = missionNamespace getVariable [_x, -1];

        if (_actionID isEqualType 0 && {_actionID >= 0}) then {
            _unit removeAction _actionID;
            missionNamespace setVariable [_x, nil];
        };
    } forEach [
        "FAR_act_Revive",
        "FAR_act_Bag",
        "FAR_act_Stabilise",
        "FAR_act_Dragging",
        "FAR_act_Carry",
        "FAR_act_Release",
        "FAR_act_UnitLoad"
    ];

    // Remove Effects.
    {
        _x ppEffectEnable false;
    } forEach [FAR_eff_ppVig, FAR_eff_ppBlur];

    // Remove unit event handlers.
    {
        private _id = _unit getVariable [_x # 0, -1];

        if (_id >= 0) then {
            _unit removeEventHandler [_x # 1, _id];
            _unit setVariable [_x # 0, nil];
        };
    } forEach [
        ["FAR_EHID_HandleDamage", "HandleDamage"],
        ["FAR_EHID_HandleDeath", "Killed"],
        ["FAR_EHID_Respawn", "Respawn"]
    ];

    // Singleplayer cleanup.
    if (isMultiplayer) exitWith { true };

    if !(isNil "FAR_EHID_TeamSwitch") then {
        removeMissionEventHandler ["TeamSwitch", FAR_EHID_TeamSwitch];
        FAR_EHID_TeamSwitch = nil;
    };

    {
        {
            _x removeAllEventHandlers _x;
        } forEach ["Killed", "Respawn", "HandleDamage"];
    } forEach (switchableUnits - [_unit]);

    true
};

FAR_fnc_PlayerActions = {
	params ["_unit", "_newUnit"];

	diag_log format [
		"[FAR] Setting up Revive Actions for %1 - NEW:%2 ALV:%3 MAN:%4",
		name _unit,
		!(isNil "_newUnit"),
		alive _unit,
		_unit isKindOf "CAManBase"
	];

	private _actionVars = [
		"FAR_act_Revive",
		"FAR_act_Bag",
		"FAR_act_Stabilise",
		"FAR_act_Dragging",
		"FAR_act_Carry",
		"FAR_act_Release",
		"FAR_act_UnitLoad"
	];

	// Keep reference to the unit that currently owns the actions.
	private _actionOwner = _unit;

	// SP Team Switch Fix.
	if (!isNil "_newUnit") then {
		{
			_x ppEffectEnable false;
		} forEach [FAR_eff_ppVig, FAR_eff_ppBlur];

		_unit = _newUnit;
	};

	// Remove existing actions from their original owner.
	{
		private _id = missionNamespace getVariable [_x, -1];

		if (
			!isNull _actionOwner &&
			{_id isEqualType 0} &&
			{_id >= 0}
		) then {
			_actionOwner removeAction _id;
		};

		missionNamespace setVariable [_x, nil];
	} forEach _actionVars;

	if (alive _unit && {_unit isKindOf "CAManBase"}) then {

		// Revive
		FAR_act_Revive = _unit addAction ["Revive", {
			params ["_target", "_caller", "_actionId", "_params"];

			private _casualty = cursorTarget;
			[_caller, _casualty] call FAR_fnc_Revive;

		}, [], 11, true, true, "", "
			private _caller = _this;
			private _cursor = cursorTarget;
			!isNull _cursor &&
			{_cursor isKindOf 'Man'} &&
			{_cursor distance _caller <= 3} &&
			{!(_caller getVariable ['FAR_var_isDragging', false])} &&
			{[_caller, _cursor] call FAR_fnc_CheckRevive}
		"];

		// Bagging
		FAR_act_Bag = _unit addAction ["Bag Body", {
			params ["_target", "_caller", "_actionId", "_params"];
			private _bodies = (_caller nearObjects ["CAManBase", 1.5]) select {
				lifeState _x in ["DEAD", "DEAD-RESPAWN"] &&
				{!isObjectHidden _x}
			};

			if (_bodies isEqualTo []) exitWith { false };

			_bodies sort true; // Not distance-based; sort using sortBy below.
			_bodies = [_bodies, [], {_caller distance _x}, "ASCEND"] call BIS_fnc_sortBy;
			
			[_caller, _bodies#0] call FAR_fnc_Bag;
		}, [], 8, false, true, "", "
			count (FAR_var_Medkit arrayIntersect (items _originalTarget)) > 0 &&
			{!(_originalTarget getVariable ['FAR_var_isDragging', false])} &&
			{!([_originalTarget] call FAR_fnc_isUnderwater)} &&
			{[_originalTarget] call FAR_fnc_CheckBag}
		"];

		// Stabilising
		FAR_act_Stabilise = _unit addAction ["Stabilize", {
			params ["_target", "_caller", "_actionId", "_params"];
			_target = cursorTarget;
			[_caller, _target] call FAR_fnc_Stabilize;
		}, [], 10, true, true, "", "
			private _cursor = cursorTarget;
			!isNull _cursor &&
			{_cursor isKindOf 'Man'} &&
			{_cursor distance _this <= 3} &&
			{!(_originalTarget getVariable ['FAR_var_isDragging', false])} &&
			{[_originalTarget, _cursor] call FAR_fnc_CheckStabilize}
		"];

		// Dragging
		FAR_act_Dragging = _unit addAction ["Drag", {
			params ["_target", "_caller", "_actionId", "_params"];
			_target = cursorTarget;
			[_caller, _target, "drag"] call FAR_fnc_UnitMove;
		}, [], 9, false, true, "", "
			private _cursor = cursorTarget;
			!isNull _cursor &&
			{_cursor isKindOf 'Man'} &&
			{_cursor distance _this <= 2.5} &&
			{!(_originalTarget getVariable ['FAR_var_isDragging', false])} &&
			{[_originalTarget, _cursor] call FAR_fnc_CheckDragging}
		"];

		// Carrying
		FAR_act_Carry = _unit addAction ["Carry", {
			params ["_target", "_caller", "_actionId", "_params"];
			_target = cursorTarget;
			[_caller, _target, "carry"] call FAR_fnc_UnitMove;
		}, [], 8, false, true, "", "
			private _cursor = cursorTarget;
			!isNull _cursor &&
			{_cursor isKindOf 'Man'} &&
			{_cursor distance _this <= 2.5} &&
			{!(_originalTarget getVariable ['FAR_var_isDragging', false])} &&
			{[_originalTarget, _cursor] call FAR_fnc_CheckUnitCarry} 
		"];

		// Loading
		FAR_act_UnitLoad = _unit addAction ["Load", {
			params ["_target", "_caller", "_actionId", "_params"];
			[_caller, cursorTarget] call FAR_fnc_UnitLoad;
		}, [], 10, false, true, "", "
			[_originalTarget, cursorTarget] call FAR_fnc_CheckUnitLoad
		"];
	};

	true
};

FAR_fnc_DeathMessage = {
	params ["_killed", ["_killer", objNull], ["_type", "killed"]];
	
	// Are DMs enabled?
	if (isNull _killer || !(missionNamespace getVariable ["FAR_var_DeathMessages",false])) exitWith {};
	
	// Death message
	if (_killer != _killed) then {	
		
		// Never announce enemy or Zeus kills.
		if (
			!([side (group _killed), side (group _killer)] call BIS_fnc_sideIsEnemy) && 
			!([getAssignedCuratorLogic _killer] call BIS_fnc_isCurator) &&
			((isPlayer _killed && isPlayer _killer) || !isMultiPlayer)
		) then {
			if (vehicle _killer != _killer) then {
				format["<TeamKill> %1 was %4 by %2 (%3)", name _killed, name _killer, getText(configFile >> "CfgVehicles" >> typeOf vehicle _killer >> "displayName"), _type] remoteExecCall ["systemChat"];
			} else {
				format["<TeamKill> %1 was %3 by %2", name _killed, name _killer, _type] remoteExecCall ["systemChat"];
			};
		};
	};
	
	true
};

FAR_fnc_HandleDamage = {
	params [
		"_unit",
		"_selection",
		"_damage",
		"_source",
		"_projectile",
		"_hitIndex",
		"_instigator",
		"_hitPoint",
		"_directHit",
		"_context"
	];

	if (!local _unit) exitWith { _damage };
	if (!isDamageAllowed _unit || {!alive _unit} || {_damage < 0.1}) exitWith { 0 };

	// Full credits; https://github.com/ferstaberinde/F3

	private _currentDamage = damage _unit;

	if (_selection != "") then { _currentDamage = _unit getHit _selection };

	private _hitSize = (_damage - _currentDamage) max 0;
	if (_hitSize <= 0) exitWith { _currentDamage };

	private _newHit = _hitSize;

	// Nonlinear damage reduction.
	private _damageReductionThreshold = 0.35;

	if (_hitSize > (_damageReductionThreshold * 0.85)) then {
		_newHit = (
			(_hitSize * (1 / _damageReductionThreshold)) ^ 0.3
		) * _damageReductionThreshold * 0.9;
	};

	// Reduce damage further when already incapacitated.
	if (lifeState _unit == "INCAPACITATED") then { _newHit = _newHit * 0.25 };

	private _newDamage = _currentDamage + _newHit;

	// Handle overall damage.
	if (_hitIndex == -1) then {
		if (_newDamage > 0.99) then {

			private _certainDeath = random 1 < _newHit;

			if (FAR_var_InstantDeath && _certainDeath) then {
				_newDamage = 100;
			} else {
				// Prevent multiple unconscious initialisations.
				if (!(_unit getVariable ["FAR_var_isBeingUnconscious", false])) then {
					_unit setVariable ["FAR_var_isBeingUnconscious", true];

					[
						_unit,
						if (isNull _instigator) then { _source } else { _instigator }
					] spawn {
						params ["_unit", "_killer"];

						[_unit, _killer] call FAR_fnc_SetUnconscious;

						_unit setVariable ["FAR_var_isBeingUnconscious", false];
					};
				};

				_newDamage = 0.95;
			};
		};
	} else {
		// Prevent individual hitpoints from killing the unit.
		_newDamage = _newDamage min 0.95;
	};

	_newDamage
};

FAR_fnc_HandleDeath = {
	params ["_unit", "_killer", "_instigator"];
	
	private _target = if (_instigator == objNull) then { _killer } else { _instigator };
	
	_unit setVariable ["FAR_var_UnitName", name _unit, true];
	
	// Player EH won't fire for AI so increase casualty counter.
	if !(isPlayer _unit) then {
		_unit spawn {
			if (time < 30) exitWith {};
	
			sleep random 5;
			
			[group _this] remoteExecCall ["f_fnc_updateCas", 2];
		};
	};
	
	if (isPlayer _target) then { [_unit, _target] spawn FAR_fnc_DeathMessage };
	
	true
};

FAR_fnc_SetUnconscious = {
	params ["_unit", ["_killer", objNull]];

	if (lifeState _unit == "INCAPACITATED" || {!alive _unit} || {!local _unit}) exitWith {};

	_unit allowDamage false;
	_unit setUnconscious true;
	_unit setCaptive true;

	private _rand = (floor random 18) + 1;

	playSound3D [
		format [
			"A3\sounds_f\characters\human-sfx\P%1\Hit_Max_%2.wss",
			format ["0%1", _rand] select [(count format ["0%1", _rand]) - 2, 2],
			(floor random 3) + 1
		],
		_unit,
		false,
		getPosASL _unit,
		1.5,
		1,
		50
	];

	// Eject unit if inside a destroyed vehicle or static weapon.
	if (vehicle _unit != _unit) then {
		if (!alive vehicle _unit || {vehicle _unit isKindOf "StaticWeapon"}) then {
			moveOut _unit;
		} else {
			[_unit, "unconscious"] remoteExecCall ["playActionNow"];
		};
	} else {
		private _timeout = time + 10;

		waitUntil {
			uiSleep 1;

			(
				((velocity _unit) # 0) isEqualTo 0 &&
				((velocity _unit) # 1) isEqualTo 0
			) || {time > _timeout}
		};

		uiSleep 1;
		_unit switchMove "unconsciousReviveDefault";
	};

	// If the unit was killed (instant death), exit.
	if (!alive _unit) exitWith {};

	// Allow the downed unit to be damaged?
	if (FAR_var_InstantDeath) then {
		_unit allowDamage true;
	};

	if (FAR_var_AICanHeal && {!isMultiplayer}) then {
		[_unit] spawn FAR_fnc_AIHeal;
	};

	// Casualty count update.
	_unit spawn {
		if (time < 60) exitWith {};

		uiSleep random 5;
		[group _this] remoteExecCall ["f_fnc_updateCas", 2];
	};

	// Apply visual effects.
	if (isPlayer _unit) then {
		// closeDialog 2;
		disableUserInput true;
		titleText ["", "BLACK FADED"];
		disableUserInput false;
		disableUserInput true;
		disableUserInput false;

		FAR_eff_ppVig ppEffectAdjust [
			1, 1, 0,
			[0.15, 0, 0, 1],
			[1.0, 0.5, 0.5, 1],
			[0.587, 0.199, 0.114, 0],
			[1, 1, 0, 0, 0, 0.2, 1]
		];

		FAR_eff_ppBlur ppEffectAdjust [0];

		{
			_x ppEffectCommit 0;
			_x ppEffectEnable true;
			_x ppEffectForceInNVG true;
		} forEach [FAR_eff_ppVig, FAR_eff_ppBlur];

		[100] call BIS_fnc_bloodEffect;
	};

	// Announce message.
	[
		_unit,
		_killer,
		["killed", "injured"] select FAR_var_InstantDeath
	] spawn FAR_fnc_DeathMessage;

	if (!([_unit] call FAR_fnc_isUnderwater) && {vehicle _unit isEqualTo _unit}) then {
		private _bPool = createSimpleObject [
			selectRandom ["BloodSpray_01_New_F", "BloodSplatter_01_Medium_New_F"],
			getPosWorld _unit
		];

		_bPool setDir random 360;
		_bPool setVectorUp surfaceNormal getPosWorld _unit;
	};

	if (isPlayer _unit) then {
		titleText ["", "BLACK IN", 1];

		if (FAR_var_BleedOut > 600) then {
			["Initialize", [_unit, [playerSide], false, false]] call BIS_fnc_EGSpectator;
		};
	};

	private _bleedOut = time + FAR_var_timer;

	// Deduct 1m from bleed-out timer.
	if (FAR_var_timer > FAR_var_reduceBleedOut) then {
		if (FAR_var_timer <= 600) then {
			FAR_var_timer = FAR_var_timer - FAR_var_reduceBleedOut;
		};
	} else {
		FAR_var_timer = FAR_var_reduceBleedOut;
	};

	private _tick = 0;
	private _nextBlood = time + 5 + random 5;
	private _nextScream = time + 15 + random 15;

	while {
		alive _unit &&
		{lifeState _unit == "INCAPACITATED"} &&
		{!(_unit getVariable ["FAR_var_isStable", false])} &&
		(FAR_var_timer < 0 || {time < _bleedOut})
	} do {
		if (isPlayer _unit) then {
			if (FAR_var_timer > 600) then {
				hintSilent format [
					"Waiting for a medic\n\n%1",
					call FAR_fnc_CheckFriendlies
				];
			} else {
				hintSilent format [
					"Bleedout in %1 seconds\n\n%2",
					round (_bleedOut - time),
					call FAR_fnc_CheckFriendlies
				];
			};
		};

		// Bleeding effects.
		if (time >= _nextBlood) then {
			if (isPlayer _unit) then {
				[100] call BIS_fnc_bloodEffect;
			};

			_nextBlood = time + 5 + random 5;
		};

		// Scream sounds.
		if (time >= _nextScream) then {
			private _scream = selectRandom [
				["Person0", [
					"P0_moan_13_words.wss", "P0_moan_14_words.wss",
					"P0_moan_15_words.wss", "P0_moan_16_words.wss",
					"P0_moan_17_words.wss", "P0_moan_18_words.wss",
					"P0_moan_19_words.wss", "P0_moan_20_words.wss"
				]],
				["Person1", [
					"P1_moan_19_words.wss", "P1_moan_20_words.wss",
					"P1_moan_21_words.wss", "P1_moan_22_words.wss",
					"P1_moan_23_words.wss", "P1_moan_24_words.wss",
					"P1_moan_25_words.wss", "P1_moan_26_words.wss",
					"P1_moan_27_words.wss", "P1_moan_28_words.wss",
					"P1_moan_29_words.wss", "P1_moan_30_words.wss",
					"P1_moan_31_words.wss", "P1_moan_32_words.wss",
					"P1_moan_33_words.wss"
				]],
				["Person2", [
					"P2_moan_14_words.wss", "P2_moan_15_words.wss",
					"P2_moan_16_words.wss", "P2_moan_17_words.wss",
					"P2_moan_18_words.wss", "P2_moan_19_words.wss",
					"P2_moan_20_words.wss", "P2_moan_21_words.wss"
				]],
				["Person3", [
					"P3_moan_10_words.wss", "P3_moan_11_words.wss",
					"P3_moan_12_words.wss", "P3_moan_13_words.wss",
					"P3_moan_14_words.wss", "P3_moan_15_words.wss",
					"P3_moan_16_words.wss", "P3_moan_17_words.wss",
					"P3_moan_18_words.wss", "P3_moan_19_words.wss",
					"P3_moan_20_words.wss"
				]]
			];

			playSound3D [
				format [
					"a3\sounds_f\characters\human-sfx\%1\%2",
					_scream # 0,
					selectRandom (_scream # 1)
				],
				_unit,
				false,
				getPosASL _unit,
				1.5,
				1,
				50
			];

			_nextScream = time + 15 + random 15;
		};

		// Handle stuck dragging player disconnect.
		if (
			_unit getVariable ["FAR_var_isDragged", false] &&
			{!isNull attachedTo _unit} &&
			{!alive attachedTo _unit}
		) then {
			detach _unit;
			[_unit, "UnconsciousReviveDefault"] remoteExecCall ["switchMove"];
			_unit setVariable ["FAR_var_isDragged", false, true];
		};

		// Check unit is in correct animation.
		if (
			objectParent _unit isEqualTo _unit &&
			{(animationState _unit) select [0, 3] != "unc"} &&
			{(animationState _unit) != "amovppnemstpsnonwnondnon_amovppnemstpsraswrfldnon"} &&
			{!(_unit getVariable ["FAR_var_isDragged", false])} &&
			{isNull attachedTo _unit}
		) then {
			systemChat format [
				"[FAR] ERROR - AnimationState incorrect: %1",
				animationState _unit
			];

			diag_log text format [
				"[FAR] ERROR - AnimationState incorrect: %1",
				animationState _unit
			];

			[_unit, "UnconsciousReviveDefault"] remoteExecCall ["switchMove"];
		};

		_tick = _tick + 0.5;
		uiSleep 0.5;
	};

	// Unit has been stabilized. Disregard bleedout timer.
	if (_unit getVariable ["FAR_var_isStable", false]) then {
		while {
			alive _unit &&
			{lifeState _unit == "INCAPACITATED"}
		} do {
			if (isPlayer _unit) then {
				hintSilent format [
					"You have been stabilized\n\n%1",
					call FAR_fnc_CheckFriendlies
				];
			};

			if !(headgear _unit in [
				"H_HeadBandage_clean_F",
				"H_HeadBandage_stained_F",
				"H_HeadBandage_bloody_F"
			]) then {
				_unit setVariable ["FAR_var_headgear", headgear _unit];
				_unit addHeadgear selectRandom [
					"H_HeadBandage_clean_F",
					"H_HeadBandage_stained_F",
					"H_HeadBandage_bloody_F"
				];
			};

			// Handle stuck dragging player disconnect.
			if (
				_unit getVariable ["FAR_var_isDragged", false] &&
				{!isNull attachedTo _unit} &&
				{!alive attachedTo _unit}
			) then {
				detach _unit;
				[_unit, "UnconsciousReviveDefault"] remoteExecCall ["switchMove"];
				_unit setVariable ["FAR_var_isDragged", false, true];
			};

			uiSleep 0.5;
		};
	};

	// Disable effects if set.
	{ _x ppEffectEnable false } forEach [FAR_eff_ppVig, FAR_eff_ppBlur];

	// Bled out.
	if (
		FAR_var_timer > 0 &&
		{time > _bleedOut} &&
		{lifeState _unit == "INCAPACITATED"} &&
		{!(_unit getVariable ["FAR_var_isStable", false])}
	) then {
		// Kill player, stop the camera.
		if (isPlayer _unit) then {
			["Terminate"] call BIS_fnc_EGSpectator;
		};

		if (FAR_var_RespawnBagTime > 0) then {
			[[format ["FAR_MKR_%1", profileName], [0, 0, 0]]] remoteExecCall ["createMarkerLocal", side group _unit];
			[format ["FAR_MKR_%1", profileName], position _unit] remoteExecCall ["setMarkerPosLocal", side group _unit];
			[format ["FAR_MKR_%1", profileName], "KIA"] remoteExecCall ["setMarkerTypeLocal", side group _unit];
			[format ["FAR_MKR_%1", profileName], "ColorYellow"] remoteExecCall ["setMarkerColorLocal", side group _unit];
			[format ["FAR_MKR_%1", profileName], [0.3, 0.3]] remoteExecCall ["setMarkerSizeLocal", side group _unit];
		};

		_unit setCaptive false;
		_unit allowDamage true;
		_unit setDamage 1;

		_rand = (floor random 11) + 1;

		playSound3D [
			format [
				"a3\dubbing_radio_f\data\eng\male%1eng\radioprotocoleng\combat\200_combatshouts\screaminge_%2.ogg",
				format ["0%1", _rand] select [(count format ["0%1", _rand]) - 2, 2],
				(floor random 3) + 1
			],
			_unit,
			false,
			getPosASL _unit,
			1.5,
			1,
			50
		];
	} else {
		// Player got revived.
		if (isPlayer _unit) then {
			["Terminate"] call BIS_fnc_EGSpectator;
		};

		uiSleep 2;

		if (headgear _unit in [
			"H_HeadBandage_clean_F",
			"H_HeadBandage_stained_F",
			"H_HeadBandage_bloody_F"
		]) then {
			removeHeadgear _unit;

			if (_unit getVariable ["FAR_var_headgear", ""] != "") then {
				_unit addHeadgear (_unit getVariable "FAR_var_headgear");
			};
		};

		// Clear the "medic nearby" hint.
		hintSilent "";

		{
			_unit setHitPointDamage [_x, 0];
		} forEach (getAllHitPointsDamage _unit select 0);

		_unit setDamage 0;
		_unit forceWalk false;
		_unit allowDamage true;
		_unit setCaptive false;
		_unit setUnconscious false;

		uiSleep 1;

		_unit playAction "Stop";

		if (currentWeapon _unit isEqualTo secondaryWeapon _unit) then {
			_unit action ["SwitchWeapon", _unit, _unit, 0];
		};

		[_unit, "AmovPpneMstpSnonWnonDnon"] remoteExec ["switchMove"];

		if (
			currentWeapon _unit == secondaryWeapon _unit &&
			{currentWeapon _unit != ""}
		) then {
			[_unit, "AmovPknlMstpSrasWlnrDnon"] remoteExec ["switchMove"];
		};

		uiSleep 0.5;

		if (!alive _unit) exitWith {};

		// Fix unit being in locked animation with switchMove.
		private _animation = animationState _unit;

		if (
			(_animation == "unconscious" || {_animation == "deadstate"} || {_animation find "unconscious" != -1}) &&
			{lifeState _unit != "INCAPACITATED"}
		) then {
			diag_log format ["%1 AnimState INVALID: %2", _unit, _animation];
			[_unit, "AmovPpneMstpSnonWnonDnon"] remoteExec ["switchMove"];
		};
	};

	// Reset variables.
	_unit setVariable ["FAR_var_isStable", false, true];
	_unit setVariable ["FAR_var_isDragged", false, true];

	true
};

FAR_fnc_CheckRevive = {
	params ["_caller", "_target"];
	//systemChat format['Check Revive - C:%1 T:%2', name _caller, name _target];

	if (isNull _target) exitWith { false };

	// Variable for CASVAC Missions etc...
	if !(_target getVariable ["FAR_var_AllowRevive", true]) exitWith { false };

	// DEBUG
	if (FAR_var_Debug) then {
		private _checks = [
			["Is Dragging", !(_caller getVariable ["FAR_var_isDragging", false])],
			["Is Friendly", !([side group _target, side group _caller] call BIS_fnc_sideIsEnemy)],
			["Medic (Mode 0)", _caller getUnitTrait "Medic" && FAR_var_ReviveMode == 0],
			["Medical Supplies (Mode 1)", (count ((FAR_var_Medkit + FAR_var_FAK) arrayIntersect (items _caller + items _target))) > 0 && FAR_var_ReviveMode == 1],
			["Medikit (Mode 2)", (count (FAR_var_Medkit arrayIntersect (items _caller + items _target))) > 0 && FAR_var_ReviveMode == 2],
			["incapacitated", lifeState _target == "INCAPACITATED"]
		];

		private _medicCheck = _checks # 2 # 1;
		private _mode1Check = _checks # 3 # 1;
		private _mode2Check = _checks # 4 # 1;

		private _checksPassed = _medicCheck || _mode1Check || _mode2Check;

		private _failed = _checks select {
			if ((_x # 0) in ["Medic trait (Mode 0)", "Medical Supplies (Mode 1)", "Medikit (Mode 2)"]) then {
				false
			} else {
				!(_x # 1)
			}
		};

		if (!_checksPassed) then { _failed pushBack ["Medical requirements", false] };

		diag_log format [
			"[FAR DEBUG] REVIVE | Caller: %1 | Target: %2 | Mode: %3 | Result: %4 | Failed: %5",
			name _caller,
			name _target,
			FAR_var_ReviveMode,
			if (_failed isEqualTo []) then {"PASS"} else {"FAIL"},
			_failed apply { _x # 0 }
		];

		{
			diag_log format ["[FAR DEBUG] REVIVE | %1: %2", _x # 0, _x # 1];
		} forEach _checks;
	};

	if (
		!(_caller getVariable ["FAR_var_isDragging", false]) &&
		!([side group _target, side group _caller] call BIS_fnc_sideIsEnemy) &&
		(
			(_caller getUnitTrait "Medic" && FAR_var_ReviveMode == 0) ||
			((count ((FAR_var_Medkit + FAR_var_FAK) arrayIntersect (items _caller + items _target))) > 0 && FAR_var_ReviveMode == 1) ||
			((count (FAR_var_Medkit arrayIntersect (items _caller + items _target))) > 0 && FAR_var_ReviveMode == 2)
		) &&
		{lifeState _target == "INCAPACITATED"}
	) exitWith {
		_caller setUserActionText [
			FAR_act_Revive,
			format ["<t color='#FF0000'>Revive<img image='%2'/>(%1)</t>", name _target, (getText (configFile >> "CfgVehicles" >> (typeOf _target) >> "icon") call bis_fnc_textureVehicleIcon)],
			"<img size='3' image='\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_reviveMedic_ca.paa'/>"
		];
		true
	};

	false
};

FAR_fnc_Revive = {
	params ["_caller", "_target"];
	//systemChat format['Revive - C:%1 T:%2', name _caller, name _target];
	
	private _underwater = [_caller] call FAR_fnc_isUnderwater;
	
	if (!_underwater) then {
		_caller playMove format["AinvP%1MstpSlayW%2Dnon_medicOther", ["knl","pne"] select (stance _caller == "PRONE"), [["rfl","pst"] select (currentWeapon _caller isEqualTo handgunWeapon _caller), "non"] select (currentWeapon _caller isEqualTo "")];
	};
	
	_target setVariable ["FAR_var_isDragged", false, true];
			
	uiSleep 4;
			
	if (lifeState _target == "INCAPACITATED") then {
		if (!_underwater) then {
			private _simpleObj = createSimpleObject [selectRandom [ "MedicalGarbage_01_1x1_v1_F", "MedicalGarbage_01_1x1_v2_F", "MedicalGarbage_01_1x1_v3_F" ], getPosWorld _caller];
			_simpleObj setDir random 360;
			_simpleObj setVectorUp surfaceNormal getPosWorld _caller;
		};
		
		if (count (FAR_var_Medkit arrayIntersect (items _caller)) == 0) then { _caller removeItem "FirstAidKit" };
		
		[_target, false] remoteExecCall ["setUnconscious", _target];
		uiSleep 1;
		[[format["<t color='#FF0080' size='1.5'>Revived</t><t size='1.5'> by %1</t>", name player], "PLAIN DOWN", -1, true, true]] remoteExecCall ["TitleText", _target];
	};
	
	true
};

FAR_fnc_CheckStabilize = {
	params ["_caller", "_target"];
	//systemChat format['Check Stabilise - C:%1 T:%2', name _caller, name _target];
	
	// DEBUG
	if (FAR_var_Debug) then {
		private _checks = [
			["Caller Dragging", !(_caller getVariable ["FAR_var_isDragging", false])],
			["Is Friendly", !([side group _target, side group _caller] call BIS_fnc_sideIsEnemy)],
			["Target Dragged", !(_target getVariable ["FAR_var_isDragged", false])],
			["Is Stable", !(_target getVariable ["FAR_var_isStable", false])],
			["Got FAK", (count (FAR_var_FAK arrayIntersect (items _caller + items _target))) > 0 || (count (FAR_var_Medkit arrayIntersect (items _caller))) > 0],
			["Incapacitated", lifeState _target == "INCAPACITATED"]
		];

		private _failed = _checks select { !(_x # 1) };

		diag_log format [
			"[FAR DEBUG] STABILIZE | Caller: %1 | Target: %2 | Result: %3 | Failed: %4",
			name _caller,
			name _target,
			if (_failed isEqualTo []) then {"PASS"} else {"FAIL"},
			_failed apply { _x # 0 }
		];

		{
			diag_log format ["[FAR DEBUG] STABILIZE | %1: %2", _x # 0, _x # 1];
		} forEach _checks;
	};

	if (
		!(_caller getVariable ["FAR_var_isDragging", false]) &&
		!([side group _target, side group _caller] call BIS_fnc_sideIsEnemy) &&
		!(_target getVariable ["FAR_var_isDragged", false]) &&
		!(_target getVariable ["FAR_var_isStable", false]) &&
		(
			(count (FAR_var_FAK arrayIntersect (items _caller + items _target))) > 0 ||
			(count (FAR_var_Medkit arrayIntersect (items _caller))) > 0
		) &&
		{lifeState _target == "INCAPACITATED"}
	) exitWith {
		_caller setUserActionText [
			FAR_act_Stabilise,
			format ["<t color='#FF0000'>Stabilize<img image='%2'/>(%1)</t>", name _target, (getText (configFile >> "CfgVehicles" >> (typeOf _target) >> "icon") call bis_fnc_textureVehicleIcon)],
			"<img size='3' image='\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_revive_ca.paa'/>"
		];
		true
	};

	false
};

FAR_fnc_Stabilize = {
	params ["_caller", "_target"];
	//systemChat format['Stabilize - C:%1 T:%2', name _caller, name _target];
	
	private _underwater = [_caller] call FAR_fnc_isUnderwater;
	
	if (!_underwater) then {
		_caller playMove format["AinvP%1MstpSlayW%2Dnon_medicOther", ["knl","pne"] select (stance _caller == "PRONE"), [["rfl","pst"] select (currentWeapon _caller isEqualTo handgunWeapon _caller), "non"] select (currentWeapon _caller isEqualTo "")];
	};
	playSound3D [
		selectRandom ["a3\sounds_f\characters\ingame\AinvPknlMstpSlayWpstDnon_medic.wss","a3\sounds_f\characters\ingame\AinvPknlMstpSlayWrflDnon_medic.wss","a3\sounds_f\characters\ingame\AinvPpneMstpSlayWpstDnon_medic.wss","a3\sounds_f\characters\ingame\AinvPpneMstpSlayWrflDnon_medic.wss"],
		objNull,
		false,
		getPos _caller,
		1,
		1,
		50
	];
		
	if (lifeState _target == "INCAPACITATED" && !(_target getVariable ["FAR_var_isStable",false])) then {
		if (!_underwater) then {
			private _simpleObj = createSimpleObject ["MedicalGarbage_01_FirstAidKit_F", getPosWorld _caller];
			_simpleObj setDir random 360;
			_simpleObj setVectorUp surfaceNormal getPosWorld _caller;
		};

		if (count (FAR_var_Medkit arrayIntersect (items _caller)) == 0) then {
			if (count (FAR_var_FAK arrayIntersect (items _caller)) == 0) then {
				_target removeItem "FirstAidKit";
				[ format [ "<t color='#FF0080' size='1.5'>Stabilised</t><t size='1.5'> by %1 using a FAK from your inventory</t>", name _caller ], "PLAIN DOWN"] remoteExecCall ["titleText", _target];
			} else {
				_caller removeItem "FirstAidKit";
			};
		};
		
		_target setVariable ["FAR_var_isStable", true, true];
	};
	
	true
};

FAR_fnc_CheckDragging = {
	params ["_caller", "_target"];
	//systemChat format['Check Dragging - C:%1 T:%2', name _caller, name _target];
	
	if (isNull _target) exitWith { false };
	
	// format["DRAG: %1 | %2 | %3 | %4 | %5", !(player getVariable ["FAR_var_isDragging", false]),!(cursorTarget getVariable ["FAR_var_isDragged",false]),!([player] call FAR_fnc_isUnderwater),!([cursorTarget] call FAR_fnc_isUnderwater),{lifeState cursorTarget == 'INCAPACITATED'} ];

	if (!(_caller getVariable ["FAR_var_isDragging", false]) && 
		!( _target getVariable ["FAR_var_isDragged",false]) && 
		!([_caller] call FAR_fnc_isUnderwater) &&
		!([_target] call FAR_fnc_isUnderwater) &&
		{lifeState _target == 'INCAPACITATED'}) 
	exitWith { 
		_caller setUserActionText [FAR_act_Dragging, format["<t color='#FF0000'>Drag<img image='%2'/>(%1)</t>",name _target, (getText (configFile >> "CfgVehicles" >> (typeOf _target) >> "icon") call bis_fnc_textureVehicleIcon)], "<img size='3' image='\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_takeOff1_ca.paa'/>"];
		true };
		
	false
};

FAR_fnc_CheckBag = {
    params ["_caller"];
	//systemChat format['Check Bag - C:%1', name _caller];

    private _bodies = (_caller nearObjects ["CAManBase", 1.5]) select {
        lifeState _x in ["DEAD", "DEAD-RESPAWN"] &&
        {!isObjectHidden _x}
    };

    if (_bodies isEqualTo []) exitWith { false };

    _bodies sort true; // Not distance-based; sort using sortBy below.
    _bodies = [_bodies, [], {_caller distance _x}, "ASCEND"] call BIS_fnc_sortBy;
	
	private _body = _bodies#0;

	_caller setUserActionText [FAR_act_Bag , format["<t color='#FF0000'>Bag Body%1</t>", if (name _body != "Error: No unit") then { format[" (%1)", _body getVariable ["FAR_var_UnitName", name _body]] } else { "Unidentified" }], "<img size='3' image='\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_forceRespawn_ca.paa'/>"];
	true 
};

FAR_fnc_Bag = {
    params ["_caller", "_target"];

    if (isNull _caller || {!alive _caller}) exitWith { false };

    // Check medkit.
    if ((FAR_var_Medkit arrayIntersect (items _caller)) isEqualTo []) exitWith {
        systemChat "[FAR] You need a Medkit to bag bodies";
        false
    };

    // Check target. If not a valid dead body, find one nearby.
    if (
        isNull _target ||
        {!(_target isKindOf "CAManBase")} ||
        {!(lifeState _target in ["DEAD", "DEAD-RESPAWN"])}
    ) then {
        private _bodies = (_caller nearObjects ["CAManBase", 2.5]) select {
            lifeState _x in ["DEAD", "DEAD-RESPAWN"] &&
            {!isObjectHidden _x}
        };

        if (_bodies isEqualTo []) exitWith { false };

        _target = _bodies # 0;
    };

    // Final target validation.
    if (
        isNull _target ||
        {!(_target isKindOf "CAManBase")} ||
        {!(lifeState _target in ["DEAD", "DEAD-RESPAWN"])} ||
        {isObjectHidden _target}
    ) exitWith { false };

    // Play bagging animation.
    _caller playMove format [
        "AinvP%1MstpSlayW%2Dnon_medicOther",
        ["knl", "pne"] select (stance _caller == "PRONE"),
        [
            ["rfl", "pst"] select (currentWeapon _caller isEqualTo handgunWeapon _caller),
            "non"
        ] select (currentWeapon _caller isEqualTo "")
    ];

    // Create bodybag.
    private _simpleObj = createSimpleObject [
        switch (getNumber (configFile >> "CfgVehicles" >> typeOf _target >> "side")) do {
            case 0: {"Land_Bodybag_01_black_F"};
            case 1: {"Land_Bodybag_01_blue_F"};
            default {"Land_Bodybag_01_white_F"};
        },
        getPosWorld _target,
		false
    ];

    _simpleObj setDir ([[0,0,0], vectorDir _target] call BIS_fnc_dirTo);
    _simpleObj setVectorUp surfaceNormal getPosWorld _target;

    // Remove casualty marker.
    private _marker = format [
        "FAR_MKR_%1",
        _target getVariable ["FAR_var_markerName", profileName]
    ];

    if (getMarkerType _marker != "") then {
        deleteMarker _marker;
    };

    // Adjust respawn time for recovered friendly players.
    if (
        FAR_var_RespawnBagTime > 0 &&
        {isPlayer _target} &&
        {!([side group _target, side group _caller] call BIS_fnc_sideIsEnemy)}
    ) then {
        {
            if (
                !alive player &&
                {playerRespawnTime > FAR_var_RespawnBagTime || {playerRespawnTime < 0}}
            ) then {
                setPlayerRespawnTime FAR_var_RespawnBagTime;

                private _layer = "BIS_fnc_respawnCounter" call BIS_fnc_rscLayer;
                RscRespawnCounter_Custom = FAR_var_RespawnBagTime;
                RscRespawnCounter_description = "";
                _layer cutRsc ["RscRespawnCounter", "PLAIN"];

                titleText [
                    format [
                        "<t size='2'>Your body was recovered. Respawn in %1 Minutes<br/>",
                        round (FAR_var_RespawnBagTime / 60)
                    ],
                    "PLAIN DOWN",
                    2,
                    true,
                    true
                ];
            };
        } remoteExecCall ["BIS_fnc_spawn", _target];
    };

    // Hide body globally.
    [_target, true] remoteExecCall ["hideObjectGlobal", 2];

    true
};

FAR_fnc_CheckUnitCarry = {
	params ["_caller", "_target"];
	//systemChat format['Check UnitCarry- C:%1 T:%2', name _caller, name _target];
	
	if ((_target getVariable ["FAR_var_isStable", false]) &&
		!(_caller getVariable ["FAR_var_isDragging", false]) && 
		!( _target getVariable ["FAR_var_isDragged", false]) && 
		!([_caller] call FAR_fnc_isUnderwater) &&
		!([_target] call FAR_fnc_isUnderwater) &&
		{lifeState _target == 'INCAPACITATED'}) 
	exitWith { 
		_caller setUserActionText [FAR_act_Carry , format["<t color='#FF0000'>Carry<img image='%2'/>(%1)</t>", name _target, (getText (configFile >> "CfgVehicles" >> (typeOf _target) >> "icon") call bis_fnc_textureVehicleIcon)], "<img size='3' image='\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_takeOff2_ca.paa'/>"];
		true
	};
		
	false
};

FAR_fnc_CheckUnitLoad = {
	params ["_caller", "_target"];

	private _attached = attachedObjects _caller;

	if (_caller getVariable ["FAR_var_isDragging", false] && count _attached > 0) then { _target = _attached # 0 };

	if (isNull _target) exitWith { false };

	private _nearVehs = (nearestObjects [_caller, ["Car", "Air", "Tank", "Ship_F"], 8]) select {
		locked _x < 2 &&
		{_x emptyPositions "cargo" > 0}
	};

	if (_nearVehs isEqualTo []) exitWith { false };

	private _veh = _nearVehs # 0;

	if (
		vehicle _caller == _caller &&
		{_target getVariable ["FAR_var_isStable", false]} &&
		{lifeState _caller in ["HEALTHY", "INJURED"]} &&
		{lifeState _target == "INCAPACITATED"}
	) exitWith {
		_caller setUserActionText [
			FAR_act_UnitLoad,
			format [
				"<t color='#FF0000'>Load<img image='%3'/>(%1) [%2]</t>",
				name _target,
				getText (configFile >> "CfgVehicles" >> typeOf _veh >> "displayName"),
				getText (configFile >> "CfgVehicles" >> typeOf _target >> "icon") call BIS_fnc_textureVehicleIcon
			],
			"<img size='3' image='\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_takeOff2_ca.paa'/>"
		];

		true
	};

	false
};

FAR_fnc_UnitLoad = {
    params ["_caller", "_target"];

    // If dragging, get the actual casualty attached to the carrier.
    if (_caller getVariable ["FAR_var_isDragging", false]) then {
        private _attached = (attachedObjects _caller) select {
            _x getVariable ["FAR_var_isDragged", false]
        };

        if (_attached isNotEqualTo []) then {
            _target = _attached # 0;
        };
    };

    if (
        isNull _target ||
        {!(_target getVariable ["FAR_var_isStable", false])} ||
        {lifeState _target != "INCAPACITATED"}
    ) exitWith { false };

    private _nearVehs = (nearestObjects [
        _caller,
        ["Car", "Air", "Tank", "Ship_F"],
        8
    ]) select {
        locked _x < 2 &&
        {_x emptyPositions "cargo" > 0}
    };

    if (_nearVehs isEqualTo []) exitWith { false };

    private _veh = _nearVehs # 0;

    // Notify the carrier.
    [
        format [
            "Loaded %1 into %2 (%3m)",
            name _target,
            getText (configFile >> "CfgVehicles" >> typeOf _veh >> "displayName"),
            round (_target distance _veh)
        ],
        "PLAIN DOWN"
    ] remoteExecCall ["titleText", _caller];

    // Clear dragging states.
    _caller setVariable ["FAR_var_isDragging", false, true];
    _target setVariable ["FAR_var_isDragged", false, true];

    // Detach casualty before moving into vehicle.
    [_target] remoteExecCall ["detach", _target];

    // Restore carrier movement and animation.
    _caller forceWalk false;
    [_caller, 1] remoteExecCall ["setAnimSpeedCoef", _caller];
    [_caller, ""] remoteExecCall ["switchMove", _caller];

    // Restore casualty animation speed and load them.
    [_target, 1] remoteExecCall ["setAnimSpeedCoef", _target];
    [_target, _veh] remoteExecCall ["moveInCargo", _target];

    // Ensure the casualty retains their unconscious animation.
    [_target, "Unconscious"] remoteExecCall ["playActionNow", _target];

    true
};

FAR_fnc_UnitMove = {
	params ["_caller", "_target", ["_type", "drag"]];
	//systemChat format['UnitMove - C:%1 T:%2 - %3', name _caller, name _target, _type];

	private _target = _target;

	// Validate target before starting.
	if (isNull _target || {!(_target isKindOf "CAManBase")}) exitWith { false };
	if (_caller getVariable ["FAR_var_isDragging", false]) exitWith { false };

	private _animList = [
		"acinpercmstpsnonwnondnon",
		"acinpknlmstpsraswrfldnon",
		"acinpknlmstpsnonwpstdnon",
		"acinpknlmstpsnonwnondnon",
		"acinpknlmwlksraswrfldb",
		"acinpknlmwlksnonwnondb"
	];

	_caller selectWeapon primaryWeapon _caller;

	_caller setVariable ["FAR_var_isDragging", true, false];
	_target setVariable ["FAR_var_isDragged", true, true];

	// Start drag or carry animation.
	if (_type == "drag") then {
		_caller forceWalk true;
		_caller playActionNow "CROUCH";

		uiSleep 0.5;

		[_caller, "grabDrag"] remoteExecCall ["playActionNow", _caller];

		_target attachTo [_caller, [0, 1.1, 0.092]];
		[_target, 180] remoteExecCall ["setDir", _target];

		[_target, "AinjPpneMrunSnonWnonDb_still"] remoteExecCall ["switchMove"];
	} else {
		[_caller, 1.7] remoteExecCall ["setAnimSpeedCoef"];
		[_target, 2] remoteExecCall ["setAnimSpeedCoef"];

		[_caller, "AcinPknlMstpSnonWnonDnon_AcinPercMrunSnonWnonDnon"] remoteExecCall ["switchMove"];
		[_target, "AinjPfalMstpSnonWrflDnon_carried_Up"] remoteExecCall ["switchMove"];
		
		_caller forceWalk true;
		_caller setDir (getDir _target + 180);
		_caller setPosASL (getPosASL _target vectorAdd (vectorDir _target));
	};

	// Wait for the initial drag/carry animation.
	private _time = time + 10;

	waitUntil {
		uiSleep 0.1;

		private _anim = toLower(animationState _caller);

		_anim in _animList ||
		isNull _target ||
		!(lifeState _caller in ["HEALTHY", "INJURED"]) ||
		time > _time ||
		( (_anim select [1, 3]) != "cin" && (_anim select [26, 3]) != "cin" )
	};

	// Reset animation speed after the initial carry animation.
	if (_type != "drag") then {
		[_caller, 1] remoteExecCall ["setAnimSpeedCoef"];
		if (!isNull _target) then {
			[_target, 1] remoteExecCall ["setAnimSpeedCoef"];
		};
	};

	// Abort if either unit is no longer in a valid state.
	if (
		isNull _target ||
		!(lifeState _caller in ["HEALTHY", "INJURED"]) ||
		lifeState _target != "INCAPACITATED" ||
		(
			(animationState _caller select [1, 3]) != "cin" &&
			(animationState _caller select [26, 3]) != "cin"
		)
	) exitWith {
		if (!isNull _target) then {
			detach _target;

			_target setVariable ["FAR_var_isDragged", false, true];

			if (alive _target && vehicle _target == _target) then {
				[_target, "UnconsciousReviveDefault"] remoteExecCall ["switchMove"];
			};

			[_target, 1] remoteExecCall ["setAnimSpeedCoef"];
		};

		if (lifeState _caller in ["HEALTHY", "INJURED"]) then {
			[_caller, ""] remoteExecCall ["switchMove"];
		};

		_caller setVariable ["FAR_var_isDragging", false, false];
		_caller forceWalk false;
		[_caller, 1] remoteExecCall ["setAnimSpeedCoef"];

		false
	};

	// Finish the carry animation and attach casualty to the shoulder.
	if (_type != "drag") then {
		[_target, "AinjPfalMstpSnonWnonDf_carried_dead"] remoteExecCall ["switchMove"];

		_target attachTo [_caller, [0.4, -0.1, -1.25], "LeftShoulder"];
		[_target, 180] remoteExecCall ["setDir", _target];
	};

	// Add a release action for this specific dragging session.
	private _releaseID = _caller addAction [
		"Release",
		{
			params ["_target", "_caller", "_actionId", "_arguments"];

			private _injured = (attachedObjects _caller) select {
				_x getVariable ["FAR_var_isDragged", false]
			};

			// Clear dragging state immediately.
			_caller setVariable ["FAR_var_isDragging", false, false];

			// Restore the carrier immediately.
			_caller forceWalk false;
			[_caller, 1] remoteExecCall ["setAnimSpeedCoef"];
			[_caller, ""] remoteExecCall ["switchMove"];

			// Detach and restore any casualty being carried.
			{
				_x setVariable ["FAR_var_isDragged", false, true];
				detach _x;

				[_x, 1] remoteExecCall ["setAnimSpeedCoef"];

				if (alive _x && vehicle _x == _x) then {
					[_x, "UnconsciousReviveDefault"] remoteExecCall ["switchMove"];
				};
			} forEach _injured;

			_caller removeAction _actionId;
		},
		[],
		10,
		true,
		true,
		"",
		"true"
	];

	_caller setUserActionText [
		_releaseID,
		format [
			"<t color='#FF0000'>Drop<img image='%2'/>(%1)</t>",
			name _target,
			(getText (configFile >> "CfgVehicles" >> (typeOf _target) >> "icon") call bis_fnc_textureVehicleIcon)
		],
		"<img size='3' image='\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_unbind_ca.paa'/>"
	];

	// Wait until dragging should stop.
	waitUntil {
		uiSleep 0.5;

		private _anim = animationState _caller;

		isNull _target ||
		(
			(
				(_anim select [1, 3]) != "cin" &&
				(_anim select [26, 3]) != "cin"
			) ||
			_caller distance _target > 5 ||
			!(lifeState _caller in ["HEALTHY", "INJURED"]) ||
			!(lifeState _target == "INCAPACITATED") ||
			!(_caller getVariable ["FAR_var_isDragging", false]) ||
			!(_target getVariable ["FAR_var_isDragged", false])
		)
	};

	// Final cleanup.
	if (!isNull _target) then {
		detach _target;

		_target setVariable ["FAR_var_isDragged", false, true];

		// If the casualty was dropped by another method, restore their animation.
		if (
			_caller getVariable ["FAR_var_isDragging", false] &&
			alive _target &&
			vehicle _target == _target
		) then {
			[_target, "UnconsciousReviveDefault"] remoteExecCall ["switchMove"];
		};

		[_target, 1] remoteExecCall ["setAnimSpeedCoef"];
	};

	// Restore carrier movement and animation.
	_caller forceWalk false;
	[_caller, 1] remoteExecCall ["setAnimSpeedCoef"];

	if (_caller getVariable ["FAR_var_isDragging", false]) then {
		if (lifeState _caller in ["HEALTHY", "INJURED"]) then {
			[_caller, ""] remoteExecCall ["switchMove"];
		};
	};

	_caller setVariable ["FAR_var_isDragging", false, false];

	// Remove this session's release action.
	if (_releaseID >= 0) then {
		_caller removeAction _releaseID;
	};

	true
};

FAR_fnc_IsFriendlyMedic = {
	private _unit = _this;
				
	if ((_unit getUnitTrait "Medic" || (getNumber (configFile >> "CfgVehicles" >> typeOf _unit >> "attendant") == 1)) &&
		alive _unit && 
		(isPlayer _unit || !isMultiPlayer) && 
		side (group _unit) == playerSide && 
		!(lifeState _unit == "INCAPACITATED")
	) exitWith { true };
	
	false
};

FAR_fnc_CheckFriendlies = {
	private _unit = objNull;
	private _units = ((position player) nearEntities [["Man", "Air", "Ship", "Car"], 300]) select { alive _x };
	private _medics = [];
	private _dist = 300;
	private _hintMsg = "";
	
	// Find nearby friendly medics
	if (count _units > 0) then {
		{
			if (_x isKindOf "Car" || _x isKindOf "Air" || _x isKindOf "Ship") then {
				if (count (crew _x) > 0) then {
					if ((crew _x) findIf {_x call FAR_fnc_IsFriendlyMedic} >= 0) then {
						_medics pushBack _x;
					};
				};
			} else {
				if (_x call FAR_fnc_IsFriendlyMedic) then {
					_medics pushBack _x;
				};
			};
		} forEach _units;
	};
	
	// Sort medics by distance
	if (count _medics > 0) then {
		{
			if (player distance _x < _dist) then {
				_unit = _x;
				_dist = player distance _x;
			};
		
		} forEach _medics;
		
		if (!isNull _unit) then {
			private _unitName = name _unit;
			private _distance = floor (player distance _unit);
			
			_hintMsg = format["Nearby Medic:\n%1 is %2m away.", _unitName, _distance];
		};
	} else {
		_hintMsg = "No medics within 300m.";
	};
	
	_hintMsg
};

FAR_fnc_getMedicalVehicles = {
	private _allUnits = [];
	private _vehicles = [];

	{
		private _grp = _x;

		if (
			(side _grp) getFriend (side group player) >= 0.6 &&
			{(units _grp) findIf { _x in (playableUnits + switchableUnits) } >= 0}
		) then {
			_allUnits append units _grp;
		};
	} forEach allGroups;

	// Find nearby medical vehicles within 100m of allied units.
	{
		private _veh = _x;

		if (
			locked _veh < 2 &&
			{fuel _veh > 0} &&
			{getNumber (configFile >> "CfgVehicles" >> typeOf _veh >> "attendant") == 1} &&
			{_allUnits findIf { _x distance2D _veh < 100 } >= 0}
		) then {
			_vehicles pushBackUnique _veh;
		};
	} forEach vehicles;

	_vehicles
};

FAR_fnc_TeleportNearestVehicle = {
	params [
		["_unit", player],
		["_foundVehs", []]
	];

	if (!isPlayer _unit || {isNull _unit} || {!alive _unit}) exitWith { false };

	// Get medical vehicles if none were supplied.
	if (_foundVehs isEqualTo []) then {
		_foundVehs = call FAR_fnc_getMedicalVehicles;
	};

	// Combine stored and newly discovered vehicles.
	private _vehicles = (missionNamespace getVariable ["FAR_var_MedicalVehs", []]) + _foundVehs;

	// Find the nearest available medical vehicle.
	private _target = objNull;
	private _nearestDistance = 1e10;

	{
		if (
			!isNull _x &&
			{alive _x} &&
			{locked _x < 2} &&
			{_x emptyPositions "cargo" > 0}
		) then {
			private _distance = _unit distance2D _x;

			if (_distance < _nearestDistance) then {
				_target = _x;
				_nearestDistance = _distance;
			};
		};
	} forEach _vehicles;

	if (isNull _target) exitWith { false };

	// Fade screen.
	[0, "BLACK", 3, 1] call BIS_fnc_fadeEffect;

	uiSleep (random 4);

	// Recheck vehicle availability after the delay.
	if (
		!alive _target ||
		{locked _target >= 2} ||
		{_target emptyPositions "cargo" <= 0}
	) exitWith {
		[1, "BLACK", 3, 1] call BIS_fnc_fadeEffect;
		false
	};

	// Move player closer if required.
	if (_unit distance2D _target > 50) then {
		_unit setVehiclePosition [_target, [], 5, "NONE"];
	};

	// Board vehicle.
	_unit moveInCargo _target;

	// Fade back in.
	[1, "BLACK", 3, 1] call BIS_fnc_fadeEffect;

	true
};

FAR_fnc_AIHeal = {
	params [["_unit", player]];
	
	if (isNil "_unit") exitWith {};
	
	private _units = (units group _unit) select { lifeState _x in ["HEALTHY","INJURED"] && !isPlayer _x && ('Medikit' in (items _x))};

	// No nearby medics, so get any near units.
	if (count _units == 0) then {
		_friendSides = [side group _unit] call BIS_fnc_friendlySides;
		_units = (_unit nearEntities ["Man", 50]) select { side _x in _friendSides && lifeState _x in ["HEALTHY","INJURED"] && !isPlayer _x };
	};
	
	_ai = objNull;
	
	// Find the closest AI
	{
		if (_unit distance2D _x < _unit distance2D _ai) then { _ai = _x };
	} forEach _units;
	
	if (isNull _ai || _ai distance _unit > 150) exitWith {
		if (isPlayer _unit && local _unit) then {
			_drone = createVehicle ["C_IDAP_UAV_06_medical_F", _unit getPos [100, random 360], [], 0, "FLY"];		
			createVehicleCrew _drone;
			
			_drone setVariable ["var_target",_unit];
			_drone allowDamage false;
			_drone flyInHeight 20;
			
			[_unit, format["Medical UAV En-route to %1 (%2)", name _unit, mapGridPosition _unit]] remoteExecCall ["GroupChat", side group _unit];
			
			_wp = (group _drone) addWaypoint [_unit, 0];
			_wp setWaypointType "SCRIPTED";
			_wp setWaypointScript "A3\functions_f\waypoints\fn_wpLand.sqf";
			_wp setWaypointStatements ["true", "
				_injured = (vehicle this) getVariable ['var_target',objNull];
				if (alive _injured) then {
					[_injured, format['Medical UAV located %1 (%2)', name _injured, mapGridPosition _injured]] remoteExecCall ['GroupChat', side group _injured];
					[_injured, false] remoteExecCall ['setUnconscious', _injured];
					_tempSmoke = 'SmokeShell' createVehicle _injured;
				};
				vehicle this flyInHeight 100;
			"];
					
			_wp = (group _drone) addWaypoint [_unit getPos [200, random 360], 0];
			_wp setWaypointType "MOVE";
			_wp setWaypointStatements ["true", "deleteVehicle (vehicle this); {deleteVehicle _x} forEach thisList; deleteGroup (group this);"];
		} else {
			[_unit, format["Man Down! No available units near %1", mapGridPosition _unit]] remoteExecCall ["SideChat", side group _unit];
		};
	};
	
	[[_ai, _unit], { 
		params ["_medic","_target"];
		
		//BIS_fnc_showSubtitle
		[_medic, format["Man down! Attending to %1 (%2m)", name _target, round (_medic distance2D _target)]] remoteExecCall ["GroupChat", side group _target];
		
		_medic allowDamage false;
		
		{ _medic disableAI _x } forEach ["AUTOCOMBAT", "AUTOTARGET", "TARGET", "SUPPRESSION"];
		
		if (_medic distance2D _target < 25) then { _medic setUnitPos "MIDDLE" };
		
		doStop _medic;
		waitUntil { uiSleep 1; _medic doMove (getPos _target); (_medic distance2D _target < 3 || lifeState _target != "INCAPACITATED"); };
		
		if (lifeState _target == "INCAPACITATED") then {
			_medic playMove format["AinvP%1MstpSlayW%2Dnon_medicOther", ["knl","pne"] select (stance _medic == "PRONE"), [["rfl","pst"] select (currentWeapon _medic isEqualTo handgunWeapon _medic), "non"] select (currentWeapon _medic isEqualTo "")];
			_medic lookAt _target;
			
			uiSleep 1;
			
			private _simpleObj = createSimpleObject [selectRandom [ "MedicalGarbage_01_1x1_v1_F", "MedicalGarbage_01_1x1_v2_F", "MedicalGarbage_01_1x1_v3_F" ], getPosWorld _medic];
			_simpleObj setDir random 360;
			_simpleObj setVectorUp surfaceNormal getPosWorld _medic;
			
			uiSleep 3;
			
			[_target, false] remoteExecCall ["setUnconscious", _target];
		};

		{ _medic enableAI _x } forEach ["AUTOCOMBAT", "AUTOTARGET", "TARGET", "SUPPRESSION"];
		
		_medic setUnitPos "AUTO";
		_medic allowDamage true;	
		//doStop _medic;
		_medic doFollow (leader group _medic);
	}] remoteExecCall ["BIS_fnc_spawn", _ai];
	
	true
};

FAR_fnc_isUnderwater = {
    params [["_unit", objNull]];

    if (_unit isEqualTo objNull) exitWith { false };
	
	if (underwater _unit) exitWith { true };
	
    ((toLower animationState _unit) select [1, 3]) in [
        "bdv", "bsw", "dve", "sdv", "ssw", "swm"
    ]
};