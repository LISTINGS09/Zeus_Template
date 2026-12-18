// F3 - Casualties Update
// Updates the respawn marker with colour-code or counter
// [group _this, 1] remoteExecCall ["f_fnc_updateCas", 2];
// [east] remoteExecCall ["f_fnc_updateCas", 2];
params [["_group", [civilian,"",grpNull]], ["_value", 1]];

{
	_x params ["_sideVar", "_markerVar"];

	// If only side was passed, correct the variables
	private _side = civilian;

	if (_group isEqualType west) then {
		_side = _group;
	} else {
		if (_group isEqualType "") then {
			_side = switch (toUpper _group) do {
				case "WEST": { west };
				case "EAST": { east };
				case "GUER";
				case "INDEPENDENT": { independent };
				case "CIV": 
				case "CIVILIAN": { civilian };
				default { civilian };
			};
		} else {
			if (_group isEqualType grpNull) then {
				_side = side _group;
			};
		};
	};
		
	if (_side == _sideVar) exitWith {
		private _casVar = ((missionNamespace getVariable [format["f_var_casualtyCount_%1",_sideVar], 0]) + _value) max 0;
		private _casCap = missionNamespace getVariable["f_param_CasualtiesCap", 80];
		missionNamespace setVariable [format["f_var_casualtyCount_%1", _sideVar], _casVar, true];
		
		// Change the respawn marker to reflect # of casualties.
		if (_casVar > _casCap * 0.5) then { _markerVar setMarkerColor "ColorOrange" };
		if (_casVar > _casCap * 0.7) then { _markerVar setMarkerColor "ColorRed" };
		
		if (missionNamespace getVariable["f_param_CasualtiesShow", false]) then { _markerVar setMarkerText format["Casualties: %1", _casVar] };
		
		if (_group isEqualType grpNull) then { _group setVariable ["f_var_casualtyCount", (_group getVariable ["f_var_casualtyCount",0]) + _value, true]; };
		
		true
	};
} forEach [
	[west, "respawn_west"],
	[east, "respawn_east"],
	[independent, "respawn_guerrila"],
	[civilian, "respawn_civilian"]
];

false