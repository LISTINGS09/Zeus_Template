// ZAU Administration

// Initialise adjustment functions
ZAU_fnc_adminAdjust = {
	params ["_var", "_step", "_min", "_max"];

	private _value = missionNamespace getVariable [_var, 0];
	_value = ((_value + _step) max _min) min _max;

	// Maintain two decimal places for skill
	if (_var == "ZAU_SetSkill") then {
		_value = round (_value * 100) / 100;
	};

	// Keep spawn distances in the correct order
	if (_var == "ZAU_DistMin") then {
		_value = _value min (missionNamespace getVariable ["ZAU_DistMax", 800]);
	};

	if (_var == "ZAU_DistMax") then {
		_value = _value max (missionNamespace getVariable ["ZAU_DistMin", 400]);
	};

	missionNamespace setVariable [_var, _value, true];

	systemChat format ["[ZAU] %1: %2", _var, _value];

	[] execVM "f\briefing\f_briefing_admin_zau.sqf";
};

ZAU_fnc_adminToggle = {
	params ["_var"];

	private _value = !(missionNamespace getVariable [_var, false]);

	missionNamespace setVariable [_var, _value, true];

	systemChat format ["[ZAU] %1: %2", _var, _value];

	[] execVM "f\briefing\f_briefing_admin_zau.sqf";
};

ZAU_fnc_adminMarker = {
	params ["_marker"];

	private _areas = missionNamespace getVariable ["ZAU_SafeAreas", []];

	if (_marker in _areas) then {
		_areas = _areas - [_marker];
	} else {
		_areas pushBack _marker;
	};

	missionNamespace setVariable ["ZAU_SafeAreas", _areas, true];

	systemChat format ["[ZAU] Safe area updated: %1", _marker];

	[] execVM "f\briefing\f_briefing_admin_zau.sqf";
};

// Read current settings
private _debug       = missionNamespace getVariable ["ZAU_Debug", false];
private _distMax     = missionNamespace getVariable ["ZAU_DistMax", 800];
private _distMin     = missionNamespace getVariable ["ZAU_DistMin", 400];
private _unitsMax    = missionNamespace getVariable ["ZAU_UnitsMax", 20];
private _chance      = missionNamespace getVariable ["ZAU_UnitsChance", 60];
private _garrison    = missionNamespace getVariable ["ZAU_UnitsGarrison", 2];
private _patrol      = missionNamespace getVariable ["ZAU_UnitsPatrol", 2];
private _sleep       = missionNamespace getVariable ["ZAU_SleepTime", 30];
private _fade        = missionNamespace getVariable ["ZAU_FadeMarker", false];
private _skill       = missionNamespace getVariable ["ZAU_SetSkill", 0.35];
private _safeAreas   = missionNamespace getVariable ["ZAU_SafeAreas", []];
private _isRunning 	 = missionNamespace getVariable ["ZAU_Running", false];

// Build diary page
private _text = "<br/><font size='18' color='#80FF00'>Zeus Admin - Ambient Units (ZAU)</font><br/>";
_text = _text + format ["Zeus Ambient Units status: %1<br/>", if _isRunning then { "<font color='#80FF00'>Running</font>" } else { "<font color='#FF5555'>Inactive</font>" }];

if (_isRunning) then {
	private _roaming = allUnits select { alive _x && {groupId (group _x) find "ZAU_FREE_" == 0} };
	private _garrisoned = allUnits select { alive _x && {groupId (group _x) find "ZAU_HOLD_" == 0}};
	
	_text = _text + format [ "Ambient Units - Roaming: <font color='#00FFFF'>%1</font>  |  Garrisoned: <font color='#00FFFF'>%2</font>  |  Total: <font color='#FF0080'>%3</font><br/>",
		count _roaming,
		count _garrisoned,
		count _roaming + count _garrisoned
	];


	// General Settings
	_text = _text + "<br/><font color='#80FF00'>General Settings</font><br/>";

	_text = _text + format [
		"Debug Markers: <font color='#%1'>%2</font> - <execute expression=""['ZAU_Debug'] call ZAU_fnc_adminToggle"">Toggle</execute><br/>",
		if (_debug) then {"80FF00"} else {"FF5555"},
		_debug
	];

	_text = _text + format [
		"Allow Repopulation: <font color='#%1'>%2</font> - <execute expression=""['ZAU_FadeMarker'] call ZAU_fnc_adminToggle"">Toggle</execute><br/>",
		if (_fade) then {"80FF00"} else {"FF5555"},
		_fade
	];

	// Spawn Settings
	_text = _text + "<br/><font color='#80FF00'>Spawn Settings</font><br/>";

	_text = _text + "<execute expression=""['ZAU_DistMin',-50,0,5000] call ZAU_fnc_adminAdjust"">[-]</execute>  |  <execute expression=""['ZAU_DistMin',50,0,5000] call ZAU_fnc_adminAdjust"">[+]</execute> ";
	_text = _text + format [
		"Minimum Spawn Distance: <font color='#00FFFF'>%1m</font><br/>",
		_distMin
	];

	_text = _text + "<execute expression=""['ZAU_DistMax',-50,0,5000] call ZAU_fnc_adminAdjust"">[-]</execute>  |  <execute expression=""['ZAU_DistMax',50,0,5000] call ZAU_fnc_adminAdjust"">[+]</execute> ";
	_text = _text + format [
		"Maximum Building Search Distance: <font color='#00FFFF'>%1m</font><br/>",
		_distMax
	];

	_text = _text + "<execute expression=""['ZAU_UnitsChance',-5,0,100] call ZAU_fnc_adminAdjust"">[-]</execute>  |  <execute expression=""['ZAU_UnitsChance',5,0,100] call ZAU_fnc_adminAdjust"">[+]</execute> ";
	_text = _text + format [
		"Spawn Chance: <font color='#00FFFF'>%1%%</font><br/>",
		_chance
	];

	// Unit Settings
	_text = _text + "<br/><font color='#80FF00'>Unit Settings</font><br/>";

	_text = _text + "<execute expression=""['ZAU_UnitsMax',-1,1,200] call ZAU_fnc_adminAdjust"">[-]</execute>  |  <execute expression=""['ZAU_UnitsMax',1,1,200] call ZAU_fnc_adminAdjust"">[+]</execute> ";
	_text = _text + format [
		"Maximum Active Units: <font color='#00FFFF'>%1</font><br/>",
		_unitsMax
	];

	_text = _text + "<execute expression=""['ZAU_UnitsGarrison',-1,1,12] call ZAU_fnc_adminAdjust"">[-]</execute>  |  <execute expression=""['ZAU_UnitsGarrison',1,1,12] call ZAU_fnc_adminAdjust"">[+]</execute> ";
	_text = _text + format [
		"Garrison Units: <font color='#00FFFF'>%1</font><br/>",
		_garrison
	];

	_text = _text + "<execute expression=""['ZAU_UnitsPatrol',-1,1,12] call ZAU_fnc_adminAdjust"">[-]</execute>  |  <execute expression=""['ZAU_UnitsPatrol',1,1,12] call ZAU_fnc_adminAdjust"">[+]</execute> ";
	_text = _text + format [
		"Patrol Units: <font color='#00FFFF'>%1</font><br/>",
		_patrol
	];
	
	// Performance Settings
	_text = _text + "<br/><font color='#80FF00'>Performance Settings</font><br/>";

	_text = _text + "<execute expression=""['ZAU_SleepTime',-5,5,300] call ZAU_fnc_adminAdjust"">[-]</execute>  |  <execute expression=""['ZAU_SleepTime',5,5,300] call ZAU_fnc_adminAdjust"">[+]</execute> ";
	_text = _text + format [
		"Sleep Interval: <font color='#00FFFF'>%1 seconds</font><br/>",
		_sleep
	];

	_text = _text + "<execute expression=""['ZAU_SetSkill',-0.05,0.05,1] call ZAU_fnc_adminAdjust"">[-]</execute>  |  <execute expression=""['ZAU_SetSkill',0.05,0.05,1] call ZAU_fnc_adminAdjust"">[+]</execute> ";
	_text = _text + format [
		"Unit Skill: <font color='#00FFFF'>%1</font><br/>",
		_skill
	];

	// Safe Areas
	_text = _text + "<br/><font color='#80FF00'>Safe Areas</font><br/>";

	_text = _text + format [
		"Only global markers are shown, ZAU uses its own server-only markers so marker counts will differ. ZAU Excluded Markers: <font color='#FF0080'>%1</font><br/><br/>",
		count _safeAreas
	];

	private _markers = (allMapMarkers select {
		toLower(_x) find "zao_" == -1 &&
		{ toLower _x find "boundingbox" == -1 } &&
		{ markerShape _x in ["RECTANGLE", "ELLIPSE"] } &&
		{ (markerSize _x) findIf {_x > 0} != -1 }
	});

	_markers sort true;

	{
		private _active = _x in _safeAreas;

		_text = _text + format [
			"<font color='#%2'>%1</font> - <font color='#%3'>%4</font> - <execute expression=""['%1'] call ZAU_fnc_adminMarker"">Toggle</execute>  |  <marker name='%1'>Locate</marker><br/>",
			_x,
			if (_active) then {"FFFFFF"} else {"AAAAAA"},
			if (_active) then {"80FF00"} else {"FF5555"},
			if (_active) then {"Protected"} else {"Unprotected"}
		];
	} forEach _markers;

	_text = _text + "<br/><font color='#808080'>----------------------------------------</font><br/><br/><font color='#80FF00'>Management</font>";
} else {
	_text = _text + "<br/>Settings will be displayed after script has started. Reload the page or force the script to start.<br/>";
};
if (missionNamespace getVariable ['ZAU_Running', false]) then { 
	_text = _text + "<br/><font color='#FF5555'><execute expression=""if (missionNamespace getVariable ['ZAU_Running', false]) then { missionNamespace setVariable ['ZAU_Running', false, true];
systemChat '[ZAU] Stop requested!'; } else { systemChat '[ZAU] Is not currently active - Reload the page!' };"">Disable ZAU</execute></font><br/>";
} else {
	private _filePath = if ( fileExists 'scripts\z_ambientUnits.sqf' ) then { 'scripts\z_ambientUnits.sqf' } else { 'scripts\ZMM\zmm_script_ambientUnits.sqf' };

	_text = _text + format["<br/><font color='#80FF00'><execute expression=""if (missionNamespace getVariable ['ZAU_Running', false]) then { systemChat '[ZAU] Is already active - Reload the page!' } else {
systemChat '[ZAU] Inilialtising (ETA 10 seconds)'; [[],'%1'] remoteExec ['BIS_fnc_execVM', 2]; };"">Force Start</execute></font><br/>", _filePath];
};

// Reload
_text = _text + "<br/><font color='#80FF00'>Administration</font><br/>";
_text = _text + "<execute expression=""systemChat '[ZAU] Reloading Page'; [] execVM 'f\briefing\f_briefing_admin_zau.sqf';"">Reload Page</execute><br/>";

// Remove previous diary record
if (!isNil "DiaryRecord_ZAU") then {
	player removeDiaryRecord ["ZeuAdmin", DiaryRecord_ZAU];
};

DiaryRecord_ZAU = player createDiaryRecord [ "ZeuAdmin", ["Script - ZAU", _text]];
