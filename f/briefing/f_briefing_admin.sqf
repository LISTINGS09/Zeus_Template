// F3 - Briefing
// Credits: Please see the F3 online manual http://www.ferstaberinde.com/f3/en/
// ====================================================================================
// ADD MISSION MAKER NOTES SECTIONS
// All text added to f_var_CustomNotes will only be visible to the current admin

f_var_isAdmin = true; // Allows the player to exit the spectator menu in fn_spectateInit.sqf

if (isNil "f_var_CustomNotes") then {
	f_var_CustomNotes = "";
};

if (isNil "var_dropAmmo") then {
	var_dropAmmo = false;
};

if (player diarySubjectExists "ZeuAdmin") then {
	player removeDiarySubject "ZeuAdmin";
};

player createDiarySubject ["ZeuAdmin", "** Admin **"];

f_var_trans = 300; // Default weather transition time (seconds)

// Zeus Curator Diary
fnc_AdminCurator = {
    // Remove previous diary entry
    if (!isNil "DiaryRecord_Zeus") then {
        player removeDiaryRecord ["ZeuAdmin", DiaryRecord_Zeus];
    };

    // Helper: create an execute link
    private _link = {
        params ["_label", "_expression"];

        format [
            "<execute expression=""%2"">%1</execute>",
            _label,
            _expression
        ]
    };

    // Helper: create section heading
    private _heading = {
        params ["_title", ["_size", 16], ["_colour", "#80FF00"]];

        format [
            "<font size='%1' color='%2'>%3</font><br/>",
            _size,
            _colour,
            _title
        ]
    };

    // Current curator assignments
    private _curators = allCurators select {
        !isNull (getAssignedCuratorUnit _x)
    };

    private _curatorText = if (_curators isEqualTo []) then {
        "<font color='#FF0000'>No Zeus curators assigned.</font><br/>"
    } else {
        (_curators apply {
            private _unit = getAssignedCuratorUnit _x;
            format [
                "<font color='#80FF00'>%1</font> - %2<br/>",
                name _unit,
                groupId (group _unit)
            ]
        }) joinString ""
    };

    private _missionZeus = "";

    // CURRENT ZEUS
    _missionZeus = _missionZeus + (["CURRENT ZEUS", 18] call _heading);
    _missionZeus = _missionZeus + _curatorText;
    _missionZeus = _missionZeus + ( ["Refresh", "[] spawn fnc_AdminCurator"] call _link );
    _missionZeus = _missionZeus + "<br/><br/>";

    // ZEUS SUPPORT
    _missionZeus = _missionZeus + (["ZEUS SUPPORT", 18] call _heading);

    _missionZeus = _missionZeus + ( [format ["Assign ZEUS to %1", profileName], 
            "if (isNull (getAssignedCuratorLogic player)) then {
                [player] remoteExec ['f_fnc_zeusAssign',2];
            } else {
                hintSilent 'A curator is already assigned!';
            };"] call _link );

    _missionZeus = _missionZeus + "  |  ";

    _missionZeus = _missionZeus + ( ["Disable ZEUS", 
            "if (isNull (getAssignedCuratorLogic player)) then {
                hintSilent 'Assign ZEUS first!';
            } else {
                [player] remoteExec ['f_fnc_zeusTerm',2];
            };"] call _link );

    _missionZeus = _missionZeus + "<br/>Assign or remove your Zeus curator.<br/><br/>";

    // OBJECT MANAGEMENT
    _missionZeus = _missionZeus + (["OBJECT MANAGEMENT", 18] call _heading);
    _missionZeus = _missionZeus + ( ["West", "[player,west] remoteExec ['f_fnc_zeusAddObjects',2];"] call _link ) + "  |  ";
    _missionZeus = _missionZeus + ( ["East", "[player,east] remoteExec ['f_fnc_zeusAddObjects',2];"] call _link ) + "  |  ";
    _missionZeus = _missionZeus + ( ["Independent", "[player,resistance] remoteExec ['f_fnc_zeusAddObjects',2];"] call _link ) + "  |  ";
    _missionZeus = _missionZeus + ( ["Civilian", "[player,civilian] remoteExec ['f_fnc_zeusAddObjects',2];"] call _link ) + "  |  ";
    _missionZeus = _missionZeus + ( ["Logic", "[player,sideLogic] remoteExec ['f_fnc_zeusAddObjects',2];"] call _link );
    _missionZeus = _missionZeus + "<br/>Add all objects belonging to a particular side.<br/><br/>";

    _missionZeus = _missionZeus + ( ["Add Everything", "[player,true] remoteExec ['f_fnc_zeusAddObjects',2];"] call _link ) + "  |  ";
    _missionZeus = _missionZeus + ( ["Remove Everything", "[player,false] remoteExec ['f_fnc_zeusAddObjects',2];"] call _link );
    _missionZeus = _missionZeus + "<br/><font color='#FF0000'>(Add Everything may cause desync)</font><br/>Add or remove all mission objects, including units, waypoints, triggers and modules.<br/><br/>";

    // AI MANAGEMENT
    _missionZeus = _missionZeus + (["AI UNITS", 16, "#FF0080"] call _heading);
	_missionZeus = _missionZeus + "Add AI leaders only or all AI units, including vehicles.<br/>";
	_missionZeus = _missionZeus + ( ["Leaders", "[player,'ai',true] remoteExec ['f_fnc_zeusAddObjects',2];"] call _link ) + "  |  ";
    _missionZeus = _missionZeus + ( ["All AI", "[player,'ai'] remoteExec ['f_fnc_zeusAddObjects',2];"] call _link ) + "<br/><br/>";
    
    // PLAYER MANAGEMENT
    _missionZeus = _missionZeus + (["PLAYERS", 16, "#FF0080"] call _heading);
	_missionZeus = _missionZeus + "Adding players to Zeus allows them to ping your position.<br/>";
    _missionZeus = _missionZeus + ( ["Leaders", "[player,(playableUnits + switchableUnits),true] remoteExec ['f_fnc_zeusAddObjects',2];"] call _link ) + "  |  ";
    _missionZeus = _missionZeus + ( ["All Players", "[player,(playableUnits + switchableUnits)] remoteExec ['f_fnc_zeusAddObjects',2];"] call _link ) + "  |  ";
    _missionZeus = _missionZeus + ( ["Remove Players", "[player] remoteExec ['f_fnc_zeusRemovePlayers',2];"] call _link ) + "<br/><br/>";

    // VEHICLES AND PROPS
    _missionZeus = _missionZeus + (["VEHICLES / PROPS", 16, "#FF0080"] call _heading);
	_missionZeus = _missionZeus + "Add all vehicles or empty objects and props.<br/>";
    _missionZeus = _missionZeus + ( ["Vehicles Only", "[player,'vehicles'] remoteExec ['f_fnc_zeusAddObjects',2];"] call _link ) + "  |  ";
    _missionZeus = _missionZeus + ( ["Objects / Props", "[player,'empty'] remoteExec ['f_fnc_zeusAddObjects',2];"] call _link ) + "<br/><br/>";

    

    // GARRISON FIX
    _missionZeus = _missionZeus + (["AI PATHING", 16, "#FF0080"] call _heading);
	_missionZeus = _missionZeus + "Re-enable AI pathing for garrison (held) units then place curator waypoints to activate the unit.<br/>";
    _missionZeus = _missionZeus + (
			["Re-enable Pathing AI", "
			if !(isNull (getAssignedCuratorLogic player)) then {
				(getAssignedCuratorLogic player) addEventHandler ['CuratorWaypointPlaced', {
					{
						if !(_x checkAIFeature 'PATH') then {
							[_x, 'PATH', true] remoteExec ['enableAI', owner _x];
						};
					} forEach units (_this # 1);
				}];

				hintSilent 'Pathing Enabled';
			};
		"] call _link
    ) + "<br/><br/>";
    

    // ADDONS
    _missionZeus = _missionZeus + ( ["ADDONS", 18, "#FF0080"] call _heading);
	_missionZeus = _missionZeus + "Remove all addons, enable basic modules or enable all available addons.<br/>";
    _missionZeus = _missionZeus + ( ["Remove All", "[player,false] remoteExec ['f_fnc_zeusAddAddons',2];"] call _link ) + "  |  ";
    _missionZeus = _missionZeus + ( ["Basic", "[player,'basic'] remoteExec ['f_fnc_zeusAddAddons',2];"] call _link ) + "  |  ";
    _missionZeus = _missionZeus + ( ["Everything", "[player,true] remoteExec ['f_fnc_zeusAddAddons',2];"] call _link);
	_missionZeus = _missionZeus + "<br/><font color='#FF0000'>Avoid using this with third-party addons such as ACE3.</font><br/>";

    // Create diary entry
    DiaryRecord_Zeus = player createDiaryRecord [ "ZeuAdmin", ["Zeus Curator", _missionZeus]];
};

[] call fnc_AdminCurator;

// SAFE START SECTION
fnc_AdminSafeStart = {
	private _missionSafe = "<br/><font size='18' color='#80FF00'>SAFE START CONTROL</font><br/>
	<execute expression=""f_param_safe_start = f_param_safe_start + 1; publicVariable 'f_param_safe_start'; hintSilent format ['Mission Timer: %1',f_param_safe_start];"">Increase Timer by 1 minute</execute><br/>
	<execute expression=""f_param_safe_start = f_param_safe_start - 1; publicVariable 'f_param_safe_start'; hintSilent format ['Mission Timer: %1',f_param_safe_start];"">Decrease Timer by 1 minute</execute><br/>
	Adjusts the Safe Start timer. If Safe Start is not running, it will need restarted using the command below.<br/>
	<br/>
	<execute expression=""[[[],'f\safeStart\f_safeStart.sqf'],'BIS_fnc_execVM',true] call BIS_fnc_MP; hintSilent 'Safe Start Running!';"">Begin Safe Start timer</execute><br/>
	Restarts the Safe Start timer for all players, if the timer has previously expired it will need additional time added to it using the Safe Start command above.<br/>
	<br/>
	<execute expression=""f_param_safe_start = -1; publicVariable 'f_param_safe_start';
	['SafeStartMissionStarting',['Safe Start Ended!']] remoteExec ['bis_fnc_showNotification',0];
	[false] remoteExec ['f_fnc_safety',0,true]; hintSilent 'Safe Start ended!';"">
	End Safe Start timer</execute><br/>
	Immediately ends the Safe Start timer for all players.<br/>
	<br/>
	<br/>";

	player createDiaryRecord ["ZeuAdmin", ["Safe Start",_missionSafe]];
};

[] call fnc_AdminSafeStart;

fnc_AdminDebug = {
    // AI COUNTS
    private _aliveAI = allUnits select { !isPlayer _x && {alive _x} };
    private _deadAI = allDeadMen select { !isPlayer _x };

    // MISSION OBJECTS
    private _objects = count (allMissionObjects "");
    private _vehicles = count vehicles;

    // BUILD DIAGNOSTICS PAGE
    private _missionDiag = "";
    _missionDiag = _missionDiag + "<font size='18' color='#80FF00'>MISSION DIAGNOSTICS</font><br/><br/>";
    _missionDiag = _missionDiag + "<font color='#80FF00'>PERFORMANCE</font><br/>";
    _missionDiag = _missionDiag + format [ "Local FPS: %1 | Players: %2<br/><br/>", diag_fps toFixed 1, if isMultiplayer then { count allPlayers } else { count (playableUnits + switchableUnits) } ];
    _missionDiag = _missionDiag + "<font color='#80FF00'>MISSION OBJECTS</font><br/>";
    _missionDiag = _missionDiag + format [ "Total Objects: %1<br/>Vehicles: %2<br/><br/>", _objects, _vehicles ];
    _missionDiag = _missionDiag + "<font color='#80FF00'>AI UNITS</font><br/>";
    _missionDiag = _missionDiag + format [ "Living AI: %1<br/>Dead AI: %2<br/><br/>", count _aliveAI, count _deadAI ];
    _missionDiag = _missionDiag + "<font color='#80FF00'>AI BY SIDE</font><br/>";

	{
		_x params ["_side", "_colour"];
		
		private _groups = count (allGroups select { side _x == _side && {units _x findIf {!isPlayer _x && {alive _x}} >= 0} });
		private _ai = {_x isKindOf "CAManBase" && {side (group _x) == _side}} count _aliveAI;
		
		_missionDiag = _missionDiag + format [ "<font color='%1'>%2:</font> %3 AI / %4 Groups<br/>", _colour, _side,  _ai, _groups];
	} forEach [
		[WEST, "#4080FF"],
		[EAST, "#FF4040"],
		[INDEPENDENT, "#40CC40"],
		[CIVILIAN, "#AAAAAA"]
	];
	
	_missionDiag = _missionDiag + "<br/><execute expression='[] call fnc_AdminDebug'>Refresh Counts</execute><br/>";
	_missionDiag = _missionDiag + "<br/><font color='#808080'>----------------------------------------</font><br/>";
	_missionDiag = _missionDiag + "<br/><execute expression=""systemChat 'Dead Units Deleted'; { if (_x distance player < 300) then { deleteVehicle _x }; } forEach allDead;"">Remove Dead Units (300m)</execute><br/>
	<br/>
	Teleport Yourself: <execute expression=""systemChat 'Map Click teleport'; player onMapSingleClick {player setPos _pos; openMap false; onMapSingleClick ''; true;};"">Map Click Teleport</execute><br/>
	Teleport Others: <execute expression=""_nul = execVM 'f\misc\f_teleportPlayer.sqf'"">Teleport Player GUI</execute><br/>
	<br/>
	Spectator <execute expression=""f_var_isAdmin = true; [true] call f_fnc_spectateInit;"">Start</execute>" + "  |  " + "<execute expression=""[false] call f_fnc_spectateInit;"">Stop</execute><br/>
	<br/>
	Reveal Players to AI (Fair): 
	<execute expression=""systemChat 'Starting Reveal'; 
	{ 
		private _playerSide = side group player;
		missionNamespace setVariable ['f_var_doReveal', true];
		while { missionNamespace getVariable ['f_var_doReveal', false] } do { 
			sleep 60; 
			{ 
				private _rGrp = _x; 
				{ if (_rGrp knowsAbout _x < 4) then { _rGrp reveal [_x, 4] } } forEach (allPlayers select { side _x != side _rGrp AND isNull objectParent _x AND stance _x == 'STAND' });
				sleep 0.5;
			} forEach (allGroups select { side _x != _playerSide });
		}; 
	} remoteExec ['BIS_fnc_spawn', 0];"">Start</execute>" + "  |  " + "<execute expression=""systemChat 'Stopping Reveal'; missionNamespace setVariable ['f_var_doReveal', false, true];"">Stop</execute><br/>
	Reveal Players to AI (Everyone): 
	<execute expression=""systemChat 'Starting Reveal'; 
	{ missionNamespace setVariable ['f_var_doRevealAll', true];
		diag_log '';
		while { missionNamespace getVariable ['f_var_doRevealAll', false] } do { 
			sleep 120; 
			{ 
				private _rGrp = _x; 
				{ if (_rGrp knowsAbout _x < 4) then { _rGrp reveal [_x, 4] } } forEach allPlayers;
			} forEach (allGroups select { !isPlayer leader _x });
		}; 
	} remoteExec ['BIS_fnc_spawn', 0];"">Start</execute>" + "  |  " + "<execute expression=""systemChat 'Stopping Reveal'; missionNamespace setVariable ['f_var_doRevealAll', false, true];"">Stop</execute><br/>
	<br/>
	<execute expression=""[player, { if (count (missionNamespace getVariable ['f_var_missionLog',[]]) > 0) then { [_this,['Diary', ['** ISSUES (Server) **', format['%1<br/>', f_var_missionLog joinString '<br/>']]]] remoteExec ['createDiaryRecord',_this]; } else { 'Server Issue log has no entries!' remoteExec ['systemChat',_this]; } }] remoteExec ['bis_fnc_spawn', 0];"">Server Issues List</execute><br/>
	<br/>
	<execute expression=""diag_log text '*** Active SQF Scripts Start ***';{diag_log _x} forEach diag_activeSQFScripts;diag_log text '*** Active SQF Scripts End ***';hintSilent 'Logging Scripts to local RPT';"">SQF Debug</execute><br/>
	Uses diag_activeSQFScripts to list all running SQF Scripts to your LOCAL report.<br/>
	<br/>
	<execute expression=""[[true],'f\misc\f_debug.sqf'] remoteExec ['BIS_fnc_execVM',2];hintSilent 'Starting Debug';"">Checking Script</execute><br/>
	This performs a basic check for any mission related logic issues and problems. It is automatically called at the start of the mission in single player.<br/>
	<br/>

	Map Border: <execute expression=""{ if (['zao_',_x] call BIS_fnc_inString) then { _x setMarkerAlphaLocal 0 } } forEach allMapMarkers;"">Hide</execute>" + "  |  " +
	"<execute expression=""{ if (['zao_',_x] call BIS_fnc_inString) then { _x setMarkerAlphaLocal 1 } } forEach allMapMarkers;"">Show</execute>" + "  |  " +
	"<execute expression=""{ if (['zao_',_x] call BIS_fnc_inString) then { _x setMarkerAlpha 0 } } forEach allMapMarkers;"">Hide (Global)</execute>" + "  |  " + 
	"<execute expression=""{ if (['zao_',_x] call BIS_fnc_inString) then { _x setMarkerAlpha 1 } } forEach allMapMarkers;"">Show (Global)</execute><br/>
	<br/><br/>";

    // REPLACE EXISTING DIARY RECORD
    if (!isNil "DiaryRecord_Debug") then { player removeDiaryRecord ["ZeuAdmin", DiaryRecord_Debug]; };
    DiaryRecord_Debug = player createDiaryRecord [ "ZeuAdmin", ["Debug", _missionDiag]];
};

// Start diagnostics
[] call fnc_AdminDebug;

// GEAR
fnc_AdminGear = {
	private _missionGear = "<font size='16' color='#80FF00'>Gear</font><br/>If you are in a vehicle, the vehicle will be used! If you are looking at a box then that will attempt to be used. Otherwise, a crate will be spawned according to the spawn mode.<br/><br/>";

	_missionGear = _missionGear + "
	Mode: <execute expression=""missionNamespace setVariable ['var_dropAmmo',false]; systemChat 'Spawn Mode: At Feet';"">Select At Feet</execute>" + "  |  " + "<execute expression=""missionNamespace setVariable ['var_dropAmmo',true]; systemChat 'Spawn Mode: Air Drop';"">Select Air Dropped</execute><br/><br/>
	<br/>
	If in a vehicle will fill that vehicles inventory. If looking at a container it will fill that container. If not looking at anything it will spawn a crate which will either be dropped or placed at your feet.<br/>
	<br/>
	<execute expression=""
		private _gearType = 'v_car';
		private _gearTarget = if (vehicle player != player) then { vehicle player } else { if (cursorObject isKindOf 'AllVehicles' || cursorObject isKindOf 'Thing') then { cursorObject } else { objNull } };
		if (isNull _gearTarget) then { _gearTarget = createVehicle ['Box_Syndicate_Ammo_F', player modelToWorld [0,2,0], [], 0, 'NONE']; if (missionNamespace getVariable ['var_dropAmmo', false]) then { _gearTarget setPos (player modelToWorld [0,1, 150]); [objNull, _gearTarget] call BIS_fnc_curatorObjectEdited; }; };
		[_gearType, _gearTarget, side group player] remoteExec ['f_fnc_assignGear', owner _gearTarget];
		systemChat format['Gear: Filled %1 (%2)', typeOf _gearTarget, _gearType];
	"">Spawn Car Inventory</execute><br/>
	<execute expression=""
		private _gearType = 'v_tr';
		private _gearTarget = if (vehicle player != player) then { vehicle player } else { if (cursorObject isKindOf 'AllVehicles' || cursorObject isKindOf 'Thing') then { cursorObject } else { objNull } };
		if (isNull _gearTarget) then { _gearTarget = createVehicle ['Box_Syndicate_Ammo_F', player modelToWorld [0,2,0], [], 0, 'NONE']; if (missionNamespace getVariable ['var_dropAmmo', false]) then { _gearTarget setPos (player modelToWorld [0,1, 150]); [objNull, _gearTarget] call BIS_fnc_curatorObjectEdited; }; };
		[_gearType, _gearTarget, side group player] remoteExec ['f_fnc_assignGear', owner _gearTarget];
		systemChat format['Gear: Filled %1 (%2)', typeOf _gearTarget, _gearType];
	"">Spawn Truck Inventory</execute><br/>
	<execute expression="" 
		private _gearType = 'v_ifv';
		private _gearTarget = if (vehicle player != player) then { vehicle player } else { if (cursorObject isKindOf 'AllVehicles' || cursorObject isKindOf 'Thing') then { cursorObject } else { objNull } };
		if (isNull _gearTarget) then { _gearTarget = createVehicle ['Box_Syndicate_Ammo_F', player modelToWorld [0,2,0], [], 0, 'NONE']; if (missionNamespace getVariable ['var_dropAmmo', false]) then { _gearTarget setPos (player modelToWorld [0,1, 150]); [objNull, _gearTarget] call BIS_fnc_curatorObjectEdited; }; };
		[_gearType, _gearTarget, side group player] remoteExec ['f_fnc_assignGear', owner _gearTarget];
		systemChat format['Gear: Filled %1 (%2)', typeOf _gearTarget, _gearType];
	"">Spawn IFV Inventory</execute><br/>
	<execute expression="" 
		private _gearType = 'crate_small';
		private _gearTarget = if (vehicle player != player) then { vehicle player } else { if (cursorObject isKindOf 'AllVehicles' || cursorObject isKindOf 'Thing') then { cursorObject } else { objNull } };
		if (isNull _gearTarget) then { _gearTarget = createVehicle ['Box_NATO_Support_F', player modelToWorld [0,2,0], [], 0, 'NONE']; if (missionNamespace getVariable ['var_dropAmmo', false]) then { _gearTarget setPos (player modelToWorld [0,1, 150]); [objNull, _gearTarget] call BIS_fnc_curatorObjectEdited; }; };
		[_gearType, _gearTarget, side group player] remoteExec ['f_fnc_assignGear', owner _gearTarget];
		systemChat format['Gear: Filled %1 (%2)', typeOf _gearTarget, _gearType];
	"">Spawn Small Crate</execute><br/>
	<execute expression="" 
		private _gearType = 'crate_med';
		private _gearTarget = if (vehicle player != player) then { vehicle player } else { if (cursorObject isKindOf 'AllVehicles' || cursorObject isKindOf 'Thing') then { cursorObject } else { objNull } };
		if (isNull _gearTarget) then { _gearTarget = createVehicle ['B_supplyCrate_F', player modelToWorld [0,2,0], [], 0, 'NONE']; if (missionNamespace getVariable ['var_dropAmmo', false]) then { _gearTarget setPos (player modelToWorld [0,1, 150]); [objNull, _gearTarget] call BIS_fnc_curatorObjectEdited; }; };
		[_gearType, _gearTarget, side group player] remoteExec ['f_fnc_assignGear', owner _gearTarget];
		systemChat format['Gear: Filled %1 (%2)', typeOf _gearTarget, _gearType];
	"">Spawn Medium Crate</execute><br/>
	<execute expression="" 
		private _gearType = 'crate_large';
		private _gearTarget = if (vehicle player != player) then { vehicle player } else { if (cursorObject isKindOf 'AllVehicles' || cursorObject isKindOf 'Thing') then { cursorObject } else { objNull } };
		if (isNull _gearTarget) then { _gearTarget = createVehicle ['B_CargoNet_01_ammo_F', player modelToWorld [0,2,0], [], 0, 'NONE']; if (missionNamespace getVariable ['var_dropAmmo', false]) then { _gearTarget setPos (player modelToWorld [0,1, 150]); [objNull, _gearTarget] call BIS_fnc_curatorObjectEdited; }; };
		[_gearType, _gearTarget, side group player] remoteExec ['f_fnc_assignGear', owner _gearTarget];
		systemChat format['Gear: Filled %1 (%2)', typeOf _gearTarget, _gearType];
	"">Large Cargo Net</execute><br/>
	<br/>";

	if ("acre_main" in activatedAddons) then {
		_missionGear = _missionGear + "<br/><font size='16' color='#80FF00'>ACRE</font><br/>Clicking any of the below will automatically add the item to your uniform inventory.<br/><br/>";

		{ 
			if (isClass (configFile >> "CfgWeapons" >> _x)) then {
				_missionGear = _missionGear + format["<img image='%4' height='20'/> <execute expression=""uniformContainer player addItemCargoGlobal ['%1', 1]; systemChat 'Added %2';"">%3</execute><br/>", 
					_x,
					getText (configFile >> "CfgWeapons" >> _x >> "displayName"),
					getText (configFile >> "CfgWeapons" >> _x >> "descriptionShort"),
					getText (configFile >> "CfgWeapons" >> _x >> "picture")
				];
			};
		} forEach ["ACRE_PRC343","ACRE_PRC148","ACRE_PRC152","ACRE_PRC77","ACRE_PRC117F","ACRE_SEM52SL","ACRE_SEM70","ACRE_BF888S"];															  
	};

	if ("ace_main" in activatedAddons) then {
		_missionGear = _missionGear + "<br/><font size='16' color='#80FF00'>ACE</font><br/>Clicking any of the below will spawn the relevant crate.<br/><br/>";

		{
			if (isClass (configFile >> "CfgVehicles" >> _x)) then {
				_missionGear = _missionGear + format["<execute expression="" 
					private _gearTarget = if (vehicle player != player) then { vehicle player } else { if (cursorObject isKindOf 'AllVehicles' || cursorObject isKindOf 'Thing') then { cursorObject } else { objNull } };
					if (isNull _gearTarget) then { _gearTarget = createVehicle ['%1', player modelToWorld [0,1,0], [], 0, 'NONE']; if (missionNamespace getVariable ['var_dropAmmo', false]) then { _gearTarget setPos (player modelToWorld [0,1, 150]); [objNull, _gearTarget] call BIS_fnc_curatorObjectEdited; }; };
					systemChat 'Gear: Created %1 (%2)';"">%2</execute><br/>",
					_x,
					getText (configFile >> "CfgVehicles" >> _x >> "displayName"),
					getText (configFile >> "CfgVehicles" >> _x >> "descriptionShort")
				];
			};
		} forEach ["ACE_medicalSupplyCrate","ACE_medicalSupplyCrate_advanced"];															  
	};

	player createDiaryRecord ["ZeuAdmin", ["Gear",_missionGear]];
};

[] call fnc_AdminGear;	

// FRAMEWORK SECTION
fnc_AdminFramework = {

	private _missionFramework = "<font size='18' color='#80FF00'>FRAMEWORK CONTROL</font><br/><br/>";

	_missionFramework = _missionFramework + format["<br/>Framework Version: <font color='#00FFFF'>v%1</font><br/>%2%3%4%5%6<br/>",
		missionNamespace getVariable ["f_var_version","0.00"],
		if (!isNil "ZMM_version") then { format["Mission Manager: <font color='#00FFFF'>v%1</font><br/>", missionNamespace getVariable ["ZMM_version","0.00"]] } else { "" },
		if (!isNil "ZUP_version") then { format["Urban Patrol: <font color='#00FFFF'>v%1</font><br/>", missionNamespace getVariable ["ZUP_version","0.00"]] } else { "" },
		if (!isNil "ZCS_version") then { format["Civilian Spawns: <font color='#00FFFF'>v%1</font><br/>", missionNamespace getVariable ["ZCS_version","0.00"]] } else { "" },
		if (!isNil "ZRA_version") then { format["Radiation Areas: <font color='#00FFFF'>v%1</font><br/>", missionNamespace getVariable ["ZRA_version","0.00"]] } else { "" },
		if (!isNil "ZAU_version") then { format["Ambient Units: <font color='#00FFFF'>v%1</font><br/>", missionNamespace getVariable ["ZAU_version","0.00"]] } else { "" }
	];

	_missionFramework = _missionFramework + "Lists the core features of the framework and allows for forced-start, re-runs or termination core components.<br/>
	<br/>
	Enhanced Logging: <font color='#80FF00'><execute expression=""f_param_debugMode = 1; publicVariable 'f_param_debugMode';hintSilent 'Logging: On';"">On</execute></font> | 
	<font color='#CF142B'><execute expression=""f_param_debugMode = 0; publicVariable 'f_param_debugMode';hintSilent 'Logging: Off';"">Off</execute></font><br/>
	Toggles the internal F3 Debug feature, which logs actions within the framework into the report log.<br/><br/>";

	// Framework Scripts

	_missionFramework = _missionFramework + "<font size='16' color='#FF0080'>VARIABLES</font><br/>Allows changing the gameplay by modifying core variables.<br/><br/>";

	// Variables - Group Markers
	_missionFramework = _missionFramework + "Markers - Group Tracking: <font color='#80FF00'>On <execute expression=""missionNamespace setVariable ['f_param_groupMarkers',1, true]; [[true, false]] remoteExec ['setGroupIconsVisible']; hintSilent 'Group Tracking: On (Global)';"">(Global)</execute> <execute expression=""missionNamespace setVariable ['f_param_groupMarkers',1]; setGroupIconsVisible [true, false]; hintSilent 'Group Tracking: On (Local)';"">(Local)</execute></font> | <font color='#CF142B'>Off <execute expression=""missionNamespace setVariable ['f_param_groupMarkers',0, true]; [[false, false]] remoteExec ['setGroupIconsVisible']; hintSilent 'Group Tracking: Off (Global)';"">(Global)</execute> <execute expression=""missionNamespace setVariable ['f_param_groupMarkers',0]; setGroupIconsVisible [false, false]; hintSilent 'Group Tracking: Off (Local)';"">(Local)</execute></font><br/>";

	// Variables- Other
	{
		_x params ["_title", "_variable", "_message"];
		_missionFramework = _missionFramework + format["%1: <font color='#80FF00'>On <execute expression="" %2 = true; publicVariable '%2'; hintSilent '%3: On (Global)';"">(Global)</execute> <execute expression=""%2 = true; hintSilent '%3: On (Local)';"">(Local)</execute></font> | <font color='#CF142B'>Off <execute expression=""%2 = false; publicVariable '%2'; hintSilent '%3: Off (Global)';"">(Global)</execute> <execute expression=""%2 = false; hintSilent '%3: Off (Local)';"">(Local)</execute></font><br/>", _title, _variable, _message];
	} forEach [
		["Markers - Team Tracking","f_var_ShowFTMarkers","Team Tracking"],
		["Markers - Display Injured","f_var_ShowInjured","Display Injured"],
		["Medical - Instant Death","FAR_var_InstantDeath","Instant Death"],
		["Medical - Friendly Fire Messages","FAR_var_DeathMessages","FF Messages"]
	];

	// Framework Scripts
	_missionFramework = _missionFramework + "<br/><font size='16' color='#FF0080'>SCRIPTS</font><br/>Allows the termination and re-running of core scripts.<br/><br/>";

	{
		_x params ["_title", "_variable", "_location"];
		_missionFramework = _missionFramework + format["
		%1: <font color='#80FF00'><execute expression=""{%2 = execVM '%3';} remoteExec ['BIS_fnc_spawn', 0];"">Run</execute></font> | <font color='#CF142B'><execute expression=""[%2] remoteExec ['terminate',0]"">Terminate</execute></font><br/>",_title, _variable, _location];
	} forEach [
		["Briefing - Core Texts","f_sqf_brief", "f\briefing\briefing.sqf"]
		,["Briefing - ORBAT","f_sqf_orbat", "f\briefing\f_showOrbat.sqf"]
		,["Briefing - Gear Selection","f_sqf_gearSel", "f\briefing\f_showLoadoutSelect.sqf"]
		,["Group - Team Colors","f_sqf_ftmk", "f\setTeamColours\f_setTeamColours.sqf"]
		,["Group - Group Markers","f_sqf_grpm", "f\groupMarkers\f_setLocGroupMkr.sqf"]
		,["Group - Team Markers","f_sqf_ftmrk", "f\FTMemberMarkers\f_initFTMarkers.sqf"]
		,["Map - AO Border","f_sqf_draw","f\briefing\f_drawAO.sqf"]
		,["Misc - Intro","f_sqf_intro","f\common\f_clientIntro.sqf"]
		,["Misc - Third Person","f_sqf_third", "f\thirdPerson\f_thirdPerson.sqf"]
		,["Misc - VAS Crate","f_sqf_vas", "f\misc\f_vas.sqf"]
		,["Misc - JIP Teleport Flag/Action","f_sqf_jip", "f\JIP\f_teleportOption.sqf"]
		,["Misc - Earplugs","f_sqf_earp", "f\earplug\f_earplugs.sqf"]
		,["Misc - Nametags","f_sqf_names", "f\nametag\f_nametags.sqf"]
		,["Misc - Safe Start","f_sqf_safe", "f\safeStart\f_safeStart.sqf"]
		,["Misc - Virtual Garage","f_sqf_vg", "f\misc\f_virtualGarage.sqf"]
	];

	if (missionNamespace getVariable ["f_var_medical_level", 0] == 1) then {
		_missionFramework = _missionFramework + "<br/>Medical - FAROOQ: <font color='#80FF00'><execute expression=""{missionNamespace setVariable ['f_var_medical_level', 1, true]; _nul = [] execVM 'f\medical\FAR_revive\FAR_revive_init.sqf'; hintSilent 'FAR Medical: Enabled';} remoteExec ['BIS_fnc_spawn', 0];"">Enable</execute></font> | <font color='#CF142B'><execute expression=""{[player] call FAR_fnc_unitRemove} remoteExec ['BIS_fnc_spawn',0]; hintSilent 'FAR Medical: Disabled';"">Disable</execute></font><br/>";
	};

	player createDiaryRecord ["ZeuAdmin", ["Framework",_missionFramework]];
};

[] call fnc_AdminFramework;

// TIME / WEATHER / VIEW ADMIN PAGE
fnc_AdminWeather = {
	// Section heading
	private _fnc_header = {
		params ["_text"];

		format [
			"<br/><br/><font color='#80FF00'>%1</font><br/>",
			toUpper _text
		];
	};

	// Execute link
	private _fnc_link = {
		params ["_label", "_expression"];

		format [
			"<execute expression=""%1"">%2</execute>",
			_expression,
			_label
		];
	};

	// Generate a row of links
	private _fnc_linkRow = {
		params ["_items"];

		_items apply {
			_x params ["_label", "_expression"];
			[_label, _expression] call _fnc_link
		} joinString "  |  "
	};

	// BUILD BRIEFING
	private _missionWeather = "";

	// TITLE
	_missionWeather = _missionWeather +
		"<font size='18' color='#80FF00'>TIME / WEATHER / VIEW</font>";

	// TIME
	_missionWeather = _missionWeather +
		(["TIME"] call _fnc_header) +
		"Instantly adjust the mission time:<br/><br/>";

	private _timeBack = [
		["-5 Minutes", -0.05],
		["-30 Minutes", -0.5],
		["-1 Hour", -1],
		["-6 Hours", -6],
		["-12 Hours", -12],
		["-24 Hours", -24]
	];

	private _timeForward = [
		["+5 Minutes", 0.05],
		["+30 Minutes", 0.5],
		["+1 Hour", 1],
		["+6 Hours", 6],
		["+12 Hours", 12],
		["+24 Hours", 24]
	];

	{
		_x params ["_label", "_hours"];

		_timeBack set [_forEachIndex, [
			_label,
			format [
				"%1 remoteExec ['skipTime',2]; hintSilent 'Time: %2';",
				_hours,
				_label
			]
		]];
	} forEach _timeBack;

	{
		_x params ["_label", "_hours"];

		_timeForward set [_forEachIndex, [
			_label,
			format [
				"%1 remoteExec ['skipTime',2]; hintSilent 'Time: %2';",
				_hours,
				_label
			]
		]];
	} forEach _timeForward;

	_missionWeather = _missionWeather +
		([_timeBack] call _fnc_linkRow) +
		"<br/>" +
		([_timeForward] call _fnc_linkRow);

	// TRANSITION DELAY
	_missionWeather = _missionWeather +
		(["TRANSITION DELAY"] call _fnc_header) +
		"Controls the transition duration for FOG and CLOUD/RAIN settings.<br/>" +
		"Default: 300 seconds (5 minutes). Wind changes remain instant.<br/><br/>";

	private _delayActions = [
		[
			"Instant",
			"f_var_trans = 0; hintSilent 'Transition delay: Instant';"
		],
		[
			"5 Minutes",
			"f_var_trans = 300; hintSilent 'Transition delay: 300 seconds';"
		],
		[
			"+60 Secs",
			"f_var_trans = f_var_trans + 60; hintSilent format ['Transition delay: %1 seconds',f_var_trans];"
		],
		[
			"-60 Secs",
			"f_var_trans = (f_var_trans - 60) max 0; hintSilent format ['Transition delay: %1 seconds',f_var_trans];"
		]
	];

	_missionWeather = _missionWeather +
		([_delayActions] call _fnc_linkRow) +
		"<br/><br/>" +
		([ "Check Delay",
			"hintSilent format ['Current transition delay: %1 seconds (%2 minutes)',f_var_trans,f_var_trans / 60];"
		] call _fnc_link);

	// FOG
	_missionWeather = _missionWeather +
		(["FOG"] call _fnc_header) +
		"Adjust server-wide fog conditions. Changes follow the selected transition delay.<br/><br/>";

	// Instant fog removal
	_missionWeather = _missionWeather +
		([
			"Remove Fog (Instant)",
			"[-1,0,[0,0,0]] remoteExec ['f_fnc_setFog',2]; hintSilent 'Fog removed (Instant)';"
		] call _fnc_link) +
		"<br/><br/>";

	private _fogLevels = [
		["None", 0],
		["Very Light", 0.1],
		["Light", 0.2],
		["Medium", 0.4],
		["Thick", 0.6],
		["Very Thick", 0.8],
		["Full", 1]
	];

	private _fogActions = _fogLevels apply {
		_x params ["_label", "_value"];

		[
			_label,
			format [
				"[ -1, f_var_trans, [%1,0,0] ] remoteExec ['f_fnc_setFog',2]; hintSilent 'Fog: %2';",
				_value,
				_label
			]
		]
	};

	_missionWeather = _missionWeather +
		([_fogActions] call _fnc_linkRow) +
		"<br/><br/>" +
		([
			"Check Fog",
			"hintSilent format ['Current fog: %1',fog];"
		] call _fnc_link);

	// CLOUDS / RAIN
	_missionWeather = _missionWeather +
		(["CLOUDS / RAIN"] call _fnc_header) +
		"Adjust server-wide cloud and rain conditions.<br/>" +
		"Weather presets also adjust wind and waves automatically.<br/>" +
		"Transition duration is controlled by the setting above.<br/><br/>";

	private _weatherPresets = [
		["Clear", 1],
		["Light Cloud", 2],
		["Overcast", 3],
		["Light Rain", 4],
		["Heavy Rain", 5],
		["Storm", 6],
		["Random", 7]
	];

	private _weatherActions = _weatherPresets apply {
		_x params ["_label", "_preset"];

		[
			_label,
			format [
				"[%1,f_var_trans] remoteExec ['f_fnc_setWeather',2]; hintSilent format ['Weather: %2 (Transition: %3 seconds)',f_var_trans];",
				_preset,
				_label
			]
		]
	};

	_missionWeather = _missionWeather +
		([_weatherActions] call _fnc_linkRow) +
		"<br/><br/>" +
		([
			"Check Clouds",
			"hintSilent format ['Current overcast: %1',overcast];"
		] call _fnc_link);

	// WIND
	_missionWeather = _missionWeather +
		(["WIND"] call _fnc_header) +
		"Wind settings override those applied by the weather presets.<br/>" +
		"Wind changes are instant and also adjust wave strength.<br/>" +
		"Selecting a CLOUD/RAIN preset will reset wind automatically.<br/><br/>";

	private _windPresets = [
		["None", 0],
		["Very Low", 2],
		["Low", 4],
		["Medium", 6],
		["Strong", 8],
		["Very Strong", 10],
		["Hurricane", 20]
	];

	private _windActions = _windPresets apply {
		_x params ["_label", "_value"];

		[
			_label,
			format [
				"[%1] remoteExec ['f_fnc_setWind',2]; hintSilent 'Wind: %2';",
				_value,
				_label
			]
		]
	};

	_missionWeather = _missionWeather +
		([_windActions] call _fnc_linkRow) +
		"<br/><br/>" +
		([
			"Check Wind",
			"hintSilent format ['Wind speed: %1 | Direction: %2',wind select 0,windDir];"
		] call _fnc_link);

	// ============================================================================
	// GLOBAL VIEW DISTANCE
	// ============================================================================

	_missionWeather = _missionWeather +
		(["GLOBAL VIEW DISTANCE"] call _fnc_header) +
		"Overrides view distance settings for all connected players.<br/>" +
		"Settings are also applied to players joining later.<br/><br/>";

	private _viewPresets = [
		["500m", 600, 500],
		["1000m", 1500, 1000],
		["1500m", 2000, 1500],
		["2000m", 2500, 2000],
		["2500m", 3000, 2500],
		["3000m", 3500, 3000],
		["5000m", 5500, 5000]
	];

	private _viewActions = _viewPresets apply {
		_x params ["_label", "_terrain", "_objects"];

		[
			_label,
			format [
				"{setViewDistance %1; setObjectViewDistance %2} remoteExec ['BIS_fnc_spawn',0,'z_viewDist']; hintSilent 'View Distance: %3';",
				_terrain,
				_objects,
				_label
			]
		]
	};

	_missionWeather = _missionWeather +
		([_viewActions] call _fnc_linkRow) +
		"<br/><br/>" +
		"<font color='#AAAAAA'>Terrain distance and object distance are configured separately.</font>" +
		"<br/>";

	// ============================================================================
	// CREATE DIARY RECORD
	// ============================================================================

	player createDiaryRecord [ "ZeuAdmin", ["Time & Weather", _missionWeather]];
};

[] call fnc_AdminWeather;

// ENDINGS SECTION
fnc_AdminEndings = {
	// This block of code collects all valid endings and formats them properly
	private _text = "<font size='18' color='#80FF00'>ENDINGS</font><br/><br/>These endings are available. To trigger an ending click on its link - It will take a few seconds to synchronise across all clients.<br/><br/>";

	for "_i" from 1 to 15 do {
		private _eID = format ["end%1",_i];

		if (getText (getMissionConfig "CfgDebriefing" >> _eID >> "Title") != "") then {	
			_text = _text + format [
				"%4<br/><execute expression=""['f_briefing_admin.sqf','End%1 called by %5','INFO'] remoteExec ['f_fnc_logIssue',2]; 'End%1' remoteExec ['BIS_fnc_endMission'];"">Ending #%1</execute> - %2:<br/>%3<br/><br/>",
				_i,
				getText (getMissionConfig "CfgDebriefing" >> _eID >> "title"),
				getText (getMissionConfig "CfgDebriefing" >> _eID >> "description"),
				format["<img image='%1' height='32'/>", getText (getMissionConfig "CfgDebriefing" >> _eID >> "picture")],
				name player
			];	
		};
	};

	// Remove previous diary record
	if (!isNil "DiaryRecord_Ending") then {
		player removeDiaryRecord ["ZeuAdmin", DiaryRecord_Ending];
	};

	// Create diary record
	DiaryRecord_Ending = player createDiaryRecord [ "ZeuAdmin", ["Endings", _text]];
};

[] call fnc_AdminEndings;

// Triggers
fnc_AdminTriggers = {
	private _missionTrigger = "<font size='18' color='#80FF00'>TRIGGER OPTIONS</font><br/><br/>This details all triggers in the mission and allows them to be force-activated, disabled, enabled or have their resulting code executed manually. Special syntax such as 'this' and 'thisList' will NOT function as expected when manually executing activation code. To run the trigger normally, use Force Activate instead.<br/>";

	// Encode special characters for structured text

	private _encodeText = {
		private _specialChars = [38, 60, 62, 34, 39];
		private _convertTo = [
			[38,97,109,112,59],   // &amp;
			[38,108,116,59],      // &lt;
			[38,103,116,59],      // &gt;
			[38,113,117,111,116,59], // &quot;
			[38,97,112,111,115,59]   // &apos;
		];

		private _chars = [];

		{
			private _index = _specialChars find _x;

			if (_index isEqualTo -1) then {
				_chars pushBack _x;
			} else {
				_chars append (_convertTo select _index);
			};
		} forEach toArray (_this param [0, "", [""]]);

		toString _chars
	};

	// Find named mission triggers
	private _triggerList = (allMissionObjects "EmptyDetector") select {
		private _name = vehicleVarName _x;
		_name != "" && {_name find "_AIPATH_" < 0}
	};

	// Sort by variable name
	_triggerList = _triggerList apply {[vehicleVarName _x, _x]};
	_triggerList sort true;

	// Build trigger entries
	{
		_x params ["_triggerName", "_trg"];

		private _statements = triggerStatements _trg;
		private _activation = _statements # 1;
		private _deactivation = _statements # 2;
		private _triggerID = _triggerName;

		_missionTrigger = _missionTrigger + format [
			"<br/><font size='16' color='#FF0080'>%1</font> - " +
			"<font color='#80FF00'><execute expression=""if !(triggerActivated %1) then {{ if (!isNil '%1') then {%1 setTriggerStatements ['true',(triggerStatements %1)#1,(triggerStatements %1)#2];}; } remoteExec ['BIS_fnc_spawn',2]; hintSilent 'Trigger %1 activation requested';} else {hintSilent 'Trigger %1 already activated';};"">Activate</execute></font>" + "  |  " +
			"<font color='#CF142B'><execute expression=""if (simulationEnabled %1) then {{ if (!isNil '%1') then {%1 enableSimulationGlobal false;}; } remoteExec ['BIS_fnc_spawn',2]; hintSilent 'Trigger %1 disable requested';} else {hintSilent 'Trigger %1 already disabled';};"">Disable</execute></font>" + "  |  " +
			"<font color='#808800'><execute expression=""if !(simulationEnabled %1) then {{ if (!isNil '%1') then {%1 enableSimulationGlobal true;}; } remoteExec ['BIS_fnc_spawn',2]; hintSilent 'Trigger %1 enable requested';} else {hintSilent 'Trigger %1 already enabled';};"">Enable</execute></font>" + "  |  " +
			"<font color='#FFD700'><execute expression=""private _pos = getPosATL %1; openMap true; private _map = (findDisplay 12) displayCtrl 51; _map ctrlMapAnimAdd [0.5,0.1,_pos]; ctrlMapAnimCommit _map;"">Locate</execute></font><br/>",
			_triggerID
		];

		// Trigger type
		if (triggerType _trg != "NONE") then {
			_missionTrigger = _missionTrigger + format [
				"Type: <font color='#888888'>%1</font><br/>",
				triggerType _trg
			];
		};

		// Trigger activation settings
		if !(triggerActivation _trg isEqualTo ["NONE", "PRESENT", false]) then {
			_missionTrigger = _missionTrigger + format [
				"Activation: <font color='#888888'>%1</font><br/>",
				triggerActivation _trg
			];
		};

		// Trigger condition
		if ((_statements # 0) != "true") then {
			_missionTrigger = _missionTrigger + format [
				"Condition: <font color='#8888BB'>%1</font><br/>",
				[_statements # 0] call _encodeText
			];
		};

		// On Activation
		if (_activation != "") then {
			_missionTrigger = _missionTrigger + format [
				"On Activation -
				<execute expression=""{
					private thisTrigger;
					thisTrigger = missionNamespace getVariable ['%2', objNull];
					if !(isNull thisTrigger) then {
						call compile ((triggerStatements thisTrigger)#1);
					};
				} remoteExec ['BIS_fnc_spawn',2];
				hintSilent '%2 activation code executed on server';"">Exec Server</execute>
				|
				<execute expression=""{
					private thisTrigger;
					thisTrigger = missionNamespace getVariable ['%2', objNull];
					if !(isNull thisTrigger) then {
						call compile ((triggerStatements thisTrigger)#1);
					};
				} remoteExec ['BIS_fnc_spawn',0];
				hintSilent '%2 activation code executed on all clients';"">Exec All Clients</execute>:<br/>
				<font color='#88BB88'>%1</font><br/>",
				[_activation] call _encodeText,
				_triggerName
			];
		};

		// On Deactivation
		if (_deactivation != "") then {
			_missionTrigger = _missionTrigger + format [
				"On Deactivation -
				<execute expression=""{
					private thisTrigger;
					thisTrigger = missionNamespace getVariable ['%2', objNull];
					if !(isNull thisTrigger) then {
						call compile ((triggerStatements thisTrigger)#2);
					};
				} remoteExec ['BIS_fnc_spawn',2];
				hintSilent '%2 deactivation code executed on server';"">Exec Server</execute>
				|
				<execute expression=""{
					private thisTrigger;
					thisTrigger = missionNamespace getVariable ['%2', objNull];
					if !(isNull thisTrigger) then {
						call compile ((triggerStatements thisTrigger)#2);
					};
				} remoteExec ['BIS_fnc_spawn',0];
				hintSilent '%2 deactivation code executed on all clients';"">Exec All Clients</execute>:<br/>
				<font color='#BB8888'>%1</font><br/>",
				[_deactivation] call _encodeText,
				_triggerName
			];
		};

		_missionTrigger = _missionTrigger + "<br/>";

	} forEach _triggerList;

	// Administration
	_missionTrigger = _missionTrigger + "<br/><font color='#80FF00'>Administration</font><br/>";
	_missionTrigger = _missionTrigger + "<execute expression=""systemChat 'Reloading Triggers'; [] call fnc_AdminTriggers;"">Reload Page</execute><br/>";

	// Remove previous diary record
	if (!isNil "DiaryRecord_Trigger") then {
		player removeDiaryRecord ["ZeuAdmin", DiaryRecord_Trigger];
	};

	// Create diary record
	DiaryRecord_Trigger = player createDiaryRecord [ "ZeuAdmin", ["Triggers", _missionTrigger]];
};

[] call fnc_AdminTriggers;

fnc_AdminTasks = {
	private _taskText = "<font size='18' color='#80FF00'>TASKS</font><br/><br/>These tasks are present in the mission. To manage a task, use its controls below.<br/><br/>";
	private _taskList = [];

	// Process tasks recursively
	private _fnc_processTask = {
		params ["_taskID"];

		if (_taskID isEqualTo "" || {_taskID in _taskList}) exitWith {};

		_taskList pushBack _taskID;

		{
			[_x] call _fnc_processTask;
		} forEach (_taskID call BIS_fnc_taskChildren);
	};

	// Find root tasks
	{
		[_x] call _fnc_processTask;
	} forEach ((player call BIS_fnc_tasksUnit) select {
		(_x call BIS_fnc_taskParent) isEqualTo ""
	});

	{
		private _taskID = _x;
		private _parent = _taskID call BIS_fnc_taskParent;
		private _description = _taskID call BIS_fnc_taskDescription;

		private _title = (_description # 1) # 0;
		private _details = (_description # 0) # 0;
		private _type = _taskID call BIS_fnc_taskType;
		private _indent = if (_parent isEqualTo "") then {""} else {"    "};

		_taskText = _taskText + format [
			"%1<img image='\A3\ui_f\data\igui\cfg\simpleTasks\types\%2_ca.paa' height='16'/> <font color='#80FF00'>%3</font><br/>"
			+ "<font color='#0080ff'><execute expression=""['%5','ASSIGNED'] remoteExec ['BIS_fnc_taskSetState',0];"">Assign</execute></font>" + "  |  "
			+ "<font color='#80FF00'><execute expression=""['%5','SUCCEEDED'] remoteExec ['BIS_fnc_taskSetState',0];"">Complete</execute></font>" + "  |  "
			+ "<font color='#CF142B'><execute expression=""['%5','FAILED'] remoteExec ['BIS_fnc_taskSetState',0];"">Fail</execute></font>" + "  |  "
			+ "<font color='#CCCCCC'><execute expression=""['%5','CANCELED'] remoteExec ['BIS_fnc_taskSetState',0];"">Cancel</execute></font>" + "  |  "
			+ "<font color='#FFD700'><execute expression=""
					private _task = ['%5', player] call BIS_fnc_taskReal;
					if (isNull _task) exitWith { systemChat 'Task not found'; };
					private _pos = taskDestination _task;
					if (_pos isEqualTo [0,0,0]) exitWith { hint 'Task has no map location'; };
					openMap true;
					private _map = (findDisplay 12) displayCtrl 51;
					_map ctrlMapAnimAdd [0.5, 0.1, _pos];
					ctrlMapAnimCommit _map;"">Locate</execute></font><br/>"
			+ "%1%4<br/>"
			+ "<br/><font color='#808080'>----------------------------------------</font><br/><br/>",
			_indent,
			_type,
			_title,
			_details,
			_taskID,
			str _title
		];

	} forEach _taskList;


	// Administration
	_taskText = _taskText + "<br/><font size='16' color='#80FF00'>Administration</font><br/>";
	_taskText = _taskText + "<execute expression=""systemChat 'Reloading Tasks'; [] call fnc_AdminTasks;"">Reload Page</execute><br/>";

	// Remove previous diary record
	if (!isNil "DiaryRecord_Task") then { player removeDiaryRecord ["ZeuAdmin", DiaryRecord_Task] };

	// Create diary record
	DiaryRecord_Task = player createDiaryRecord ["ZeuAdmin", ["Tasks", _taskText]];
};

[] call fnc_AdminTasks;

// MISSION-MAKER NOTES
// This section displays notes made by the mission-maker for the ADMIN

if (f_var_CustomNotes != "") then {
	private _missionNotes = "<br/><font size='18' color='#80FF00'>MISSION-MAKER NOTES</font><br/>";
	_missionNotes = _missionNotes + f_var_CustomNotes + "<br/><br/>";
	
	// Remove previous record if this script has already run.
	if (!isNil "DiaryRecord_Notes") then {
		player removeDiaryRecord ["ZeuAdmin", DiaryRecord_Notes];
	};

	DiaryRecord_Notes = player createDiaryRecord [ "ZeuAdmin", ["Mission Notes", _missionNotes] ];
};

// ADMIN BRIEFING
fnc_AdminIntro = {
	// This is a generic section displayed only to the ADMIN
	private _adminIntro ="<br/><font size='18' color='#80FF00'>ADMIN SECTION</font><br/><br/>This briefing section can only be seen by server administrators.<br/><br/>";

	private _playerSide = side group player;
	private _sideColor = switch (_playerSide) do {
			case west:       { "#0080FF" };
			case east:       { "#CF142B" };
			case independent:{ "#80FF00" };
			default          { "#FFFFFF" };
		};

	_adminIntro = _adminIntro + format["<font color='#80FF00'>CASUALTY COUNTER</font><br/>Player Side: <font color='%1'>%2</font><br/>Casualty Cap: <font color='#FF0080'>%3</font><br/><br/>", _sideColor, _playerSide, missionNamespace getVariable ["f_param_CasualtiesCap",-1]];

	{
		private _side = _x;

		private _casualties = missionNamespace getVariable [
			format ["f_var_casualtyCount_%1", _side],
			0
		];

		private _sideColour = switch (_side) do {
			case west:        { "#0080FF" };
			case east:        { "#CF142B" };
			case independent: { "#80FF00" };
			default           { "#FFFFFF" };
		};

		private _playerSideText = if (_side == _playerSide) then {
			"-  <font color='#FF7F00'>(YOUR SIDE)</font>"
		} else {
			""
		};

		_adminIntro = _adminIntro + format [
			"<font color='#80FF00'><execute expression=""['%1', 1] remoteExecCall ['f_fnc_updateCas', 2]; [] spawn fnc_AdminIntro;"">+1</execute></font>  |  " +
			"<font color='#CF142B'><execute expression=""['%1', -1] remoteExecCall ['f_fnc_updateCas', 2]; [] spawn fnc_AdminIntro;"">-1</execute></font>  |  " +
			"<font color='#0080FF'><execute expression=""['%1', -99] remoteExecCall ['f_fnc_updateCas', 2]; [] spawn fnc_AdminIntro;"">Reset</execute></font>  |  " +
			"<font color='%2'>%1</font>  %3%4<br/>",
			_side,
			_sideColour,
			if (_casualties > 0) then { format ["-  Casualties: <font color='#FFFFFF'>%1</font>  ", _casualties] } else { "" },
			_playerSideText
		];
	} forEach [west, east, independent];

	_adminIntro = _adminIntro + "<br/><font color='#00FFFF'><execute expression=""[] spawn fnc_AdminIntro;"">Refresh Casualty Counts</execute></font><br/>";

	//_adminIntro = _adminIntro + "<br/><font color='#80FF00'>Task Control</font><br/><execute expression=""systemChat 'Generating Task List'; "">Load Mission Tasks</execute><br/>"

	_adminIntro = _adminIntro + "<br/><font color='#80FF00'>AI SKILL</font><br/>Set Unit Skill<br/>"
		+ "<execute expression=""systemChat 'Skill - Easy'; {{ _x setSkill 0.2 } forEach allUnits } remoteExec ['BIS_fnc_spawn', 0];"">Easy</execute>" + "  |  "
		+ "<execute expression=""systemChat 'Skill - Average'; {{ _x setSkill 0.5 } forEach allUnits } remoteExec ['BIS_fnc_spawn', 0];"">Average</execute>" + "  |  "
		+ "<execute expression=""systemChat 'Skill - Hard'; {{ _x setSkill 0.8 } forEach allUnits } remoteExec ['BIS_fnc_spawn', 0];"">Hard</execute>" + "  |  "
		+ "<execute expression=""systemChat 'Skill - Ultra'; {{ _x setSkill 1 } forEach allUnits } remoteExec ['BIS_fnc_spawn', 0];"">Ultra</execute>" + "  |  "
		+ "<execute expression=""systemChat 'Skill - Ranked'; {{ _x setSkill (if (leader _x == _x) then { 0.4 + random 0.2 } else { 0.2 + random 0.2 }) } forEach allUnits } remoteExec ['BIS_fnc_spawn', 0];"">Unit Rank</execute>" + "  |  "
		+ "<execute expression=""systemChat 'Skill - Default'; {{ _x setSkill 0.4 } forEach allUnits } remoteExec ['BIS_fnc_spawn', 0];"">Default</execute><br/>"
		+ "<br/><font color='#808080'>----------------------------------------</font><br/>";


	_adminIntro = _adminIntro + "<br/><font color='#80FF00'>SCRIPT CONTROL</font><br/>Control any of the following scripts by loading the relevant control page.<br/>";

	if (fileExists 'scripts\UPS\UPS_Lite.sqf' || fileExists 'scripts\ZMM\Functions\fnc_ai_ups.sqf') then {
		_adminIntro = _adminIntro + "<execute expression=""systemChat 'UPS Section Added'; [] execVM 'f\briefing\f_briefing_admin_ups.sqf';"">Zeus Urban Patrol</execute><br/>";
	};

	if (fileExists 'scripts\qrfSpawn.sqf' || fileExists 'scripts\ZMM\Functions\fnc_area_qrf.sqf') then {
		_adminIntro = _adminIntro + "<execute expression=""systemChat 'QRF Section Added'; [] execVM 'f\briefing\f_briefing_admin_zqrf.sqf';"">Zeus QRF</execute><br/>";
	};

	if (fileExists 'scripts\z_ambientUnits.sqf' || fileExists 'scripts\ZMM\zmm_script_ambientUnits.sqf') then {
		_adminIntro = _adminIntro + "<execute expression=""systemChat 'ZAU Section Added'; [] execVM 'f\briefing\f_briefing_admin_zau.sqf';"">Zeus Ambient Units</execute><br/>";
	};

	if (fileExists 'scripts\civPopulation.sqf') then {
		_adminIntro = _adminIntro + "<execute expression=""systemChat 'ZCIV Section Added'; [] execVM 'f\briefing\f_briefing_admin_civ.sqf';"">Zeus Civlian Spawn</execute><br/>";
	};
	
	// Remove previous record if this script has already run.
	if (!isNil "DiaryRecord_Intro") then { player removeDiaryRecord ["ZeuAdmin", DiaryRecord_Intro]; };

	DiaryRecord_Intro = player createDiaryRecord [ "ZeuAdmin", ["* Admin Menu *", _adminIntro]];
};

[] call fnc_AdminIntro;
