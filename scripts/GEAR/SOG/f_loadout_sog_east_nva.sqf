// F3 - Folk ARPS Assign Gear Script - NATO
// Credits: Please see the F3 online manual (http://www.ferstaberinde.com/f3/en/)
// ================================
// GENERAL EQUIPMENT USED BY MULTIPLE CLASSES
// ATTACHMENTS - PRIMARY
f_radios_backpack = "vn_o_pack_t884_01";

_attach1 = "vn_b_type56";
_attach2 = "vn_b_sks";

_flashHider = "";
_silencer1 = ""; // Rifleman
_silencer2 = ""; // MG

_scope1 = []; // CQB
_scope2 = []; // Low
_scope3 = ["vn_o_3x_m9130"]; // Medium
_scope4 = []; // High

_bipod1 = [];

// Default setup
_attachments = [_attach1,_attach2]; // The default attachment set for most units, overwritten in the individual unitType

// Predefined Class Attachment Setup
_attach_co = [];
_attach_dc = []; // Also SL!
_attach_fl = [];
_attach_mg = [];
_attach_dm = [_scope3];
_attach_sn = [_scope3];

// [] = remove all
// [_attach1,_scope1,_silencer] = remove all, add items assigned in _attach1, _scope1 and _silencer1
// [_scope2] = add _scope2, remove rest

// ================================

// ATTACHMENTS - HANDGUN
_hg_silencer1 = "";
_hg_scope1 = "";

// Default setup
_hg_attachments= []; // The default attachment set for handguns, overwritten in the individual unitType

// ================================

// WEAPON SELECTION

// Basic magazine counts given to most infantry, MMG etc get _defMags_tr as default count.
_defMags = 5;
_defMags_tr = 3;

// Standard Riflemen ( MMG Assistant Gunner, Assistant Automatic Rifleman, MAT Assistant Gunner, MTR Assistant Gunner, Rifleman)
_rifle = ["vn_type56", "vn_sks"];
_riflemag = "vn_type56_mag";
_riflemag_tr = "vn_type56_t_mag";

// Standard Carabineer (Medic, Rifleman (AT), MAT Gunner, MTR Gunner, Carabineer)
_carbine = "vn_ppsh41";
_carbinemag = "vn_ppsh41_35_mag";
_carbinemag_tr = "vn_ppsh41_35_t_mag";

// Standard Submachine Gun/Personal Defence Weapon (Aircraft Pilot, Submachinegunner)
_smg = "vn_pps43";
_smgmag = "vn_pps_mag";
_smgmag_tr = "vn_pps_t_mag";

// Diver
_diverWep = "arifle_SDAR_F";
_diverMag1 = "30Rnd_556x45_Stanag";
_diverMag2 = "20Rnd_556x45_UW_mag";

// Rifle with GL and HE grenades (CO, DC, FTLs)
_glrifle = "vn_sks_gl";
_glriflemag = "vn_sks_t_mag";
_glriflemag_tr = "vn_sks_t_mag";
_glmag = "vn_22mm_m60_frag_mag";

// Smoke for FTLs, Squad Leaders, etc
_glsmoke = "vn_22mm_m22_smoke_mag";
_glsmokealt1 = "vn_22mm_m60_heat_mag";
_glsmokealt2 = "vn_22mm_m19_wp_mag";

// Flares for FTLs, Squad Leaders, etc
_glflare = "vn_22mm_lume_mag";
_glflarealt = "vn_22mm_lume_mag";

// Pistols (CO, DC, Automatic Rifleman, Medium MG Gunner)
_pistol = "vn_fkb1_pm";
_pistolmag = "vn_pm_mag";

// Grenades
_grenade = "vn_rgd5_grenade_mag";
_grenadealt = "vn_molotov_grenade_mag";
_smokegrenade = "vn_rdg2_mag";
_smokegrenadealt = "vn_rdg2_mag";

// misc medical items.
_firstaid = "vn_o_item_firstaidkit";
_medkit = "vn_b_item_medikit_01";

// Binoculars
_binos1 = "vn_mk21_binocs";
_binos2 = ["vn_mk21_binocs","vn_anpvs2_binoc"];

// Night Vision Goggles (NVGoggles)
_nvg = "NVGoggles_OPFOR";

// UAV Terminal
_uavterminal = "O_UavTerminal";

// Chemlights
_chem =  "vn_rgd33_grenade_mag";
_chemalt = "vn_rkg3_grenade_mag";

// Backpacks
_bagsmall = "vn_o_pack_01";
_bagmedium = ["vn_o_pack_01","vn_o_pack_02","vn_o_pack_04","vn_o_pack_06"];
_baglarge =  "vn_o_pack_05";
_bagmediumdiver =  "B_AssaultPack_blk";			// used by divers
_baguav = "O_UAV_01_backpack_F";				// used by UAV operator
_baghmgg = "vn_o_pack_static_dshkm_high_01";	// used by Heavy MG gunner
_baghmgag = "vn_o_pack_static_base_01";			// used by Heavy MG assistant gunner
_baghatg = "vn_o_pack_static_at3_01";				// used by Heavy AT gunner
_baghatag = "vn_o_pack_static_base_01";			// used by Heavy AT assistant gunner
_bagmtrg = "vn_o_pack_static_type63_01";			// used by Mortar gunner
_bagmtrag = "vn_o_pack_static_base_01";			// used by Mortar assistant gunner
_baghsamg = "vn_o_pack_static_dshkm_high_02";		// used by Heavy SAM gunner
_baghsamag = "vn_o_pack_static_base_01";		// used by Heavy SAM assistant gunner

// ================================

// UNIQUE, ROLE-SPECIFIC EQUIPMENT

// Automatic Rifleman
_AR = ["vn_rpd","vn_rpd_shorty_01"];
_ARmag = "vn_rpd_100_mag";
_ARmag_tr = "vn_rpd_100_mag";

// Medium MG
_MMG = "vn_pk";
_MMGmag = "vn_pk_100_mag";
_MMGmag_tr = "vn_pk_100_mag";

// Marksman rifle
_DMrifle = "vn_sks";
_DMriflemag = "vn_sks_mag";

// Rifleman AT
_RAT = "vn_rpg2";
_RATmag = "vn_rpg2_mag";
_RATmag2 = "vn_rpg2_mag";

// Medium AT
_MAT = "vn_rpg7";
_MATmag1 = "vn_rpg7_mag";
_MATmag2 = "vn_rpg7_mag";

// Surface Air
_SAM = "vn_sa7b";
_SAMmag = "vn_sa7b_mag";

// Heavy AT
_HAT = "vn_rpg7";
_HATmag1 = "vn_rpg7_mag";
_HATmag2 = "vn_rpg7_mag";

// Sniper
_SNrifle = "vn_sks";
_SNrifleMag = "vn_sks_mag";

// Engineer items
_ATmine = "vn_mine_tm57_mag";
_satchel = "vn_mine_satchel_remote_02_mag";
_APmine1 = "vn_mine_punji_02_mag";
_APmine2 = "vn_mine_tripwire_f1_02_mag";

// ================================

// FACE, CLOTHES AND UNIFORMS

// Define classes. This defines which gear class gets which uniform
// "medium" vests are used for all classes if they are not assigned a specific uniform
// FACE, CLOTHES AND UNIFORMS
_light = [];
_heavy =  ["eng","engm"];
_diver = ["div"];
_pilot = ["pp","pcc","pc"];
_crew = ["vc","vg","vd"];
_ghillie = ["sn","sp"];
_specOp = [];

// Basic clothing
// The outfit-piece is randomly selected from the array for each unit
_baseUniform = ["vn_o_uniform_nva_army_01_04","vn_o_uniform_nva_army_02_04","vn_o_uniform_nva_army_03_04","vn_o_uniform_nva_army_04_04","vn_o_uniform_nva_army_05_04","vn_o_uniform_nva_army_06_04","vn_o_uniform_nva_army_07_04","vn_o_uniform_nva_army_08_04","vn_o_uniform_nva_army_09_04","vn_o_uniform_nva_army_10_04","vn_o_uniform_nva_army_11_04"];
_baseHelmet = ["vn_o_helmet_nva_01","vn_o_helmet_nva_02","vn_o_helmet_nva_03","vn_o_helmet_nva_04"];
_baseGlasses = "";
// Vests
_lightRig = "vn_o_vest_vc_01";
_mediumRig = ["vn_o_vest_01","vn_o_vest_02","vn_o_vest_03","vn_o_vest_06"]; 	// default for all infantry classes
_heavyRig = "vn_o_vest_08";
// Diver
_diverUniform =  "U_B_Wetsuit";
_diverHelmet = [];
_diverRig = "V_RebreatherB";
_diverGlasses = "G_Diving";

// Pilot
_pilotUniform = "vn_o_uniform_nva_army_01_03";
_pilotHelmet = ["vn_o_helmet_shl61_02","vn_o_helmet_zsh3_02","vn_o_helmet_shl61_01"];
_pilotRig = "V_BandollierB_blk";
_pilotGlasses = "";

// Crewman
_crewUniform = ["vn_o_uniform_nva_army_04_03","vn_o_uniform_nva_army_02_03","vn_o_uniform_nva_army_05_03"];
_crewHelmet = ["vn_o_helmet_tsh3_01","vn_o_helmet_tsh3_02"];
_crewRig = ["vn_o_vest_06","vn_o_vest_07"];
_crewGlasses = "vn_o_acc_goggles_01";

// Ghillie
_ghillieUniform = "vn_o_uniform_nva_army_04_01";
_ghillieHelmet = "vn_o_helmet_nva_06";
_ghillieRig = "vn_o_vest_02";
_ghillieGlasses = ["vn_o_scarf_01_01","vn_o_scarf_01_02","vn_o_scarf_01_03","vn_o_scarf_01_04"];;

// Spec Op
_sfuniform = [];
_sfhelmet = [];
_sfRig = [];
_sfGlasses = [];

// ================================

// This block needs only to be run on an infantry unit
if (_isMan) then {
	// PREPARE UNIT FOR GEAR ADDITION
	// The following code removes all existing weapons, items, magazines and backpacks
	removeBackpack _unit;
	removeAllWeapons _unit;
	removeAllItemsWithMagazines _unit;
	removeAllAssignedItems _unit;

	// HANDLE CLOTHES
	// Handle clothes and helmets and such using the include file called next.
	#include "..\..\f\assignGear\f_assignGear_clothes.sqf";

	// ADD UNIVERSAL ITEMS
	// Add items universal to all units of this faction

	_unit addItem _firstaid;		// Add a single first aid kit (FAK)
	_unit linkItem "vn_o_item_map";		// Add and equip the map
	_unit linkItem "ItemCompass";	// Add and equip a compass
	_unit linkItem "vn_o_item_radio_m252";		// Add and equip A3's default radio
	_unit linkItem "vn_b_item_watch";		// Add and equip a watch
	_unit addItem "vn_o_poncho_01_01";
};

// SETUP BACKPACKS
// Include the correct backpack file for the faction

_backpack = {
	_typeOfBackPack = _this select 0;
	_loadout = f_param_backpacks;
	if (count _this > 1) then {_loadout = _this select 1};
	switch (_typeOfBackPack) do
	{
		#include "f_backpack.sqf";
	};
};

// DEFINE UNIT TYPE LOADOUTS
// The following blocks of code define loadouts for each type of unit (the unit type
// is passed to the script in the first variable)

switch (_typeOfUnit) do
{

	// LOADOUT: COMMANDER
	case "co":
	{
		["g"] call _backpack;
		_unit addHeadgear "vn_o_helmet_nva_02";
		_unit setUnitTrait ["engineer",true];
		_unit addMagazines [_glriflemag,_defMags];
		_unit addMagazines [_glriflemag_tr,_defMags_tr];
		_unit addMagazines [_glmag,3];
		[_unit, _glrifle] call f_fnc_addWeapon;
		_unit addMagazines [_grenade,4];
		_unit addMagazines [_smokegrenade,4];
		[_unit, _pistol] call f_fnc_addWeapon;
		_unit addMagazines [_pistolmag,4];
		[_unit, _binos1] call f_fnc_addWeapon;
		_attachments = _attach_co;
	};

	// LOADOUT: DEPUTY COMMANDER AND SQUAD LEADER
	case "dc":
	{
		["g"] call _backpack;
		_unit addHeadgear "vn_o_helmet_nva_02";
		_unit addMagazines [_glriflemag,_defMags];
		_unit addMagazines [_glriflemag_tr,_defMags_tr];
		_unit addMagazines [_glmag,3];
		[_unit, _glrifle] call f_fnc_addWeapon;
		_unit addMagazines [_grenade,4];
		_unit addMagazines [_smokegrenade,4];
		[_unit, _pistol] call f_fnc_addWeapon;
		_unit addMagazines [_pistolmag,4];
		[_unit, _binos1] call f_fnc_addWeapon;
		_attachments = _attach_dc;
	};

	// LOADOUT: MEDIC
	case "m":
	{
		[_typeOfUnit] call _backpack;
		_unit setUnitTrait ["medic",1];
		_unit addMagazines [_carbinemag,_defMags];
		_unit addMagazines [_carbinemag_tr,_defMags_tr];
		[_unit, _carbine] call f_fnc_addWeapon;
		_unit addMagazines [_smokegrenadealt,4];
		{_unit addItem _firstaid} forEach [1,2,3,4];
	};

	// LOADOUT: FIRE TEAM LEADER
	case "ftl":
	{
		["g"] call _backpack;
		_unit addHeadgear "vn_o_helmet_nva_02";
		_unit addMagazines [_glriflemag,_defMags];
		_unit addMagazines [_glriflemag_tr,_defMags_tr];
		_unit addMagazines [_glmag,3];
		[_unit, _glrifle] call f_fnc_addWeapon;
		_unit addMagazines [_grenade,4];
		[_unit, _pistol] call f_fnc_addWeapon;
		_unit addMagazines [_pistolmag,4];
		[_unit, _binos1] call f_fnc_addWeapon;
		_attachments = _attach_fl;
	};


	// LOADOUT: AUTOMATIC RIFLEMAN
	case "ar":
	{
		[_typeOfUnit] call _backpack;
		_unit addMagazines [_ARmag,_defMags_tr];
		_unit addMagazines [_ARmag_tr,1];
		[_unit, _AR] call f_fnc_addWeapon;
		_unit addMagazines [_grenade,4];
		_unit addMagazines [_smokegrenade,4];
		_unit addMagazines [_pistolmag,2];
		[_unit, _pistol] call f_fnc_addWeapon;
		_attachments = _attach_mg;
	};

	// LOADOUT: ASSISTANT AUTOMATIC RIFLEMAN
	case "aar":
	{
		[_typeOfUnit] call _backpack;
		_unit addMagazines [_riflemag,_defMags];
		_unit addMagazines [_riflemag_tr,_defMags_tr];
		[_unit, _rifle] call f_fnc_addWeapon;
		_unit addMagazines [_grenade,4];
		_unit addMagazines [_smokegrenade,4];
		[_unit, _binos1] call f_fnc_addWeapon;
	};

	// LOADOUT: RIFLEMAN (AT)
	case "rat":
	{
		_bagmedium = "vn_o_pack_03";
		[_typeOfUnit] call _backpack;
		_unit addMagazines [_carbinemag,_defMags];
		_unit addMagazines [_carbinemag_tr,_defMags_tr];
		[_unit, _carbine] call f_fnc_addWeapon;
		_unit addMagazines [_grenade,4];
		_unit addMagazines [_smokegrenade,4];
		[_unit, _RAT] call f_fnc_addWeapon;
	};

	// LOADOUT: DESIGNATED MARKSMAN
	case "dm":
	{
		[_typeOfUnit] call _backpack;
		_unit addMagazines [_DMriflemag,_defMags];
		[_unit, _DMrifle] call f_fnc_addWeapon;
		_unit addMagazines [_grenade,4];
		_unit addMagazines [_smokegrenade,4];
		_unit addMagazines [_pistolmag,2];
		[_unit, _pistol] call f_fnc_addWeapon;
		_attachments = _attach_dm;
	};

	// LOADOUT: MEDIUM MG GUNNER
	case "mmgg":
	{
		[_typeOfUnit] call _backpack;
		_unit addMagazines [_MMGmag,_defMags_tr];
		_unit addMagazines [_MMGmag_tr,1];
		[_unit, _MMG] call f_fnc_addWeapon;
		_unit addMagazines [_smokegrenade,4];
		_unit addMagazines [_pistolmag,3];
		[_unit, _pistol] call f_fnc_addWeapon;
		_attachments = _attach_mg;
	};

	// LOADOUT: MEDIUM MG ASSISTANT GUNNER
	case "mmgag":
	{
		[_typeOfUnit] call _backpack;
		_unit addMagazines [_riflemag,_defMags];
		_unit addMagazines [_riflemag_tr,2];
		[_unit, _rifle] call f_fnc_addWeapon;
		[_unit, _binos1] call f_fnc_addWeapon;
		_unit addMagazines [_grenade,4];
		_unit addMagazines [_smokegrenade,4];
	};

	// LOADOUT: HEAVY MG GUNNER
	case "hmgg":
	{
		[_typeOfUnit] call _backpack;
		_unit addMagazines [_carbinemag,_defMags];
		_unit addMagazines [_carbinemag_tr,_defMags_tr];
		[_unit, _carbine] call f_fnc_addWeapon;
		_unit addMagazines [_grenade,4];
		_unit addMagazines [_smokegrenade,4];
	};

	// LOADOUT: HEAVY MG ASSISTANT GUNNER
	case "hmgag":
	{
		[_typeOfUnit] call _backpack;
		_unit addMagazines [_carbinemag,_defMags];
		_unit addMagazines [_carbinemag_tr,_defMags_tr];
		[_unit, _carbine] call f_fnc_addWeapon;
		[_unit, _binos1] call f_fnc_addWeapon;
		_unit addMagazines [_grenade,4];
		_unit addMagazines [_smokegrenade,4];
	};

	// LOADOUT: MEDIUM AT GUNNER
	case "matg":
	{	
		_baglarge = selectRandom ["vn_o_pack_03","vn_o_pack_07"];
		[_typeOfUnit] call _backpack;
		_unit addMagazines [_carbinemag,_defMags];
		_unit addMagazines [_carbinemag_tr,_defMags_tr];
		_unit addMagazines [_smokegrenade,4];
		[_unit, _carbine] call f_fnc_addWeapon;
		[_unit, _MAT] call f_fnc_addWeapon;
	};

	// LOADOUT: MEDIUM AT ASSISTANT GUNNER
	case "matag":
	{
		_baglarge = selectRandom ["vn_o_pack_03","vn_o_pack_07"];
		[_typeOfUnit] call _backpack;
		_unit addMagazines [_carbinemag,_defMags];
		_unit addMagazines [_carbinemag_tr,_defMags_tr];
		[_unit, _carbine] call f_fnc_addWeapon;
		[_unit, _binos1] call f_fnc_addWeapon;
		_unit addMagazines [_grenade,4];
		_unit addMagazines [_smokegrenade,4];
	};

	// LOADOUT: HEAVY AT GUNNER
	case "hatg":
	{
		[_typeOfUnit] call _backpack;
		_unit addMagazines [_carbinemag,_defMags];
		[_unit, _carbine] call f_fnc_addWeapon;
		[_unit, _HAT] call f_fnc_addWeapon;
	};

	// LOADOUT: HEAVY AT ASSISTANT GUNNER
	case "hatag":
	{
		[_typeOfUnit] call _backpack;
		_unit addMagazines [_carbinemag,_defMags];
		_unit addMagazines [_carbinemag_tr,_defMags_tr];
		[_unit, _carbine] call f_fnc_addWeapon;
		[_unit, _binos1] call f_fnc_addWeapon;
		_unit addMagazines [_grenade,4];
		_unit addMagazines [_smokegrenade,4];
	};

	// LOADOUT: MORTAR GUNNER
	case "mtrg":
	{
		[_typeOfUnit] call _backpack;
		_unit addMagazines [_carbinemag,_defMags];
		_unit addMagazines [_carbinemag_tr,_defMags_tr];
		[_unit, _carbine] call f_fnc_addWeapon;
		_unit addMagazines [_grenade,4];
		_unit addMagazines [_smokegrenade,4];
	};

	// LOADOUT: MORTAR ASSISTANT GUNNER
	case "mtrag":
	{
		[_typeOfUnit] call _backpack;
		_unit addMagazines [_carbinemag,_defMags];
		_unit addMagazines [_carbinemag_tr,_defMags_tr];
		[_unit, _carbine] call f_fnc_addWeapon;
		_unit addMagazines [_grenade,4];
		_unit addMagazines [_smokegrenade,4];
		[_unit, _binos1] call f_fnc_addWeapon;
	};

	// LOADOUT: MEDIUM SAM GUNNER
	case "msamg":
	{
		[_typeOfUnit] call _backpack;
		_unit addMagazines [_carbinemag,_defMags];
		_unit addMagazines [_carbinemag_tr,_defMags_tr];
		[_unit, _carbine] call f_fnc_addWeapon;
		_unit addMagazines [_grenade,4];
		_unit addMagazines [_smokegrenade,2];
		[_unit, _SAM] call f_fnc_addWeapon;
		
	};

	// LOADOUT: MEDIUM SAM ASSISTANT GUNNER
	case "msamag":
	{
		[_typeOfUnit] call _backpack;
		_unit addMagazines [_carbinemag,_defMags];
		_unit addMagazines [_carbinemag_tr,_defMags_tr];
		[_unit, _carbine] call f_fnc_addWeapon;
		[_unit, _binos1] call f_fnc_addWeapon;
		_unit addMagazines [_grenade,4];
		_unit addMagazines [_smokegrenade,2];
	};

	// LOADOUT: HEAVY SAM GUNNER
	case "hsamg":
	{
		[_typeOfUnit] call _backpack;
		_unit addMagazines [_carbinemag,_defMags];
		_unit addMagazines [_carbinemag_tr,_defMags_tr];
		[_unit, _carbine] call f_fnc_addWeapon;
		_unit addMagazines [_grenade,4];
		_unit addMagazines [_smokegrenade,2];
	};

	// LOADOUT: HEAVY SAM ASSISTANT GUNNER
	case "hsamag":
	{
		[_typeOfUnit] call _backpack;
		_unit addMagazines [_carbinemag,_defMags];
		_unit addMagazines [_carbinemag_tr,_defMags_tr];
		[_unit, _carbine] call f_fnc_addWeapon;
		[_unit, _binos1] call f_fnc_addWeapon;
		_unit addMagazines [_grenade,4];
		_unit addMagazines [_smokegrenade,2];
	};

	// LOADOUT: SNIPER
	case "sn":
	{
		_unit addMagazines [_SNrifleMag,_defMags];
		_unit addMagazines [_SNrifleMag,_defMags_tr];
		[_unit, _SNrifle] call f_fnc_addWeapon;
		_unit addMagazines [_pistolmag,3];
		[_unit, _pistol] call f_fnc_addWeapon;
		_unit addMagazines [_smokegrenade,2];
		_attachments = _attach_sn;
	};

	// LOADOUT: SPOTTER
	case "sp":
	{
		["small"] call _backpack;
		_unit addMagazines [_glriflemag,_defMags];
		_unit addMagazines [_SNrifleMag,_defMags];
		_unit addMagazines [_glriflemag_tr,_defMags_tr];
		_unit addMagazines [_glmag,3];
		_unit addMagazines [_glsmoke,4];
		[_unit, _glrifle] call f_fnc_addWeapon;
		_unit addMagazines [_smokegrenade,2];
		[_unit, _binos1] call f_fnc_addWeapon;
	};

	// LOADOUT: VEHICLE COMMANDER
	case "vc":
	{
		["cc"] call _backpack;
		_unit setUnitTrait ["engineer",true];
		_unit addMagazines [_smgmag,_defMags];
		[_unit, _smg] call f_fnc_addWeapon;
		_unit addMagazines [_smokegrenade,4];
		[_unit, _binos1] call f_fnc_addWeapon;
	};

	// LOADOUT: VEHICLE DRIVER
	case "vd":
	{
		["cc"] call _backpack;
		_unit setUnitTrait ["engineer",true];
		_unit addMagazines [_smgmag,_defMags];
		[_unit, _smg] call f_fnc_addWeapon;
		_unit addMagazines [_smokegrenade,4];
	};

	// LOADOUT: VEHICLE GUNNER
	case "vg":
	{
		_unit addMagazines [_smgmag,_defMags];
		[_unit, _smg] call f_fnc_addWeapon;
		_unit addMagazines [_smokegrenade,4];
	};

	// LOADOUT: AIR VEHICLE PILOTS
	case "pp":
	{
		["cc"] call _backpack;
		_unit setUnitTrait ["engineer",true];
		_unit addMagazines [_smgmag,_defMags];
		[_unit, _smg] call f_fnc_addWeapon;
		_unit addMagazines [_smokegrenade,4];
	};

	// LOADOUT: AIR VEHICLE CREW CHIEF
	case "pcc":
	{
		["cc"] call _backpack;
		_unit setUnitTrait ["engineer",true];
		_unit addMagazines [_smgmag,_defMags];
		[_unit, _smg] call f_fnc_addWeapon;
		_unit addMagazines [_smokegrenade,4];
	};

	// LOADOUT: AIR VEHICLE CREW
	case "pc":
	{
		_unit setUnitTrait ["engineer",true];
		_unit addMagazines [_smgmag,_defMags];
		[_unit, _smg] call f_fnc_addWeapon;
		_unit addMagazines [_smokegrenade,4];
	};

	// LOADOUT: ENGINEER (DEMO)
	case "eng":
	{
		[_typeOfUnit] call _backpack;
		_unit setUnitTrait ["engineer",true];
		_unit setUnitTrait ["explosiveSpecialist",true];
		_unit addItem "MineDetector";
		_unit addMagazines [_carbinemag,_defMags];
		[_unit, _carbine] call f_fnc_addWeapon;
		_unit addMagazines [_smokegrenade,4];
		_unit addMagazines [_grenade,4];
		_unit addMagazines [_satchel,2];
	};

	// LOADOUT: ENGINEER (MINES)
	case "engm":
	{
		[_typeOfUnit] call _backpack;
		_unit setUnitTrait ["engineer",true];
		_unit setUnitTrait ["explosiveSpecialist",true];
		_unit addItem "MineDetector";
		_unit addMagazines [_carbinemag,_defMags];
		[_unit, _carbine] call f_fnc_addWeapon;
		_unit addMagazines [_smokegrenade,4];
		_unit addMagazines [_grenade,4];
		_unit addMagazines [_APmine2,2];
	};

	// LOADOUT: UAV OPERATOR
	case "uav":
	{
		[_typeOfUnit] call _backpack;
		_unit addMagazines [_smgmag,_defMags];
		[_unit, _smg] call f_fnc_addWeapon;
		_unit addMagazines [_smokegrenade,4];
		_unit addMagazines [_grenade,4];
		_unit linkItem _uavterminal;
		_unit addMagazines ["Laserbatteries",4];	// Batteries added for the F3 UAV Recharging component
	};

	// LOADOUT: Diver
	case "div":
	{
		[_typeOfUnit] call _backpack;
		_unit addMagazines [_diverMag1,_defMags];
		_unit addMagazines [_diverMag2,_defMags_tr];
		[_unit, _diverWep] call f_fnc_addWeapon;
		_unit addMagazines [_smokegrenade,6];
		_unit addMagazines [_grenade,4];
	};

	// LOADOUT: RIFLEMAN
	case "r":
	{
		[_typeOfUnit] call _backpack;
		_unit addMagazines [_riflemag,_defMags];
		_unit addMagazines [_riflemag_tr,_defMags_tr];
		[_unit, _rifle] call f_fnc_addWeapon;
		_unit addMagazines [_smokegrenade,6];
		_unit addMagazines [_grenade,4];
	};

// LOADOUT: CARABINEER
	case "car":
	{
		[_typeOfUnit] call _backpack;
		_unit addMagazines [_carbinemag,_defMags];
		_unit addMagazines [_carbinemag_tr,_defMags_tr];
		[_unit, _carbine] call f_fnc_addWeapon;
		_unit addMagazines [_smokegrenade,6];
		_unit addMagazines [_grenade,4];
	};

	// LOADOUT: SUBMACHINEGUNNER
	case "smg":
	{
		[_typeOfUnit] call _backpack;
		_unit addMagazines [_smgmag,_defMags];
		[_unit, _smg] call f_fnc_addWeapon;
		_unit addMagazines [_smokegrenade,6];
		_unit addMagazines [_grenade,4];
	};

	// LOADOUT: GRENADIER
	case "gren":
	{
		["g"] call _backpack;
		_unit addMagazines [_glriflemag,_defMags];
		_unit addMagazines [_glriflemag_tr,_defMags_tr];
		[_unit, _glrifle] call f_fnc_addWeapon;
		_unit addMagazines [_glmag,5];
		_unit addMagazines [_glsmoke,2];
		_unit addMagazines [_glflare,2];
		_unit addMagazines [_smokegrenade,6];
		_unit addMagazines [_grenade,4];
	};

	case "empty": 
	{
		_skipCheck = true;
	};
	
	#include "f_vehicle_loadout.sqf";

	// LOADOUT: DEFAULT/UNDEFINED (use RIFLEMAN)
   default
   {
		_unit addMagazines [_riflemag,_defMags];
		[_unit, _rifle] call f_fnc_addWeapon;

		_unit selectWeapon primaryWeapon _unit;

		if (true) exitWith {diag_log text format ["[F3] DEBUG (f_loadout_sog_east_nva.sqf): Unit = %1. Gear template %2 does not exist!",_unit,_typeOfUnit]};
   };

// END SWITCH FOR DEFINE UNIT TYPE LOADOUTS
};

// Handle weapon attachments
#include "..\..\f\assignGear\f_assignGear_attachments.sqf";


// ENSURE UNIT HAS CORRECT WEAPON SELECTED ON SPAWNING

_unit selectWeapon primaryWeapon _unit;