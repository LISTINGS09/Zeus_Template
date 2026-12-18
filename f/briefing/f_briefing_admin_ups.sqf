// UPS Control

// Adjust configuration
ZAI_fnc_adminAdjust = {
	params ["_var", "_step", "_min", "_max"];

	private _value = missionNamespace getVariable [_var, 0];
	_value = ((_value + _step) max _min) min _max;

	// Maintain floating-point precision
	if (_var == "ZAI_ArtyChance") then {
		_value = round (_value * 100) / 100;
	};

	missionNamespace setVariable [_var, _value, true];

	systemChat format ["[UPS] %1: %2", _var, _value];

	[] execVM "f\briefing\f_briefing_admin_ups.sqf";
};

// Toggle debugging
ZAI_fnc_adminToggle = {
	private _value = !(missionNamespace getVariable ["ZAI_Debug", false]);

	missionNamespace setVariable ["ZAI_Debug", _value, true];

	systemChat format ["[UPS] Debug: %1", _value];

	[] execVM "f\briefing\f_briefing_admin_ups.sqf";
};

// Read settings
private _cycle       = missionNamespace getVariable ["ZAI_Cycle", 20];
private _safeDist    = missionNamespace getVariable ["ZAI_SafeDist", 200];
private _closeEnough = missionNamespace getVariable ["ZAI_CloseEnough", 50];
private _shareDist   = missionNamespace getVariable ["ZAI_ShareDist", 400];
private _alertTime   = missionNamespace getVariable ["ZAI_AlertTime", 300];
private _artyTime    = missionNamespace getVariable ["ZAI_ArtyTime", 300];
private _artySafeDist = missionNamespace getVariable ["ZAI_ArtySafeDist", 100];
private _artyChance  = missionNamespace getVariable ["ZAI_ArtyChance", 0.3];
private _debug       = missionNamespace getVariable ["ZAI_Debug", false];

private _upsSides = [];
private _upsGroups = 0;

{
	if (_x getVariable ["ZAI_ID", ""] != "") then {
		_upsGroups = _upsGroups + 1;
		private _side = side _x;

		if !(_side in _upsSides) then {
			_upsSides pushBack _side;
		};
	};
} forEach allGroups;



// Build diary page
private _text = "<br/><font size='18' color='#80FF00'>Zeus Admin - UPS (ZAI)</font><br/>";
_text = _text + "Urban Patrol Script Configuration.<br/>";
_text = _text + format["Active UPS Groups: <font color='#FF0080'>%1</font><br/><br/>", if (_upsGroups > 0) then { _upsGroups } else { "None" } ];

// --------------------------------------------------
// General Settings
// --------------------------------------------------

_text = _text + "<font color='#80FF00'>General Settings</font><br/>";

_text = _text + format [
	"Debug Logging: <font color='#%1'>%2</font> - <execute expression=""call ZAI_fnc_adminToggle"">Toggle</execute><br/>",
	if (_debug) then {"80FF00"} else {"FF5555"},
	_debug
];

// --------------------------------------------------
// Patrol Settings
// --------------------------------------------------

_text = _text + "<br/><font color='#80FF00'>Patrol Settings</font><br/>";

_text = _text + "<execute expression=""['ZAI_Cycle',-5,5,120] call ZAI_fnc_adminAdjust"">[-]</execute>  |  <execute expression=""['ZAI_Cycle',5,5,120] call ZAI_fnc_adminAdjust"">[+]</execute> ";
_text = _text + format [
	"Cycle Interval: <font color='#00FFFF'>%1 seconds</font><br/>",
	_cycle
];

_text = _text + "<execute expression=""['ZAI_SafeDist',-25,25,1000] call ZAI_fnc_adminAdjust"">[-]</execute>  |  <execute expression=""['ZAI_SafeDist',25,25,1000] call ZAI_fnc_adminAdjust"">[+]</execute> ";
_text = _text + format [
	"Safe Distance: <font color='#00FFFF'>%1m</font><br/>",
	_safeDist
];

_text = _text + "<execute expression=""['ZAI_CloseEnough',-10,10,200] call ZAI_fnc_adminAdjust"">[-]</execute>  |  <execute expression=""['ZAI_CloseEnough',10,10,200] call ZAI_fnc_adminAdjust"">[+]</execute> ";
_text = _text + format [
	"Waypoint Completion Radius: <font color='#00FFFF'>%1m</font><br/>",
	_closeEnough
];

_text = _text + "<execute expression=""['ZAI_ShareDist',-50,50,2000] call ZAI_fnc_adminAdjust"">[-]</execute>  |  <execute expression=""['ZAI_ShareDist',50,50,2000] call ZAI_fnc_adminAdjust"">[+]</execute> ";
_text = _text + format [
	"AI Communication Range: <font color='#00FFFF'>%1m</font><br/>",
	_shareDist
];

_text = _text + "<execute expression=""['ZAI_AlertTime',-30,30,1800] call ZAI_fnc_adminAdjust"">[-]</execute>  |  <execute expression=""['ZAI_AlertTime',30,30,1800] call ZAI_fnc_adminAdjust"">[+]</execute> ";
_text = _text + format [
	"Alert Duration: <font color='#00FFFF'>%1 seconds</font><br/>",
	_alertTime
];

// --------------------------------------------------
// Artillery Settings
// --------------------------------------------------

_text = _text + "<br/><font color='#80FF00'>Artillery Settings</font><br/>";

_text = _text + "<execute expression=""['ZAI_ArtyTime',-30,30,1800] call ZAI_fnc_adminAdjust"">[-]</execute>  |  <execute expression=""['ZAI_ArtyTime',30,30,1800] call ZAI_fnc_adminAdjust"">[+]</execute> ";

_text = _text + format [
	"Artillery Cooldown: <font color='#00FFFF'>%1 seconds</font><br/>",
	_artyTime
];

_text = _text + "<execute expression=""['ZAI_ArtySafeDist',-25,25,1000] call ZAI_fnc_adminAdjust"">[-]</execute>  |  <execute expression=""['ZAI_ArtySafeDist',25,25,1000] call ZAI_fnc_adminAdjust"">[+]</execute> ";

_text = _text + format [
	"Friendly Safety Distance: <font color='#00FFFF'>%1m</font><br/>",
	_artySafeDist
];

_text = _text + "<execute expression=""['ZAI_ArtyChance',-0.05,0,1] call ZAI_fnc_adminAdjust"">[-]</execute>  |  <execute expression=""['ZAI_ArtyChance',0.05,0,1] call ZAI_fnc_adminAdjust"">[+]</execute> ";

_text = _text + format [
	"Artillery Request Chance: <font color='#00FFFF'>%1%%</font><br/>",
	round (_artyChance * 100)
];

_text = _text + "<br/><font color='#80FF00'>Manual Artillery Strike</font><br/>";

if (_upsSides isEqualTo []) then {
    _text = _text + "<font color='#FF5555'>No UPS groups available.</font><br/><br/>";
} else {
    _text = _text + "Request artillery on your current position:<br/>";

    {
        private _sideName = str _x;

        _text = _text + format [
            "<execute expression=""private _queueName = 'ZAI_%1_ArtyQueue'; private _queue = missionNamespace getVariable [_queueName, []]; _queue pushBack (getPosATL player); missionNamespace setVariable [_queueName, _queue, true]; systemChat '[UPS] Artillery strike requested.';"">[Request %1 Artillery]</execute><br/>",
            _sideName
        ];
    } forEach _upsSides;

    _text = _text + "<br/>";
};


// --------------------------------------------------
// Administration
// --------------------------------------------------

_text = _text + "<font color='#80FF00'>Administration</font><br/>";

_text = _text + "<execute expression=""systemChat '[UPS] Reloading Page'; [] execVM 'f\briefing\f_briefing_admin_ups.sqf';"">Reload Page</execute><br/>";

// Remove previous record
if (!isNil "DiaryRecord_UPS") then {
	player removeDiaryRecord ["ZeuAdmin", DiaryRecord_UPS];
};

DiaryRecord_UPS = player createDiaryRecord ["ZeuAdmin", ["Script - UPS", _text]];