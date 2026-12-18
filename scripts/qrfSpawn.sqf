/*
	Author: 2600K / Josef Zemanek

	Description:
	Enemy Reinforcements Spawner
	
	_nul = [getMarkerPos "Objective"] execVM "scripts\qrfSpawn.sqf";
	_nul = [thisTrigger] execVM "scripts\qrfSpawn.sqf";
	_nul = [TR_QRF] execVM "scripts\qrfSpawn.sqf";
	
	Any marker containing text 'safezone' will not spawn units.
	Any marker containing text 'spawn' will act as an additional spawn point.
*/
ZQR_version = 1.85;
if !isServer exitWith {};

params [
	"_destination",			// Hunt/Search location.
	["_delay", 300],		// Seconds between waves.
	["_waveMax", 6],		// Maximum Wave #
	["_spawnDist", 1200]	// Spawning Distance
];

// Configuration - Pick ONE side.

/*

//**********************
//*** VANILLA GROUPS ***
//**********************

// WEST - NATO TANOA (VANILLA)
_side = WEST;
ZMM_WEST_Man = ["B_T_Soldier_F","B_T_soldier_LAT_F","B_T_Soldier_F","B_T_soldier_AR_F","B_T_Soldier_F","B_T_Soldier_TL_F","B_T_Soldier_F",selectRandom["B_T_Soldier_AA_F","B_T_Soldier_AT_F"]];
ZMM_WEST_Truck = ["B_T_Pickup_rf","B_T_Truck_01_covered_F","B_T_Truck_01_transport_F"];
ZMM_WEST_Light = [["B_ION_Pickup_rcws_rf","[_grpVeh,['NATO_P',1]] call BIS_fnc_initVehicle;"],"B_T_MRAP_01_gmg_F","B_T_MRAP_01_hmg_F","B_T_LSV_01_AT_F","B_T_LSV_01_armed_F"];
ZMM_WEST_Medium = [["B_T_AFV_Wheeled_01_up_cannon_F","[_grpVeh,false,['showCamonetTurret',0.3,'showCamonetHull',0.5]] call BIS_fnc_initVehicle;"],["B_T_APC_Wheeled_01_cannon_F","[_grpVeh,false,['showCamonetTurret',0.3,'showCamonetHull',0.5,'showSLATHull',0.6,'showSLATTurret',0.3]] call BIS_fnc_initVehicle;"],["B_T_APC_Tracked_01_rcws_F","[_grpVeh,false,['showCamonetHull',0.3]] call BIS_fnc_initVehicle;"]];
ZMM_WEST_Heavy = [["B_T_APC_Tracked_01_AA_F","[_grpVeh,false,['showCamonetTurret',0.3,'showCamonetHull',0.5]] call BIS_fnc_initVehicle;"],["B_T_MBT_01_TUSK_F","[_grpVeh,false,['showCamonetTurret',0.3,'showCamonetHull',0.5]] call BIS_fnc_initVehicle;"]];
ZMM_WEST_Air = ["B_Heli_Light_01_F",["B_Heli_Transport_01_F","[_grpVeh,['Green',1]] call BIS_fnc_initVehicle;"],"B_Heli_Transport_03_F"];
ZMM_WEST_Cas = ["B_Heli_Light_01_dynamicLoadout_F",["B_Heli_Attack_01_dynamicLoadout_F","_grpVeh setPylonLoadout [3,'PylonRack_12Rnd_missiles'];_grpVeh setPylonLoadout [4,'PylonRack_12Rnd_missiles'];"],["B_Plane_CAS_01_dynamicLoadout_F","_grpVeh setPylonLoadout [3,'PylonRack_7Rnd_Rocket_04_HE_F'];_grpVeh setPylonLoadout [4,'PylonMissile_1Rnd_Mk82_F'];_grpVeh setPylonLoadout [5,'PylonMissile_1Rnd_BombCluster_03_F'];_grpVeh setPylonLoadout [6,'PylonMissile_1Rnd_BombCluster_03_F'];_grpVeh setPylonLoadout [7,'PylonMissile_1Rnd_Mk82_F'];_grpVeh setPylonLoadout [8,'PylonRack_7Rnd_Rocket_04_AP_F'];"]];
ZMM_WEST_Boat = ["B_Boat_Armed_01_minigun_F","I_C_Boat_Transport_02_F","EF_B_CombatBoat_HMG_NATO"];

// WEST - NATO (VANILLA)
_side = WEST;
ZMM_WEST_Man = ["B_Soldier_F","B_soldier_LAT_F","B_Soldier_F","B_soldier_AR_F","B_Soldier_F","B_Soldier_TL_F","B_Soldier_F",selectRandom["B_Soldier_AA_F","B_Soldier_AT_F"]];
ZMM_WEST_Truck = ["B_Truck_01_transport_F","B_Truck_01_covered_F","B_Pickup_rf"];
ZMM_WEST_Light = [["B_ION_Pickup_rcws_rf","[_grpVeh,['NATO',1]] call BIS_fnc_initVehicle;"],"B_MRAP_01_gmg_F","B_MRAP_01_hmg_F","B_LSV_01_AT_F","B_LSV_01_armed_F"];
ZMM_WEST_Medium = [["B_AFV_Wheeled_01_up_cannon_F","[_grpVeh,false,['showCamonetTurret',0.3,'showCamonetHull',0.5]] call BIS_fnc_initVehicle;"],["B_APC_Wheeled_01_cannon_F","[_grpVeh,false,['showCamonetTurret',0.3,'showCamonetHull',0.5,'showSLATHull',0.6,'showSLATTurret',0.3]] call BIS_fnc_initVehicle;"],["B_APC_Tracked_01_rcws_F","[_grpVeh,false,['showCamonetHull',0.3]] call BIS_fnc_initVehicle;"]];
ZMM_WEST_Heavy = [["B_APC_Tracked_01_AA_F","[_grpVeh,false,['showCamonetTurret',0.3,'showCamonetHull',0.5]] call BIS_fnc_initVehicle;"],["B_MBT_01_TUSK_F","[_grpVeh,false,['showCamonetTurret',0.3,'showCamonetHull',0.5]] call BIS_fnc_initVehicle;"]];
ZMM_WEST_Air = ["B_Heli_Light_01_F","B_Heli_Transport_01_F",["B_Heli_Transport_03_F","[_grpVeh,['Black',1]] call BIS_fnc_initVehicle;"]];
ZMM_WEST_Cas = ["B_Heli_Light_01_dynamicLoadout_F",["B_Heli_Attack_01_dynamicLoadout_F","_grpVeh setPylonLoadout [3,'PylonRack_12Rnd_missiles'];_grpVeh setPylonLoadout [4,'PylonRack_12Rnd_missiles'];"],["B_Plane_CAS_01_dynamicLoadout_F","_grpVeh setPylonLoadout [3,'PylonRack_7Rnd_Rocket_04_HE_F'];_grpVeh setPylonLoadout [4,'PylonMissile_1Rnd_Mk82_F'];_grpVeh setPylonLoadout [5,'PylonMissile_1Rnd_BombCluster_03_F'];_grpVeh setPylonLoadout [6,'PylonMissile_1Rnd_BombCluster_03_F'];_grpVeh setPylonLoadout [7,'PylonMissile_1Rnd_Mk82_F'];_grpVeh setPylonLoadout [8,'PylonRack_7Rnd_Rocket_04_AP_F'];"]];
ZMM_WEST_Boat = ["B_Boat_Armed_01_minigun_F","I_C_Boat_Transport_02_F",["EF_B_CombatBoat_HMG_NATO","[_grpVeh,['Grey',1]] call BIS_fnc_initVehicle;"]];

// WEST - NATO (WOODLAND)
_side = WEST;
ZMM_WEST_Man = ["B_W_Soldier_F","B_W_soldier_AR_F","B_W_Soldier_F","B_W_Soldier_TL_F","B_W_Soldier_F","B_W_Soldier_LAT2_F","B_W_Soldier_F",selectRandom["B_W_Soldier_AA_F","B_W_Soldier_AT_F"]];
ZMM_WEST_Truck = ["B_T_Pickup_rf","B_T_Truck_01_covered_F","B_T_Truck_01_transport_F"];
ZMM_WEST_Light = [["B_ION_Pickup_rcws_rf","[_grpVeh,['NATO_P',1]] call BIS_fnc_initVehicle;"],"B_T_MRAP_01_gmg_F","B_T_MRAP_01_hmg_F","B_T_LSV_01_AT_F","B_T_LSV_01_armed_F"];
ZMM_WEST_Medium = [["B_T_AFV_Wheeled_01_up_cannon_F","[_grpVeh,false,['showCamonetTurret',0.3,'showCamonetHull',0.5]] call BIS_fnc_initVehicle;"],["B_T_APC_Wheeled_01_cannon_F","[_grpVeh,false,['showCamonetTurret',0.3,'showCamonetHull',0.5,'showSLATHull',0.6,'showSLATTurret',0.3]] call BIS_fnc_initVehicle;"],["B_T_APC_Tracked_01_rcws_F","[_grpVeh,false,['showCamonetHull',0.3]] call BIS_fnc_initVehicle;"]];
ZMM_WEST_Heavy = [["B_T_APC_Tracked_01_AA_F","[_grpVeh,false,['showCamonetTurret',0.3,'showCamonetHull',0.5]] call BIS_fnc_initVehicle;"],["B_T_MBT_01_TUSK_F","[_grpVeh,false,['showCamonetTurret',0.3,'showCamonetHull',0.5]] call BIS_fnc_initVehicle;"]];
ZMM_WEST_Air = ["B_Heli_Light_01_F",["B_Heli_Transport_01_F","[_grpVeh,['Green',1]] call BIS_fnc_initVehicle;"],"B_Heli_Transport_03_F"];
ZMM_WEST_Cas = ["B_Heli_Light_01_dynamicLoadout_F","B_Heli_Attack_01_dynamicLoadout_F"];
ZMM_WEST_Boat = ["B_Boat_Armed_01_minigun_F","I_C_Boat_Transport_02_F","EF_B_CombatBoat_HMG_NATO"];

// WEST - FIA (VANILLA)
_side = WEST;
ZMM_WEST_Man = ["B_G_Soldier_F","B_G_Soldier_LAT_F","B_G_Soldier_F","B_G_Soldier_SL_F","B_G_Soldier_F","B_G_Soldier_AR_F"];
ZMM_WEST_Truck = ["B_G_Offroad_01_F","B_G_Van_01_transport_F","B_G_Van_02_transport_F","B_G_Pickup_rf"];
ZMM_WEST_Light = ["B_G_Offroad_01_AT_F","B_G_Offroad_01_armed_F"];
ZMM_WEST_Medium = [["I_APC_Wheeled_03_cannon_F","[_grpVeh,['Guerilla_02',1],['showSLATHull',0.3]] call BIS_fnc_initVehicle;"]];
ZMM_WEST_Heavy = [["I_APC_Wheeled_03_cannon_F","[_grpVeh,['Guerilla_02',1],['showSLATHull',0.7]] call BIS_fnc_initVehicle;"]];
ZMM_WEST_Air = [["B_Heli_Light_01_F","_grpVeh setObjectTextureGlobal [0, selectRandom['\A3\air_f\heli_light_01\data\skins\heli_light_01_ext_graywatcher_co.paa','\A3\air_f\heli_light_01\data\heli_light_01_ext_ion_co.paa','\A3\air_f\heli_light_01\data\skins\heli_light_01_ext_wasp_co.paa','\A3\air_f\heli_light_01\data\skins\heli_light_01_ext_shadow_co.paa']];"]];
ZMM_WEST_Cas = [["B_Heli_Light_01_dynamicLoadout_F","_grpVeh setObjectTextureGlobal [0, selectRandom['\A3\air_f\heli_light_01\data\skins\heli_light_01_ext_graywatcher_co.paa','\A3\air_f\heli_light_01\data\heli_light_01_ext_ion_co.paa','\A3\air_f\heli_light_01\data\skins\heli_light_01_ext_wasp_co.paa','\A3\air_f\heli_light_01\data\skins\heli_light_01_ext_shadow_co.paa']];"]];
ZMM_WEST_Boat = ["I_C_Boat_Transport_02_F"];

// WEST - GENDARME (VANILLA)
_side = WEST;
ZMM_WEST_Man = ["B_GEN_Soldier_F","B_GEN_Commander_F","B_GEN_Soldier_F","B_GEN_Soldier_F"];
ZMM_WEST_Truck = ["B_GEN_Offroad_01_gen_F","B_GEN_Pickup_covered_rf","B_GEN_Van_02_transport_F"];
ZMM_WEST_Light = [["B_G_Offroad_01_armed_F","[_grpVeh,false,['HideDoor1',0,'HideDoor2',0,'HideDoor3',0,'HideBackpacks',1,'HideBumper1',0,'HideBumper2',1,'HideConstruction',0]] call BIS_fnc_initVehicle;_grpVeh setObjectTextureGlobal [0,'\A3\Soft_F_Exp\Offroad_01\Data\Offroad_01_ext_gen_CO.paa']"]];
ZMM_WEST_Medium = ["EF_B_Gyra_HMG_GEN",["O_MRAP_02_hmg_F","_grpVeh setObjectTextureGlobal [0,'#(rgb,8,8,3)color(0.7,0.8,1,0.03)'];_grpVeh setObjectTextureGlobal [1,'#(rgb,8,8,3)color(1,1,1,0.01)'];_grpVeh setObjectTextureGlobal [2,'#(rgb,8,8,3)color(1,1,1,0.01)'];"]];
ZMM_WEST_Heavy = [["O_T_APC_Wheeled_02_rcws_v2_ghex_F","_grpVeh setObjectTextureGlobal [0,'#(rgb,8,8,3)color(0.7,0.8,1,0.03)'];_grpVeh setObjectTextureGlobal [1,'#(rgb,8,8,3)color(1,1,1,0.01)'];_grpVeh setObjectTextureGlobal [2,'#(rgb,8,8,3)color(1,1,1,0.01)'];_grpVeh setObjectTextureGlobal [4,'#(rgb,8,8,3)color(0,0,0,1)'];"]];
ZMM_WEST_Air = [["I_Heli_Transport_02_F","_grpVeh setObjectTextureGlobal [0,'a3\air_f_beta\Heli_Transport_02\Data\Skins\heli_transport_02_1_ion_co.paa'];_grpVeh setObjectTextureGlobal [1,'a3\air_f_beta\Heli_Transport_02\Data\Skins\heli_transport_02_2_ion_co.paa'];_grpVeh setObjectTextureGlobal [2,'a3\air_f_beta\Heli_Transport_02\Data\Skins\heli_transport_02_3_ion_co.paa'];"]];
ZMM_WEST_Cas = [];
ZMM_WEST_Boat = ["I_C_Boat_Transport_02_F"];

// EAST - CSAT TANOA (VANILLA)
_side = EAST;
ZMM_EAST_Man = ["O_T_Soldier_F","O_T_Soldier_LAT_F","O_T_Soldier_F","O_T_Soldier_GL_F","O_T_Soldier_F","O_T_Soldier_AR_F","O_T_Soldier_F",selectRandom["O_T_Soldier_AA_F","O_T_Soldier_AT_F"]];
ZMM_EAST_Truck = ["O_T_Pickup_rf","O_T_Truck_03_transport_ghex_F","O_T_Truck_03_covered_ghex_F","O_T_Truck_02_transport_F","O_T_Truck_02_F"];
ZMM_EAST_Light = ["O_T_Pickup_rcws_rf","O_T_MRAP_02_hmg_ghex_F","O_T_LSV_02_armed_F"];
ZMM_EAST_Medium = ["EF_O_Gyra_HMG_OPF_T","EF_O_Gyra_Armed_OPF_T",["O_T_APC_Wheeled_02_rcws_v2_ghex_F","[_grpVeh,false,['showCamonetHull',0.5,'showSLATHull',0.5]] call BIS_fnc_initVehicle;"],["O_T_APC_Tracked_02_cannon_ghex_F","[_grpVeh,false,['showSLATHull',0.5]] call BIS_fnc_initVehicle;"]];
ZMM_EAST_Heavy = [["O_T_APC_Tracked_02_AA_ghex_F","[_grpVeh,false,['showSLATHull',0.5,'showCamonetHull',0.5,'showCamonetTurret',0.3]] call BIS_fnc_initVehicle;"],["O_T_MBT_02_cannon_ghex_F","[_grpVeh,false,['showCamonetHull',0.5,'showCamonetTurret',0.3]] call BIS_fnc_initVehicle;"],["O_T_MBT_04_command_F","[_grpVeh,false,['showCamonetHull',0.5,'showCamonetTurret',0.3]] call BIS_fnc_initVehicle;"]];
ZMM_EAST_Air = [["O_Heli_Light_02_unarmed_F","[_grpVeh,['Black',1]] call BIS_fnc_initVehicle;"],["O_Heli_Transport_04_covered_F","[_grpVeh,['Black',1]] call BIS_fnc_initVehicle;"]];
ZMM_EAST_Cas = [["O_T_VTOL_02_infantry_dynamicLoadout_F","_grpVeh setPylonLoadout [1,'PylonRack_19Rnd_Rocket_Skyfire']; _grpVeh setPylonLoadout [4,'PylonRack_19Rnd_Rocket_Skyfire'];"],["O_Heli_Light_02_dynamicLoadout_F","[_grpVeh,['Black',1]] call BIS_fnc_initVehicle;_grpVeh setPylonLoadout [2,'PylonRack_12Rnd_missiles'];"],["O_Heli_Attack_02_dynamicLoadout_F","[_grpVeh,['Black',1]] call BIS_fnc_initVehicle; _grpVeh setPylonLoadout [1,'PylonRack_19Rnd_Rocket_Skyfire']; _grpVeh setPylonLoadout [4,'PylonRack_19Rnd_Rocket_Skyfire'];"],"O_Plane_CAS_02_dynamicLoadout_F"];
ZMM_EAST_Boat = ["I_C_Boat_Transport_02_F","O_Boat_Armed_01_hmg_F","EF_O_CombatBoat_HMG_OPF"];

// EAST - CSAT (VANILLA)
_side = EAST;
ZMM_EAST_Man = ["O_Soldier_F","O_Soldier_LAT_F","O_Soldier_F","O_Soldier_GL_F","O_Soldier_F","O_Soldier_AR_F","O_Soldier_F",selectRandom["O_Soldier_AA_F","O_Soldier_AT_F"]];
ZMM_EAST_Truck = ["O_Truck_03_covered_F","O_Truck_03_transport_F","O_Truck_02_transport_F","O_Truck_02_covered_F","O_Pickup_rf"];
ZMM_EAST_Light = ["O_Pickup_rcws_rf","O_MRAP_02_gmg_F","O_MRAP_02_hmg_F","O_LSV_02_AT_F","O_LSV_02_armed_F"];
ZMM_EAST_Medium = ["EF_O_Gyra_HMG_OPF","EF_O_Gyra_Armed_OPF",["O_APC_Wheeled_02_rcws_v2_F","[_grpVeh,false,['showCamonetHull',0.5,'showSLATHull',0.5]] call BIS_fnc_initVehicle;"],["O_APC_Tracked_02_cannon_F","[_grpVeh,false,['showSLATHull',0.5]] call BIS_fnc_initVehicle;"]];
ZMM_EAST_Heavy = [["O_APC_Tracked_02_AA_F","[_grpVeh,false,['showSLATHull',0.5,'showCamonetHull',0.5,'showCamonetTurret',0.3]] call BIS_fnc_initVehicle;"],["O_MBT_02_railgun_F","[_grpVeh,false,['showCamonetHull',0.5,'showCamonetTurret',0.3]] call BIS_fnc_initVehicle;"],["O_MBT_02_cannon_F","[_grpVeh,false,['showCamonetHull',0.5,'showCamonetTurret',0.3]] call BIS_fnc_initVehicle;"],["O_MBT_04_command_F","[_grpVeh,false,['showCamonetHull',0.5,'showCamonetTurret',0.3]] call BIS_fnc_initVehicle;"]];
ZMM_EAST_Air = ["O_Heli_Light_02_unarmed_F","O_Heli_Transport_04_covered_F"];
ZMM_EAST_Cas = [["O_T_VTOL_02_infantry_dynamicLoadout_F","[_grpVeh,['Hex',1]] call BIS_fnc_initVehicle;_grpVeh setPylonLoadout [1,'PylonRack_19Rnd_Rocket_Skyfire']; _grpVeh setPylonLoadout [4,'PylonRack_19Rnd_Rocket_Skyfire'];"],["O_Heli_Light_02_dynamicLoadout_F","_grpVeh setPylonLoadout [2,'PylonRack_12Rnd_missiles'];"],["O_Heli_Attack_02_dynamicLoadout_F", "_grpVeh setPylonLoadout [1,'PylonRack_19Rnd_Rocket_Skyfire']; _grpVeh setPylonLoadout [4,'PylonRack_19Rnd_Rocket_Skyfire'];"],"O_Plane_CAS_02_dynamicLoadout_F"];
ZMM_EAST_Boat = ["I_C_Boat_Transport_02_F","O_Boat_Armed_01_hmg_F","EF_O_CombatBoat_HMG_OPF"];

// EAST - SPETSNAZ (VANILLA)
_side = EAST;
ZMM_EAST_Man = ["O_R_Soldier_TL_F","O_R_soldier_M_F","O_R_Soldier_AR_F","O_R_JTAC_F","O_R_medic_F","O_R_Soldier_LAT_F","O_R_Soldier_GL_F"];
ZMM_EAST_Truck = ["O_T_Pickup_rf"];
ZMM_EAST_Light = ["O_T_Pickup_rcws_rf","O_T_MRAP_02_hmg_ghex_F","O_T_LSV_02_armed_F"];
ZMM_EAST_Medium = ["EF_O_Gyra_HMG_OPF_T","EF_O_Gyra_Armed_OPF_T",["O_T_APC_Wheeled_02_rcws_v2_ghex_F","[_grpVeh,false,['showCamonetHull',0.5,'showSLATHull',0.5]] call BIS_fnc_initVehicle;"],["O_T_APC_Tracked_02_cannon_ghex_F","[_grpVeh,false,['showSLATHull',0.5]] call BIS_fnc_initVehicle;"]];
ZMM_EAST_Heavy = [["O_T_APC_Tracked_02_AA_ghex_F","[_grpVeh,false,['showSLATHull',0.5,'showCamonetHull',0.5,'showCamonetTurret',0.3]] call BIS_fnc_initVehicle;"],["O_T_MBT_02_cannon_ghex_F","[_grpVeh,false,['showCamonetHull',0.5,'showCamonetTurret',0.3]] call BIS_fnc_initVehicle;"],["O_T_MBT_04_cannon_F","[_grpVeh,false,['showCamonetHull',0.5,'showCamonetTurret',0.3]] call BIS_fnc_initVehicle;"]];
ZMM_EAST_Air = [["O_Heli_Light_02_unarmed_F","[_grpVeh,['Black',1]] call BIS_fnc_initVehicle;"],["O_Heli_Transport_04_bench_F","[_grpVeh,['Black',1]] call BIS_fnc_initVehicle;"]];
ZMM_EAST_Cas = [["O_T_VTOL_02_infantry_dynamicLoadout_F","[_grpVeh,['Grey',1]] call BIS_fnc_initVehicle;_grpVeh setPylonLoadout [1,'PylonRack_19Rnd_Rocket_Skyfire']; _grpVeh setPylonLoadout [4,'PylonRack_19Rnd_Rocket_Skyfire'];"],["O_Heli_Light_02_dynamicLoadout_F","[_grpVeh,['Black',1]] call BIS_fnc_initVehicle;_grpVeh setPylonLoadout [2,'PylonRack_12Rnd_missiles'];"],["O_Heli_Attack_02_dynamicLoadout_F","[_grpVeh,['Black',1]] call BIS_fnc_initVehicle; _grpVeh setPylonLoadout [1,'PylonRack_19Rnd_Rocket_Skyfire']; _grpVeh setPylonLoadout [4,'PylonRack_19Rnd_Rocket_Skyfire'];"],"O_Plane_CAS_02_dynamicLoadout_F"];
ZMM_EAST_Boat = ["I_C_Boat_Transport_02_F","O_Boat_Armed_01_hmg_F","EF_O_CombatBoat_HMG_OPF"];

// EAST - FIA (VANILLA)
_side = EAST;
ZMM_EAST_Man = ["O_G_Soldier_SL_F","O_G_Soldier_F","O_G_Soldier_AR_F","O_G_Soldier_F","O_G_Soldier_LAT_F","O_G_Soldier_F"];
ZMM_EAST_Truck = ["O_G_Van_01_transport_F"];
ZMM_EAST_Light = ["O_G_Offroad_01_armed_F","O_G_Offroad_01_AT_F"];
ZMM_EAST_Medium = [["I_LT_01_cannon_F","[_grpVeh,['Indep_Olive',1],['showCamonetHull',0.5,'showSLATHull',0.5]] call BIS_fnc_initVehicle;"],["I_LT_01_AT_F","[_grpVeh,['Indep_Olive',1],['showCamonetHull',0.5,'showSLATHull',0.5]] call BIS_fnc_initVehicle;"]];
ZMM_EAST_Heavy = [["I_APC_Wheeled_03_cannon_F","[_grpVeh,['Guerilla_02',1],['showSLATHull',0.5]] call BIS_fnc_initVehicle;"]];
ZMM_EAST_Air = [["B_Heli_Light_01_F","_grpVeh setObjectTextureGlobal [0, selectRandom['\A3\air_f\heli_light_01\data\skins\heli_light_01_ext_graywatcher_co.paa','\A3\air_f\heli_light_01\data\heli_light_01_ext_ion_co.paa','\A3\air_f\heli_light_01\data\skins\heli_light_01_ext_wasp_co.paa','\A3\air_f\heli_light_01\data\skins\heli_light_01_ext_shadow_co.paa']];"]];
ZMM_EAST_Cas = [["B_Heli_Light_01_dynamicLoadout_F","_grpVeh setObjectTextureGlobal [0, selectRandom['\A3\air_f\heli_light_01\data\skins\heli_light_01_ext_graywatcher_co.paa','\A3\air_f\heli_light_01\data\heli_light_01_ext_ion_co.paa','\A3\air_f\heli_light_01\data\skins\heli_light_01_ext_wasp_co.paa','\A3\air_f\heli_light_01\data\skins\heli_light_01_ext_shadow_co.paa']];"]];
ZMM_EAST_Boat = ["I_C_Boat_Transport_02_F"];

// GUER - SYNDIKAT (VANILLA)
_side = INDEPENDENT;
ZMM_GUER_Man = ["I_C_Soldier_Para_7_F","I_C_Soldier_Para_4_F","I_C_Soldier_Para_1_F","I_C_Soldier_Para_2_F"];
ZMM_GUER_Truck = ["I_C_Van_01_transport_F","I_C_Van_02_transport_F","I_C_Pickup_rf"];
ZMM_GUER_Light = ["I_C_Offroad_02_LMG_F","I_C_Offroad_02_AT_F"];
ZMM_GUER_Medium = [["I_LT_01_cannon_F","[_grpVeh,['Indep_Olive',1],['showCamonetHull',0.5,'showSLATHull',0.5]] call BIS_fnc_initVehicle;"],["I_LT_01_AT_F","[_grpVeh,['Indep_Olive',1],['showCamonetHull',0.5,'showSLATHull',0.5]] call BIS_fnc_initVehicle;"]];
ZMM_GUER_Heavy = [["I_APC_Wheeled_03_cannon_F","[_grpVeh,['Guerilla_01',1,'Guerilla_03',0.5],['showSLATHull',0.5]] call BIS_fnc_initVehicle;"]];
ZMM_GUER_Air = ["I_Heli_light_03_unarmed_F"];
ZMM_GUER_Cas = [["I_Heli_light_03_dynamicLoadout_F","[_grpVeh,['Green',1],TRUE] call BIS_fnc_initVehicle;"]];
ZMM_GUER_Boat = ["I_C_Boat_Transport_02_F"];

// GUER - AAF (VANILLA)
_side = INDEPENDENT;
ZMM_GUER_Man = ["I_Soldier_F","I_Soldier_LAT2_F","I_Soldier_F","I_Soldier_GL_F","I_Soldier_F","I_Soldier_AR_F","I_Soldier_F",selectRandom["I_Soldier_AA_F","I_Soldier_AT_F"]];
ZMM_GUER_Truck = ["I_Pickup_rf","I_Truck_02_transport_F","I_Truck_02_covered_F"];
ZMM_GUER_Light = ["I_Pickup_rcws_rf","I_MRAP_03_hmg_F","I_MRAP_03_gmg_F"];
ZMM_GUER_Medium = [["I_LT_01_cannon_F","[_grpVeh,false,['showCamonetHull',0.5,'showSLATHull',0.5]] call BIS_fnc_initVehicle;"],["I_LT_01_AT_F","[_grpVeh,false,['showCamonetHull',0.5,'showSLATHull',0.5]] call BIS_fnc_initVehicle;"],["I_APC_Wheeled_03_cannon_F","[_grpVeh,false,['showCamonetHull',0.5,'showSLATHull',0.5]] call BIS_fnc_initVehicle;"],["I_APC_tracked_03_cannon_F","[_grpVeh,false,['showCamonetHull',0.5,'showCamonetTurret',0.3,'showSLATHull',0.5,'showSLATTurret',0.3]] call BIS_fnc_initVehicle;"]];
ZMM_GUER_Heavy = [["I_MBT_03_cannon_F","[_grpVeh,false,['HideTurret',0.3,'HideHull',0.3,'showCamonetHull',0.5,'showCamonetTurret',0.3]] call BIS_fnc_initVehicle;"]];
ZMM_GUER_Air = [["I_Heli_light_03_unarmed_F","[_grpVeh,['Indep',1]] call BIS_fnc_initVehicle;"],"I_Heli_Transport_02_F", ["O_Heli_Light_02_unarmed_F","_grpVeh setObjectTextureGlobal [0,'\a3\air_f\Heli_Light_02\Data\heli_light_02_ext_indp_co.paa'];"], ["B_Heli_Light_01_F","_grpVeh setObjectTextureGlobal [0,'A3\Air_F\Heli_Light_01\Data\heli_light_01_ext_indp_co.paa'];"]];
ZMM_GUER_Cas = ["I_Heli_light_03_dynamicLoadout_F","I_Plane_Fighter_03_dynamicLoadout_F",["O_Heli_Light_02_dynamicLoadout_F","_grpVeh setObjectTextureGlobal [0,'\a3\air_f\Heli_Light_02\Data\heli_light_02_ext_indp_co.paa']; _grpVeh setPylonLoadout [2,'PylonRack_12Rnd_missiles'];"]];
ZMM_GUER_Boat = ["I_C_Boat_Transport_02_F",["EF_B_CombatBoat_HMG_NATO","[_grpVeh,['Grey',1]] call BIS_fnc_initVehicle;"]];

// GUER - LDF (VANILLA)
_side = INDEPENDENT;
ZMM_GUER_Man = ["I_E_Soldier_F","I_E_Soldier_LAT2_F","I_E_Soldier_F","I_E_Soldier_AR_F","I_E_Soldier_F","I_E_Soldier_TL_F","I_E_Soldier_F",selectRandom["I_E_Soldier_AA_F","I_E_Soldier_AT_F"]];
ZMM_GUER_Truck = ["I_E_Offroad_01_F","I_E_Pickup_rf","I_E_Truck_02_transport_F","I_E_Truck_02_F","I_E_Van_02_transport_F"];
ZMM_GUER_Light = [["I_Pickup_rcws_rf","[_grpVeh,['EAF',1]] call BIS_fnc_initVehicle;"],["I_G_Offroad_01_armed_F","[_grpVeh,['EAF',1]] call BIS_fnc_initVehicle;"],["I_MRAP_03_HMG_F","{ _grpVeh setObjectTextureGlobal [_forEachIndex,_x] } forEach ['\A3\soft_f_beta\mrap_03\data\mrap_03_ext_co.paa','\A3\data_f\vehicles\turret_co.paa'];"],["I_MRAP_03_GMG_F","{ _grpVeh setObjectTextureGlobal [_forEachIndex,_x] } forEach ['\A3\soft_f_beta\mrap_03\data\mrap_03_ext_co.paa','\A3\data_f\vehicles\turret_co.paa'];"]];
ZMM_GUER_Medium = [["I_LT_01_cannon_F","[_grpVeh,['Indep_Olive',1],['showCamonetHull',0.5,'showSLATHull',0.5]] call BIS_fnc_initVehicle;"],["I_LT_01_AT_F","[_grpVeh,['Indep_Olive',1],['showCamonetHull',0.5,'showSLATHull',0.5]] call BIS_fnc_initVehicle;"]];
ZMM_GUER_Heavy = [["I_E_APC_tracked_03_cannon_F","[_grpVeh,false,['showCamonetHull',0.5,'showCamonetTurret',0.3,'showSLATHull',0.5,'showSLATTurret',0.3]] call BIS_fnc_initVehicle;"]];
ZMM_GUER_Air = ["I_E_Heli_light_03_unarmed_F"];
ZMM_GUER_Cas = ["I_E_Heli_light_03_dynamicLoadout_F"];
ZMM_GUER_Boat = ["I_C_Boat_Transport_02_F",["EF_B_CombatBoat_HMG_NATO","[_grpVeh,['Grey',1]] call BIS_fnc_initVehicle;"]];

//********************
//*** ADDON GROUPS ***
//********************

// WEST - CDF (RHS)
_side = WEST;
ZMM_WEST_Man = ["rhsgref_cdf_b_reg_machinegunner","rhsgref_cdf_b_reg_rifleman","rhsgref_cdf_b_reg_grenadier","rhsgref_cdf_b_reg_grenadier_rpg"];
ZMM_WEST_Truck = [configFile >> "CfgGroups" >> "West" >> "rhsgref_faction_cdf_b_ground" >> "rhs_group_cdf_b_gaz66" >> "rhs_group_cdf_b_gaz66_squad", configFile >> "CfgGroups" >> "West" >> "rhsgref_faction_cdf_b_ground" >> "rhs_group_cdf_b_ural" >> "rhs_group_cdf_b_ural_squad"];
ZMM_WEST_Light = ["rhsgref_cdf_b_reg_uaz_ags","rhsgref_cdf_b_reg_uaz_dshkm","rhsgref_cdf_b_reg_uaz_spg9"];
ZMM_WEST_Medium = ["rhsgref_cdf_b_btr70","rhsgref_cdf_b_bmp2k","rhsgref_cdf_b_bmd1k","rhsgref_cdf_b_bmd2k"];
ZMM_WEST_Heavy = ["rhsgref_cdf_b_zsu234","rhsgref_cdf_b_t72bb_tv"];
ZMM_WEST_Air = ["rhsgref_cdf_b_reg_Mi8amt","rhsgref_cdf_b_reg_Mi17Sh"];
ZMM_WEST_Cas = ["rhsgref_cdf_b_Mi35","rhsgref_cdf_b_su25"];
ZMM_WEST_Boat = ["I_C_Boat_Transport_02_F"];

// WEST - US ARMY D (RHS)
_side = WEST;
ZMM_WEST_Man = ["rhsusf_army_ocp_rifleman","rhsusf_army_ocp_machinegunner","rhsusf_army_ocp_grenadier","rhsusf_army_ocp_riflemanat","rhsusf_army_ocp_squadleader"];
ZMM_WEST_Truck = [configFile >> "CfgGroups" >> "CfgGroups" >> "West" >> "rhs_faction_usarmy_d" >> "rhs_group_nato_usarmy_d_RG33" >> "rhs_group_nato_usarmy_d_RG33_m2_squad", configFile >> "CfgGroups" >> "West" >> "rhs_faction_usarmy_d" >> "rhs_group_nato_usarmy_d_RG33" >> "rhs_group_nato_usarmy_d_RG33_squad"];
ZMM_WEST_Light = ["rhsusf_m1025_d_m2","rhsusf_m1025_d_Mk19"];
ZMM_WEST_Medium = ["rhsusf_m113d_usarmy","rhsusf_m113d_usarmy_MK19"];
ZMM_WEST_Heavy = ["RHS_M2A3","RHS_M6","rhsusf_m1a1aimd_usarmy"];
ZMM_WEST_Air = ["RHS_UH60M2_d","RHS_UH60M_d","RHS_MELB_MH6M"];
ZMM_WEST_Cas = ["RHS_MELB_AH6M","RHS_AH64DGrey","RHS_AH1Z"];
ZMM_WEST_Boat = ["I_C_Boat_Transport_02_F"];

// WEST - US ARMY W (RHS)
_side = WEST;
ZMM_WEST_Man = ["rhsusf_army_ucp_rifleman","rhsusf_army_ucp_machinegunner","rhsusf_army_ucp_grenadier","rhsusf_army_ucp_riflemanat","rhsusf_army_ucp_squadleader"];
ZMM_WEST_Truck = [configFile >> "CfgGroups" >> "CfgGroups" >> "West" >> "rhs_faction_usarmy_wd" >> "rhs_group_nato_usarmy_wd_RG33" >> "rhs_group_nato_usarmy_wd_RG33_m2_squad", configFile >> "CfgGroups" >> "West" >> "rhs_faction_usarmy_wd" >> "rhs_group_nato_usarmy_wd_RG33" >> "rhs_group_nato_usarmy_wd_RG33_squad"];
ZMM_WEST_Light = ["rhsusf_m1025_w_m2","rhsusf_m1025_w_Mk19"];
ZMM_WEST_Medium = ["rhsusf_m113_usarmy","rhsusf_m113_usarmy_MK19"];
ZMM_WEST_Heavy = ["RHS_M2A3_wd","RHS_M6_wd","rhsusf_m1a1aimwd_usarmy"];
ZMM_WEST_Air = ["RHS_UH60M2","RHS_UH60M","RHS_MELB_MH6M"];
ZMM_WEST_Cas = ["RHS_MELB_AH6M","RHS_AH64D_wd"];
ZMM_WEST_Boat = ["I_C_Boat_Transport_02_F"];

// WEST - HORIZON (RHS)
_side = WEST;
ZMM_WEST_Man = ["rhsgref_hidf_grenadier","rhsgref_hidf_squadleader","rhsgref_hidf_autorifleman"];
ZMM_WEST_Truck = ["rhsgref_hidf_m998_4dr"];
ZMM_WEST_Light = ["rhsgref_hidf_m1025_m2","rhsgref_hidf_m1025_mk19"];
ZMM_WEST_Medium = ["rhsgref_hidf_m113a3_m2","rhsgref_hidf_m113a3_mk19"];
ZMM_WEST_Heavy = ["RHS_M2A3_wd","RHS_M6_wd","rhsusf_m1a1aimwd_usarmy"];
ZMM_WEST_Air = ["RHS_UH60M2","RHS_UH60M","RHS_MELB_MH6M"];
ZMM_WEST_Cas = ["RHS_MELB_AH6M","RHS_AH64D_wd"];
ZMM_WEST_Boat = ["I_C_Boat_Transport_02_F"];

// EAST - RU MSV (RHS)
_side = EAST;
ZMM_EAST_Man = ["rhs_msv_rifleman","rhs_msv_grenadier","rhs_msv_rifleman","rhs_msv_LAT","rhs_msv_rifleman","rhs_msv_grenadier_rpg","rhs_msv_rifleman","rhs_msv_machinegunner"];
ZMM_EAST_Truck = [configFile >> "CfgGroups" >> "East" >> "rhs_faction_msv" >> "rhs_group_rus_msv_Ural" >> "rhs_group_rus_msv_Ural_squad", configFile >> "CfgGroups" >> "East" >> "rhs_faction_msv" >> "rhs_group_rus_msv_gaz66" >> "rhs_group_rus_msv_gaz66_squad"];
ZMM_EAST_Light = ["rhs_tigr_sts_msv","rhsgref_nat_uaz_dshkm","rhsgref_nat_uaz_ags","rhsgref_nat_uaz_spg9"];
ZMM_EAST_Medium = ["rhs_btr80a_msv","rhs_btr70_msv","rhs_btr80_msv"];
ZMM_EAST_Heavy = ["rhs_bmp1_msv","rhs_bmp2e_msv","rhs_bmp3_msv"];
ZMM_EAST_Air = ["RHS_Mi8mt_vvsc","RHS_Mi8AMT_vvsc"];
ZMM_EAST_Cas = ["RHS_Mi24P_vvsc","RHS_Ka52_vvsc"];
ZMM_EAST_Boat = ["I_C_Boat_Transport_02_F"];

// EAST - RU DESERT (RHS)
_side = EAST;
ZMM_EAST_Man = ["rhs_vdv_mflora_rifleman","rhs_vdv_mflora_at","rhs_vdv_mflora_grenadier","rhs_vdv_mflora_sergeant","rhs_vdv_mflora_machinegunner"];
ZMM_EAST_Truck = [["RHS_Ural_VDV_01","[_grpVeh,['rhs_sand',1]] call BIS_fnc_initVehicle;"]];
ZMM_EAST_Light = [["RHS_Ural_Zu23_VDV_01","[_grpVeh,['rhs_sand',1]] call BIS_fnc_initVehicle;"],["rhs_btr70_vdv","[_grpVeh,['rhs_sand',1]] call BIS_fnc_initVehicle;"]];
ZMM_EAST_Medium = [["rhs_bmd2","[_grpVeh,['Desert',1]] call BIS_fnc_initVehicle;"],["rhs_bmp1k_vdv","[_grpVeh,['rhs_sand',1]] call BIS_fnc_initVehicle;"]];
ZMM_EAST_Heavy = [["rhs_t72bc_tv","[_grpVeh,['rhs_Sand',1]] call BIS_fnc_initVehicle;"], ["rhs_zsu234_aa","[_grpVeh,['rhs_sand',1]] call BIS_fnc_initVehicle;"]];
ZMM_EAST_Air = ["RHS_Mi8mt_vvsc","RHS_Mi8AMT_vvsc"];
ZMM_EAST_Cas = [["RHS_Mi24V_vvs","_grpVeh setPylonLoadout [5,'']; _grpVeh setPylonLoadout [6,''];"]];
ZMM_EAST_Boat = ["I_C_Boat_Transport_02_F"];

// EAST - TAKI (ZEU)
_side = EAST;
ZMM_EAST_Man = ["O_Taki_soldier_TL_F","O_Taki_soldier_R26_F","O_Taki_soldier_R_AK103_F","O_Taki_soldier_R_AK105_F"];
ZMM_EAST_Truck = [configFile >> "CfgGroups" >> "East" >> "Taki_Opfor" >> "Motorized" >> "Taki_MountedWarband"];
ZMM_EAST_Light = ["Taki_Ural_Zu23_F","Taki_UAZ_ags30_F","Taki_UAZ_dshkm_F","Taki_UAZ_spg9_F"];
ZMM_EAST_Medium = ["Taki_bmd1_F","Taki_bmp1_F"];
ZMM_EAST_Heavy = ["Taki_t72_F", "Taki_zsu_F"];
ZMM_EAST_Air = ["Taki_mi8_armed_F"];
ZMM_EAST_Cas = ["Taki_mi8_armed_F"];
ZMM_EAST_Boat = ["I_C_Boat_Transport_02_F"];

// GUER - SAF (RHS)
_side = INDEPENDENT;
ZMM_GUER_Man = ["rhssaf_army_m93_oakleaf_summer_spec_aa","rhssaf_army_m93_oakleaf_summer_spec_at","rhssaf_army_m93_oakleaf_summer_sq_lead","rhssaf_army_m93_oakleaf_summer_ft_lead","rhssaf_army_m93_oakleaf_summer_rifleman_m70","rhssaf_army_m93_oakleaf_summer_mgun_m84","rhssaf_army_m93_oakleaf_summer_gl","rhssaf_army_m93_oakleaf_summer_rifleman_at"];
ZMM_GUER_Truck = [configFile >> "CfgGroups" >> "Indep" >> "rhsgref_faction_chdkz_g" >> "rhs_group_indp_ins_g_ural" >> "rhs_group_chdkz_ural_squad"];
ZMM_GUER_Light = ["rhsgref_nat_uaz_ags","rhsgref_nat_uaz_spg9","rhsgref_nat_uaz_dshkm"];
ZMM_GUER_Medium = ["rhsgref_nat_btr70"];
ZMM_GUER_Heavy = ["rhsgref_ins_g_bmp1k"];
ZMM_GUER_Air = [["RHS_Mi8mt_vvs","[_grpVeh,['Camo1',1]] call BIS_fnc_initVehicle;"]];
ZMM_GUER_Cas = ["rhsgref_ins_g_Mi8amt"];
ZMM_GUER_Boat = ["I_C_Boat_Transport_02_F"];

// GUER - REBELS (RHS)
_side = INDEPENDENT;
ZMM_GUER_Man = ["rhsgref_ins_g_rifleman","rhsgref_ins_g_machinegunner","rhsgref_ins_g_grenadier","rhsgref_ins_g_rifleman_RPG26"];
ZMM_GUER_Truck = [configFile >> "CfgGroups" >> "Indep" >> "rhsgref_faction_chdkz_g" >> "rhs_group_indp_ins_g_ural" >> "rhs_group_chdkz_ural_squad"];
ZMM_GUER_Light = ["rhsgref_ins_g_uaz_ags","rhsgref_ins_g_uaz_dshkm_chdkz","rhsgref_ins_g_uaz_spg9"];
ZMM_GUER_Medium = ["rhsgref_ins_g_btr70"];
ZMM_GUER_Heavy = ["rhsgref_ins_g_bmd1","rhsgref_ins_g_bmp1","rhsgref_ins_g_zsu234"];
ZMM_GUER_Air = [["RHS_Mi8mt_vvs","[_grpVeh,['Camo1',1]] call BIS_fnc_initVehicle;"]];
ZMM_GUER_Cas = [["RHS_Mi8MTV3_vvs","[_grpVeh,['Camo1',1]] call BIS_fnc_initVehicle;"]];
ZMM_GUER_Boat = ["I_C_Boat_Transport_02_F"];


//***************************
//*** GLOBAL MOBILISATION ***
//***************************

// East Germany - Winter
_side = EAST;
ZMM_EAST_Man = ["gm_gc_army_antitank_mpiak74n_rpg7_80_win","gm_gc_army_machinegunner_pk_80_win","gm_gc_army_rifleman_mpiak74n_80_win","gm_gc_army_squadleader_mpiak74n_80_win"];
ZMM_EAST_Truck = [configFile >> "CfgGroups" >> "East" >> "gm_gc_army_win" >> "gm_motorizedinfantry_80" >> "gm_gc_army_motorizedinfantly_squad_ural4320_cargo"];
ZMM_EAST_Light = ["gm_gc_army_brdm2_olw"];
ZMM_EAST_Medium = ["gm_gc_army_bmp1sp2_olw","gm_gc_army_btr60pa_olw"];
ZMM_EAST_Heavy = ["2gm_gc_army_t55a_olw","gm_gc_army_zsu234v1_olw"];
ZMM_EAST_Air = [["gm_gc_airforce_mi2p","[_grpVeh,['gm_gc_un',1]] call BIS_fnc_initVehicle;"]];
ZMM_EAST_Cas = [["gm_gc_airforce_mi2urn","[_grpVeh,['gm_gc_un',1]] call BIS_fnc_initVehicle;"]];
ZMM_EAST_Boat = ["I_C_Boat_Transport_02_F"];

// East Germany - Summer
_side = EAST;
ZMM_EAST_Man = ["gm_gc_army_rifleman_mpiak74n_80_str","gm_gc_army_squadleader_mpiak74n_80_str","gm_gc_army_machinegunner_pk_80_str","gm_gc_army_antitank_mpiak74n_rpg7_80_str","gm_gc_army_squadleader_mpiak74n_80_str"];
ZMM_EAST_Truck = [configFile >> "CfgGroups" >> "East" >> "gm_gc_army" >> "gm_motorizedinfantry_80" >> "gm_gc_army_motorizedinfantly_squad_ural4320_cargo"];
ZMM_EAST_Light = ["gm_gc_army_brdm2"];
ZMM_EAST_Medium = ["gm_gc_army_bmp1sp2","gm_gc_army_btr60pa"];
ZMM_EAST_Heavy = ["2gm_gc_army_t55a","gm_gc_army_zsu234v1"];
ZMM_EAST_Air = ["gm_gc_airforce_mi2p"];
ZMM_EAST_Cas = ["gm_gc_airforce_mi2urn"];
ZMM_EAST_Boat = ["I_C_Boat_Transport_02_F"];

// West Germany - Summer
_side = WEST;
ZMM_WEST_Man = ["gm_ge_army_grenadier_g3a3_80_ols","gm_ge_army_rifleman_g3a3_80_ols","gm_ge_army_squadleader_g3a3_p2a1_80_ols","gm_ge_army_machinegunner_mg3_80_ols"];
ZMM_WEST_Truck = [configFile >> "CfgGroups" >> "West" >> "gm_ge_army" >> "gm_motorizedinfantry_80" >> "gm_ge_army_motorizedInfantry_squad_u1300l"];
ZMM_WEST_Light = ["gm_ge_army_iltis_milan"];
ZMM_WEST_Medium = ["gm_ge_army_fuchsa0_engineer","gm_ge_army_m113a1g_apc"];
ZMM_WEST_Heavy = ["gm_ge_army_Leopard1a3","gm_ge_army_gepard1a1"];
ZMM_WEST_Air = [["gm_ge_army_bo105p1m_vbh_swooper","[_grpVeh,['gm_ge_oli',1]] call BIS_fnc_initVehicle;"]];
ZMM_WEST_Cas = [["gm_ge_army_bo105p_pah1","[_grpVeh,['gm_ge_oli',1]] call BIS_fnc_initVehicle;"]];
ZMM_WEST_Boat = ["I_C_Boat_Transport_02_F"];

// West Germany - Winter
_side = WEST;
ZMM_WEST_Man = ["gm_ge_army_machinegunner_mg3_parka_80_win","gm_ge_army_rifleman_g3a3_parka_80_win","gm_ge_army_squadleader_g3a3_p2a1_parka_80_win","gm_ge_army_grenadier_g3a3_parka_80_win"];
ZMM_WEST_Truck = [configFile >> "CfgGroups" >> "West" >> "gm_ge_army_win" >> "gm_motorizedinfantry_80" >> "gm_ge_army_motorizedInfantry_squad_u1300l"];
ZMM_WEST_Light = ["gm_ge_army_iltis_milan_win"];
ZMM_WEST_Medium = ["gm_ge_army_fuchsa0_engineer_win","gm_ge_army_m113a1g_apc_win"];
ZMM_WEST_Heavy = ["gm_ge_army_Leopard1a1a1_win","gm_ge_army_gepard1a1_win"];
ZMM_WEST_Air = [["gm_ge_army_bo105p1m_vbh_swooper","[_grpVeh,['gm_ge_un',1]] call BIS_fnc_initVehicle;"]];
ZMM_WEST_Cas = [["gm_ge_army_bo105p_pah1","[_grpVeh,['gm_ge_un',1]] call BIS_fnc_initVehicle;"]];
ZMM_WEST_Boat = ["I_C_Boat_Transport_02_F"];

// West Germany - Tropical
_side = WEST;
ZMM_WEST_Man = ["gm_ge_army_grenadier_g3a3_80_ols","gm_ge_army_rifleman_g3a3_80_ols","gm_ge_army_squadleader_g3a3_p2a1_80_ols","gm_ge_army_machinegunner_mg3_80_ols"];
ZMM_WEST_Truck = [["gm_ge_army_u1300l_cargo","[_grpVeh,['gm_ge_trp',1]] call BIS_fnc_initVehicle;"]];
ZMM_WEST_Light = ["gm_ge_army_iltis_milan_trp"];
ZMM_WEST_Medium = ["gm_ge_army_fuchsa0_engineer_trp","gm_ge_army_m113a1g_apc_trp"];
ZMM_WEST_Heavy = ["gm_ge_army_Leopard1a3_trp","gm_ge_army_gepard1a1_trp"];
ZMM_WEST_Air = [["gm_ge_army_bo105p1m_vbh_swooper","[_grpVeh,['gm_ge_oli',1]] call BIS_fnc_initVehicle;"]];
ZMM_WEST_Cas = [["gm_ge_army_bo105p_pah1","[_grpVeh,['gm_ge_oli',1]] call BIS_fnc_initVehicle;"]];
ZMM_WEST_Boat = ["I_C_Boat_Transport_02_F"];

// West Germany - Desert
_side = WEST;
ZMM_WEST_Man = ["gm_ge_army_grenadier_g3a3_80_ols","gm_ge_army_rifleman_g3a3_80_ols","gm_ge_army_squadleader_g3a3_p2a1_80_ols","gm_ge_army_machinegunner_mg3_80_ols"];
ZMM_WEST_Truck = [["gm_ge_army_u1300l_cargo","[_grpVeh,['gm_ge_des',1]] call BIS_fnc_initVehicle;"]];
ZMM_WEST_Light = ["gm_ge_army_iltis_milan_des"];
ZMM_WEST_Medium = ["gm_ge_army_fuchsa0_engineer_des","gm_ge_army_m113a1g_apc_des"];
ZMM_WEST_Heavy = ["gm_ge_army_Leopard1a3_des","gm_ge_army_gepard1a1_des"];
ZMM_WEST_Air = [["gm_ge_army_bo105p1m_vbh_swooper","[_grpVeh,['gm_ge_oli',1]] call BIS_fnc_initVehicle;"]];
ZMM_WEST_Cas = [["gm_ge_army_bo105p_pah1","[_grpVeh,['gm_ge_oli',1]] call BIS_fnc_initVehicle;"]];
ZMM_WEST_Boat = ["I_C_Boat_Transport_02_F"];

// Poland - Winter
_side = EAST;
ZMM_EAST_Man = ["gm_pl_army_rifleman_akm_80_win","gm_pl_army_squadleader_akm_80_win","gm_pl_army_machinegunner_pk_80_win","gm_pl_army_antitank_akm_rpg7_80_win"];
ZMM_EAST_Truck = [configFile >> "CfgGroups" >> "East" >> "gm_pl_army_win" >> "gm_motorizedinfantry_80" >> "gm_pl_army_motorizedinfantly_squad_ural4320_cargo_80"];
ZMM_EAST_Light = ["gm_pl_army_brdm2_olw"];
ZMM_EAST_Medium = ["gm_pl_army_bmp1sp2_olw","gm_pl_army_ot64a_olw"];
ZMM_EAST_Heavy = ["gm_pl_army_zsu234v1_olw","gm_pl_army_pt76b_olw","gm_pl_army_t55_olw"];
ZMM_EAST_Air = [["gm_pl_airforce_mi2p","[_grpVeh,['gm_pl_un',1]] call BIS_fnc_initVehicle;"]];
ZMM_EAST_Cas = [["gm_pl_airforce_mi2urn","[_grpVeh,['gm_pl_un',1]] call BIS_fnc_initVehicle;"]];
ZMM_EAST_Boat = ["I_C_Boat_Transport_02_F"];

// Poland - Summer
_side = EAST;
ZMM_EAST_Man = ["gm_pl_army_rifleman_akm_80_autumn_moro","gm_pl_army_squadleader_akm_80_autumn_moro","gm_pl_army_machinegunner_pk_80_autumn_moro","gm_pl_army_antitank_akm_rpg7_80_autumn_moro"];
ZMM_EAST_Truck = [configFile >> "CfgGroups" >> "East" >> "gm_pl_army" >> "gm_motorizedinfantry_80" >> "gm_pl_army_motorizedinfantly_squad_ural4320_cargo_80"];
ZMM_EAST_Light = ["gm_pl_army_brdm2"];
ZMM_EAST_Medium = ["gm_pl_army_bmp1sp2","gm_pl_army_ot64a"];
ZMM_EAST_Heavy = ["gm_pl_army_zsu234v1","gm_pl_army_pt76b","gm_pl_army_t55"];
ZMM_EAST_Air = ["gm_pl_airforce_mi2p"];
ZMM_EAST_Cas = ["gm_pl_airforce_mi2urn"];
ZMM_EAST_Boat = ["I_C_Boat_Transport_02_F"];

// GMX CDF - 1980
_side = WEST;
ZMM_WEST_Man = ["gmx_cdf_army_antitank_ak74_rpg7_ttsko","gmx_cdf_army_rifleman_ak74_ttsko","gmx_cdf_army_machinegunner_rpk_ttsko","gmx_cdf_army_rifleman_ak74_ttsko","gmx_cdf_army_squadleader_ak74_ttsko","gmx_cdf_army_rifleman_ak74_ttsko","gmx_cdf_army_rifleman_ak74_ttsko"];
ZMM_WEST_Truck = ["gmx_cdf_ural4320_cargo_wdl"];
ZMM_WEST_Light = ["gmx_cdf_uaz469_spg9_wdl","gmx_cdf_uaz469_dshkm_wdl"];
ZMM_WEST_Medium = ["gmx_cdf_btr60pb_wdl","gmx_cdf_bmp1sp2_wdl","gmx_cdf_brdm2_wdl"];
ZMM_WEST_Heavy = ["gmx_cdf_zsu234v1_wdl","gmx_cdf_pt76b_wdl","gmx_cdf_t55_wdl"];
ZMM_WEST_Air = ["gmx_cdf_mi2p_wdl"];
ZMM_WEST_Cas = ["gmx_cdf_mi2urn_wdl"];
ZMM_WEST_Boat = ["I_C_Boat_Transport_02_F"];

// GMX CDF - 2022
_side = WEST;
ZMM_WEST_Man = ["gmx_cdf2022_army_rifleman_trg21_digittsko","gmx_cdf2022_army_machinegunner_pk_digittsko","gmx_cdf2022_army_rifleman_trg21_digittsko","gmx_cdf2022_army_antitank_trg21_pzf3_digittsko","gmx_cdf2022_army_rifleman_trg21_digittsko","gmx_cdf2022_army_squadleader_trg21_digittsko"];
ZMM_WEST_Truck = ["gmx_cdf2022_ural4320_cargo_wdl"];
ZMM_WEST_Light = ["gmx_cdf2022_uaz469_dshkm_wdl","gmx_cdf2022_uaz469_spg9_wdl"];
ZMM_WEST_Medium = ["gm_ge_army_fuchsa0_engineer_trp","gm_ge_army_m113a1g_apc_trp"];
ZMM_WEST_Heavy = ["gm_ge_army_Leopard1a3_trp","gm_ge_army_gepard1a1_trp"];
ZMM_WEST_Air = ["gmx_cdf2022_mi2p_wdl"];
ZMM_WEST_Cas = ["gmx_cdf2022_mi2urn_wdl"];
ZMM_WEST_Boat = ["I_C_Boat_Transport_02_F"];

// GMX ChDkz
_side = EAST;
ZMM_EAST_Man = ["gmx_chdkz_army_rifleman_akm_mix","gmx_chdkz_army_squadleader_akm_win","gmx_chdkz_army_rifleman_akm_mix","gmx_chdkz_army_antitank_akm_rpg7_mix","gmx_chdkz_army_machinegunner_rpk_mix","gmx_chdkz_army_rifleman_akm_mix","gmx_chdkz_army_grenadier_akm_pallad_mix"];
ZMM_EAST_Truck = ["gmx_chdkz_ural4320_cargo_wdr"];
ZMM_EAST_Light = ["gmx_chdkz_uaz469_dshkm_wdr","gmx_chdkz_uaz469_spg9_wdr"];
ZMM_EAST_Medium = ["gmx_chdkz_bmp1sp2_wdr","gmx_chdkz_brdm2_wdr","gmx_chdkz_btr60pb_wdr","gmx_chdkz_ot64a_wdr"];
ZMM_EAST_Heavy = ["gmx_chdkz_zsu234v1_wdr","gmx_chdkz_t55_wdr","gmx_chdkz_t55_wdr"];
ZMM_EAST_Air = ["gmx_chdkz_mi2p_wdl"];
ZMM_EAST_Cas = ["gmx_chdkz_mi2urn_wdl"];
ZMM_EAST_Boat = ["I_C_Boat_Transport_02_F"];

// GMX AAF 1990
_side = INDEPENDENT;
ZMM_GUER_Man = ["I_Soldier_F","I_Soldier_LAT_F","I_Soldier_GL_F","I_Soldier_AR_F"];
ZMM_GUER_Truck = [];
ZMM_GUER_Light = ["gmx_aaf_fuchsa0_engineer_wdl","gmx_aaf_iltis_milan_wdl"];
ZMM_GUER_Medium = ["gmx_aaf_luchsa2_wdl","gmx_aaf_marder1a2_wdl"];
ZMM_GUER_Heavy = ["gmx_aaf_gepard1a1_wdl","gmx_aaf_leopard1a5_wdl","gmx_aaf_leopard1a5_wdl"];
ZMM_GUER_Air = [["I_Heli_light_03_unarmed_F","[_grpVeh,['Indep',1]] call BIS_fnc_initVehicle;"],"I_Heli_Transport_02_F", ["O_Heli_Light_02_unarmed_F","_grpVeh setObjectTextureGlobal [0,'\a3\air_f\Heli_Light_02\Data\heli_light_02_ext_indp_co.paa'];"], ["B_Heli_Light_01_F","_grpVeh setObjectTextureGlobal [0,'A3\Air_F\Heli_Light_01\Data\heli_light_01_ext_indp_co.paa'];"]];
ZMM_GUER_Cas = ["I_Heli_light_03_dynamicLoadout_F","I_Plane_Fighter_03_dynamicLoadout_F",["O_Heli_Light_02_dynamicLoadout_F","_grpVeh setObjectTextureGlobal [0,'\a3\air_f\Heli_Light_02\Data\heli_light_02_ext_indp_co.paa']; _grpVeh setPylonLoadout [2,'PylonRack_12Rnd_missiles'];"]];
ZMM_GUER_Boat = ["I_C_Boat_Transport_02_F"];

// GM Revolutionaries
_side = INDEPENDENT;
ZMM_GUER_Man = ["gm_xx_army_squadleader_m16a1_80_grn","gm_xx_army_rifleman_01_akm_alp","gm_xx_army_machinegunner_rpk_80_oli","gm_xx_army_assault_ak74nk_80_wdl","gm_xx_army_antitank_hk53a2_rpg7_80_oli"];
ZMM_GUER_Truck = [["gmx_chdkz_ural4320_cargo_wdr","[_grpVeh,['gmx_chdkz_wdl',1]] call BIS_fnc_initVehicle;"]];
ZMM_GUER_Light = [[["gmx_chdkz_uaz469_dshkm_wdr","[_grpVeh,['gmx_chdkz_wdl',1]] call BIS_fnc_initVehicle;"]],[["gmx_chdkz_uaz469_spg9_wdr","[_grpVeh,['gmx_chdkz_wdl',1]] call BIS_fnc_initVehicle;"]]];
ZMM_GUER_Medium = [[["gmx_chdkz_btr60pb_wdr","[_grpVeh,['gmx_chdkz_wdl',1]] call BIS_fnc_initVehicle;"]]];
ZMM_GUER_Heavy = [[["gmx_chdkz_bmp1sp2_wdr","[_grpVeh,['gmx_chdkz_wdl',1]] call BIS_fnc_initVehicle;"]],[["gmx_chdkz_t55_wdr","[_grpVeh,['gmx_chdkz_wdl',1]] call BIS_fnc_initVehicle;"]]];
ZMM_GUER_Air = ["gmx_chdkz_mi2p_wdl"];
ZMM_GUER_Cas = ["gmx_chdkz_mi2urn_wdl"];
ZMM_GUER_Boat = ["I_C_Boat_Transport_02_F"];


//*****************
//*** SPEADHEAD ***
//*****************

// Germany (Sturmtroopers)
_side = WEST;
ZMM_WEST_Man = ["SPE_sturmtrooper_SquadLead","SPE_sturmtrooper_mgunner","SPE_sturmtrooper_rifleman","SPE_sturmtrooper_medic","SPE_sturmtrooper_rifleman","SPE_sturmtrooper_stggunner","SPE_sturmtrooper_rifleman","SPE_sturmtrooper_amgunner","SPE_sturmtrooper_LAT_rifleman","SPE_sturmtrooper_ober_grenadier","SPE_sturmtrooper_rifleman"];
ZMM_WEST_Truck = ["SPE_ST_OpelBlitz"];
ZMM_WEST_Light = [["SPE_GER_R200_MG34","[_grpVeh,['Camo1',1]] call BIS_fnc_initVehicle;"],["SPE_SdKfz250_1","[_grpVeh,['Camo1',1]] call BIS_fnc_initVehicle;"]];
ZMM_WEST_Medium = [["SPE_OpelBlitz_Flak38","[_grpVeh,['Camo1',1]] call BIS_fnc_initVehicle;"],["SPE_StuH_42","[_grpVeh,['Camo1',1]] call BIS_fnc_initVehicle;"],["SPE_ST_PzKpfwIII_J","[_grpVeh,['Camo1',1]] call BIS_fnc_initVehicle;"],["SPE_PzKpfwIV_G","[_grpVeh,['Camo1',1]] call BIS_fnc_initVehicle;"]];
ZMM_WEST_Heavy = [["SPE_Jagdpanther_G1","[_grpVeh,['Camo1',1]] call BIS_fnc_initVehicle;"],["SPE_PzKpfwV_G","[_grpVeh,['Camo1',1]] call BIS_fnc_initVehicle;"],["SPE_PzKpfwVI_H1","[_grpVeh,['Camo1',1]] call BIS_fnc_initVehicle;"]];
ZMM_WEST_Cas = ["SPE_FW190F8"];
ZMM_WEST_Boat = ["I_C_Boat_Transport_02_F"];

/// Germany (Wehrmacht)
_side = WEST;
ZMM_WEST_Man = ["SPE_GER_SquadLead","SPE_GER_rifleman","SPE_GER_mgunner","SPE_GER_medic","SPE_GER_rifleman","SPE_GER_amgunner","SPE_GER_rifleman","SPE_GER_LAT_Rifleman","SPE_GER_ober_grenadier","SPE_GER_rifleman"];
ZMM_WEST_Truck = ["SPE_OpelBlitz"];
ZMM_WEST_Light = [["SPE_GER_R200_MG34","[_grpVeh,['Camo1',1]] call BIS_fnc_initVehicle;"],["SPE_SdKfz250_1","[_grpVeh,['Camo1',1]] call BIS_fnc_initVehicle;"]];
ZMM_WEST_Medium = [["SPE_OpelBlitz_Flak38","[_grpVeh,['Camo1',1]] call BIS_fnc_initVehicle;"],["SPE_StuH_42","[_grpVeh,['Camo1',1]] call BIS_fnc_initVehicle;"],["SPE_ST_PzKpfwIII_J","[_grpVeh,['Camo1',1]] call BIS_fnc_initVehicle;"],["SPE_PzKpfwIV_G","[_grpVeh,['Camo1',1]] call BIS_fnc_initVehicle;"]];
ZMM_WEST_Heavy = [["SPE_Jagdpanther_G1","[_grpVeh,['Camo1',1]] call BIS_fnc_initVehicle;"],["SPE_PzKpfwV_G","[_grpVeh,['Camo1',1]] call BIS_fnc_initVehicle;"],["SPE_PzKpfwVI_H1","[_grpVeh,['Camo1',1]] call BIS_fnc_initVehicle;"]];
ZMM_WEST_Cas = ["SPE_FW190F8"];
ZMM_WEST_Boat = ["I_C_Boat_Transport_02_F"];

// US Army
_side = INDEPENDENT;
ZMM_GUER_Man = ["SPE_US_Rangers_SquadLead","SPE_US_Rangers_HMGunner","SPE_US_Rangers_rifleman","SPE_US_Rangers_medic","SPE_US_Rangers_rifleman","SPE_US_Rangers_AHMGunner","SPE_US_Rangers_rifleman","SPE_US_Rangers_grenadier","SPE_US_Rangers_Rifleman_AmmoBearer","SPE_US_Rangers_rifleman"];
ZMM_GUER_Truck = ["SPE_US_M3_Halftrack_Unarmed"];
ZMM_GUER_Light = ["SPE_US_M3_Halftrack"];
ZMM_GUER_Medium = ["SPE_US_M16_Halftrack"];
ZMM_GUER_Heavy = ["SPE_M10","SPE_M4A1_75"];
ZMM_GUER_Air = ["SPEX_C47_Skytrain"];
ZMM_GUER_Cas = ["SPE_P47"];
ZMM_GUER_Boat = ["I_C_Boat_Transport_02_F"];

// French Revolutionaries
_side = INDEPENDENT;
ZMM_GUER_Man = ["SPE_FR_SquadLead","SPE_FR_Rifleman_Carbine","SPE_FR_Autorifleman","SPE_FR_Rifleman","SPE_FR_Assist_SquadLead","SPE_FR_Rifleman_Carbine","SPE_FR_AT_Soldier","SPE_FR_Rifleman","SPE_FR_Grenadier","SPE_FR_Rifleman"];
ZMM_GUER_Truck = ["SPE_FFI_OpelBlitz"];
ZMM_GUER_Light = [["SPE_GER_R200_MG34","[_grpVeh,['Panzergrau',1]] call BIS_fnc_initVehicle;"],["SPE_SdKfz250_1","[_grpVeh,['Panzergrau',1]] call BIS_fnc_initVehicle;"]];
ZMM_GUER_Medium = [["SPE_SdKfz250_1","[_grpVeh,['Panzergrau',1]] call BIS_fnc_initVehicle;"],["SPE_OpelBlitz_Flak38","[_grpVeh,['Panzergrau',1]] call BIS_fnc_initVehicle;"],["SPE_SdKfz250_1","[_grpVeh,['Panzergrau',1]] call BIS_fnc_initVehicle;"]];
ZMM_GUER_Heavy = [["SPE_PzKpfwIII_J","[_grpVeh,['Panzergrau',1]] call BIS_fnc_initVehicle;"]];
ZMM_GUER_Air = [["SPEX_C47_Skytrain","[_grpVeh,['bare',1]] call BIS_fnc_initVehicle;"]];
ZMM_GUER_Cas = ["SPE_P47"];
ZMM_GUER_Boat = ["I_C_Boat_Transport_02_F"];

//**********************
//*** WESTERN SAHARA ***
//**********************

// WEST - ION
_side = WEST;
ZMM_WEST_Man = ["B_ION_TL_lxWS","B_ION_Soldier_lxWS","B_ION_soldier_AR_lxWS","B_ION_Soldier_lxWS","B_ION_Soldier_GL_lxWS","B_ION_Soldier_lxWS","B_ION_shot_lxWS",selectRandom["B_ION_medic_lxWS","B_ION_marksman_lxWS"]];
ZMM_WEST_Truck = ["B_ION_Offroad_lxWS","B_ION_Pickup_rf","B_ION_Truck_02_covered_lxWS"];
ZMM_WEST_Light = ["B_ION_Pickup_mmg_rf","B_ION_Offroad_armed_lxWS"];
ZMM_WEST_Medium = ["B_ION_APC_Wheeled_02_hmg_lxWS"];
ZMM_WEST_Heavy = ["B_ION_APC_Wheeled_01_command_lxWS"];
ZMM_WEST_Air = ["B_ION_Heli_EC_01_RF"];
ZMM_WEST_Cas = ["B_ION_Heli_Light_02_dynamicLoadout_lxWS"];
ZMM_WEST_Boat = ["I_C_Boat_Transport_02_F"];

// WS - SFIA
_side = EAST; 
ZMM_EAST_Man = ["O_SFIA_Soldier_TL_lxWS","O_SFIA_soldier_lxWS","O_SFIA_soldier_at_lxWS","O_SFIA_soldier_lxWS","O_SFIA_Soldier_AR_lxWS","O_SFIA_medic_lxWS",selectRandom["O_SFIA_sharpshooter_lxWS","O_SFIA_medic_lxWS"]]; 
ZMM_EAST_Truck = ["O_SFIA_Truck_02_covered_lxWS","O_SFIA_Truck_02_transport_lxWS","O_SFIA_Offroad_lxWS"];
ZMM_EAST_Light = ["O_SFIA_Offroad_AT_lxWS","O_SFIA_Offroad_armed_lxWS"];
ZMM_EAST_Medium = ["EF_O_Gyra_HMG_SFIA","EF_O_Gyra_Armed_SFIA","O_SFIA_Truck_02_aa_lxWS","O_SFIA_APC_Wheeled_02_hmg_lxWS"];
ZMM_EAST_Heavy = ["O_SFIA_MBT_02_cannon_lxWS","O_SFIA_APC_Tracked_02_30mm_lxWS","O_SFIA_APC_Tracked_02_AA_lxWS"];
ZMM_EAST_Air = ["O_SFIA_Heli_EC_02_RF"];
ZMM_EAST_Cas = ["O_SFIA_Heli_Attack_02_dynamicLoadout_lxWS"];
ZMM_EAST_Boat = ["I_C_Boat_Transport_02_F"];

// WS - TURA
_side = EAST; 
ZMM_EAST_Man = ["O_Tura_enforcer_lxWS","O_Tura_hireling_lxWS","O_Tura_watcher_lxWS","O_Tura_defector_lxWS","O_Tura_deserter_lxWS",selectRandom["O_Tura_scout_lxWS","O_Tura_medic2_lxWS","O_Tura_thug_lxWS"]];
ZMM_EAST_Truck = ["O_Tura_Pickup_01_RF","O_Tura_Offroad_armor_lxWS"];
ZMM_EAST_Light = ["O_Tura_Offroad_armor_AT_lxWS","O_Tura_Offroad_armor_armed_lxWS"];
ZMM_EAST_Medium = ["O_Tura_Truck_02_aa_lxWS","O_SFIA_APC_Wheeled_02_hmg_lxWS"];
ZMM_EAST_Heavy = ["O_SFIA_APC_Wheeled_02_hmg_lxWS"];
ZMM_EAST_Air = ["O_SFIA_Heli_EC_02_RF"];
ZMM_EAST_Cas = ["O_SFIA_Heli_Attack_02_dynamicLoadout_lxWS"];
ZMM_EAST_Boat = ["I_C_Boat_Transport_02_F"];

//****************************
//*** EXPEDITIONARY FORCES ***
//****************************

// WEST - MJTF (Desert)
_side = WEST;
ZMM_WEST_Man = ["EF_B_Marine_R_Des","EF_B_Marine_LAT2_Des","EF_B_Marine_R_Des","EF_B_Marine_TL_Des","EF_B_Marine_R_Des","EF_B_Marine_AR_Des","EF_B_Marine_R_Des",selectRandom["EF_B_Marine_Mark_Des","EF_B_Marine_Medic_Des","EF_B_Marine_Exp_Des","EF_B_Marine_AA_Des","EF_B_Marine_AT_Des"]]; // WEST - MTJF (ARID)
ZMM_WEST_Truck = ["EF_B_Truck_01_covered_MJTF_Des"];
ZMM_WEST_Light = ["EF_B_MRAP_01_FSV_MJTF_Des","EF_B_MRAP_01_gmg_MJTF_Des","EF_B_MRAP_01_hmg_MJTF_Des"];
ZMM_WEST_Medium = ["EF_B_AAV9_MJTF_Des","EF_B_AAV9_50mm_MJTF_Des"];
ZMM_WEST_Heavy = ["EF_B_MBT_01_TUSK_MJTF_Des"];
ZMM_WEST_Air = ["EF_B_Heli_Transport_01_MJTF_Des"];
ZMM_WEST_Cas = ["EF_B_Heli_Attack_01_dynamicLoadout_MJTF_Des"];
ZMM_WEST_Boat = ["I_C_Boat_Transport_02_F","EF_B_CombatBoat_HMG_MJTF_Des"];

// WEST - MJTF (Woodland)
_side = WEST; 
ZMM_WEST_Man = ["EF_B_Marine_R_Wdl","EF_B_Marine_LAT2_Wdl","EF_B_Marine_R_Wdl","EF_B_Marine_TL_Wdl","EF_B_Marine_R_Wdl","EF_B_Marine_AR_Wdl","EF_B_Marine_R_Wdl",selectRandom["EF_B_Marine_Mark_Wdl","EF_B_Marine_Medic_Wdl","EF_B_Marine_Exp_Wdl","EF_B_Marine_AA_Wdl","EF_B_Marine_AT_Wdl"]]; // WEST - MTJF (WOODLAND)
ZMM_WEST_Truck = ["EF_B_Truck_01_covered_MJTF_Wdl"];
ZMM_WEST_Light = ["EF_B_MRAP_01_FSV_MJTF_Wdl","EF_B_MRAP_01_gmg_MJTF_Wdl","EF_B_MRAP_01_hmg_MJTF_Wdl"];
ZMM_WEST_Medium = ["EF_B_AAV9_MJTF_Wdl","EF_B_AAV9_50mm_MJTF_Wdl"];
ZMM_WEST_Heavy = ["EF_B_MBT_01_TUSK_MJTF_Wdl"];
ZMM_WEST_Air = ["EF_B_Heli_Transport_01_MJTF_Wdl"];
ZMM_WEST_Cas = ["EF_B_Heli_Attack_01_dynamicLoadout_MJTF_Wdl"];
ZMM_WEST_Boat = ["I_C_Boat_Transport_02_F","EF_B_CombatBoat_HMG_MJTF_Wdl"];

*/

/*
//
ZQR_WaveDetail = [
	[
		// Wave 1
		[selectRandom ["land","house"], 4],
		[selectRandom ["land","house"], 4]
	],
	[
		// Wave 2
		["road", selectRandom (
			(missionNamespace getVariable [format["ZMM_%1_Light",_side],[]]) + 
			(missionNamespace getVariable [format["ZMM_%1_Truck",_side],[]])
		)],
		,[selectRandom ["land","house"], 4],
		[selectRandom ["land","house"], 4]
	],
	[
		// Wave 3
		["road", selectRandom (
			(missionNamespace getVariable [format["ZMM_%1_Light",_side],[]]) + 
			(missionNamespace getVariable [format["ZMM_%1_Truck",_side],[]])
		)],
		["road", selectRandom (
			(missionNamespace getVariable [format["ZMM_%1_Medium",_side],[]]) + 
			(missionNamespace getVariable [format["ZMM_%1_Truck",_side],[]])
		)],
		[selectRandom ["land","house"], 4],
		[selectRandom ["land","house"], 4]
	],
	[
		// Wave 4
		["road", selectRandom (
			(missionNamespace getVariable [format["ZMM_%1_Light",_side],[]]) + 
			(missionNamespace getVariable [format["ZMM_%1_Truck",_side],[]])
		)],
		["road", selectRandom (
			(missionNamespace getVariable [format["ZMM_%1_Medium",_side],[]]) + 
			(missionNamespace getVariable [format["ZMM_%1_Light",_side],[]])
		)],
		[selectRandom ["land","house"], 4],
		[selectRandom ["land","house"], 4]
	],
	[
		// Wave 5
		["road", selectRandom (
			(missionNamespace getVariable [format["ZMM_%1_Light",_side],[]]) + 
			(missionNamespace getVariable [format["ZMM_%1_Truck",_side],[]])
		)],
		["road", selectRandom (
			(missionNamespace getVariable [format["ZMM_%1_Heavy",_side],[]]) + 
			(missionNamespace getVariable [format["ZMM_%1_Medium",_side],[]])
		)],
		["road", selectRandom (
			(missionNamespace getVariable [format["ZMM_%1_Heavy",_side],[]]) + 
			(missionNamespace getVariable [format["ZMM_%1_Medium",_side],[]])
		)],
		["house", 6],
		["house", 6]
	]
];
*/

// CORE Functions - Don't touch these!
zmm_fnc_misc_logMsg = {
	params [["_lev", "INFO"], ["_msg", ""]];

	if ( missionNamespace getVariable ["ZQR_Debug", false] || !(toUpper _lev isEqualTo "DEBUG") ) then { 
		diag_log text format ["[QRF] [%1] %2", _lev, _msg];
	};
	
	if ( missionNamespace getVariable ["ZQR_Debug", false] || toUpper _lev isEqualTo "ERROR" ) then { 
		format ["[QRF] [%1] %2", _lev, _msg] remoteExec ["SystemChat"]
	} else {
		systemChat format ["[QRF] [%1] %2", _lev, _msg]
	};
};

zmm_fnc_qrf_spawnCrew = {
	// zmm_fnc_qrf_spawnCrew
	params [
		"_veh",
		"_side",
		["_includeCargo", false],
		["_cargoGroupMaxSize", 6],
		["_cargoGroupMaxCount", 2]
	];

	private _difficulty = missionNamespace getVariable [ "f_param_ZMMDiff", missionNamespace getVariable ["ZZM_Diff", 1]];
	private _crewPositions = fullCrew [_veh, "", true];
	private _vehicleCrewSeats = _crewPositions select { (_x # 1) in ["driver", "gunner", "commander", "turret"] };
	private _cargoSeats = _crewPositions select { (_x # 1) isEqualTo "cargo" };
	private _crewCount = count _vehicleCrewSeats;
	private _enemyMen = missionNamespace getVariable [ format ["ZMM_%1_Man", _side], [(["O_Soldier_F","B_Soldier_F","I_Soldier_F"] select (_side call BIS_fnc_sideID))]];
	private _spawnPos = _veh getPos [5, random 360];

	// MAIN VEHICLE CREW
	private _crewUnits = [];

	for "_i" from 0 to (_crewCount - 1) do {
		_crewUnits pushBack ( if (_i < 3) then { _enemyMen # 0 } else { selectRandom _enemyMen } );
	};

	private _crewGrp = [ _spawnPos, _side, _crewUnits ] call BIS_fnc_spawnGroup;

	_crewGrp addVehicle _veh;

	{ _x moveInAny _veh } forEach units _crewGrp;

	if !(isNull driver _veh) then { (driver _veh) assignAsDriver _veh };
	if !(isNull commander _veh) then { (commander _veh) assignAsCommander _veh };
	if !(isNull gunner _veh) then { (gunner _veh) assignAsGunner _veh };

	_crewGrp deleteGroupWhenEmpty true;
	
	// CARGO GROUPS
	private _cargoGroups = [];

	if (_includeCargo && {count _cargoSeats > 0}) then {
		private _cargoRemaining = count _cargoSeats;
		private _groupsRemaining = round (_cargoGroupMaxCount * _difficulty) max 1;
		private _groupSizeMax = round (_cargoGroupMaxSize * _difficulty) max 4;

		while {
			_cargoRemaining > 0 &&
			_groupsRemaining > 0
		} do {
			// Determine how many units this group will contain
			private _groupSize = _cargoRemaining min _groupSizeMax;
			private _cargoUnits = [];

			for "_i" from 1 to _groupSize do {
				_cargoUnits pushBack (selectRandom _enemyMen);
			};

			// Create cargo group
			private _cargoGrp = [_spawnPos, _side, _cargoUnits] call BIS_fnc_spawnGroup;

			// Put the group into the vehicle
			_cargoGrp addVehicle _veh;
			{ _x moveInCargo _veh } forEach units _cargoGrp;

			// Delete group when all its units are gone
			_cargoGrp deleteGroupWhenEmpty true;

			// Store the group
			_cargoGroups pushBack _cargoGrp;

			// Update remaining capacity
			_cargoRemaining = _cargoRemaining - _groupSize;
			_groupsRemaining = _groupsRemaining - 1;

			// Add cargo units to Zeus
			{
				_x addCuratorEditableObjects [units _cargoGrp];
			} forEach allCurators;
		};
	};

	[_veh, [1,0.8,0.2]] remoteExec ["setVehicleTIPars"];
	{ _x addCuratorEditableObjects [[_veh] + (units _crewGrp)] } forEach allCurators;

	["DEBUG", format["spawnCrew - %1 - %2 cargo groups (%3)", typeOf _veh, count _cargoGroups, _side]] call zmm_fnc_misc_logMsg;

	[_crewGrp, _cargoGroups]
};

zmm_fnc_qrf_spawnGroup = {
	// [0, getPos player, [player getPos [3000, random 360]], EAST, 8] call zmm_fnc_qrf_spawnGroup;
	// [0, getPos (selectRandom (allPlayers select { alive _x })), [((selectRandom (allPlayers select { alive _x })) getPos [4000, random 360])], EAST, selectRandom ZMM_GUER_CasP] call zmm_fnc_qrf_spawnGroup;
	// zmm_fnc_qrf_spawnGroup
	params [
		["_zoneID", 0],				// The instance this group belongs to
		["_targetPos", []],			// Target Destination to stop at
		["_spawnArray", []],		// Array of String/Object/Marker Starting Positions
		["_side", WEST],			// Side of spawned vehicle
		["_startClass", ""],		// Classname, Config, Number or Array [classname,code]
		["_spawnDistCheck", 500],	// Don't spawn this close to players
		["_tries", 0],				// If too close to players, then try up to 5 times
		["_UPSMkr",""]				// ZMM Compatability - If this exists will call UPS to allow patrol instead of travel
	];

	if (_startClass isEqualTo "") exitWith { ["WARNING", format["spawnGroup - Empty Unit Passed: %1 (%2)", _startClass, _side]] call zmm_fnc_misc_logMsg };
	if (_tries > 5 || count _spawnArray == 0 || count _targetPos == 0) exitWith {
		["WARNING", format["spawnGroup - Exiting: %1 %2 %3", _tries, _spawnArray, _targetPos]] call zmm_fnc_misc_logMsg
	};

	["DEBUG", format["Zone %1 - qrf_spawnGroup - Creating - %2 [%3] Attempt:%4", _zoneID, _startClass, _side, _tries]] call zmm_fnc_misc_logMsg;

	private _unitClass = _startClass;
	private _mainGrp = grpNull;
	private _suppGrps = [];
	private _grpVeh = objNull;
	private _vehType = "";
	private _customInit = "";

	// Fix any positions are not in array format
	{
		switch (typeName _x) do {
			case "STRING": { _spawnArray set [_forEachIndex, getMarkerPos _x] };
			case "OBJECT": { _spawnArray set [_forEachIndex, getPos _x] };
		};
	} forEach _spawnArray;

	// TODO: Handle Single spawnArray
	private _startingPos = selectRandom _spawnArray;
	_startingPos set [2,0];
	private _enemyMen = missionNamespace getVariable [format["ZMM_%1_Man", _side], [(["O_Soldier_F","B_Soldier_F","I_Soldier_F"] select (_side call BIS_fnc_sideID))]];

	// Don't spawn object if too close to any players.
	if ( isMultiplayer && {allPlayers findIf { alive _x && _x distance2D _startingPos < _spawnDistCheck } > -1} ) exitWith {
		sleep 30;
		[_zoneID, _targetPos, _spawnArray, _side, _startClass, _spawnDistCheck, _tries + 1, _UPSMkr] call zmm_fnc_qrf_spawnGroup;
	};

	private _id = missionNamespace getVariable [format["ZQR_%1_Wave", _zoneID], 0];
	private _gid = "ERROR";

	if (_UPSMkr isEqualTo "") then { 
		private _countQRF = (missionNamespace getVariable [format["ZQR_%1_Count", _zoneID], 0]) + 1;	
		missionNamespace setVariable [format["ZQR_%1_Count", _zoneID], _countQRF];
		_gid = format["QRF%1_W%2_G%3", if (_zoneID > 1) then { format["_Z%1",_zoneID] } else { "" }, _id, _countQRF] 
	} else { 
		private _countZGR = (missionNamespace getVariable [format["ZGR_%1_Count", _zoneID], 0]) + 1;	
		missionNamespace setVariable [format["ZGR_%1_Count", _zoneID], _countZGR];
		_gid = format["Z%1_%2_%3", _zoneID, _id, _countZGR] 
	};

	// If _unitClass is array, extract the custom init.
	// if (_unitClass isEqualType []) then { _unitClass params ["_unitClass","_customInit"] }; // Does this overwrite class correctly??
	if (_unitClass isEqualType []) then { _customInit = _unitClass#1; _unitClass = _unitClass#0 };

	// If _unitClass is a number, fill it with random units.
	if (_unitClass isEqualType 1) then {
		_vehType = "Man";
		private _enemyTeam = [];
		for "_i" from 0 to (_unitClass - 1) do {  _enemyTeam set [_i, selectRandom _enemyMen] };
		_unitClass = _enemyTeam;
	};

	private _isArmed = false;
		
	//["DEBUG", format["%1 - qrf_spawnGroup - Spawning - %2 [%3] at %4", _gid, _unitClass, _side, _startingPos]] call zmm_fnc_misc_logMsg;

	if (_unitClass isEqualType "") then {
		_vehType = toLower getText (configFile >> "CfgVehicles" >> _unitClass >> "vehicleClass");
		
		if ("Air" in ([(configFile >> "CfgVehicles" >> _unitClass), true] call BIS_fnc_returnParents)) then { _vehType = "air"; _startingPos set [2, 800]; };
		if ("Ship" in ([(configFile >> "CfgVehicles" >> _unitClass), true] call BIS_fnc_returnParents)) then { _vehType = "ship"; };
		
		_grpVeh = createVehicle [_unitClass, _startingPos, [], 0, if (_vehType == "air") then {"FLY"} else {"NONE"}];
		private _dir = _grpVeh getDir _targetPos;
		_grpVeh setDir _dir;
		
		_isArmed = [_grpVeh] call zmm_fnc_misc_isArmed;
		private _fillVeh = if (_vehType in ["ship","air"] || !_isArmed || ( _UPSMkr isEqualTo "" && random 1 > 0.6)) then { true } else { false };
						
		if (_vehType == "air") then {
			//_grpVeh setVelocity ((vectorNormalized (_targetPos vectorDiff _startingPos)) vectorMultiply 100);
			_grpVeh setVelocity [100 * (sin _dir), 100 * (cos _dir), 0];
			if (_isArmed && (count (fullCrew [_grpVeh, "cargo", true]) <= 4)) then { _fillVeh = false };
		};
		
		([_grpVeh, _side, _fillVeh] call zmm_fnc_qrf_spawnCrew) params ["_crewGrp","_cargoGrps"];
		_mainGrp = _crewGrp;
		
		["DEBUG", format["%1 - spawnGroup %2%3%4", _gid, _unitClass, if (_fillVeh) then { " with inf" } else {""}, _startingPos]] call zmm_fnc_misc_logMsg;
		// Leave group as main if its unarmed, otherwise split them into a infantry group
		if _fillVeh then {
			{ 
				_x setGroupIdGlobal [format["%1_INF%2", _gid, _forEachIndex + 1]];
				_x addVehicle _grpVeh;
				_wp = _x addWaypoint [_targetPos, 50];
				_wp setWaypointType "GUARD";
			} forEach _cargoGrps;
		
			{ [_x#0] joinSilent (_cargoGrps#0) } forEach (if (count (fullCrew [_grpVeh, "turret"]) <= 4) then { [] } else { fullCrew [_grpVeh, "turret"] });
			_suppGrps = _cargoGrps;
		};
	} else {
		["DEBUG", format["%1 - spawnGroup %2", _gid, _unitClass]] call zmm_fnc_misc_logMsg;
		_mainGrp = [_startingPos, _side, _unitClass] call BIS_fnc_spawnGroup;
		_mainGrp deleteGroupWhenEmpty true;
		{ _x addCuratorEditableObjects [units _mainGrp] } forEach allCurators;
			
		_vehArray = (units _mainGrp apply { assignedVehicle _x }) - [objNull];
		
		if (count (_vehArray arrayIntersect _vehArray) > 0) then {
			_grpVeh = (_vehArray arrayIntersect _vehArray)#0;
			_vehType = "car";
			_isArmed = [_grpVeh] call zmm_fnc_misc_isArmed;
			uiSleep 0.5;
			{ _x moveInAny _grpVeh; if (vehicle _x == _x) then { deleteVehicle _x } } forEach (units _mainGrp select { vehicle _x == _x });
			{ _x addCuratorEditableObjects [[_grpVeh]] } forEach allCurators;
		};
	};

	_mainGrp setGroupIdGlobal [_gid];

	if (!isNull _grpVeh && (_vehType == "air" || (random 1 > 0.2 && _isArmed))) then { _grpVeh setVehicleLock "LOCKEDPLAYER" };

	// Run custom init for vehicle (set camos etc).
	if !(isNil "_customInit") then { 
		if !(_customInit isEqualTo "") then { call compile _customInit; };
	};

	// *** UPS Marker was passed, so don't set any further waypoints. ***
	if (_UPSMkr != "") exitWith { ([leader _mainGrp, _UPSMkr] + (if (_vehType == "man") then { ["RANDOM", "SHOWMARKER"] } else { ["SHOWMARKER"] })) spawn zmm_fnc_aiUPS };

	// SET GROUP WAYPOINTS
	switch (toLower _vehType) do {
		// INFANTRY ONLY
		case "man": {
			_wp = _mainGrp addWaypoint [_startingPos, 0];
			_wp setWaypointType "MOVE";
			_largestGrps = [allGroups select { isPlayer leader _x }, [], { count units _x }, "DESCEND"] call BIS_fnc_sortBy;
			[_mainGrp, _largestGrps#0, 10, 25] spawn BIS_fnc_stalk;
		};
		
		// BOAT VEHICLES
		case "ship": {
			// Armed with no cargo, nothing to dismount
			if (_isArmed && count _suppGrps == 0) exitWith {
				_wp = _mainGrp addWaypoint [_startingPos, 300];
				_wp setWaypointType "SAD";
				_mainGrp setCombatMode "RED";
				_wp = _mainGrp addWaypoint [_startingPos, 300];
				_wp setWaypointType "GUARD";
			};
			
			// Find shoreline from sea spawn toward target
			private _beachPos = _targetPos;
			private _dir = _startingPos getDir _targetPos;

			// Search along the route
			for "_i" from 0 to (_startingPos distance2D _targetPos) step 50 do {
				private _checkPos = _startingPos getPos [_i, _dir];
				if !(surfaceIsWater _checkPos) exitWith { _beachPos = _checkPos getPos [-25, _dir] };
			};
			
			_wp = _mainGrp addWaypoint [_beachPos, 0];
			_wp setWaypointType "MOVE";
			_wp setWaypointSpeed "FULL";
			_wp setWaypointCompletionRadius 50;
			_wp setWaypointStatements ["true", "
				if (vehicle this == this|| !local this) exitWith {};
				(vehicle this) spawn {
					private _counter = 0;
					waitUntil { 
						sleep 1;
						_counter = _counter + 1;
						if (_counter >= 30) then {
							{
								if (alive _x) then { moveOut _x; unassignVehicle _x; [_x] orderGetIn false; _x allowFleeing 0; };
							} forEach (if ([_this] call zmm_fnc_misc_isArmed) then { (fullCrew [_this, 'cargo']) apply { _x#0 } } else { units _this });
						}; 
						count (fullCrew [_this, 'cargo']) == 0
					};
				};
			"];
						
			// If is armed with cargo just unload the cargo, otherwise everyone gets out.
			_wp = _mainGrp addWaypoint [_beachPos, 0];
			_wp setWaypointType (if _isArmed then { "TR UNLOAD" } else { "GETOUT" });
			_wp setWaypointCompletionRadius 50;
			
			if _isArmed then {
				_wp setWaypointStatements ["count (fullCrew [vehicle this, 'cargo']) == 0", format["
					if !(local this) exitWith{};
					if (random 1 < 0.4) then { [vehicle this, 'SmokeLauncher'] spawn BIS_fnc_fire; };
				", _startingPos]];
		
				_wp = _mainGrp addWaypoint [selectRandom _spawnArray, 50];
				_wp setWaypointSpeed "NORMAL";
				_wp setWaypointType "MOVE";
			};
			
			_wp = _mainGrp addWaypoint [selectRandom _spawnArray, 50];
			_wp setWaypointType "MOVE";
			
			_wp = _mainGrp addWaypoint [selectRandom _spawnArray, 300];
			_wp setWaypointType "GUARD";
			
			if (count _suppGrps > 0) then {
				 {
					_wp = _x addWaypoint [_beachPos, 0];
					_wp setWaypointType "GETOUT";
					_wp setWaypointCompletionRadius 50;
						
					_wp = _x addWaypoint [_targetPos, 300];
					_wp setWaypointType "SAD";
					
					_wp = _x addWaypoint [_targetPos, 50];
					_wp setWaypointType "GUARD";
				} forEach _suppGrps;
			};
		};
		
		// AIR VEHICLES
		case "air": {
			private _hasInf = count _suppGrps > 0;
			// Armed with no cargo, nothing to dismount
			if (_isArmed && !_hasInf) exitWith {
				// Blackfish specific logic (CCW Loiter Path)
				if (typeOf _grpVeh isEqualTo "B_T_VTOL_01_armed_F") then {
					_grpVeh flyInHeight 250;
					_wp = _mainGrp addWaypoint [_targetPos, 200];
					_wp setWaypointType "LOITER";
					_wp setWaypointLoiterType "CIRCLE_L";
					_wp setWaypointLoiterRadius 600;
				} else {
					_wp = _mainGrp addWaypoint [_targetPos, 200];
					_wp setWaypointType "SAD";
					_wp setWaypointCompletionRadius 500;
					_wp setWaypointBehaviour "AWARE";
					_wp = _mainGrp addWaypoint [_targetPos getPos [400, random 360], 200];
					_wp setWaypointType "LOITER";
					_wp setWaypointCompletionRadius 1000;
				};
			};
			
			private _infPos = _targetPos;
			if _isArmed then {
				// Far unload WP for transport
				_infPos = _targetPos getPos [600, random 360];
				_wp = _mainGrp addWaypoint [_infPos, 50];
				_wp setWaypointType "TR UNLOAD";
				_wp setWaypointCompletionRadius 100;
			
				// Add tracking code for last WP completion
				_wp setWaypointStatements ["true", "
					if (vehicle this == this || !local this) exitWith {};
					(vehicle this) spawn {
						private _timeOut = time + 600;
						private _mainGrp = group effectiveCommander _this;
						_mainGrp setBehaviour 'AWARE';
						waitUntil {
							uiSleep 15;
							{ if (_mainGrp knowsAbout _x < 4) then { _mainGrp reveal [_x, 4] } } forEach (allPlayers select { _x distance2D leader _mainGrp < 2000 });
							time > _timeOut || (count units _mainGrp == 0 || !(alive vehicle _this));
						};
					};
				"];
				
				_wp = _mainGrp addWaypoint [_targetPos, 0];
				_wp setWaypointType "SAD";
				_wp setWaypointCompletionRadius 500;
				_wp setWaypointBehaviour "AWARE";
				_wp = _mainGrp addWaypoint [_targetPos getPos [400, random 360], 0];
				_wp setWaypointType "LOITER";
				_wp setWaypointCompletionRadius 800;
			} else {
				// Close unload WP
				_infPos = _targetPos getPos [400, random 360];
				_wp = _mainGrp addWaypoint [_infPos, 50];
				_wp setWaypointType "TR UNLOAD";
				_wp setWaypointCompletionRadius 100;
				//_wp setWaypointStatements ["((count fullCrew [vehicle this, 'cargo']) + (count fullCrew [vehicle this, 'turret'])) == 0", ""];
				
				private _farPos = _targetPos getPos [3000, random 360];
				_wp = _mainGrp addWaypoint [_farPos, 200];
				_wp setWaypointType "MOVE";
				_wp setWaypointSpeed "FULL";
				
				_wp = _mainGrp addWaypoint [_farPos, 50];
				_wp setWaypointType "MOVE";
				_wp setWaypointStatements ["true", "private _mainGrp = group this; private _veh = vehicle this; { deleteVehicle _x } forEach (crew _veh); deleteVehicle _veh; deleteGroup _mainGrp;"];
			};
			
			// Infantry WPs 
			if _hasInf then {
				_mainGrp setBehaviour "CARELESS";
				{
					_wp = _x addWaypoint [_infPos, 0];
					_wp setWaypointType "GETOUT";
					_wp setWaypointCompletionRadius 200;
						
					_wp = _x addWaypoint [_targetPos, 300];
					_wp setWaypointType "SAD";
					
					_wp = _x addWaypoint [_targetPos, 50];
					_wp setWaypointType "GUARD";
				} forEach _suppGrps;
			};
		};
		
		// ANY OTHER VEHICLE TYPES
		default {
			private _hasInf = count _suppGrps > 0;
			
			_wp = _mainGrp addWaypoint [_startingPos, 0];
			_wp setWaypointType "MOVE";
			
			// Armed with no cargo, nothing to dismount
			if (_isArmed && !_hasInf) exitWith {				
				if (random 1 > 0.3) then {
					_wp = _mainGrp addWaypoint [_targetPos, 100];
					_wp setWaypointType "SAD";
				};

				_wp = _mainGrp addWaypoint [_targetPos, 250];
				_wp setWaypointType "GUARD";
			};
			
			_wp = _mainGrp addWaypoint [_startingPos, 0];
			_wp setWaypointType "MOVE";
			_wp setWaypointSpeed selectRandom ["FULL","NORMAL","FULL"];
			
			private _radius = (if _hasInf then { 300 } else { if _isArmed then { 100 } else { 200 } }) + random 200;
			
			// If is armed with cargo just unload the cargo, otherwise everyone gets out.
			_wp = _mainGrp addWaypoint [_targetPos, 0];
			_wp setWaypointType (if _isArmed then { "TR UNLOAD" } else { "GETOUT" });
			_wp setWaypointCompletionRadius _radius;
			_wp setWaypointStatements ["count (fullCrew [vehicle this, 'cargo']) == 0", "if !(local this) exitWith{}; if (random 1 > 0.5) then { [vehicle this, 'SmokeLauncher'] spawn BIS_fnc_fire };"];

			_wp = _mainGrp addWaypoint [_targetPos, 200];
			_wp setWaypointType 'SAD';
			
			_wp = _mainGrp addWaypoint [_targetPos, 50];
			_wp setWaypointType "GUARD";
			
			if !(_isArmed) then { 
				_grpVeh setVehicleLock 'UNLOCKED' 
			};
			
			if _hasInf then {
				{
					_wp = _x addWaypoint [_targetPos, 0];
					_wp setWaypointType "GETOUT";
					_wp setWaypointCompletionRadius _radius;
					
					_wp = _x addWaypoint [_targetPos, 300];
					_wp setWaypointType 'SAD';
					
					_wp = _x addWaypoint [_targetPos, 50];
					_wp setWaypointType 'GUARD';
				} forEach _suppGrps;
			};
		};
	};
	
	true
};

zmm_fnc_qrf_spawnPara = {
	// [] call zmm_fnc_qrf_spawnPara;
	// zmm_fnc_qrf_spawnPara from QRF
	params [
		["_zoneID", 0],
		["_targetPos", (getPos selectRandom (allPlayers select { alive _x }))],
		["_spawnArray", []],
		["_side", CIVILIAN],
		["_veh", ""]
	];
	
	["DEBUG", format["Zone %1 - qrf_spawnPara - Creating - %2 [%3]", _zoneID, _veh, _side]] call zmm_fnc_misc_logMsg;

	if (_side isEqualTo CIVILIAN) then {
		if !(isNil "zmm_fnc_misc_findEnemySide") then { _side = [_targetPos] call zmm_fnc_misc_findEnemySide } else { _side = EAST };
	};
	if (_veh isEqualTo "") then { 
		_vehArray = missionNamespace getVariable [format["ZMM_%1_Air",_side],[]];
		
		_veh = if (count _vehArray > 0) then {
			selectRandom _vehArray;
		} else {
			["O_Heli_Light_02_unarmed_F","B_Heli_Transport_01_F","I_Heli_light_03_unarmed_F"] select (_side call BIS_fnc_sideID);
		};
	};

	if (_spawnArray isEqualTo []) then { _spawnArray = [_targetPos getPos [3000, random 360]] };

	private _enemyMen = missionNamespace getVariable [format["ZMM_%1_Man",_side], [(["O_Soldier_F","B_Soldier_F","I_Soldier_F"] select (_side call BIS_fnc_sideID))]];

	private _id = missionNamespace getVariable [format["ZQR_%1_Wave", _zoneID], 0];
	private _num = (missionNamespace getVariable [format["ZQR_%1_Count", _zoneID], 0]) + 1;	
	missionNamespace setVariable [format["ZQR_%1_Count", _zoneID], _num];

	private _gid = format["W%1_G%2", _id, _num];
	if (_zoneID > 0) then { _gid = format["Z%1_%2", _zoneID, _gid] };

	private _groupMax = 99; // Maximum para groups
	private _groupSize = 8; // Units number per para group
	private _startPos = selectRandom _spawnArray;
	private _flyHeight = 100 + (selectRandom [0,100]);

	// Split out init from class.
	private _customInit = "";
	if (_veh isEqualType []) then { _customInit = _veh#1; _veh = _veh#0 };

	["DEBUG", format["%1 - spawnPara %2", _gid, _veh]] call zmm_fnc_misc_logMsg;

	_startPos set [2, _flyHeight];
	private _grpVeh = createVehicle [_veh, _startPos, [], 0, "FLY"];
	private _dirTo = _startPos getDir _targetPos;
	private _dirFrom = _dirTo + 180;
	private _isArmed = [_grpVeh] call zmm_fnc_misc_isArmed;
	_grpVeh setDir _dirTo;
	_grpVeh setVehicleLock "LOCKEDPLAYER";

	// Find the number of seats we can hold
	private _cargoMax = count (fullCrew [_grpVeh, "cargo", true]);

	// Run the custom init 
	if !(isNil "_customInit") then { if !(_customInit isEqualTo "") then { call compile _customInit; } };

	([_grpVeh, _side, true] call zmm_fnc_qrf_spawnCrew) params ["_grpPilot", ["_grpCargo",[]]];

	//["DEBUG", format["%1 - spawnPara %2 - GP:%3 GC:%4", _gid, _veh, count units _grpPilot, count _grpCargo]] call zmm_fnc_misc_logMsg;

	private _doDelete = false;
	if (count _grpCargo == 0 && !_isArmed) then {
		// No cargo groups: split pilot group into vehicle crew and infantry cargo
		private _cargoUnits = (units _grpPilot) select { _x != commander _grpVeh && _x != driver _grpVeh && _x != gunner _grpVeh };

		// Need enough infantry to make a cargo group
		if (count _cargoUnits >= 4) then {
			private _cargoGrp = createGroup [_side, true];
			{ [_x] joinSilent _cargoGrp } forEach _cargoUnits;
			_grpCargo pushBack _cargoGrp;
		} else {
			_doDelete = true
		};
	} else {
		if (count _grpCargo > 1) then {
			private _validCargo = [];
			// Remove undersized cargo groups
			{
				if (count units _x < 4) then {
					{ deleteVehicle _x } forEach units _x;
					deleteGroup _x;
				} else {
					_validCargo pushBack _x;
				};

			} forEach _grpCargo;
			_grpCargo = _validCargo;
		};
	};

	if (_doDelete) exitWith {
		["WARNING", format["%1 - spawnPara %2 DELETED - Does not have enough cargo", _gid, _veh]] call zmm_fnc_misc_logMsg;
		{ deleteVehicle _x } forEach (crew _grpVeh);
		deleteVehicle _grpVeh;
		deleteGroup _grpPilot;
		false
	};

	{
		_x setGroupIdGlobal [format["QRF_%1_PARA%2", _gid, _forEachIndex]];
		private _wp = _x addWaypoint [_targetPos, 0];
		_wp setWaypointType 'SAD';
		_wp = _x addWaypoint [_targetPos, 0];
		_wp setWaypointType 'GUARD';
	} forEach _grpCargo;

	// Set pilot wayPoints
	_wp = _grpPilot addWaypoint [_startPos, 0];
	_wp setWaypointType "MOVE";
	_wp setWaypointSpeed "FULL";
	_wp setWaypointBehaviour "CARELESS";
	_wp setWaypointStatements ["true","(vehicle this) setCollisionLight true;"];

	// Set Pilots wayPoints
	//_grpVeh flyInHeight _flyHeight;
	private  _dropStart = _targetPos getPos [_cargoMax * 30, _dirFrom];
	//private _tmp = createMarkerLocal ["dropStart", _dropStart];
	//_tmp setMarkerTypeLocal "mil_dot";
	//_tmp setMarkerTextLocal "Drop Start";

	_wp = _grpPilot addWaypoint [_dropStart, 0];
	_wp setWaypointType "MOVE";
	_wp setWaypointCompletionRadius 25;
	_wp setWaypointSpeed "FULL";
	_wp setWaypointBehaviour "CARELESS";
	_wp setWaypointStatements ["true","
		if (!local this) exitWith {};
		(vehicle this) spawn {
			{
				unassignVehicle _x;
				[_x] orderGetIn false;
				[_x] allowGetIn false;
				moveOut _x;
				sleep 0.5;
				private _pc = createVehicle ['Steerable_Parachute_F', (getPosATL _x), [], 0, 'NONE'];
				_pc setPosATL (getPosatl _x);
				private _vel = velocity _pc;
				private _dir = random 360;
				_pc setVelocity [(_vel#0) + (sin _dir * 10),  (_vel#1) + (cos _dir * 10), (_vel#2)];
				_x moveinDriver _pc;
			} forEach ((crew _this) - (units group driver _this));
		};
	"];

	if (_isArmed && random 1 > 0.65) then {
		_grpPilot setGroupIdGlobal [format["QRF_%1_CREW", _gid]];
		_wp = _grpPilot addWaypoint [_targetPos, 0];
		_wp setWaypointType "SAD";
		_wp setWaypointCompletionRadius 300;
		_wp setWaypointBehaviour "AWARE";
		_wp = _grpPilot addWaypoint [_targetPos, 1];
		_wp setWaypointType "LOITER";
		_wp setWaypointCompletionRadius 500;
	} else {
		private _dropDelete = _targetPos getPos [3000, _dirTo];
		_wp = _grpPilot addWaypoint [_dropDelete, 0];
		_wp setWaypointType "MOVE";
		_wp setWaypointCompletionRadius 200;
		_wp setWaypointSpeed "FULL";
		_wp setWaypointBehaviour "CARELESS";
		_wp setWaypointStatements ["true","private _mainGrp = group this; private _veh = vehicle this; { deleteVehicle _x } forEach (crew _veh); deleteVehicle _veh; deleteGroup _mainGrp;"];
	};

	true
};

zmm_fnc_misc_isArmed = { 
	// zmm_fnc_misc_isArmed 
	params ["_veh"];

	if (isNil "_veh" || {isNull _veh}) exitWith { false };

	private _weapCount = 0;

	{
		_weapCount = _weapCount + count ((_veh weaponsTurret _x) select { 
			!(
				"dispenser" in toLower _x ||
				"fcs" in toLower _x ||
				"flare" in toLower _x ||
				"horn" in toLower _x ||
				"laser" in toLower _x ||
				"safe" in toLower _x ||
				"smoke" in toLower _x
			)
		})
	} forEach [[-1]] + allTurrets _veh;

	_weapCount > 0
};

zmm_fnc_misc_unitGlossary = {
    // [] call zmm_fnc_misc_unitGlossary; // Displays configured units for WEST, EAST and INDEPENDENT.
    if (!hasInterface) exitWith {};

    private _sides = [
        [WEST, "#4080FF", "\A3\ui_f\data\map\markers\nato\b_inf.paa"],
        [EAST, "#FF4040", "\A3\ui_f\data\map\markers\nato\o_inf.paa"],
        [INDEPENDENT, "#80FF00", "\A3\ui_f\data\map\markers\nato\n_inf.paa"]
    ];

    private _categories = [
        [
            "Ground Vehicles",
            ["Truck", "Light", "Medium", "Heavy"],
            "\A3\ui_f\data\map\markers\nato\b_armor.paa"
        ],
        [
            "Aircraft",
            ["Air", "CasP", "CasH"],
            "\A3\ui_f\data\map\markers\nato\b_air.paa"
        ],
        [
            "Combat Support",
            ["Cas", "Static"],
            "\A3\ui_f\data\map\markers\nato\b_art.paa"
        ]
    ];

    // Escape display names before inserting them into diary HTML.
    private _fnc_escapeHTML = {
        params ["_text"];

        private _result = "";

        {
            _result = _result + (
                switch (_x) do {
                    case 38:  {"&amp;"};
                    case 60:  {"&lt;"};
                    case 62:  {"&gt;"};
                    case 34:  {"&quot;"};
                    case 39:  {"&#39;"};
                    default   {toString [_x]};
                }
            );
        } forEach toArray _text;

        _result
    };

    // Retrieve display names and icons from ZMM configurations.
    private _fnc_getUnits = {
        params ["_sideKey", "_configNames"];

        private _units = [];

        {
            private _varName = format ["ZMM_%1_%2", _sideKey, _x];
            private _config = missionNamespace getVariable [_varName, []];

            {
                private _class = if (_x isEqualType []) then {
                    _x param [0, ""]
                } else {
                    _x
                };

                if (_class isEqualType "" && {
                    isClass (configFile >> "CfgVehicles" >> _class)
                }) then {
                    private _cfg = configFile >> "CfgVehicles" >> _class;

                    private _displayName = getText (_cfg >> "displayName");
                    if (_displayName isEqualTo "") then {
                        _displayName = _class;
                    };

                    // Resolve the configured vehicle icon.
                    private _iconName = getText (_cfg >> "icon");
                    private _icon = "";

                    if (_iconName != "") then {
                        if (_iconName select [0, 1] == "\") then {
                            _icon = _iconName;
                        } else {
                            _icon = getText (
                                configFile >> "CfgVehicleIcons" >> _iconName
                            );
                        };
                    };

                    // Fallback for classes without a usable icon.
                    if (_icon isEqualTo "") then {
                        _icon = "\A3\ui_f\data\map\vehicleicons\iconMan_ca.paa";
                    };

                    _units pushBackUnique [
                        _displayName,
                        _icon
                    ];
                };
            } forEach _config;

        } forEach _configNames;

        _units sort true;
        _units
    };

    private _html = "
    <font color='#80FF00' size='18'>UNIT INTELLIGENCE</font><br/>
	The following forces may be encountered during operations.<br>Actual enemy deployments will vary depending on the mission.
    <br/><br/>
    ";

    {
        _x params ["_side", "_sideColour", "_sideIcon"];

		private _sideHTML = "";
        /*private _sideHTML = format [
            "<img image='%1' color='%2' width='45' height='45'/> <font color='%2' size='16'>%1</font><br/><br/>",
            _sideIcon,
            _sideColour
        ];*/

        private _sideHasUnits = false;

        {
            _x params ["_category", "_configNames", "_icon"];

            private _units = [_side, _configNames] call _fnc_getUnits;

            if !(_units isEqualTo []) then {
                _sideHasUnits = true;

                _sideHTML = _sideHTML + format [
                    "<font color='%2'>%1 %3</font><br/>",
                    _side,
					_sideColour,
                    _category
                ];

                {
                    _x params ["_displayName", "_unitIcon"];

                    _sideHTML = _sideHTML + format [
                        "<img image='%1' width='20' height='20'/> %2<br/>",
                        _unitIcon,
                        [_displayName] call _fnc_escapeHTML
                    ];
                } forEach _units;

                _sideHTML = _sideHTML + "<br/>";
            };

        } forEach _categories;

        if (_sideHasUnits) then {
            _html = _html + _sideHTML;
        };

    } forEach _sides;

	// Remove previous record if this script has already run.
	if (!isNil "DiaryRecord_ZMMUnits") then {
		player removeDiaryRecord ["Diary", DiaryRecord_ZMMUnits];
	};

	DiaryRecord_ZMMUnits = player createDiaryRecord [ "Diary", ["Unit Intelligence", _html]];
	
	true
};

zmm_fnc_misc_checkConfig = {
	// zmm_fnc_misc_checkConfig
	params [["_side", EAST]];

	private _configs = ["Man","Man_SF","Truck","Light","Medium","Heavy","Air","Para","CasP","CasH","Cas","Boat","Static","Util"];

	{
		private _varName = format ["ZMM_%1_%2", _side, _x];
		private _config = missionNamespace getVariable [_varName, []];
		private _clean = [];

		if (_x in ["Man","Man_SF"]) then {
			if (count _config > 1 && {(_config # 0) isEqualType ""} && {(_config # 1) isEqualType 0}) then {
				for "_i" from 0 to (count _config - 1) step 2 do {
					if (_i + 1 >= count _config) exitWith {
						["ERROR", format ["%1: Incomplete weighted entry", _varName]] call zmm_fnc_misc_logMsg;
					};
					private _class = _config # _i;
					private _weight = _config # (_i + 1);
					if (_class isEqualType "" && {_weight isEqualType 0} && {isClass (configFile >> "CfgVehicles" >> _class)}) then {
						_clean append [_class, _weight];
					} else {
						["ERROR", format ["%1: Invalid Unit: %2", _varName, _class]] call zmm_fnc_misc_logMsg;
					};
				};
			} else {
				{
					if (_x isEqualType "" && {isClass (configFile >> "CfgVehicles" >> _x)}) then {
						_clean pushBack _x;
					} else {
						["ERROR", format ["%1: Invalid Unit: %2", _varName, _x]] call zmm_fnc_misc_logMsg;
					};
				} forEach _config;
			};
		} else {
			{
				private _obj = if (_x isEqualType []) then {_x param [0, ""]} else {_x};
				private _valid = if (_obj isEqualType "") then {isClass (configFile >> "CfgVehicles" >> _obj)} else {isClass _obj};

				if (_valid) then {
					_clean pushBack _x;
				} else {
					["ERROR", format ["%1: Invalid Config: %2", _varName, _obj]] call zmm_fnc_misc_logMsg;
				};
			} forEach _config;
		};

		if (count _clean > 0) then { missionNamespace setVariable [_varName, _clean, true]; };
	} forEach _configs;
};

zmm_fnc_qrf_createWave = {
	// zmm_fnc_qrf_createWave
	params [
		["_zoneID", 0]
		,["_wave", 1]
		,["_side", EAST]
		,["_difficulty", missionNamespace getVariable ["ZZM_Diff", missionNamespace getVariable ["f_param_ZMMDiff", 1]]]
	];
	
	private _hasLand = count (missionNamespace getVariable [format["ZQR_%1_Spawn_Land", _zoneID], []]) > 1;
	private _hasRoad = count (missionNamespace getVariable [format["ZQR_%1_Spawn_Road", _zoneID], []]) > 0;
	private _hasSea = count (missionNamespace getVariable [format["ZQR_%1_Spawn_Sea", _zoneID], []]) > 0;
	private _hasAir = count (missionNamespace getVariable [format["ZQR_%1_Spawn_Air", _zoneID], missionNamespace getVariable [format["ZQR_%1_Spawn_AirFar", _zoneID], []]]) > 0;
	
	private _waveInfo = [];
	private _players = (if (isMultiplayer) then {
		count (allPlayers select { alive _x })
	} else {
		8
	}) max 4;

	private _gunners = 0;

	{
		if (
			alive _x &&
			vehicle _x != _x &&
			_x == gunner (vehicle _x)
		) then {
			_gunners = _gunners + (
				if ((vehicle _x) isKindOf "Air") then { 1 } else { 0.5 }
			);
		};
	} forEach allPlayers;

	_gunners = _gunners min 4;

	private _effectivePlayers = (_players * (1 + _gunners * 0.25)) * (0.75 + _difficulty * 0.25);

	["DEBUG", format["Zone %1 Wave %2 - qrf_createWave - PLRS:%3 (%4) - LAND:%5 ROAD:%6 SEA:%7 AIR:%8", _zoneID, _wave, _players, _effectivePlayers, _hasLand, _hasRoad, _hasSea, _hasAir]] call zmm_fnc_misc_logMsg;

	// Vehicle pools
	private _vehTruck = missionNamespace getVariable [format["ZMM_%1_Truck",_side],[]];
	private _vehLight = missionNamespace getVariable [format["ZMM_%1_Light",_side],[]];
	private _vehMedium = missionNamespace getVariable [format["ZMM_%1_Medium",_side],[]];
	private _vehHeavy = missionNamespace getVariable [format["ZMM_%1_Heavy",_side],[]];
	private _vehUtil = missionNamespace getVariable [format["ZMM_%1_Util",_side],[]];
	private _vehStatic = missionNamespace getVariable [format["ZMM_%1_Static",_side],[]];
	private _vehAirTransport =  missionNamespace getVariable [format["ZMM_%1_Air",_side],[]];
	private _vehAirPara =  missionNamespace getVariable [format["ZMM_%1_Para",_side], missionNamespace getVariable [format["ZMM_%1_Air",_side],[]]];
	private _vehAirPlane = missionNamespace getVariable [format["ZMM_%1_CasP",_side], missionNamespace getVariable [format["ZMM_%1_Cas",_side],[]]];
	private _vehAirHeli = missionNamespace getVariable [format["ZMM_%1_CasH",_side], missionNamespace getVariable [format["ZMM_%1_Cas",_side],[]]];
	private _vehBoat = missionNamespace getVariable [format["ZMM_%1_Boat",_side],["I_C_Boat_Transport_02_F"]];
	private _vehAirCas = _vehAirHeli + _vehAirPlane;

	// Unit Counts
	private _unitFactor = switch (true) do {
		case (_wave <= 3): { 1 };
		case (_wave <= 4): { 1.1 };
		case (_wave <= 5): { 1.25 };
		default { 1.5 };
	};

	private _unitCount = (
			round (
				4 *
				_unitFactor *
				(0.75 + _difficulty * 0.25) *
				(1 + ((_players - 4) max 0) * 0.03)
			)
		) max 3 min 6;

	// Group Counts

	 // Group Counts
	private _infantryFactor = switch (true) do {
		case (_wave < 3): { 0.75 };
		case (_wave < 5): { 1.15 };
		default { 1.5 };
	};

	// Reduce the number of separate infantry groups for larger player counts.
	private _infantryDivisor = switch (true) do {
		case (_players >= 16): { 7 };
		case (_players >= 12): { 6 };
		default { 4 };
	};

	// Scale infantry groups using effective player count.
	private _infantryGroups = (
		round ((_effectivePlayers / _infantryDivisor) * _infantryFactor)
	) max 1 min (
		if (_players >= 16) then { 3 } else {
			if (_players >= 12) then { 4 } else { 5 }
		}
	);

	private _lightVehGroups = (floor((_effectivePlayers / 10) * (_wave / 3) * _difficulty)) min 4;
	private _mediumVehGroups = if (_wave >= 3) then { (floor((_effectivePlayers / 12) * ((_wave - 2) / 3) * _difficulty)) max (if (_wave >= 6 && _players >= 8) then { 1 } else { 0 }) min 3 } else { 0 };
	private _heavyVehGroups = if (_wave >= 5) then { floor((_effectivePlayers / 14) * ((_wave - 4) / 4) * _difficulty) min 2 } else { 0 };

	 // Reduce infantry groups based on ground vehicles only. Aircraft do not reduce infantry numbers.
	private _vehicleGroupCount = _lightVehGroups + _mediumVehGroups + _heavyVehGroups;
	private _infantryReduction = floor (_vehicleGroupCount / 3);
	_infantryGroups = ( _infantryGroups - _infantryReduction ) max 2;


	private _planeVehGroups = 0;

	if (_wave >= 3) then {
		// Much rarer aircraft scaling
		private _planeChance = (0.01 * _wave * _difficulty) min 0.25;
		if ((random 1) < _planeChance) then { 
			_planeVehGroups = 1;
			if (_wave >= 5 && _difficulty >= 1.5 && (random 1) < 0.2) then {
				_planeVehGroups = 2;
			};
		};
	};

	// Work out what the default should be
	private _fnc_defaultType = {
		switch (true) do {
			case (_hasLand): { [ selectRandom ["house","land"], _unitCount] };
			case (_hasSea && {count _vehBoat > 0}): { [ "sea", selectRandom _vehBoat] };
			case (_hasAir && {count _vehAirTransport > 0}): { [ "air", selectRandom _vehAirTransport] };
			default { [ "land", _unitCount] };
		};
	};

	if (_infantryGroups > 0) then {
		for "_i" from 1 to _infantryGroups do {
			private _chanceHigh = random 1 < (((((_wave min 6) - 1) / (6 - 1)) * 0.5) min 0.5);
			private _chanceLow = random 1 < (((((_wave min 6) - 1) / (6 - 1)) * 0.2) min 0.2);
		
			switch (true) do {
				case (_chanceHigh && _hasRoad && {count _vehTruck > 0} ): {
					_waveInfo pushBack [ "road", selectRandom _vehTruck];
				};
				case (_chanceHigh && _hasSea && {count _vehBoat > 0} ): {
					_waveInfo pushBack [ "sea", selectRandom _vehBoat];
				};
				case (_chanceLow && _hasAir && {count _vehAirTransport > 0}): {
					_waveInfo pushBack [ selectRandom ["air", "drop"], selectRandom _vehAirTransport];
				};
				default {
					_waveInfo pushBack call _fnc_defaultType;
				};
			};
		};
	};

	if (_lightVehGroups > 0) then {
		for "_i" from 1 to _lightVehGroups do {
			private _chanceHigh = random 1 < (((((_wave min 6) - 1) / (6 - 1)) * 0.5) min 0.5);
			
			switch (true) do {
				case (_chanceHigh && _hasRoad && {count _vehTruck > 0}): {
					_waveInfo pushBack [ "road", selectRandom _vehTruck];
				};
				case (_hasRoad && {count _vehLight > 0}): {
					_waveInfo pushBack [ "road", selectRandom _vehLight];
				};
				case (_hasSea && {count _vehBoat > 0}): {
					_waveInfo pushBack [ "sea", selectRandom _vehBoat];
				};
				default {
					_waveInfo pushBack call _fnc_defaultType;
				};
			};
		};
	};

	if (_mediumVehGroups > 0) then {
		for "_i" from 1 to _mediumVehGroups do {
			private _chanceLow = random 1 < (((((_wave min 6) - 1) / (6 - 1)) * 0.2) min 0.2);
			
			switch (true) do {
				case (_chanceLow && _hasAir && {count _vehAirTransport > 0}): {
					_waveInfo pushBack [ selectRandom ["air", "drop"], selectRandom _vehAirTransport];
				};
				case (_hasRoad && {count _vehMedium > 0}): {
					_waveInfo pushBack [ "road", selectRandom _vehMedium];
				};
				case (_hasRoad && {count _vehLight > 0}): {
					_waveInfo pushBack [ "road", selectRandom _vehLight];
				};
				case (_hasSea && {count _vehBoat > 0}): {
					_waveInfo pushBack [ "sea", selectRandom _vehBoat];
				};
				default {
					_waveInfo pushBack call _fnc_defaultType;
				};
			};
		};
	};

	if (_heavyVehGroups > 0) then {
		for "_i" from 1 to _heavyVehGroups do {
			private _chanceLow = random 1 < (((((_wave min 6) - 1) / (6 - 1)) * 0.2) min 0.2);
			
			// 20% chance to replace with airdrop
			switch (true) do {
				case (_chanceLow && _hasAir && {count _vehAirTransport > 0}): {
					_waveInfo pushBack [ selectRandom ["air", "drop"], selectRandom _vehAirTransport];
				};
				case (_hasRoad && {count _vehHeavy > 0}): {
					_waveInfo pushBack ["road", selectRandom _vehHeavy];
				};
				case (_hasRoad && {count _vehMedium > 0}): {
					_waveInfo pushBack ["road", selectRandom _vehMedium];
				};
				case (_hasRoad && {count _vehLight > 0}): {
					_waveInfo pushBack ["road", selectRandom _vehLight];
				};
				case (_hasSea && {count _vehBoat > 0}): {
					_waveInfo pushBack ["sea", selectRandom _vehBoat];
				};
				case (_hasAir && {count _vehAirTransport > 0}): {
					_waveInfo pushBack [ selectRandom ["air", "drop"], selectRandom _vehAirTransport];
				};
				default {
					_waveInfo pushBack call _fnc_defaultType;
				};
			};
		};
	};

	if (_planeVehGroups > 0 && {count _vehAirCas > 0} && _hasAir) then {
		for "_i" from 1 to _planeVehGroups do {
			_waveInfo pushBack ["cas", selectRandom _vehAirCas];
			// TODO IF THIS HAS FREE SEATS MAKE IT PARADROP
		};
	};

	["INFO", format["W%1 - qrf_createWave - INF:%2(%3) LGT:%4 MED:%5 HVY:%6 AIR:%7", _wave, _infantryGroups, _unitCount, _lightVehGroups, _mediumVehGroups, _heavyVehGroups, _planeVehGroups]] call zmm_fnc_misc_logMsg;

	_waveInfo
};

zmm_fnc_qrf_singleSpawn = {
	// [1, "TEAM"] spawn zmm_fnc_qrf_singleSpawn;
	params [["_zoneID", 1], ["_qrfType", "TEAM"]];
	
	if (_zoneID < 0) exitWith {};
		
	private _centre = getMarkerPos format["MKR_ZQR_%1", _zoneID];
	private _side = missionNamespace getVariable [format["ZQR_%1_Side", _zoneID], EAST];
	
	private _posArr = [];
	private _vehArr = [];
	
	if (_centre isEqualTo [0,0,0]) then {
		["WARNING", format["[QRF] Zone%1 - Invalid Destination Marker: 'MKR_ZQR_%1'", _zoneID]] call zmm_fnc_misc_logMsg;
	};
		
	switch (toUpper(_qrfType)) do {
		case "PARA": {
			_vehArr = missionNamespace getVariable [format["ZMM_%1_Para", _side], missionNamespace getVariable [format["ZMM_%1_Air", _side], []]];
			_posArr = missionNamespace getVariable [format["ZQR_%1_Spawn_Air", _zoneID], []];
			if (count _vehArr > 0 && count _posArr > 0) exitWith { [_zoneID, _centre, _posArr, _side, selectRandom _vehArr] spawn zmm_fnc_qrf_spawnPara };
		};
		case "TRUCK": {
			_vehArr = missionNamespace getVariable [format["ZMM_%1_Truck", _side], []];
			_posArr = missionNamespace getVariable [format["ZQR_%1_Spawn_Road", _zoneID], []];
			if (count _vehArr > 0 && count _posArr > 0) exitWith { [_zoneID, _centre, _posArr, _side, selectRandom _vehArr, 500] spawn zmm_fnc_qrf_spawnGroup };
		};
		case "LIGHT": {
			_vehArr = missionNamespace getVariable [format["ZMM_%1_Light", _side], []];
			_posArr = missionNamespace getVariable [format["ZQR_%1_Spawn_Road", _zoneID], []];
			if (count _vehArr > 0 && count _posArr > 0) exitWith { [_zoneID, _centre, _posArr, _side, selectRandom _vehArr, 500] spawn zmm_fnc_qrf_spawnGroup };
		};
		case "MEDIUM": {
			_vehArr = missionNamespace getVariable [format["ZMM_%1_Medium", _side], []];
			_posArr = missionNamespace getVariable [format["ZQR_%1_Spawn_Road", _zoneID], []];
			if (count _vehArr > 0 && count _posArr > 0) exitWith { [_zoneID, _centre, _posArr, _side, selectRandom _vehArr, 500] spawn zmm_fnc_qrf_spawnGroup };
		};
		case "HEAVY": {
			_vehArr = missionNamespace getVariable [format["ZMM_%1_Heavy", _side], []];
			_posArr = missionNamespace getVariable [format["ZQR_%1_Spawn_Road", _zoneID], []];
			if (count _vehArr > 0 && count _posArr > 0) exitWith { [_zoneID, _centre, _posArr, _side, selectRandom _vehArr, 500] spawn zmm_fnc_qrf_spawnGroup };
		};
		case "AIR": {
			_vehArr = missionNamespace getVariable [format["ZMM_%1_Air", _side], []];
			_posArr = missionNamespace getVariable [format["ZQR_%1_Spawn_Air", _zoneID], []];
			if (count _vehArr > 0 && count _posArr > 0) exitWith { [_zoneID, _centre, _posArr, _side, selectRandom _vehArr, 1000] spawn zmm_fnc_qrf_spawnGroup };
		};
		case "CASH": {
			_vehArr = missionNamespace getVariable [format["ZMM_%1_CasH", _side], missionNamespace getVariable [format["ZMM_%1_Cas", _side], []]];
			_posArr = missionNamespace getVariable [format["ZQR_%1_Spawn_AirFar", _zoneID], []];
			if (count _vehArr > 0 && count _posArr > 0) exitWith { [_zoneID, _centre, _posArr, _side, selectRandom _vehArr, 1000] spawn zmm_fnc_qrf_spawnGroup };
		};
		case "CASP": {
			_vehArr = missionNamespace getVariable [format["ZMM_%1_CasP", _side], missionNamespace getVariable [format["ZMM_%1_Cas", _side], []]];
			_posArr = missionNamespace getVariable [format["ZQR_%1_Spawn_AirFar", _zoneID], []];
			if (count _vehArr > 0 && count _posArr > 0) exitWith { [_zoneID, _centre, _posArr, _side, selectRandom _vehArr, 1000] spawn zmm_fnc_qrf_spawnGroup };
		};
		case "BOAT": {
			_vehArr = missionNamespace getVariable [format["ZMM_%1_Boat", _side], []];
			_posArr = missionNamespace getVariable [format["ZQR_%1_Spawn_Sea", _zoneID], []];
			if (count _vehArr > 0 && count _posArr > 0) exitWith { [_zoneID, _centre, _posArr, _side, selectRandom _vehArr, 500] spawn zmm_fnc_qrf_spawnGroup };
		};
		case "TEAM": {
			_posArr = missionNamespace getVariable [format["ZQR_%1_Spawn_House", _zoneID], []];
			if (count _posArr > 0) exitWith { [_zoneID, _centre, _posArr, _side, 4, 200] spawn zmm_fnc_qrf_spawnGroup };
		};
		case "SQUAD": {
			_posArr = missionNamespace getVariable [format["ZQR_%1_Spawn_House", _zoneID], []];
			if (count _posArr > 0) exitWith { [_zoneID, _centre, _posArr, _side, 8, 200] spawn zmm_fnc_qrf_spawnGroup };
		};
		default {
			["ERROR", format["Zone %1 - qrf_spawnType - Invalid Type: %2", _zoneID, _qrfType]] call zmm_fnc_misc_logMsg;
		};
	};
	
	["DEBUG", format["Zone %1 - qrf_spawnType - Failed to create %2 - No valid %3%4", _zoneID, _qrfType, if (count _posArr > 0) then { "" } else { "Positions" }, if (count _vehArr > 0) then { "" } else { "Vehicles" } ]] call zmm_fnc_misc_logMsg;
};

zmm_fnc_qrf_waveLoop = {
	params [["_zoneID", 1]];
	
	private _centre = getMarkerPos format["MKR_ZQR_%1", _zoneID];
	private _side = missionNamespace getVariable [format["ZQR_%1_Side", _zoneID], EAST];
	private _delay = missionNamespace getVariable [format["ZQR_%1_WaveDelay", _zoneID], 600];
	private _spawnDist = missionNamespace getVariable [format["ZQR_%1_SpawnDist", _zoneID], 1200];
	
	if (_centre isEqualTo [0,0,0]) then {
		["WARNING", format["[QRF] Zone%1 - Invalid Destination Marker: 'MKR_ZQR_%1'", _zoneID]] call zmm_fnc_misc_logMsg;
	};
	
	private _spawnAir = missionNamespace getVariable [format["ZQR_%1_Spawn_Air", _zoneID], []];
	private _spawnAirFar = missionNamespace getVariable [format["ZQR_%1_Spawn_AirFar", _zoneID], []];
	private _spawnSea = missionNamespace getVariable [format["ZQR_%1_Spawn_Sea", _zoneID], []];
	private _spawnLand = missionNamespace getVariable [format["ZQR_%1_Spawn_Land", _zoneID], []];
	private _spawnRoad = missionNamespace getVariable [format["ZQR_%1_Spawn_Road", _zoneID], []];
	private _spawnHouse = missionNamespace getVariable [format["ZQR_%1_Spawn_House", _zoneID], []];
			
	private _waveCustom = missionNamespace getVariable ["ZMM_WaveCustom", missionNamespace getVariable ["ZQR_WaveCustom", missionNamespace getVariable [format["ZQR_%1_WaveCustom", _zoneID], []]]];
	private _waveSource = if (count _waveCustom > 0) then {
		if (count (missionNamespace getVariable ["ZMM_WaveCustom", []]) > 0) then {
			"ZMM_WaveCustom"
		} else {
			if (count (missionNamespace getVariable ["ZQR_WaveCustom", []]) > 0) then {
				"ZQR_WaveCustom"
			} else {
				format ["ZQR_%1_WaveCustom", _zoneID]
			};
		};
	} else {
		"DYNAMIC"
	};
			
	// Correct if no houses are avaliable
	if (count _spawnHouse == 0) then { _spawnHouse = _spawnLand };
	if (count _spawnAir == 0) then { _spawnAir = _spawnAirFar };

	// MAIN
	// Spawn waves.
	for [{_wave = 1}, {_wave <= (missionNamespace getVariable [format["ZQR_%1_WaveMax", _zoneID], 3])}, {_wave = _wave + 1}] do {
		missionNamespace setVariable [format["ZQR_%1_Wave", _zoneID], _wave];
		missionNamespace setVariable [format["ZQR_%1_Count", _zoneID], 0];	
		
		if (missionNamespace getVariable [format["ZQR_%1_Stop", _zoneID], false]) exitWith {};
		
		// Stop spawns if no-one is nearby.
		if (({ _centre distance2D _x < (_spawnDist + 1000) } count (switchableUnits + playableUnits)) isEqualTo 0 && isMultiplayer) exitWith {
			["DEBUG", format["Wave %1 QRF - Aborted - No players within %2 meters!", _wave, _spawnDist + 1000]] call zmm_fnc_misc_logMsg;
		};
		
		private  _waveInfo = [];
		if (count _waveCustom > 0) then {
			_waveInfo = _waveCustom select ((_wave - 1) min (count _waveCustom - 1));
		} else {
			// Dynamically Generated per Wave
			_waveInfo = [_zoneID, _wave, _side] call zmm_fnc_qrf_createWave;
		};
				
		["INFO", format["Zone %1 QRF Wave %2/%3 - Starting %4 Attack Groups (%5)", _zoneID, _wave, (missionNamespace getVariable [format["ZQR_%1_WaveMax", _zoneID], 3]), count _waveInfo, _waveSource]] call zmm_fnc_misc_logMsg;
		
		{
			_x params ["_location","_object"];
			
			["DEBUG", format["Zone %1 QRF Wave %2 Group %3 - Spawning %4 (%5)", _zoneID, _wave, _forEachIndex + 1, _location, _object]] call zmm_fnc_misc_logMsg;
		
			switch (toLower _location) do {
				case "air": { [_zoneID, _centre, _spawnAir, _side, _object, 1000] call zmm_fnc_qrf_spawnGroup };
				case "cas": { [_zoneID, _centre, _spawnAirFar, _side, _object, 1000] call zmm_fnc_qrf_spawnGroup };
				case "drop": { [_zoneID, _centre, _spawnAir, _side, _object] call zmm_fnc_qrf_spawnPara };
				case "house": { [_zoneID, _centre, _spawnHouse, _side, _object, 200] call zmm_fnc_qrf_spawnGroup };
				case "land": { [_zoneID, _centre, _spawnLand, _side, _object, 500] call zmm_fnc_qrf_spawnGroup };
				case "road": { [_zoneID, _centre, _spawnRoad, _side, _object, 500] call zmm_fnc_qrf_spawnGroup };
				case "sea": { [_zoneID, _centre, _spawnSea, _side, _object, 800] call zmm_fnc_qrf_spawnGroup };
				default { ["ERROR", format["QRF Wave %1 - Invalid Spawn Location Type (%2)", _wave, _location]] call zmm_fnc_misc_logMsg };
			};
			
			sleep 5;
		} forEach _waveInfo;
		
		_tNextWave = time + _delay;	
		waitUntil {sleep 10; time > _tNextWave};
	};
};

// Main Code Start
private _instance = (missionNamespace getVariable ["ZQR_ZoneID", 0]) + 1;
private _difficulty = if !(isNil "_diff") then { _diff } else { missionNamespace getVariable ["ZZM_Diff", missionNamespace getVariable ["f_param_ZMMDiff", 1]] };

// ZMM Stealh Ops support
if !(isNil "_zoneID") then { _instance = _zoneID } else { ZQR_ZoneID = _instance };

missionNamespace setVariable [format["ZQR_%1_WaveMax", _instance], (_waveMax * _difficulty) max 3];
missionNamespace setVariable [format["ZQR_%1_WaveDelay", _instance], _delay];
missionNamespace setVariable [format["ZQR_%1_SpawnDist", _instance], _spawnDist];
missionNamespace setVariable [format["ZQR_%1_Side", _instance], _side];

// Convert passed destination
switch (typeName _destination) do {
	case "STRING": {_destination = getMarkerPos _destination};
	case "OBJECT": {_destination = getPos _destination};
};

// Basic Error Checking
if !(_destination isEqualType []) exitWith { ["ERROR", "Invalid Destination Object/Position"] call zmm_fnc_misc_logMsg };
if isNil "_side" exitWith { ["ERROR", "Variable Undefined: '_side'"] call zmm_fnc_misc_logMsg };
if (count (allGroups select { side _x == _side }) == 0) then { ["WARNING", format["No groups present for %1 - Wrong faction?", _side]] call zmm_fnc_misc_logMsg };
if (count (missionNamespace getVariable [format["ZMM_%1_Man",_side],[]]) == 0) then {
	if (count (missionNamespace getVariable [format["ZMM_%1Man",_side],[]]) > 0) exitWith { 
		missionNamespace setVariable [format["ZMM_%1_Man",_side], missionNamespace getVariable [format["ZMM_%1Man",_side],[]]]
	};
	["ERROR", format["No units in ZMM_%1_Man variable",_side]] call zmm_fnc_misc_logMsg 
};

// Set Marker (needs to be global so admins can custom spawn
private _mkr = createMarker [format ["MKR_ZQR_%1", _instance], _destination];
_mkr setMarkerPos _destination;
_mkr setMarkerAlpha 0;
_mkr setMarkerType "mil_dot";
_mkr setMarkerColorLocal format["color%1", _side];
_mkr setMarkerTextLocal format["QRF #%1", _instance];
		
// Position arrays
private _safeMarkers = [];
private _spawnAir = [];
private _spawnAirFar = [];
private _spawnHouse = [];
private _spawnLand = [];
private _spawnRoad = [];
private _spawnSea = [];

// Create safe-zones around spawn.
{
	if (_x in allMapMarkers && count (allMapMarkers select { _x isEqualTo format["safezone_%1",_x] }) == 0) then {
		_mkr = createMarkerLocal [format ["safezone_%1", _x], getMarkerPos _x];
		_mkr setMarkerShapeLocal "ELLIPSE";
		_mkr setMarkerSizeLocal [1000,1000];
		_mkr setMarkerAlphaLocal 0.25;
	};
} forEach ["respawn_west","respawn_east","respawn_guerrila","respawn_civilian"];

{	
	if (["safezone_", toLower _x] call BIS_fnc_inString) then { _safeMarkers pushBackUnique _x; };
} forEach allMapMarkers;

// White list custom spawns - Change this marker if needed!
{	
	if (["qrf_", toLower _x] call BIS_fnc_inString) then { _spawnLand pushBackUnique getMarkerPos _x; };
} forEach allMapMarkers;

// Collect all roads 2km around the location that are not in a safe location.
for [{_i = 0}, {_i <= 360}, {_i = _i + 5}] do {
	private _posR = _destination getPos [_spawnDist, _i];
	_roads = (_posR nearRoads 50) select {((boundingBoxReal _x) select 0) distance2D ((boundingBoxReal _x) select 1) >= 25};
	
	if (count _roads > 0 && { _posR inArea _x } count _safeMarkers == 0) then {
		_road = _roads select 0;
		if ({_x distance2D _road < 200} count _spawnRoad == 0) then {
			_spawnRoad pushBackUnique (getPos _road);		
		};
	};
	
	// House Pos not in safe area and more than 200m away from another point	
	private _posH = _destination getPos [(_spawnDist * 0.3), _i];
	private _nearBuilds = nearestObjects [_posH, ["House"], 100];
	
	if (_nearBuilds isNotEqualTo []) then {
		private _nearBuild = _nearBuilds#0;
		if (_nearBuild distance2D _posH < 100 && { _posH inArea _x } count _safeMarkers == 0) then {
			private _bpos = _nearBuild buildingPos -1;		
			_bpos = _bpos select { !(surfaceIsWater _x) };
			if (count _bpos > 0) then {
				private _lowestPos = ([_bpos, [], { _x select 2 }, "ASCEND"] call BIS_fnc_sortBy) select 0;
				if ({_x distance2D _lowestPos < 100} count _spawnHouse == 0) then {
					_spawnHouse pushBackUnique _lowestPos;
				};
			};
		};
	};
	
	// Land Pos not in safe area and more than 400m away from another point	
	private _posL = _destination getPos [(_spawnDist * 0.5), _i];
	if (!surfaceIsWater _posL && { _posL inArea _x } count _safeMarkers == 0) then {
		if ({_x distance2D _posL < 400} count _spawnLand == 0) then {
			_posL set [2, 0.5];
			_spawnLand pushBackUnique _posL;
		};
	};
	
	// Water Pos not in safe area and more than 400m away from another point
	private _posS = _destination getPos [_spawnDist, _i];
	if (surfaceIsWater _posS && { _posS inArea _x } count _safeMarkers == 0) then {
		if ({_x distance2D _posS < 400} count _spawnSea == 0 && (0 - (getTerrainHeightASL _posS)) > 15) then {
			_posS set [2, (0 - (getTerrainHeightASL _posS))];
			_spawnSea pushBackUnique _posS;
		};
	};
	
	// Air Pos not in safe area and more than 800m away from another point
	private _posA = _destination getPos [(_spawnDist * 3), _i];
	if ({ _posA inArea _x } count _safeMarkers == 0) then {
		if ({_x distance2D _posA < 1500} count _spawnAir == 0) then {
			_posA set [2, 500];
			_spawnAir pushBackUnique _posA;
		};
	};
	
	// AirFar Pos not in safe area and more than 5000m away from another point
	private _posAF = _destination getPos [(_spawnDist * 5), _i];
	if ({ _posAF inArea _x } count _safeMarkers == 0) then {
		if ({_x distance2D _posAF < 5000} count _spawnAirFar == 0) then {
			_posAF set [2, 500];
			_spawnAirFar pushBackUnique _posAF;
		};
	};
};

// DEBUG: Show Spawn Markers in local
{
	_x params ["_posType", "_mkrName", "_mkrText", "_mkrColor"];
	{
		private _mrkr = createMarkerLocal [format [_mkrName, _instance, _forEachIndex], _x];
		_mrkr setMarkerPosLocal _x;
		_mrkr setMarkerTypeLocal "mil_dot";
		_mrkr setMarkerColorLocal _mkrColor;
		_mrkr setMarkerTextLocal format[_mkrText, _instance, _forEachIndex];
	} forEach _posType;
} forEach [
	[_spawnRoad, "mkr_zqm_road_%1_%2", "R%1_%2", "ColorYellow"]
	,[_spawnLand, "mkr_zqm_land_%1_%2", "L%1_%2", "ColorOrange"]
	,[_spawnHouse, "mkr_zqm_house_%1_%2", "H%1_%2", "ColorRed"]
	,[_spawnSea, "mkr_zqm_water_%1_%2", "W%1_%2", "ColorBlue"]
	,[_spawnAir, "mkr_zqm_air_%1_%2", "A%1_%2", "ColorWhite"]
	,[_spawnAirFar, "mkr_zqm_airf_%1_%2", "F%1_%2", "ColorGreen"]
];

// Set Variables
missionNamespace setVariable [format["ZQR_%1_Spawn_Air", _instance], _spawnAir];
missionNamespace setVariable [format["ZQR_%1_Spawn_AirFar", _instance], _spawnAirFar];
missionNamespace setVariable [format["ZQR_%1_Spawn_Sea", _instance], _spawnSea];
missionNamespace setVariable [format["ZQR_%1_Spawn_Land", _instance], _spawnLand];
missionNamespace setVariable [format["ZQR_%1_Spawn_Road", _instance], _spawnRoad];
missionNamespace setVariable [format["ZQR_%1_Spawn_House", _instance], _spawnHouse];

[_side] call zmm_fnc_misc_checkConfig;

["DEBUG", format["[INIT] ZQR_ZoneID = %1", _instance]] call zmm_fnc_misc_logMsg;
["DEBUG", format["[INIT] ZQR_%1_WaveMax = %2", _instance, (missionNamespace getVariable [format["ZQR_%1_WaveMax", _instance], 3])]] call zmm_fnc_misc_logMsg;
["DEBUG", format["[INIT] ZQR_%1_WaveDelay = %2", _instance, _delay]] call zmm_fnc_misc_logMsg;
["DEBUG", format["[INIT] ZQR_%1 Spawns - Air: %2 | Sea: %3 | Land: %4 | Road: %5 | House: %6", _instance, count _spawnAir, count _spawnSea, count _spawnLand, count _spawnRoad, count _spawnHouse]] call zmm_fnc_misc_logMsg;
["DEBUG", format["[INIT] ZQR_%1_Stop = %2", _instance, false]] call zmm_fnc_misc_logMsg;

[_instance] spawn zmm_fnc_qrf_waveLoop;
