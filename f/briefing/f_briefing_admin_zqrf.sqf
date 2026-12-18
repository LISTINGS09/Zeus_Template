// QRF Control
if (isNil "ZQR_ZoneId_Player") then { ZQR_ZoneId_Player = -1 };

private _text = format["<br/><font size='18' color='#80FF00'>Zeus Admin - Reaction Force Spawning (ZQR)</font><br/><br/><font size='16' color='#80FF00'>Active Zone</font><br/>Selected: [%1]<br/><br/>", if (ZQR_ZoneId_Player < 0) then { "None" } else { format["<font color='#FF0080'>Zone %1</font>", ZQR_ZoneId_Player] }];

private _markers = allMapMarkers select {
    _x find "MKR_ZQR_" == 0
};

_markers = _markers apply { [parseNumber (_x select [8]), _x] };
_markers sort true;

if (count _markers > 0) then {
	_text = _text + "Switch QRF Zone:<br/>";
	
	{
		private _zoneId = _x select 0;

		_text = _text + format [
			"<execute expression=""ZQR_ZoneId_Player = %1; systemChat '[QRF] Zone %1 Selected'; [] execVM 'f\briefing\f_briefing_admin_zqrf.sqf';"">Zone %1</execute>  |  <marker name='MKR_ZQR_%1'>Locate</marker><br/>",
			_zoneId
		];
	} forEach _markers;
} else {
	_text = _text + "<font color='#FF5555'>No Active Zones</font><br/>Has the QRF been triggered? Reload the page!<br/>";
};

if (ZQR_ZoneId_Player >= 0) then { 

	_text = _text + "<br/><font color='#80FF00'>Spawn Control</font><br/>";

	{
		_x params ["_group", "_label", "_type"];

		_text = _text + format [
			"%3 - <execute expression=""if (ZQR_ZoneId_Player < 0) then { systemChat '[QRF] Select a zone first'; } else { systemChat '[QRF] Requested: %1'; [ZQR_ZoneId_Player, '%2'] remoteExec ['zmm_fnc_qrf_singleSpawn', 2]; }"">%1</execute><br/>",
			_label,
			_type,
			_group
		];
	} forEach [
		["Infantry", "Fireteam", "TEAM"],
		["Infantry", "Squad", "SQUAD"],
		["Vehicle", "Truck", "TRUCK"],
		["Vehicle", "Light", "LIGHT"],
		["Vehicle", "Medium", "MEDIUM"],
		["Vehicle", "Heavy", "HEAVY"],
		["Air", "Paradrop", "PARA"],
		["Air", "Transport", "AIR"],
		["Air", "CAS (Rotary)", "CASH"],
		["Air", "CAS (Fixed Wing)", "CASP"],
		["Sea", "Boat", "BOAT"]
	];

	// Player Location QRF
	ZQR_Delay_Player = 300;
	ZQR_WaveMax_Player = 6;

	_text = _text + "<br/><font color='#808080'>----------------------------------------</font><br/>";
};

	_text = _text + "<br/><font color='#80FF00' size='18'>Create Player Location QRF</font>";

	// Delay selection
	_text = _text + "<br/><font color='#80FF00'>Initial + Wave Delay (seconds):</font> ";

	{
		private _delay = _x;

		_text = _text + format [
			"<execute expression=""ZQR_Delay_Player = %1; systemChat '[QRF] Wave delay: %1 seconds';"">%1s</execute>  |  ",
			_delay
		];
	} forEach [30, 60, 120, 180, 300, 600];

	// Wave selection
	_text = _text + "<br/><br/><font color='#80FF00'>Maximum Waves:</font> ";

	{
		private _waves = _x;

		_text = _text + format [
			"<execute expression=""ZQR_WaveMax_Player = %1; systemChat '[QRF] Maximum waves: %1';"">%1</execute>  |  ",
			_waves
		];
	} forEach [1, 2, 3, 4, 6, 8];

// Display current settings
_text = _text + "<br/><br/>Check <execute expression=""systemChat format ['[QRF] Delay: %1s  |  Waves: %2', ZQR_Delay_Player, ZQR_WaveMax_Player];"">Player QRF Settings</execute>";

// Spawn QRF
if ( fileExists 'scripts\qrfSpawn.sqf' ) then { 
	_text = _text + "<br/><font color='#00FFFF'><execute expression=""systemChat '[QRF] Requesting QRF at Player Location'; [[getPosATL player, ZQR_Delay_Player, ZQR_WaveMax_Player], 'scripts\qrfSpawn.sqf'] remoteExec ['BIS_fnc_execVM', 2];"">[Spawn QRF at My Location]</execute></font><br/>";
} else {
	_text = _text + 
		"<br/><font color='#00FFFF'><execute expression=""
			private _markers = allMapMarkers select {
				_x regexMatch '^MKR_Z[0-9]+_LOC$'
			};

			private _closestMarker = [
				_markers,
				[],
				{ player distance2D (getMarkerPos _x) },
				'ASCEND'
			] call BIS_fnc_sortBy;

			private _zoneID = if (_closestMarker isEqualTo []) then {
				-1
			} else {
				parseNumber ((_closestMarker # 0) select [5, (count (_closestMarker # 0)) - 9])
			};

			if (_zoneID < 0) exitWith {
				systemChat '[QRF] No QRF zone found nearby!';
			};

			systemChat format ['[QRF] Requesting QRF for Zone %1', _zoneID];

			if (fileExists 'scripts\qrfSpawn.sqf') then {
				;
			} else {
				[_zoneID, false, 300, 0, -1] remoteExec ['ZMM_fnc_areaQRF', 2];
			};
		"">[ZMM QRF at Nearest Location]</execute></font><br/>";
};

_text = _text + "<br/><font color='#808080'>----------------------------------------</font><br/><br/><font color='#80FF00'>QRF Management</font><br/>";
_text = _text + "<font color='#FF5555'><execute expression=""{
    missionNamespace setVariable [format ['ZQR_%1_Stop', _x], true, true];
} forEach (allMapMarkers select {_x find 'MKR_ZQR_' == 0} apply {parseNumber (_x select [8])});
systemChat '[QRF] Stop requested for all active zone QRFs';"">STOP ALL QRF</execute></font><br/>";

_text = _text + "<br/><font color='#80FF00'>Administration</font><br/>";
_text = _text + "<execute expression=""systemChat '[QRF] Reloading Page'; [] execVM 'f\briefing\f_briefing_admin_zqrf.sqf';"">Reload Page</execute><br/>";

// Remove previous record if this script has already run.
if (!isNil "DiaryRecord_ZQR") then {
    player removeDiaryRecord ["ZeuAdmin", DiaryRecord_ZQR];
};

DiaryRecord_ZQR = player createDiaryRecord [ "ZeuAdmin", ["Script - QRF", _text] ];
