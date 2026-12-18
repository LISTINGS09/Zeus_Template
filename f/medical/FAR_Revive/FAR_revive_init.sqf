// Farooq's Revive 3.3 (2600K Edit)

// Parameters - If not set in scripts.sqf defaults will be used below.
if (isNil "FAR_var_InstantDeath") then { FAR_var_InstantDeath = FALSE } else { FAR_var_InstantDeath = [FALSE,TRUE] select FAR_var_InstantDeath; }; // Heavy hits to head and body will instantly kill.
if (isNil "FAR_var_BleedOut") then { FAR_var_BleedOut = 180 }; // Seconds until unconscious unit bleeds out and dies. Set to 0 to disable.
if (isNil "FAR_var_reduceBleedOut") then { FAR_var_reduceBleedOut = 30 }; // When you die, decrease the bleed out time by this much.
if (isNil "FAR_var_RespawnBagTime") then { FAR_var_RespawnBagTime = 180 }; // Time for player to respawn (if allowed). Set to 0 or less to disable.
if (isNil "FAR_var_ReviveMode") then { FAR_var_ReviveMode = 2 }; // 0 = Only medics can revive  1 = All units can revive (Uses 1 FAK)  2 = Same as 1 but a medikit is required to revive
if (isNil "FAR_var_DeathMessages") then { FAR_var_DeathMessages = TRUE }; // Enable Team Kill notifications
if (isNil "FAR_var_SpawnInMedical") then { FAR_var_SpawnInMedical = FALSE }; // Units respawn in the nearest medical vehicle (if available and respawn enabled).
if (isNil "FAR_var_AICanHeal") then { FAR_var_AICanHeal = FALSE }; // Nearest AI in team will automatically revive players.
if (isNil "FAR_var_SkipSide") then { FAR_var_SkipSide = [sideLogic] }; // Don't allow these sides to use the medical script.
if (isNil "FAR_var_Debug") then { FAR_var_Debug = !isMultiplayer };	// Debug Mode

// Compile FAR functions before initialising any units.
call compile preprocessFileLineNumbers "f\medical\FAR_revive\FAR_revive_funcs.sqf";

if !hasInterface exitWith {};

if !(FAR_var_SkipSide isEqualType []) then { FAR_var_SkipSide = [FAR_var_SkipSide]; };

if (side group player in FAR_var_SkipSide) exitWith {};

// Create PP effects.
FAR_eff_ppVig = ppEffectCreate ["ColorCorrections", 1633];
FAR_eff_ppBlur = ppEffectCreate ["DynamicBlur", 525];

FAR_var_Medkit = [
    "Medikit",
    "gm_gc_army_medkit",
    "gm_ge_army_medkit_80",
    "vn_b_item_medikit_01",
    "SPE_US_Medkit",
    "SPE_GER_Medkit",
    "SPEX_CW_Medkit"
];

FAR_var_FAK = [
    "FirstAidKit",
    "gm_gc_army_gauzeBandage",
    "gm_ge_army_burnBandage",
    "gm_ge_army_gauzeBandage",
    "gm_ge_army_gauzeCompress",
    "vn_b_item_firstaidkit",
    "vn_o_item_firstaidkit",
    "SPE_US_FirstAidKit",
    "SPE_GER_FirstAidKit",
    "SPEX_CW_FirstAidKit"
];

// Initialise local AI units.
[] spawn {
	waitUntil { time > 0 };
	
	if (isMultiplayer) exitWith {};

	{
		if (
			local _x &&
			{!isPlayer _x} &&
			{_x isKindOf "CAManBase"}
		) then {
			[_x] call FAR_fnc_unitInit;
		};
	} forEach allUnits;
};

// Initialise player.
[] spawn {
	waitUntil {
		!isNull player &&
		{local player} &&
		{time > 0}
	};

	[player] call FAR_fnc_unitInit;

	// If vehicle list isn't populated, fill it.
	if (FAR_var_SpawnInMedical && {isNil "FAR_var_MedicalVehs"}) then {
		FAR_var_MedicalVehs = call FAR_fnc_getMedicalVehicles;
	};

	// Single-player Team Switch support.
	if (!isMultiplayer) then {
		FAR_EHID_TeamSwitch = addMissionEventHandler [
			"TeamSwitch",
			{
				params ["_previousUnit", "_newUnit"];

				_previousUnit enableAI "TeamSwitch";
				[_previousUnit, _newUnit] spawn FAR_fnc_PlayerActions;
			}
		];

		{
			if (_x != player) then {
				[_x] call FAR_fnc_unitInit;
			};
		} forEach switchableUnits;
	};
};