//
//  Urban Patrol Script Zeus Edition
//  Author: 2600K & Kronzky (www.kronzky.info / kronzky@gmail.com)
//  BIS Forum: http://forums.bistudio.com/showthread.php?147904-Urban-Patrol-Script&highlight=Urban+Patrol+Script
//
//  Required parameters:
//    unit          = Unit to patrol zone
//    markername    = Name of marker/trigger that covers the active zone
//
//  Optional parameters: 
//    RANDOM        = Start unit at random position in zone
//    NOWP        	= Unit will hold position until enemy is spotted
//    NOFOLLOW      = Unit will only follow an enemy within the marker zone.
//    NOSLOW        = Keep default behaviour/speed of unit (don't change to "safe" and "limited").
//    NOAI          = Don't use enhanced AI for skills, evasive and flanking manoeuvres.
//    SHOWMARKER    = Display the zone marker.
//    TRACK         = Display a position and destination marker for each unit.
//    COPY          = Duplicates group n times
//
//	  _nul = [this,"UPSZ","RANDOM"] execVM "scripts\UPS\UPS_Lite.sqf";
//
ZAI_version = 2.81;
if !isServer exitWith {};

// Global UPS Configuration
{
	_x params ["_var", "_default"];
	if (isNil _var) then { missionNamespace setVariable [_var, _default, true] };
} forEach [
	["ZAI_Cycle", 		20],
	["ZAI_SafeDist",    200],
	["ZAI_CloseEnough", 50],
	["ZAI_ShareDist",   400],
	["ZAI_AlertTime",   300],
	["ZAI_ArtyTime",    300],
	["ZAI_ArtySafeDist",100],
	["ZAI_ArtyChance",  0.3]
];

// Debugging
if (isNil "ZAI_Debug") then { ZAI_Debug = !isMultiplayer }; // Disable debug mode if not set

private _unitSkill = [['aimingAccuracy',0.2],['aimingShake',0.15],['aimingSpeed',0.05],['commanding',1],['courage',1],['general',1],['reloadSpeed',1],['spotDistance',1],['spotTime',0.85]]; // Average AI



ZAI_fnc_LogMsg = {
	// Message Logging Function
	params [["_lev", "INFO"], ["_msg", ""]];

	if ( missionNamespace getVariable ["ZAI_Debug", false] || !(toUpper _lev isEqualTo "DEBUG") ) then { 
		diag_log text format ["[UPS] [%1] %2", _lev, _msg];
	};
	
	if (ZAI_Debug || {_lev == "ERROR"}) then {
		format ["[UPS] [%1] %2", _lev, _msg] remoteExec ["systemChat", 0];
	};
};

ZAI_fnc_setGroupVariable = {
	// Group Tasking Function
	params ["_grp","_type","_tsk"];
	private _grpID = _grp getVariable ["ZAI_ID", -1];
	_grp setVariable [format["ZAI_%1", toUpper _type], _tsk];
	if (_type == "Task") then { _grp setGroupIdGlobal [format["ZAI_%1_%2_%3", _grpID, _tsk, behaviour leader _grp]]};
	//["DEBUG", format["[%1] Set Variable %2: %3", _grpIDx, _type, _tsk]] call ZAI_fnc_LogMsg;
};

ZAI_fnc_mainManager = {
	if (!isServer || {missionNamespace getVariable ["ZAI_ManagerRunning", false]}) exitWith {};

	ZAI_ManagerRunning = true;
	if (isNil "ZAI_Groups") then { ZAI_Groups = []; };

	while {ZAI_ManagerRunning} do {
		private _removeGroups = [];

		{
			private _grp = _x;

			if (isNull _grp || {({alive _x} count units _grp) == 0}) then {
				_removeGroups pushBack _grp;
			} else {
				private _players = units _grp select {isPlayer _x};

				if !(_players isEqualTo []) then {
					_grp selectLeader (_players # 0);
					_removeGroups pushBack _grp;
				} else {
					if (time >= (_grp getVariable ["ZAI_NextUpdate", 0]) && {!(_grp getVariable ["ZAI_Processing", false])}) then {
						_grp setVariable ["ZAI_Processing", true];
						[_grp] spawn {
							params ["_grp"];
							[_grp] call ZAI_fnc_processGroup;
							if (!isNull _grp) then { _grp setVariable ["ZAI_Processing", false]; };
						};
					};
				};
			};
		} forEach ZAI_Groups;

		ZAI_Groups = ZAI_Groups - _removeGroups;
		sleep 1;
	};
};

ZAI_fnc_processArtillery = {
	params ["_grp", "_grpLeader", "_lastTime"];

	private _grpIDx = _grp getVariable ["ZAI_Init_grpIDx", ""];
	private _grpVehicle = _grp getVariable ["ZAI_Init_grpVehicle", objNull];
	private _artyTime = missionNamespace getVariable ["ZAI_ArtyTime", 300];
	private _artySafeDist = missionNamespace getVariable ["ZAI_ArtySafeDist", 100];
	private _queueName = format ["ZAI_%1_ArtyQueue", side _grp];
	private _queue = missionNamespace getVariable [_queueName, []];

	if (_queue isEqualTo []) exitWith {_lastTime};

	private _queueSummary = _queue apply {
		format ["[%1, %2]", round (_x # 0), round (_x # 1)]
	};
	
	private _nextFire = _lastTime;
	private _cooldown = (_nextFire - time) max 0;

	["INFO", format [
		"[%1] Artillery Queue: %2 | Cooldown: %3m %4s | Positions: %5",
		_grpIDx, count _queue, floor (_cooldown / 60),
		floor (_cooldown mod 60), _queueSummary joinString " | "
	]] call ZAI_fnc_LogMsg;

	if (isNull _grpVehicle || {!alive _grpVehicle}) exitWith {
		_grp setVariable ["ZAI_Init_isArty", false];
		["WARNING", format ["[%1] Artillery Disabled (Gun Unavailable)", _grpIDx]] call ZAI_fnc_LogMsg;
		_lastTime
	};

	_grpVehicle setVehicleAmmo 1;

	if (!canFire _grpVehicle) exitWith {
		["DEBUG", format ["[%1] Artillery Waiting (Gun Cannot Fire)", _grpIDx]] call ZAI_fnc_LogMsg;
		time + 10
	};

	if (_lastTime > time) exitWith {
		["DEBUG", format ["[%1] Artillery Waiting (Ready: %2s - Waiting: %3)", _grpIDx, _lastTime - time, count _queue]] call ZAI_fnc_LogMsg;
		_lastTime
	};

	private _artyAmmo = getArtilleryAmmo [_grpVehicle];
	if (_artyAmmo isEqualTo []) exitWith {
		["DEBUG", format ["[%1] Artillery Aborted (No Ammunition Available)", _grpIDx]] call ZAI_fnc_LogMsg;
		time + 30
	};

	private _mainAmmo = _artyAmmo # 0;
	private _target = [];
	private _remaining = [];

	{
		private _pos = +_x;
		private _nearby = (_pos nearEntities _artySafeDist) select {
			!isAgent _x && {side _x in [WEST, EAST, INDEPENDENT, CIVILIAN]}
		};

		private _friendly = {_x == side _grp || {_x == CIVILIAN}} count (_nearby apply {side _x});
		private _enemy = {_x != side _grp && {_x != CIVILIAN}} count (_nearby apply {side _x});
		
		if (_enemy > _friendly) then {
			if (_target isEqualTo []) then {
				private _dir = random 360;
				_target = [
					(_pos # 0) + (sin _dir * 15),
					(_pos # 1) + (cos _dir * 15),
					_pos param [2, 0]
				];

				["DEBUG", format ["[%1] Artillery Target Found %2 (Friendly: %3 Enemy: %4)", _grpIDx, _target, _friendly, _enemy]] call ZAI_fnc_LogMsg;
			} else {
				_remaining pushBack _pos;
			};
		} else {
			["DEBUG", format ["[%1] Artillery Removing Invalid Request %2 (Friendly: %3 Enemy: %4)", _grpIDx, _pos, _friendly, _enemy]] call ZAI_fnc_LogMsg;
		};
	} forEach _queue;

	if (_target isEqualTo []) exitWith {
		missionNamespace setVariable [_queueName, _remaining];
		["DEBUG", format ["[%1] Artillery Aborted (No Valid Targets)", _grpIDx]] call ZAI_fnc_LogMsg;
		time + 10
	};

	if !(_target inRangeOfArtillery [[_grpLeader], _mainAmmo]) exitWith {
		missionNamespace setVariable [_queueName, _queue];
		["DEBUG", format ["[%1] Artillery Aborted (Invalid Range) Target: %2 Ammo: %3", _grpIDx, _target, _mainAmmo]] call ZAI_fnc_LogMsg;
		time + 10
	};

	missionNamespace setVariable [_queueName, _remaining];
	["DEBUG", format ["[%1] Artillery Mission Started %2", _grpIDx, _target]] call ZAI_fnc_LogMsg;

	private _bearing = random 360;
	private _signalAmmo = "";

	private _smokeAmmo = _artyAmmo select {
		_x in ["8Rnd_82mm_Mo_Smoke_white", "6Rnd_155mm_Mo_smoke", "6Rnd_155mm_Mo_smoke_O"]
	};
	private _flareAmmo = _artyAmmo select {
		_x in ["8Rnd_82mm_Mo_Flare_white", "8Rnd_82mm_Mo_Flare_white_illumination"]
	};

	_signalAmmo = if (sunOrMoon > 0.9) then {
		_smokeAmmo param [0, ""]
	} else {
		_flareAmmo param [0, _smokeAmmo param [0, ""]]
	};

	if (_signalAmmo != "") then {
		["DEBUG", format ["[%1] Artillery Spotting Started (Ammo: %2)", _grpIDx, _signalAmmo]] call ZAI_fnc_LogMsg;

		for "_i" from 1 to 3 do {
			private _distance = 25 + random 25;
			private _dir = _bearing + (-35 + random 70);
			private _pos = [
				(_target # 0) + (sin _dir * _distance),
				(_target # 1) + (cos _dir * _distance),
				_target param [2, 0]
			];

			_grpLeader commandArtilleryFire [_pos, _signalAmmo, 1];
			sleep (5 + random 10);
		};
	} else {
		["DEBUG", format ["[%1] Artillery Spotting Skipped (No Compatible Smoke or Flare Ammo)", _grpIDx]] call ZAI_fnc_LogMsg;
	};

	sleep (5 + random 30);

	{
		private _pos = [
			(_target # 0) + (sin _bearing * _x),
			(_target # 1) + (cos _bearing * _x),
			_target param [2, 0]
		];

		private _offset = -15 + random 30;
		_pos = [
			(_pos # 0) + (sin (_bearing + 90) * _offset),
			(_pos # 1) + (cos (_bearing + 90) * _offset),
			_pos # 2
		];

		_grpLeader commandArtilleryFire [_pos, _mainAmmo, 1];

		["DEBUG", format ["[%1] Artillery Walk-In (%2 of 6) - Distance: %3m", _grpIDx, _forEachIndex + 1, _x]] call ZAI_fnc_LogMsg;
		sleep (5 + random 7);
	} forEach [150, 110, 75, 45, 20, 0];

	_grpVehicle setVehicleAmmo 1;
	["DEBUG", format ["[%1] Artillery Mission Complete", _grpIDx]] call ZAI_fnc_LogMsg;

	time + _artyTime + random _artyTime
};

ZAI_fnc_processGroup = {
	params ["_grp"];
	if (isNull _grp) exitWith {};

	private _areaMarker = _grp getVariable ["ZAI_Init_areaMarker", ""];
	private _areaName = _grp getVariable ["ZAI_Init_areaName", ""];
	private _minDist = _grp getVariable ["ZAI_Init_minDist", 0];
	private _alliedUnitList = _grp getVariable ["ZAI_Init_alliedUnitList", []];
	private _noFollow = _grp getVariable ["ZAI_Init_noFollow", false];
	private _noShare = _grp getVariable ["ZAI_Init_noShare", false];
	private _holdMove = _grp getVariable ["ZAI_Init_holdMove", false];
	private _grpVehicle = _grp getVariable ["ZAI_Init_grpVehicle", objNull];
	private _isAir = _grp getVariable ["ZAI_Init_isAir", false];
	private _isBoat = _grp getVariable ["ZAI_Init_isBoat", false];
	private _isCar = _grp getVariable ["ZAI_Init_isCar", false];
	private _isTank = _grp getVariable ["ZAI_Init_isTank", false];
	private _isStatic = _grp getVariable ["ZAI_Init_isStatic", false];
	private _isMan = _grp getVariable ["ZAI_Init_isMan", false];
	private _isSoldier = _grp getVariable ["ZAI_Init_isSoldier", false];
	private _grpType = _grp getVariable ["ZAI_Init_grpType", []];
	private _grpIDx = _grp getVariable ["ZAI_Init_grpIDx", ""];

	private _lastDamage = _grp getVariable ["ZAI_LastDamage", 0];
	private _lastCount = _grp getVariable ["ZAI_LastCount", 0];
	private _lastPos = _grp getVariable ["ZAI_LastPos", getPosATL leader _grp];
	private _currCycle = _grp getVariable ["ZAI_CurrCycle", missionNamespace getVariable ["ZAI_Cycle", 20]];

	if (({alive _x} count units _grp > 0) && {{isPlayer _x} count units _grp == 0}) then {
		private _cycle = missionNamespace getVariable ["ZAI_Cycle", 20];
		private _safeDist = missionNamespace getVariable ["ZAI_SafeDist", 200];
		private _closeEnough = missionNamespace getVariable ["ZAI_CloseEnough", 50];
		private _shareDist = missionNamespace getVariable ["ZAI_ShareDist", 400];
		private _alertTime = missionNamespace getVariable ["ZAI_AlertTime", 300];

		private _grpUnits = units _grp;
		private _grpLeader = leader _grp;
		private _lastTime = _grp getVariable ["ZAI_WaitTime", 0];
		private _wasHit = false;
		private _wp = objNull;

		if ((_grpUnits select {alive _x && {!(_x getVariable ["ACE_isUnconscious", false])}}) isEqualTo []) exitWith {
			["DEBUG", format ["[%1] Exiting - All dead or down!", _grpIDx]] call ZAI_fnc_LogMsg;
		};

		// Damage detection.
		private _newDamage = 0;
		{
			if (damage _x > 0.2) then {
				_newDamage = _newDamage + damage _x;

				if (_newDamage > _lastDamage) then {
					["DEBUG", format ["[%1] Taken Damage (%2/%3)", _grpIDx, _newDamage, _lastDamage]] call ZAI_fnc_LogMsg;
					_lastDamage = _newDamage;
					_wasHit = true;
					_currCycle = 0.25;
				};
			};
		} forEach _grpUnits;

		private _unitPos = getPos _grpLeader;
		private _foundEnemy = _grpLeader findNearestEnemy _unitPos;
		private _enemyContact = !isNull _foundEnemy && {_grpLeader distance2D _foundEnemy < _shareDist};

		// Find nearest allied combat group.
		private _assistLeader = objNull;
		private _assistDist = _shareDist * 2;

		if (!_noFollow) then {
			{
				if (alive _x && {leader group _x == _x} && {group _x != _grp} && {side _x == side _grp} && {behaviour _x == "COMBAT"}) then {
					private _dist = _grpLeader distance2D _x;

					if (_dist < _assistDist) then {
						_assistLeader = _x;
						_assistDist = _dist;
					};
				};
			} forEach _alliedUnitList;
		};

		private _combatArea = !isNull _assistLeader;

		// Enemy contact.
		if (_enemyContact) then {
			private _enemyOffset = (21 - ((_grp knowsAbout _foundEnemy) * 5)) * 5;
			private _attackPos = _foundEnemy getPos [random _enemyOffset, random 360];
			_attackPos set [2, 0];

			// Queue artillery request.
			private _queueName = format ["ZAI_%1_ArtyQueue", side _grp];
			private _queue = missionNamespace getVariable [_queueName, []];

			if ({_x distance _attackPos < _safeDist} count _queue == 0 && {random 1 <= missionNamespace getVariable ["ZAI_ArtyChance", 0.3]}) then {
				_queue pushBack _attackPos;
				missionNamespace setVariable [_queueName, _queue];
			};

			// Alert nearby ZAU groups.
			{
				private _leader = leader _x;

				if (groupId _x find "ZAU_FREE_" == 0 && { alive _leader} && {_leader distance2D _grpLeader < _shareDist} && {behaviour _leader == "SAFE"}) then {
					_x setBehaviourStrong "AWARE";
					_x setSpeedMode "NORMAL";
					["DEBUG", format ["[%1] Alerting Nearby Group: %2", _grpIDx, groupId _x]] call ZAI_fnc_LogMsg;
				};
			} forEach (allGroups select {side _x == side _grp});

			// Share enemy knowledge.
			if (!_noShare && {_grp knowsAbout _foundEnemy >= 1.5}) then {
				{
					private _allyGrp = group _x;
					private _kbType = _allyGrp getVariable ["ZAI_Type", []];
					private _kb = switch (true) do {
						case ("VEHICLE" in _kbType): {2};
						case ("ARMOURED" in _kbType): {3};
						case ("STATIC" in _kbType): {3};
						case ("AIR" in _kbType): {4};
						default {1.5};
					};

					if (_allyGrp knowsAbout _foundEnemy < _kb) then {
						["DEBUG", format ["[%1] Revealing %2 to %3", _grpIDx, _foundEnemy, _allyGrp]] call ZAI_fnc_LogMsg;
						_allyGrp reveal [_foundEnemy, _kb];
					};
				} forEach (_alliedUnitList select {
					alive _x && {local _x} && {leader group _x == _x} && {group _x != _grp} &&
					{_x distance _foundEnemy < _shareDist || {"STATIC" in ((group _x) getVariable ["ZAI_Type", []])}} &&
					{(group _x) getVariable ["ZAI_AREA", _areaName] == _areaName}
				});
			};

			// Reaction cooldown and airborne target checks.
			if (time < _lastTime || {isNull _foundEnemy} || {!alive _foundEnemy} || {(getPosATL _foundEnemy) # 2 > 25}) exitWith {};

			["DEBUG", format ["[%1] Spotted %2 - %3m", _grpIDx, name _foundEnemy, round (_grpLeader distance2D _foundEnemy)]] call ZAI_fnc_LogMsg;

			if (_wasHit) then {
				_grp enableAttack true;

				if (_isMan) then {
					{
						if (alive _x) then {
							_x setUnitPosWeak "DOWN";
							_x doWatch _foundEnemy;

							if (random 1 > 0.5) then {
								sleep 1;
								_x selectWeapon "throw";
								_x forceWeaponFire ["SmokeShellMuzzle", "SmokeShellMuzzle"];
							};
						};
					} forEach _grpUnits;

					(selectRandom (_grpUnits select {alive _x})) suppressFor (10 + random 10);
				};
			};

			_lastTime = time + _alertTime;

			if (_isStatic || {!_isSoldier}) exitWith {};

			_holdMove = false;

			private _moveDist = _safeDist min (_grpLeader distance _foundEnemy);
			private _dir = _grpLeader getRelDir _foundEnemy;
			private _enemyDir = _foundEnemy getRelDir _grpLeader;
			private _offset = 90 + random 25 - random 25;

			private _avoidPos = _grpLeader getRelPos [_moveDist, _dir - _offset];
			private _flankPos = _foundEnemy getRelPos [_moveDist, _enemyDir + _offset];
			private _avoidPosR = _grpLeader getRelPos [_moveDist, _dir + _offset];
			private _flankPosR = _foundEnemy getRelPos [_moveDist, _enemyDir - _offset];

			if (random 1 > 0.5) then {
				_avoidPos = _avoidPosR;
				_flankPos = _flankPosR;
			};

			// Adjust vehicle waypoints to roads.
			if (!isNull _grpVehicle) then {
				private _road = [_avoidPos, 100] call BIS_fnc_nearestRoad;
				if (!isNull _road) then {_avoidPos = getPos _road};

				_road = [_flankPos, 100] call BIS_fnc_nearestRoad;
				if (!isNull _road) then {_flankPos = getPos _road};
			};

			private _movePos = _avoidPos;
			{
				if ((_x # 0) inArea _areaMarker) exitWith {_movePos = _x # 0};
			} forEach (selectBestPlaces [_foundEnemy, _safeDist, "(6*hills + 2*forest + 4*houses + 1.5*meadow + 2*trees) - (1000*sea) - (100*deadbody)", 100, 5]);

			private _evadeWPs = [_avoidPos, _flankPos, _attackPos] select {!surfaceIsWater _x};
			if (_evadeWPs isEqualTo []) exitWith {};
			if (surfaceIsWater _movePos) then {_movePos = selectRandom _evadeWPs};

			while {count wayPoints _grp > 1} do {
				deleteWaypoint ((wayPoints _grp) # 0);
				sleep 0.5;
			};

			if (_wasHit && _isMan) then {
				if (count _grpUnits > 2) then {
					_wp = _grp addWaypoint [_attackPos, 0];
					_wp setWaypointType "SAD";
					_wp setWaypointSpeed "NORMAL";
					_wp setWaypointFormation "WEDGE";
					_wp setWaypointBehaviour "COMBAT";
					_grp setCurrentWaypoint _wp;
					_grp enableAttack true;
					[_grp, "Task", "ATTACK"] call ZAI_fnc_setGroupVariable;
				} else {
					"SmokeShell" createVehicle (_grpLeader getPos [random 3, _attackPos getDir _grpLeader]);

					_wp = _grp addWaypoint [_grpLeader getPos [_safeDist, _attackPos getDir _grpLeader], 0];
					_wp setWaypointSpeed "NORMAL";
					_wp setWaypointStatements ["true", "(group this) enableAttack true"];
					_wp setWaypointFormation "WEDGE";
					_wp setWaypointBehaviour "AWARE";
					_grp setCurrentWaypoint _wp;
					_grp enableAttack false;

					{doStop _x; _x doFollow _grpLeader} forEach _grpUnits;
					[_grp, "Task", "RETREAT"] call ZAI_fnc_setGroupVariable;
				};
			} else {
				private _taskType = selectRandom ["EVADE", "EVADE", "FLANK", "ATTACK", "ASSAULT"];
				[_grp, "Task", _taskType] call ZAI_fnc_setGroupVariable;

				switch (_taskType) do {
					case "EVADE": {_evadeWPs = [_movePos]};
					case "FLANK": {_evadeWPs = _evadeWPs - [_attackPos]};
					case "ATTACK": {_evadeWPs = _evadeWPs - [_avoidPos] - [_flankPos]};
				};

				{
					_wp = _grp addWaypoint [_x, 0];
					_wp setWaypointType "MOVE";
					_wp setWaypointSpeed "NORMAL";
					_wp setWaypointBehaviour "AWARE";
					_wp setWaypointCompletionRadius (_closeEnough / 2);

					if (_isMan) then {_wp setWaypointFormation "WEDGE"};
					if (_forEachIndex == 0) then {_grp setCurrentWaypoint _wp};

					if (_x isEqualTo _flankPos && {!canFire vehicle _grpLeader}) then {
						_wp setWaypointType "GETOUT";
						_wp setWaypointStatements ["true", "{unassignVehicle _x; [_x] orderGetIn false;} forEach units this;"];
					};

					if (_x isEqualTo _attackPos) then {_wp setWaypointType "SAD"};
				} forEach _evadeWPs;

				["DEBUG", format ["[%1] Task %2 - %3 WPs added.", _grpIDx, _taskType, count _evadeWPs]] call ZAI_fnc_LogMsg;
			};

			_lastTime = time + _alertTime;
		};

		// Patrol and assistance.
		if (!_isStatic && {!_holdMove || {_enemyContact} || {_combatArea}}) then {
			if (count wayPoints _grp - currentWaypoint _grp == 0) then {
				private _newGrpPos = getPos _grpLeader;

				if (_combatArea) then {
					_newGrpPos = getPosATL _assistLeader;
				} else {
					private _tries = 0;

					while {_unitPos distance2D _newGrpPos < _minDist} do {
						_tries = _tries + 1;
						private _tempPos = [_areaMarker] call BIS_fnc_randomPosTrigger;
						private _roads = (_tempPos nearRoads _safeDist) select {count roadsConnectedTo _x > 0};
						private _water = surfaceIsWater _tempPos;

						if (_isAir || {_isBoat && _water}) exitWith {_newGrpPos = _tempPos};

						if (!_water && {(_isCar || _isTank) && {!(_roads isEqualTo [])}}) exitWith {
							_newGrpPos = getPos (_roads # 0);
						};

						if (!_water && _isMan) exitWith {
							if (_roads isNotEqualTo [] && {random 1 > 0.5}) then {
								_newGrpPos = getPos (_roads # 0);
							} else {
								private _buildings = nearestObjects [_tempPos, ["House"], 75];
								_newGrpPos = if (count _buildings > 0 && {random 1 > 0.4}) then {
									getPosATL (selectRandom _buildings)
								} else {
									_tempPos
								};
							};
						};

						if (_tries > 25) exitWith {
							if !(_grp getVariable ["ZAI_Warned", false]) then {
								["WARNING", format ["[%1] Tried %2 times to find WP [%3]", _grpIDx, _tries, _grpType]] call ZAI_fnc_LogMsg;
								_grp setVariable ["ZAI_Warned", true];
							};

							if (_isAir || {!_water && {!_isBoat}}) then {_newGrpPos = _tempPos};
						};

						sleep 0.1;
					};
				};

				_newGrpPos set [2, 0];
				_wp = _grp addWaypoint [_newGrpPos, 25];
				_wp setWaypointType (["MOVE", "SAD"] select _isAir);
				_wp setWaypointCompletionRadius (_closeEnough / 2);
				_wp setWaypointCombatMode "YELLOW";
				_wp setWaypointFormation "FILE";
				_wp setWaypointBehaviour (["SAFE", "AWARE"] select (_enemyContact || _combatArea));
				_wp setWaypointSpeed (["LIMITED", "NORMAL"] select (_enemyContact || _combatArea));
				_grp setCurrentWaypoint _wp;

				if (_combatArea) then {
					[_grp, "Task", "ASSIST"] call ZAI_fnc_setGroupVariable;
				} else {
					if (!_enemyContact) then {[_grp, "Task", "PATROL"] call ZAI_fnc_setGroupVariable};
				};

				_currCycle = if (_combatArea || _enemyContact) then {2} else {_cycle};

				if ("Man" in _grpType) then {
					_grpLeader commandMove _newGrpPos;
					{doStop _x; _x doFollow _grpLeader} forEach _grpUnits;
				};
			} else {
				if (_combatArea && {behaviour _grpLeader == "SAFE"}) then {
					_grp setBehaviourStrong "AWARE";
					_grp setSpeedMode "NORMAL";
				};
			};
		};

		// Artillery is processed separately.
		if (_grp getVariable ["ZAI_Init_isArty", false]) then {
			_lastTime = [_grp, _grpLeader, _lastTime] call ZAI_fnc_processArtillery;
		};

		// Stuck recovery.
		if (
			!_isStatic &&
			(!_holdMove || {_enemyContact} || {_combatArea}) &&
			!_wasHit &&
			{alive _grpLeader} &&
			{isNull _grpVehicle || {!dynamicSimulationEnabled _grpVehicle}}
		) then {
			private _currentPos = getPosATL _grpLeader;
			_lastCount = if (_lastPos distance2D _currentPos < 2) then {_lastCount + 1} else {0};

			private _wps = wayPoints _grp;
			private _currentWP = _wps select {(_x # 1) == currentWaypoint _grp};
			private _destination = if (_currentWP isEqualTo []) then {[]} else {getWPPos (_currentWP # 0)};
			private _hasDestination = !(_destination isEqualTo []) && {_currentPos distance2D _destination > _closeEnough};

			if (_lastCount == 3 && _hasDestination) then {
				["INFO", format ["[%1] Stuck Recovery Stage 1 - Reissuing movement order", _grpIDx]] call ZAI_fnc_LogMsg;

				while {count wayPoints _grp > 1} do {deleteWaypoint ((wayPoints _grp) # 0)};

				_wp = _grp addWaypoint [_destination, 0];
				_wp setWaypointType "MOVE";
				_wp setWaypointCompletionRadius (_closeEnough / 2);
				_wp setWaypointSpeed "NORMAL";
				_wp setWaypointBehaviour "AWARE";
				_grp setCurrentWaypoint _wp;
				_grpLeader doMove _destination;
			};

			if (_lastCount == 5 && _hasDestination) then {
				["WARNING", format ["[%1] Stuck Recovery Stage 2 - Attempting local recovery", _grpIDx]] call ZAI_fnc_LogMsg;

				if (_isMan) then {
					{
						if (alive _x && {vehicle _x == _x}) then {
							doStop _x;
							_x doFollow _grpLeader;
						};
					} forEach _grpUnits;
				} else {
					_grpLeader doMove _destination;
					if (!isNull _grpVehicle) then {_grpVehicle engineOn true};
				};
			};

			if (_lastCount == 9 && _hasDestination) then {
				if (_isMan) then {
					private _recoveryPos = [_currentPos, 20, 60, 3, 0, 0, 0] call BIS_fnc_findSafePos;

					if !(_recoveryPos isEqualTo [] || {surfaceIsWater _recoveryPos}) then {
						["WARNING", format ["[%1] Stuck Recovery Stage 3 - Redirecting infantry", _grpIDx]] call ZAI_fnc_LogMsg;

						while {count wayPoints _grp > 1} do {deleteWaypoint ((wayPoints _grp) # 0)};

						_wp = _grp addWaypoint [_recoveryPos, 0];
						_wp setWaypointType "MOVE";
						_wp setWaypointCompletionRadius 10;
						_wp setWaypointSpeed "NORMAL";
						_wp setWaypointBehaviour "AWARE";
						_grp setCurrentWaypoint _wp;
						_grpLeader doMove _recoveryPos;
					} else {
						["WARNING", format ["[%1] Stuck Recovery Stage 3 - No safe position found", _grpIDx]] call ZAI_fnc_LogMsg;
					};
				} else {
					if (!isNull _grpVehicle) then {
						if (damage _grpVehicle > 0.35) then {
							_grpVehicle setDamage ((damage _grpVehicle) min 0.25);
							["WARNING", format ["[%1] Stuck Recovery Stage 3 - Partially repairing vehicle", _grpIDx]] call ZAI_fnc_LogMsg;
						};

						_grpLeader doMove _destination;
					};
				};

				_lastCount = 0;
			};
		} else {
			_lastCount = 0;
		};

		_lastPos = getPosATL _grpLeader;

		[_grp, "EnemyUnit", _foundEnemy] call ZAI_fnc_setGroupVariable;
		[_grp, "EnemyPos", if (isNull _foundEnemy) then {[0,0,0]} else {getPos _foundEnemy}] call ZAI_fnc_setGroupVariable;
		[_grp, "Behaviour", behaviour _grpLeader] call ZAI_fnc_setGroupVariable;
		[_grp, "Speed", speedMode _grp] call ZAI_fnc_setGroupVariable;
		[_grp, "WaitTime", _lastTime] call ZAI_fnc_setGroupVariable;
	};

	_grp setVariable ["ZAI_LastDamage", _lastDamage];
	_grp setVariable ["ZAI_LastCount", _lastCount];
	_grp setVariable ["ZAI_LastPos", _lastPos];
	_grp setVariable ["ZAI_CurrCycle", _currCycle];
	_grp setVariable ["ZAI_NextUpdate", time + (_currCycle max 1)];
};


// *************** MAIN CODE START ***************
// We need a group and marker as minimum
if (count _this < 2) exitWith {
	if (format["%1",_this]!="INIT") then {
		["ERROR", "Unit and marker name have to be defined!"] call ZAI_fnc_LogMsg;
	};
};

// Convert params to UPPER CASE
private _params = [];
{ if ( _x isEqualType "" ) then { _params pushBack (toUpper _x) } } forEach _this;

params ["_grp", "_areaMarker"];

if (isNil "_areaMarker") exitWith { ["ERROR", "Area marker not defined. Typo, or name not enclosed in quotation marks?"] call ZAI_fnc_LogMsg };	

private _areaName = if (_areaMarker isEqualType "") then { _areaMarker } else { vehicleVarName _areaMarker };
private _areaSize = if (_areaMarker isEqualType "") then { getMarkerSize _areaMarker } else { triggerArea _areaMarker };
if (_areaMarker isEqualType "" && !("SHOWMARKER" in _params)) then { _areaMarker setMarkerAlpha 0; };
if (_areaSize isEqualTo [] || {_areaSize#0 == 0}) exitWith { ["ERROR", format ["Invalid Marker/Trigger: %1", _areaName]] call ZAI_fnc_LogMsg };

// Minimum WP distance
private _minDist = (_areaSize#0 + _areaSize#1) / 4;

// Wait until mission start to continue
sleep 3 + random 3;
// Validate group.
if (isNil "_grp") exitWith { ["ERROR", "Invalid Group or Object"] call ZAI_fnc_LogMsg };
if (_grp isEqualType objNull) then { _grp = group _grp };
if (isNull _grp || {({alive _x} count units _grp) == 0}) exitWith { ["ERROR", format ["No living units in %1", _grp]] call ZAI_fnc_LogMsg };
if ((_grp getVariable ["ZAI_ID", -1]) > 0) exitWith { ["ERROR", format ["UPS Already Active on %1", _grp]] call ZAI_fnc_LogMsg };

// Assign unique instance ID.
private _id = (missionNamespace getVariable ["ZAI_ID", 0]) + 1;
missionNamespace setVariable ["ZAI_ID", _id, true];

private _grpIDx = str _id;
_grp setVariable ["ZAI_ID", _id, true];
_grp setVariable ["ZAI_AREA", _areaName];
missionNamespace setVariable [format ["ZAI_%1_%2", side _grp, _grpIDx], _grp];

private _grpVehicle = objNull;
{ 
	if (!isNull assignedVehicle _x) then { _grpVehicle = vehicle _x };
} forEach units _grp;

// What type of "vehicle" is unit ?
private _isAir = _grpVehicle isKindOf "air";
private _isBoat = _grpVehicle isKindOf "ship";
private _isCar = _grpVehicle isKindOf "car";
private _isTank = _grpVehicle isKindOf "tank" || _grpVehicle isKindOf "armored";
private _isArty = if (!isNull _grpVehicle) then { "Artillery" in getArray (configFile >> "CfgVehicles" >> typeOf _grpVehicle >> "availableForSupportTypes") } else { FALSE }; 
private _isStatic = _grpVehicle isKindOf "staticWeapon" || _grpVehicle isKindOf "static" || (!isNull _grpVehicle && isNull driver _grpVehicle);
private _isMan = !_isAir && !_isBoat && !_isCar && !_isTank && !_isStatic && !_isArty;

if (!isNull _grpVehicle && _isMan) then { ["WARNING", format["[%1] was an unknown vehicle type", typeOf _grpVehicle]] call ZAI_fnc_LogMsg; };
if (!isNull _grpVehicle) then { _grp selectLeader driver _grpVehicle; [leader _grp] orderGetIn true; };

private _grpType = ([(["","Arty"] select _isArty), (["","Man"] select _isMan), (["","Air"] select _isAir), (["","Ship"] select _isBoat), (["","Vehicle"] select _isCar), (["","Armoured"] select _isTank), (["","Static"] select _isStatic)] - [""]);
_grp setGroupIdGlobal [format["ZAI_%1_%2", _grpIDx, toUpper (_grpType#0)]];
_grp setVariable ["ZAI_Type", _grpType apply { toUpper _x }];
_grp setVariable ["ZAI_Vehicle", _grpVehicle];
["DEBUG", format["[%1] was detected as %2 %3 %4", groupID _grp, _grpType  joinString ", ", if (!isNull _grpVehicle) then { format["(%1)", typeOf _grpVehicle] } else {  format["(%1)", typeOf leader _grp] }, _params]] call ZAI_fnc_LogMsg;

//if _isStatic then { [_grp, "Task", "STATIC"] call ZAI_fnc_setGroupVariable; }; // Statics won't be tasked.

// check to see whether group is neutral (for attack and avoidance manoeuvres)
private _isSoldier = FALSE;
{
	if (side _grp getFriend _x < 0.6) exitWith { _isSoldier = TRUE };
} forEach [EAST, WEST, INDEPENDENT, CIVILIAN];

private _alliedUnitList = [];

if _isSoldier then {
	{
		if ([side _x, side _grp] call BIS_fnc_areFriendly) then { _alliedUnitList pushBack _x };
	} forEach allUnits;
};

_alliedUnitList = _alliedUnitList - (switchableUnits + playableUnits) - (units _grp);

private _noFollow = ("NOFOLLOW" in _params);
private _noShare = ("NOSHARE" in _params);
private _holdMove = ("NOMOVE" in _params || "NOWP" in _params);
if ("NOAI" in _params) then {_isSoldier = FALSE } else {
	{
		private _ai = _x;
		_ai setSkill 1;
		_ai allowFleeing 0;
		{ _ai setSkill _x } forEach _unitSkill;
	} forEach units _grp;
};

if (_holdMove) then { [_grp, "Task", "HOLD"] call ZAI_fnc_setGroupVariable; };

if (!_holdMove && !("NOSLOW" in _params)) then {
	_grp setBehaviourStrong "SAFE";
	_grp setSpeedMode "LIMITED";
	_grp setCombatMode "YELLOW";
	{ _x setUnitPos "AUTO" } forEach units _grp;
};

// Set random pos if required.
private _unitPos = getPos leader _grp;
if ("RANDOM" in _params) then {
	if (dynamicSimulationEnabled _grp) then {
		_grp enableDynamicSimulation false;
		_grp spawn {
			sleep 30;
			if (!isNull _this) then { _this enableDynamicSimulation true };
		};
	};
	
	// Find a random position (try a max of 20 positions)
	private _randPos = _unitPos;

	private _choosePos = TRUE;
	private _counter = 0;
	while {_choosePos} do {
		_counter = _counter + 1;
		_randPos = [_areaMarker] call BIS_fnc_randomPosTrigger;
		
		// If no mines are nearby check agains the type.
		if (isNull (nearestObject [_randPos, "MineGeneric"])) then {
			if (_isAir) exitWith { _choosePos = FALSE };
			if (_isBoat && surfaceIsWater _randPos) exitWith { _choosePos = FALSE };
			if (!surfaceIsWater _randPos) exitWith { _choosePos = FALSE };
		};
		
		// Just exit if we've been searching too long.
		if (_counter > 25) then { _choosePos = FALSE };
	};
	
	_randPos = [_randPos, 1, 50, 2, 0, 0, 0, [], [_unitPos,_unitPos]] call BIS_fnc_findSafePos;
	
	// Put vehicle to a random spot
	if (!isNull _grpVehicle && !_isStatic) then {
		private _vehArray = (units _grp apply { assignedVehicle _x }) - [objNull];		
		_randPos = [_randPos, 1, 250, round ((sizeOf (typeOf _grpVehicle)) / 2), 0, 0, 0, [], [_randPos,_randPos]] call BIS_fnc_findSafePos;
		
		// Get all assigned vehicles & move them to a safe location.
		{ 
			private _roads = _randPos nearRoads 250;
			
			if (count _roads > 0 && (_isCar || _isTank)) then {
				_x setVehiclePosition [getPos (selectRandom _roads), [], 25, "NONE"]; 
			} else {
				_x setVehiclePosition [_randPos, [], 50, "NONE"]; 
			};
			
			_randPos = getPos _x;
			//_tempPos = [_randPos, 1, 250, round ((sizeOf (typeOf _grpVehicle)) / 2), 0, 0, 0, [], [_randPos,_randPos]] call BIS_fnc_findSafePos;
			//if (count _tempPos > 0) then { _x setPos _tempPos } else { _x setPos _randPos };
		} forEach (_vehArray arrayIntersect _vehArray);
	};
	
	// Move anyone over 25m away to the area.
	{ 
		if (_x distance2D _randPos > 25 && vehicle _x == _x) then { 
			_x setVehiclePosition [_randPos, [], 5, "NONE"]; 
			//_x setPos ([_randPos, 1, 50, 1, 1, 0, 0, [], [_randPos,_randPos]] call BIS_fnc_findSafePos) 
		};
	} forEach units _grp;
};

// track unit
private _trackGrp = ("TRACK" in _params || ZAI_Debug);
if (_trackGrp) then {
	private _icon = "o_unknown";
	
	switch true do {
		case (_grpVehicle isKindOf "staticWeapon"): { if ("Artillery" in getArray (configFile >> "CfgVehicles" >> typeOf _grpVehicle >> "availableForSupportTypes")) then { _icon = "o_mortar" } else { _icon = "o_installation" } };
		case (_grpVehicle isKindOf "Truck" || _grpVehicle isKindOf "Car"): { _icon = "o_mech_inf" };
		case (_grpVehicle isKindOf "Tank"): { _icon = "o_armor" };
		case (_grpVehicle isKindOf "Plane_Base_F"): { _icon = "o_plane" };
		case (_grpVehicle isKindOf "UAV_02_base_F"): { _icon = "o_uav" };
		case (_grpVehicle isKindOf "Helicopter"): { _icon = "o_air" };
		case (_grpVehicle isKindOf "Boat_F"): { _icon = "o_naval" };
		case (isNull _grpVehicle || _grpVehicle isKindOf "Man"): { _icon = "o_inf" };
	};

	_grp addGroupIcon [_icon];
	_grp setgroupIconParams [[side _grp, false] call BIS_fnc_sideColor,_grpIDx,0.8,TRUE];
	
	if !ZAI_Debug exitWith {};
	
	if (isNil "ZAI_GroupIconEH") then {
		ZAI_GroupIconEH = addMissionEventHandler ["GroupIconOverEnter", {
			params [
				"_is3D", "_group", "_waypointId",
				"_posX", "_posY",
				"_shift", "_control", "_alt"
			];
			
			private _fnc_MarkDot = { 
				params ["_name","_pos","_color"];
				private _mkr = createMarkerLocal [_name, _pos];
				_mkr setMarkerShapeLocal "ICON";
				_mkr setMarkerTypeLocal "MIL_DOT";
				_mkr setMarkerColorLocal _color;
				_mkr setMarkerSizeLocal [.8,.8];
			};
			
			private _fnc_MarkLine = {
				params ["_name","_from","_to","_color"];
				private _la = createMarkerLocal [_name, _from];
				_la setMarkerShapelocal "RECTANGLE";
				_la setMarkerColorlocal _color;
				private _ld = ((_from distance _to) / 2);
				private _lr = ((_to#0) - (_from#0)) atan2 ((_to#1) - (_from#1));
				private _lp = [(_from#0) + (Sin (_lr) * _ld),(_from#1) + (Cos (_lr) * _ld),0];
				_la setMarkerSizelocal [_ld,1];
				_la setMarkerPosLocal _lp;
				_la setMarkerDirlocal (_lr - 90);
			};
			
			//_sideColor = [side _group, true] call BIS_fnc_sideColor;
			private _wp = (wayPoints _group) param [currentWaypoint _group, []];
			
			private _text = format["<br/><t size='1.25' font='TahomaB' color='#72E500'>%1 Group</t><br/>",groupId _group];
			
			_text = _text + format["%1 Units - %2", {alive _x } count units _group, (_group getVariable ["ZAI_Type", []]) joinString ", "];
			_text = _text + "<t align='left'>";
			_text = _text + format["Task: %1 (%2)<br/>",_group getVariable ["ZAI_Task", "-"], if (_group getVariable ["ZAI_WaitTime", time] >= time ) then { (_group getVariable ["ZAI_WaitTime", time]) - time } else { "-" }];
			_text = _text + format["Combat: %1<br/>", combatMode leader _group];
			_text = _text + format["Behaviour: (%1/%2)<br/>",_group getVariable ["ZAI_Behaviour", "-"], behaviour leader _group];
			_text = _text + format["Speed: (%1/%2)<br/>",_group getVariable ["ZAI_Speed", "-"], speedMode leader _group];
			_text = _text + format["Nearest Enemy: %1 (%2)<br/>",if (isNull (_group getVariable ["ZAI_EnemyUnit", objNull])) then { "None" } else { _group getVariable "ZAI_EnemyUnit" }, _group knowsAbout (_group getVariable ["ZAI_EnemyUnit", objNull])];
			_text = _text + format["Attack Pos: %1 (Wait Time: %2)<br/>",_group getVariable ["ZAI_EnemyPos", []],_group getVariable ["ZAI_WaitTime", []]];
			_text = _text + "<br/>";
			
			if !(_wp isEqualTo []) then {
				_text = _text + format["Current WP (#%1)<br/>Type: %2<br/>Combat: %3<br/>Speed: %4<br/>", (currentWaypoint _group), waypointType _wp, waypointBehaviour _wp, waypointSpeed _wp];
			};
			_text = _text + "</t><br/><br/><br/>";
			
			private _lastPos = getPos leader _group;
			
			// Draw out wayPoints
			{
				_x params ["_grp","_wpID"];
				
				private _color = switch (waypointBehaviour _x) do {
					case "CARELESS": { "ColorWhite" };
					case "SAFE": { "ColorGreen" };
					case "AWARE": { "ColorOrange" };
					case "COMBAT": { "ColorRed" };
					case "STEALTH": { "ColorBlue" };
					default { "ColorBlack" };
				};
				
				[format["gIcon_wp_dot_%1", _forEachIndex], getWPPos _x, _color] call _fnc_MarkDot;
				[format["gIcon_wp_line_%1", _forEachIndex], _lastPos, getWPPos _x, _color] call _fnc_MarkLine;

				_lastPos = getWPPos _x;
			} forEach (wayPoints _group select { _x#1 >= (currentWaypoint _group) });
			
			// Draw attack position
			if !(_group getVariable ["ZAI_EnemyPos", []] in [[],[0,0,0]]) then {
				private _pos = _group getVariable ["ZAI_EnemyPos", []];
				["gIcon_at_dot",_pos,"ColorRed"] call _fnc_MarkDot;
				["gIcon_at_line",getPos leader _group,_pos,"ColorRed"] call _fnc_MarkLine;
			};
				
			hintSilent parseText _text;
		}];
	};
	
	if (isNil "ZAI_GroupIconEHL") then {
		ZAI_GroupIconEHL = addMissionEventHandler ["GroupIconOverLeave", {
			{ deleteMarkerLocal _x; } forEach (allMapMarkers select { ["gIcon_",_x] call BIS_fnc_inString }); hintSilent "" 
		}];
	};
};	

// duplicate team
if (_params findIf { "COPY" in _x } > -1) then {
	private _copyParam = _params select (_params findIf { "COPY" in _x });
	private _copyParts = _copyParam splitString ":";
	private _num = parseNumber (_copyParts param [1, "0"]);

	if (_num < 1) exitWith { ["DEBUG", format["[%1] Cannot COPY - Invalid Number", _grpIDx]] call ZAI_fnc_LogMsg; };
	if !_isMan exitWith { ["DEBUG", format["[%1] Cannot COPY - Vehicles are not supported", _grpIDx]] call ZAI_fnc_LogMsg; };
	
	for "_i" from 1 to _num do {
		private _grpN = createGroup [side _grp, true];

		{
			private _unitO = _x;
			[_unitO, [missionNamespace, "var_ups_tempGear"]] call BIS_fnc_saveInventory;
			
			private _unitN = _grpN createUnit [typeOf _x, [0,0,0], [], 0, "FORM"];
			[_unitN] joinSilent _grpN;
			
			[_unitN, [missionNamespace, "var_ups_tempGear"]] call BIS_fnc_loadInventory;
			
			sleep 0.5;
		} forEach (units _grp);
		
		[_grpN, _areaMarker, "RANDOM"] execVM "scripts\UPS\UPS_Lite.sqf";
	};
};

// UPS Loop Common Variables
private _lastDamage = 0;
private _lastCount = 0;

_grp deleteGroupWhenEmpty TRUE; // Don't keep the group when empty.

private _currCycle = missionNamespace getVariable ["ZAI_Cycle", 20];

// Register this group with the central ZAI manager.
_grp setVariable ["ZAI_LastDamage", 0];
_grp setVariable ["ZAI_LastCount", 0];
_grp setVariable ["ZAI_LastPos", _unitPos];
_grp setVariable ["ZAI_CurrCycle", missionNamespace getVariable ["ZAI_Cycle", 20]];
_grp setVariable ["ZAI_NextUpdate", time];
_grp setVariable ["ZAI_Processing", false];
_grp setVariable ["ZAI_Init_areaMarker", _areaMarker];
_grp setVariable ["ZAI_Init_areaName", _areaName];
_grp setVariable ["ZAI_Init_minDist", _minDist];
_grp setVariable ["ZAI_Init_alliedUnitList", _alliedUnitList];
_grp setVariable ["ZAI_Init_noFollow", _noFollow];
_grp setVariable ["ZAI_Init_noShare", _noShare];
_grp setVariable ["ZAI_Init_holdMove", _holdMove];
_grp setVariable ["ZAI_Init_grpVehicle", _grpVehicle];
_grp setVariable ["ZAI_Init_isAir", _isAir];
_grp setVariable ["ZAI_Init_isBoat", _isBoat];
_grp setVariable ["ZAI_Init_isCar", _isCar];
_grp setVariable ["ZAI_Init_isTank", _isTank];
_grp setVariable ["ZAI_Init_isArty", _isArty];
_grp setVariable ["ZAI_Init_isStatic", _isStatic];
_grp setVariable ["ZAI_Init_isMan", _isMan];
_grp setVariable ["ZAI_Init_isSoldier", _isSoldier];
_grp setVariable ["ZAI_Init_grpType", _grpType];
_grp setVariable ["ZAI_Init_grpIDx", _grpIDx];
_grp setVariable ["ZAI_Init_unitPos", _unitPos];
if (isNil "ZAI_Groups") then { ZAI_Groups = []; };
if !(_grp in ZAI_Groups) then { ZAI_Groups pushBack _grp; };

// Start the shared manager if it is not already running.
if (isNil "ZAI_ManagerRunning" || {!ZAI_ManagerRunning}) then { [] spawn ZAI_fnc_mainManager };
