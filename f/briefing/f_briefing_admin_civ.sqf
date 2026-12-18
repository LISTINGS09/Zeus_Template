// ZCS Control

// Adjust configuration
ZCS_fnc_adminAdjust = {
	params ["_var", "_step", "_min", "_max"];

	private _value = missionNamespace getVariable [_var, 0];
	_value = ((_value + _step) max _min) min _max;

	// Maintain floating-point precision
	if (_var in ["ZCS_var_RunChance", "ZCS_var_UnitsPerBuilding", "ZCS_var_EnemyChance", "ZCS_var_BomberChance"]) then {
		_value = round (_value * 1000) / 1000;
	};

	missionNamespace setVariable [_var, _value, true];

	systemChat format ["[ZCS] %1: %2", _var, _value];

	[] execVM "f\briefing\f_briefing_admin_civ.sqf";
};

// Toggle boolean setting
ZCS_fnc_adminToggle = {
	params ["_var"];

	private _value = !(missionNamespace getVariable [_var, false]);
	missionNamespace setVariable [_var, _value, true];

	systemChat format ["[ZCS] %1: %2", _var, _value];

	[] execVM "f\briefing\f_briefing_admin_civ.sqf";
};

// Toggle blacklist marker
ZCS_fnc_adminBlacklist = {
	params ["_marker"];

	private _blacklist = missionNamespace getVariable ["ZCS_var_BlackList", []];

	if (_marker in _blacklist) then {
		_blacklist = _blacklist - [_marker];
	} else {
		_blacklist pushBack _marker;
	};

	missionNamespace setVariable ["ZCS_var_BlackList", _blacklist, true];

	systemChat format ["[ZCS] Blacklist updated: %1", _marker];

	[] execVM "f\briefing\f_briefing_admin_civ.sqf";
};

// Read settings
private _waitTime        = missionNamespace getVariable ["ZCS_var_WaitTime", 60];
private _runChance       = missionNamespace getVariable ["ZCS_var_RunChance", 0.25];
private _unitsPerBuilding = missionNamespace getVariable ["ZCS_var_UnitsPerBuilding", 0.1];
private _maxGrpCount     = missionNamespace getVariable ["ZCS_var_MaxGrpCount", 15];
private _minDist         = missionNamespace getVariable ["ZCS_var_MinDist", 100];
private _maxDist         = missionNamespace getVariable ["ZCS_var_MaxDist", 300];
private _enemyChance     = missionNamespace getVariable ["ZCS_var_EnemyChance", 0.05];
private _bomberChance    = missionNamespace getVariable ["ZCS_var_BomberChance", 0.005];
private _blacklist       = missionNamespace getVariable ["ZCS_var_BlackList", []];
private _hideMrk         = missionNamespace getVariable ["ZCS_var_HideMrk", false];
private _lowTasks        = missionNamespace getVariable ["ZCS_var_LOWTasks", true];
private _debug           = missionNamespace getVariable ["ZCS_var_Debug", false];
private _isRunning 		 = missionNamespace getVariable ["ZCS_var_Running", false];

// Build diary page
private _text = "<br/><font size='18' color='#80FF00'>Zeus Admin - Civilian Spawning (ZCS)</font><br/>";
_text = _text + format ["Civilian and hostile civilian status: %1<br/>", if _isRunning then { "<font color='#80FF00'>Running</font>" } else { "<font color='#FF5555'>Inactive</font>" }];

if (_isRunning) then {
	_text = _text + "<br/><font color='#80FF00'>Civilian Threats</font><br/>";
	_text = _text + "Manually introduce hostile civilians into the area:<br/>";
	_text = _text + "<img image='\A3\ui_f\data\igui\cfg\simpleTasks\types\meet_ca.paa' width='20' height='20'/> <execute expression=""systemChat 'Requesting Civilian'; [] remoteExec ['ZCS_fnc_SpawnUnit', 2];"">Spawn Civilian</execute><br/>";
	_text = _text + "<img image='\A3\ui_f\data\igui\cfg\simpleTasks\types\rifle_ca.paa' width='20' height='20'/> <execute expression=""systemChat 'Requesting Hunter'; [] remoteExec ['ZCS_fnc_SpawnHunter', 2];"">Spawn Hunter</execute><br/>";
	_text = _text + "<img image='\A3\ui_f\data\igui\cfg\simpleTasks\types\destroy_ca.paa' width='20' height='20'/> <execute expression=""systemChat 'Requesting Bomber'; [] remoteExec ['ZCS_fnc_SpawnBomber', 2];"">Spawn Bomber</execute><br/>";

	// General Settings
	_text = _text + "<br/><font color='#80FF00'>General Settings</font><br/>";

	_text = _text + format [
		"Debug Logging: <font color='#%1'>%2</font> - <execute expression=""['ZCS_var_Debug'] call ZCS_fnc_adminToggle"">Toggle</execute><br/>",
		if (_debug) then {"80FF00"} else {"FF5555"},
		_debug
	];

	_text = _text + format [
		"Hide Markers: <font color='#%1'>%2</font> - <execute expression=""['ZCS_var_HideMrk'] call ZCS_fnc_adminToggle"">Toggle</execute><br/>",
		if (_hideMrk) then {"80FF00"} else {"FF5555"},
		_hideMrk
	];

	_text = _text + format [
		"LOW Tasks: <font color='#%1'>%2</font> - <execute expression=""['ZCS_var_LOWTasks'] call ZCS_fnc_adminToggle"">Toggle</execute><br/>",
		if (_lowTasks) then {"80FF00"} else {"FF5555"},
		_lowTasks
	];

	// Civilian Behaviour
	_text = _text + "<br/><font color='#80FF00'>Civilian Behaviour</font><br/>";

	_text = _text + "<execute expression=""['ZCS_var_WaitTime',-5,5,600] call ZCS_fnc_adminAdjust"">[-]</execute>  |  <execute expression=""['ZCS_var_WaitTime',5,5,600] call ZCS_fnc_adminAdjust"">[+]</execute> ";
	_text = _text + format [
		"Maximum Standing Time: <font color='#00FFFF'>%1 seconds</font><br/>",
		_waitTime
	];

	_text = _text + "<execute expression=""['ZCS_var_RunChance',-0.05,0,1] call ZCS_fnc_adminAdjust"">[-]</execute>  |  <execute expression=""['ZCS_var_RunChance',0.05,0,1] call ZCS_fnc_adminAdjust"">[+]</execute> ";
	_text = _text + format [
		"Run Chance: <font color='#00FFFF'>%1%%</font><br/>",
		round (_runChance * 100)
	];

	_text = _text + "<execute expression=""['ZCS_var_UnitsPerBuilding',-0.05,0,5] call ZCS_fnc_adminAdjust"">[-]</execute>  |  <execute expression=""['ZCS_var_UnitsPerBuilding',0.05,0,5] call ZCS_fnc_adminAdjust"">[+]</execute> ";
	_text = _text + format [
		"Units Per Building: <font color='#00FFFF'>%1</font><br/>",
		_unitsPerBuilding
	];

	_text = _text + "<execute expression=""['ZCS_var_MaxGrpCount',-1,1,100] call ZCS_fnc_adminAdjust"">[-]</execute>  |  <execute expression=""['ZCS_var_MaxGrpCount',1,1,100] call ZCS_fnc_adminAdjust"">[+]</execute> ";
	_text = _text + format [
		"Maximum Groups: <font color='#00FFFF'>%1</font><br/>",
		_maxGrpCount
	];

	// Spawn Settings
	_text = _text + "<br/><font color='#80FF00'>Spawn Settings</font><br/>";

	_text = _text + "<execute expression=""['ZCS_var_MinDist',-25,0,2000] call ZCS_fnc_adminAdjust"">[-]</execute>  |  <execute expression=""['ZCS_var_MinDist',25,0,2000] call ZCS_fnc_adminAdjust"">[+]</execute> ";
	_text = _text + format [
		"Minimum Spawn Distance: <font color='#00FFFF'>%1m</font><br/>",
		_minDist
	];

	_text = _text + "<execute expression=""['ZCS_var_MaxDist',-25,0,3000] call ZCS_fnc_adminAdjust"">[-]</execute>  |  <execute expression=""['ZCS_var_MaxDist',25,0,3000] call ZCS_fnc_adminAdjust"">[+]</execute> ";
	_text = _text + format [
		"Maximum Spawn Distance: <font color='#00FFFF'>%1m</font><br/>",
		_maxDist
	];

	// Hostile Civilians
	_text = _text + "<br/><font color='#80FF00'>Hostile Civilians</font><br/>";

	_text = _text + "<execute expression=""['ZCS_var_EnemyChance',-0.01,0,1] call ZCS_fnc_adminAdjust"">[-]</execute>  |  <execute expression=""['ZCS_var_EnemyChance',0.01,0,1] call ZCS_fnc_adminAdjust"">[+]</execute> ";
	_text = _text + format [
		"Hostile Civilian Chance: <font color='#00FFFF'>%1%%</font><br/>",
		round (_enemyChance * 100)
	];

	_text = _text + "<execute expression=""['ZCS_var_BomberChance',-0.005,0,1] call ZCS_fnc_adminAdjust"">[-]</execute>  |  <execute expression=""['ZCS_var_BomberChance',0.005,0,1] call ZCS_fnc_adminAdjust"">[+]</execute> ";
	_text = _text + format [
		"Bomber Chance: <font color='#00FFFF'>%1%%</font><br/>",
		round (_bomberChance * 100)
	];

	// Blacklisted Markers
	_text = _text + "<br/><font color='#80FF00'>Blacklisted Markers</font><br/>";
	_text = _text + format ["Currently blacklisted: <font color='#FF0080'>%1</font><br/><br/>", count _blacklist];

	private _markers = (allMapMarkers select {
		toLower(_x) find "zao_" == -1 &&
		{ toLower(_x) find "_zau_" == -1 } &&
		{ toLower _x find "boundingbox" == -1 } &&
		{ markerShape _x in ["RECTANGLE", "ELLIPSE"] } &&
		{ (markerSize _x) findIf {_x > 0} != -1 }
	});

	_markers sort true;

	{
		private _marker = _x;
		private _isBlacklisted = _marker in _blacklist;

		_text = _text + format [
			"<font color='#%1'>%2</font> - <execute expression=""['%2'] call ZCS_fnc_adminBlacklist"">%3</execute><br/>",
			if (_isBlacklisted) then {"FFFFFF"} else {"AAAAAA"},
			_marker,
			if (_isBlacklisted) then {"Remove"} else {"Add"}
		];
	} forEach _markers;

	if (_markers isEqualTo []) then {
		_text = _text + "No map markers found.<br/>";
	};

	_text = _text + "<br/><font color='#808080'>----------------------------------------</font><br/><br/><font color='#80FF00'>Management</font>";
} else {
	_text = _text + "<br/>Settings will be displayed after script has started. Reload the page or force the script to start.<br/>";
};

if (missionNamespace getVariable ['ZCS_var_Running', false]) then { 
	_text = _text + "<br/><font color='#FF5555'><execute expression=""if (missionNamespace getVariable ['ZCS_var_Running', false]) then { missionNamespace setVariable ['ZCS_var_Running', false, true];
systemChat '[ZCV] Stop requested!'; } else { systemChat '[ZCV] Is not currently active - Reload the page!' };"">Disable ZCV</execute></font><br/>";
} else {
	_text = _text + "<br/><font color='#80FF00'><execute expression=""if (missionNamespace getVariable ['ZCS_var_Running', false]) then { systemChat '[ZCV] Is already active - Reload the page!' } else {
systemChat '[ZCV] Inilialtising (ETA 10 seconds)'; [[],'scripts\civPopulation.sqf'] remoteExec ['BIS_fnc_execVM', 2]; };"">Force Start</execute></font><br/>";
};

// Administration
_text = _text + "<br/><font color='#80FF00'>Administration</font><br/>";
_text = _text + "<execute expression=""systemChat '[ZCS] Reloading Page'; [] execVM 'f\briefing\f_briefing_admin_civ.sqf';"">Reload Page</execute><br/>";

// Remove previous record
if (!isNil "DiaryRecord_ZCIV") then {
	player removeDiaryRecord ["ZeuAdmin", DiaryRecord_ZCIV];
};

DiaryRecord_ZCIV = player createDiaryRecord [ "ZeuAdmin", ["Script - CIV", _text]];