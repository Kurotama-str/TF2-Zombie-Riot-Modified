#pragma semicolon 1
#pragma newdecls required

#define ULTRA_MODEL				"models/zombie_riot/ultrarasmus/ultrarasmus.mdl"
#define ULTRA_GARGOYLE_MODEL	"models/props_halloween/gargoyle_ghost.mdl"
#define ULTRA_SKELETON_MODEL	"models/bots/skeleton_sniper/skeleton_sniper.mdl"
#define ULTRA_BEAM_MATERIAL		"materials/sprites/laserbeam.vmt"
#define ULTRA_LASER_MATERIAL	"materials/sprites/laser.vmt"
#define ULTRA_HALO_MATERIAL		"materials/sprites/halo01.vmt"
#define ULTRA_PORTAL_SOUND		"misc/halloween/spell_teleport.wav"
#define ULTRA_SKELETON_SOUND	"misc/halloween/skeleton_break.wav"

#define ULTRA_RAID_TIME			500.0

//All times the scaling, about 29 at wave 45
#define ULTRA_STAFF_DAMAGE		42.0	//To punish meleeing him while he isn't stunned
#define ULTRA_ZAP_DAMAGE		20.0
#define ULTRA_BOMB_DAMAGE		40.0
#define ULTRA_PHASE2_TIME		350.0	//Time left
#define ULTRA_PHASE3_TIME		200.0
#define ULTRA_PHASE2_HEALTH		0.67	//Of max health
#define ULTRA_PHASE3_HEALTH		0.34
#define ULTRA_KILL_TIME			30.0	//Given back for each summoned boss
#define ULTRA_HHH_HEALTH		(4.0 / 15.0)	//Of his own max health
#define ULTRA_MONO_HEALTH		(3.0 / 15.0)
#define ULTRA_SUMMON_TIME		3.0		//Portal shows before the boss does
#define ULTRA_MELEE_ARMOR		0.95	//None while stunned
#define ULTRA_RANGED_ARMOR		0.35	//Halved on top of Merasmus' while there are no bridges
#define ULTRA_RANGED_MELEEPHASE	0.7

#define ULTRA_HUD_HEIGHT		1400.0
#define ULTRA_RISE_TIME			8.0
#define ULTRA_INTRO_TIME		7.5		//Talking once up, still invulnerable
#define ULTRA_RISE_MARGIN		60.0	//Players are pushed this far clear of his hitbox while he rises
#define ULTRA_RISE_PUSH			450.0
#define ULTRA_RISE_DEPTH		3450.0	//His head starts just under the bottom of the skybox
#define ULTRA_TURN_SPEED		90.0	//Degrees per second

#define ULTRA_BRIDGE_TIME		10.0		//Then the bridges take 5 more to leave
#define ULTRA_STUN_TIME			12.0

#define ULTRA_HALF_WIDTH		150.0	//Of his hitbox
//A low hitbox on each of his faces, allies can't reach his own middle
#define ULTRA_BRICK_HALF_WIDE	100.0
#define ULTRA_BRICK_HALF_DEEP	20.0
#define ULTRA_BRICK_HEIGHT		60.0
#define ULTRA_MELEE_RANGE		270.0	//Horizontal, from the edge of his hitbox
#define ULTRA_MELEE_TOP			1480.0	//Above where he stands, a little over his head
#define ULTRA_MELEE_KNOCKBACK	900.0
#define ULTRA_ZAP_RANGE			850.0	//Horizontal, about the closest part of the permanent bridges
#define ULTRA_ZAP_TARGETS		6

#define ULTRA_BOMB_COOLDOWN		10.0
#define ULTRA_BOMB_KNOCKBACK	900.0	//Right on top of it, 30% of that at the edge
#define ULTRA_CURSED_CHANCE		0.2		//Per skeleton, a Cursed one instead
#define ULTRA_CURSED_DAMAGE		0.15	//Times the boss' scaling, about the last waves' Cursed
#define ULTRA_BOMB_FLIGHT		2.5
#define ULTRA_BOMB_FUSE			1.0		//After landing
#define ULTRA_BOMB_ARC			600.0

#define ULTRA_LASER_COOLDOWN	18.0
#define ULTRA_LASER_WARNING		2.0
#define ULTRA_LASER_TIME		8.0
#define ULTRA_LASER_PATIENCE	1.0		//Behind a wall this long, it picks someone else
#define ULTRA_LASER_TURN		25.0	//Degrees per second the beam swings after its target
#define ULTRA_LASER_DAMAGE		3.6		//Per 0.1s, times the scaling
#define ULTRA_LASER_CHAOS		0.1		//Of the hit, added as chaos to wear armor down
#define ULTRA_LASER_WIDTH		60.0	//Hit distance from the beam's middle
#define ULTRA_LASER_ALERT		3.0		//Klaxon this long before it picks someone
#define ULTRA_LASER_ALERT_SOUND	"mvm/mvm_cpoint_klaxon.wav"
#define ULTRA_LASER_FIRE_SOUND	"weapons/physcannon/superphys_launch4.wav"

#define ULTRA_PROP_COOLDOWN		45.0

#define ULTRA_SKELETON_COOLDOWN	12.0
#define ULTRA_SKELETON_WAVE		3
#define ULTRA_SKELETON_MAX		14
#define ULTRA_SKELETON_BOSS_MAX	4		//While a summoned boss is alive
#define ULTRA_SKELETON_DAMAGE	7.0
#define ULTRA_SKELETON_HEALTH	200		//Boss max health divided by this
#define ULTRA_SKELETON_HAT		"models/player/items/all_class/merasmus_skull_sniper.mdl"
#define ULTRA_CAR_CHANCE		0.2		//Per summoning, one of them comes in a bumper car
#define ULTRA_CAR_HEALTH		3.0		//Times a skeleton's health
#define ULTRA_DUCK_CHANCE		0.2		//Of those cars, to carry a bonus duck instead of a bomb
#define ULTRA_DUCK_HEALTH		2.5		//Times a skeleton's health
#define ULTRA_CAR_DAMAGE		0.05	//Times the boss' scaling, as the car already hits hard

#define ULTRA_FAKE_DELAY		30.0	//Between fake Bombinomicon barrages

#define ULTRA_WHEEL_COOLDOWN	120.0
#define ULTRA_WHEEL_SPIN		3.0		//Before it lands
#define ULTRA_WHEEL_TIME		8.0
#define ULTRA_WHEEL_DOT			0.5		//Fire and bleed, per half second times the scaling

#define ULTRA_KEEPOUT			500.0	//Monoculus stays this far

static const char g_UltraGargSpawnLines[][] =
{
	"vo/halloween_merasmus/hall2015_garg_spawn_01.mp3",
	"vo/halloween_merasmus/hall2015_garg_spawn_02.mp3",
	"vo/halloween_merasmus/hall2015_garg_spawn_03.mp3",
	"vo/halloween_merasmus/hall2015_garg_spawn_04.mp3",
	"vo/halloween_merasmus/hall2015_garg_spawn_05.mp3",
	"vo/halloween_merasmus/hall2015_garg_spawn_06.mp3"
};

static const char g_UltraGargGoneLines[][] =
{
	"vo/halloween_merasmus/hall2015_garg_gone_01.mp3",
	"vo/halloween_merasmus/hall2015_garg_gone_02.mp3",
	"vo/halloween_merasmus/hall2015_garg_gone_03.mp3",
	"vo/halloween_merasmus/hall2015_garg_gone_05.mp3",
	"vo/halloween_merasmus/hall2015_garg_gone_06.mp3",
	"vo/halloween_merasmus/hall2015_garg_gone_07.mp3",
	"vo/halloween_merasmus/hall2015_garg_gone_08.mp3",
	"vo/halloween_merasmus/hall2015_garg_gone_09.mp3"
};

static const char g_UltraWheelNames[][] =
{
	"Super speed",
	"Super jump",
	"Low gravity",
	"Crits",
	"Ubercharge",
	"Attack frenzy",
	"Jarate",
	"Fire",
	"Bleed",
	"Big heads",
	"Tiny",
	"Curse",
	"Sluggish"
};

//Merasmus' wheel lines for each, "sf12_wheel_<this>"
static const char g_UltraWheelVoice[][] =
{
	"speed",
	"jump",
	"gravity",
	"crits",
	"ubercharge",
	"nonspecific",
	"jarate",
	"fire",
	"bloody",
	"bighead",
	"tinyhead",
	"nonspecific",
	"nonspecific"
};

static const char g_UltraWheelLines[][] =
{
	"vo/halloween_merasmus/sf12_wheel_speed01.mp3",
	"vo/halloween_merasmus/sf12_wheel_jump01.mp3",
	"vo/halloween_merasmus/sf12_wheel_jump02.mp3",
	"vo/halloween_merasmus/sf12_wheel_gravity01.mp3",
	"vo/halloween_merasmus/sf12_wheel_gravity02.mp3",
	"vo/halloween_merasmus/sf12_wheel_gravity03.mp3",
	"vo/halloween_merasmus/sf12_wheel_gravity04.mp3",
	"vo/halloween_merasmus/sf12_wheel_gravity05.mp3",
	"vo/halloween_merasmus/sf12_wheel_crits02.mp3",
	"vo/halloween_merasmus/sf12_wheel_ubercharge01.mp3",
	"vo/halloween_merasmus/sf12_wheel_nonspecific04.mp3",
	"vo/halloween_merasmus/sf12_wheel_jarate01.mp3",
	"vo/halloween_merasmus/sf12_wheel_jarate02.mp3",
	"vo/halloween_merasmus/sf12_wheel_jarate03.mp3",
	"vo/halloween_merasmus/sf12_wheel_jarate04.mp3",
	"vo/halloween_merasmus/sf12_wheel_jarate05.mp3",
	"vo/halloween_merasmus/sf12_wheel_fire01.mp3",
	"vo/halloween_merasmus/sf12_wheel_fire02.mp3",
	"vo/halloween_merasmus/sf12_wheel_fire03.mp3",
	"vo/halloween_merasmus/sf12_wheel_fire04.mp3",
	"vo/halloween_merasmus/sf12_wheel_fire05.mp3",
	"vo/halloween_merasmus/sf12_wheel_bloody01.mp3",
	"vo/halloween_merasmus/sf12_wheel_bloody02.mp3",
	"vo/halloween_merasmus/sf12_wheel_bloody03.mp3",
	"vo/halloween_merasmus/sf12_wheel_bloody04.mp3",
	"vo/halloween_merasmus/sf12_wheel_bloody05.mp3",
	"vo/halloween_merasmus/sf12_wheel_bighead01.mp3",
	"vo/halloween_merasmus/sf12_wheel_bighead02.mp3",
	"vo/halloween_merasmus/sf12_wheel_bighead03.mp3",
	"vo/halloween_merasmus/sf12_wheel_bighead04.mp3",
	"vo/halloween_merasmus/sf12_wheel_bighead05.mp3",
	"vo/halloween_merasmus/sf12_wheel_bighead06.mp3",
	"vo/halloween_merasmus/sf12_wheel_bighead07.mp3",
	"vo/halloween_merasmus/sf12_wheel_tinyhead01.mp3",
	"vo/halloween_merasmus/sf12_wheel_tinyhead02.mp3",
	"vo/halloween_merasmus/sf12_wheel_tinyhead03.mp3",
	"vo/halloween_merasmus/sf12_wheel_tinyhead04.mp3",
	"vo/halloween_merasmus/sf12_wheel_tinyhead05.mp3",
	"vo/halloween_merasmus/sf12_wheel_tinyhead06.mp3",
	"vo/halloween_merasmus/sf12_wheel_spin01.mp3",
	"vo/halloween_merasmus/sf12_wheel_spin02.mp3",
	"vo/halloween_merasmus/sf12_wheel_spin04.mp3",
	"vo/halloween_merasmus/sf12_wheel_spin05.mp3",
	"vo/halloween_merasmus/sf12_wheel_spin06.mp3",
	"vo/halloween_merasmus/sf12_wheel_spin07.mp3",
	"vo/halloween_merasmus/sf12_wheel_spin08.mp3",
	"vo/halloween_merasmus/sf12_wheel_spin09.mp3",
	"vo/halloween_merasmus/sf12_wheel_spin10.mp3",
	"vo/halloween_merasmus/sf12_wheel_spin11.mp3",
	"vo/halloween_merasmus/sf12_wheel_spin12.mp3",
	"vo/halloween_merasmus/sf12_wheel_spin13.mp3",
	"vo/halloween_merasmus/sf12_wheel_spin15.mp3",
	"vo/halloween_merasmus/sf12_wheel_spin18.mp3",
	"vo/halloween_merasmus/sf12_wheel_spin19.mp3",
	"vo/halloween_merasmus/sf12_wheel_spin21.mp3",
	"vo/halloween_merasmus/sf12_wheel_spin22.mp3",
	"vo/halloween_merasmus/sf12_wheel_spin23.mp3",
	"vo/halloween_merasmus/sf12_wheel_spin24.mp3",
	"vo/halloween_merasmus/sf12_wheel_spin25.mp3",
	"vo/halloween_merasmus/sf12_wheel_spin26.mp3"
};

static int i_UltraSkeletonId;
static int i_UltraRef = INVALID_ENT_REFERENCE;
static int i_UltraBrick[4];
static float f_UltraNextBrick;
//Per attacker, so one swing or blast never counts twice
static int i_UltraHitTick[MAXENTITIES];
static int i_UltraBrickTick[MAXENTITIES];
static int i_UltraBrickUsed[MAXENTITIES];
static bool b_UltraForwarding;
static int i_UltraBeam;
static int i_UltraHalo;
static int i_UltraPhase[MAXENTITIES];
static int i_UltraHorsemann[MAXENTITIES];
static int i_UltraMonoculus[MAXENTITIES];
static int i_UltraFake[MAXENTITIES];
static int i_UltraGargoyle[MAXENTITIES];
static int i_UltraLaserTarget[MAXENTITIES];
static int i_UltraSummoning[MAXENTITIES];
static float f_UltraScaling[MAXENTITIES];
static int i_UltraWave[MAXENTITIES];
static float f_UltraRiseEnd[MAXENTITIES];
static float f_UltraIntroEnd[MAXENTITIES];
static float f_UltraLastThink[MAXENTITIES];
static float f_UltraBase[MAXENTITIES][3];
static float f_UltraYaw[MAXENTITIES];
static float f_UltraStunEnd[MAXENTITIES];
static float f_UltraBridgeOff[MAXENTITIES];
static float f_UltraSummonEnd[MAXENTITIES];
static float f_UltraSummonSpot[MAXENTITIES][3];
static float f_UltraNextMelee[MAXENTITIES];
static float f_UltraNextZap[MAXENTITIES];
static float f_UltraNextBomb[MAXENTITIES];
static float f_UltraNextLaser[MAXENTITIES];
static float f_UltraLaserStart[MAXENTITIES];
static float f_UltraLaserTick[MAXENTITIES];
static float f_UltraLaserSound[MAXENTITIES];
static bool b_UltraLaserAlerted[MAXENTITIES];
static float f_UltraLaserBlocked[MAXENTITIES];
static float f_UltraLaserAim[MAXENTITIES][3];
static float f_UltraNextProps[MAXENTITIES];
static float f_UltraNextSkeletons[MAXENTITIES];
static float f_UltraNextFake[MAXENTITIES];
static int i_UltraRiser[MAXENTITIES];
static float f_UltraNextWheel[MAXENTITIES];
static float f_UltraWheelResult[MAXENTITIES];
static int i_UltraWheelLast[MAXENTITIES];

void Ultrarasmus_OnMapStart_NPC()
{
	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Ultrarasmus");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_ultrarasmus");
	strcopy(data.Icon, sizeof(data.Icon), "ultrarasmus");
	data.IconCustom = true;
	data.Flags = MVM_CLASS_FLAG_MINIBOSS|MVM_CLASS_FLAG_ALWAYSCRIT;
	data.Category = Type_Raid;
	data.Func = ClotSummon;
	data.Precache = ClotPrecache;
	NPC_Add(data);

	NPCData skeleton;
	strcopy(skeleton.Name, sizeof(skeleton.Name), "Doubleskulled");
	strcopy(skeleton.Plugin, sizeof(skeleton.Plugin), "npc_ultrarasmus_skeleton");
	strcopy(skeleton.Icon, sizeof(skeleton.Icon), "doubleskulled");
	skeleton.IconCustom = true;
	skeleton.Flags = 0;
	skeleton.Category = Type_Raid;
	skeleton.Func = SkeletonSummon;
	i_UltraSkeletonId = NPC_Add(skeleton);

	NPCData brick;
	strcopy(brick.Name, sizeof(brick.Name), "Ultrarasmus");
	strcopy(brick.Plugin, sizeof(brick.Plugin), "npc_ultrarasmus_brick");
	brick.Category = Type_Hidden;
	brick.Func = BrickSummon;
	NPC_Add(brick);
}

static void ClotPrecache()
{
	//His bombs, props and voice are Merasmus'
	Merasmus_PrecacheAssets();
	PrecacheModel(ULTRA_MODEL);
	PrecacheModel(ULTRA_SKELETON_MODEL);
	PrecacheModel(ULTRA_SKELETON_HAT);
	PrecacheModel(ULTRA_BEAM_MATERIAL);
	i_UltraBeam = PrecacheModel(ULTRA_LASER_MATERIAL);
	i_UltraHalo = PrecacheModel(ULTRA_HALO_MATERIAL);
	PrecacheSound(ULTRA_PORTAL_SOUND);
	PrecacheSoundArray(g_DefaultLaserLaunchSound);
	PrecacheSound(ULTRA_LASER_ALERT_SOUND);
	PrecacheSound(ULTRA_LASER_FIRE_SOUND);
	PrecacheSoundCustom(g_RuinaLaserLoop[0]);
	PrecacheSound(ULTRA_SKELETON_SOUND);
	PrecacheParticleSystem("eyeboss_tp_vortex");
	PrecacheParticleSystem("merasmus_spawn");

	PrecacheModel(ULTRA_GARGOYLE_MODEL);
	Ultrarasmus_WheelStatuses();
	for(int i; i < sizeof(g_UltraWheelLines); i++)
	{
		PrecacheSound(g_UltraWheelLines[i]);
	}
	for(int i; i < sizeof(g_UltraGargSpawnLines); i++)
	{
		PrecacheSound(g_UltraGargSpawnLines[i]);
	}
	for(int i; i < sizeof(g_UltraGargGoneLines); i++)
	{
		PrecacheSound(g_UltraGargGoneLines[i]);
	}
}

static void Ultrarasmus_WheelStatuses()
{
	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), "Wheel Speed");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "SPD");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	data.DamageTakenMulti			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.MovementspeedModifPlayer	= 1.4;
	data.JumpBoostModifPlayer		= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive					= true;
	data.ShouldScaleWithPlayerCount	= false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Wheel Jump");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "JMP");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	data.DamageTakenMulti			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.MovementspeedModifPlayer	= -1.0;
	data.JumpBoostModifPlayer		= 2.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive					= true;
	data.ShouldScaleWithPlayerCount	= false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Wheel Crits");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "CRIT");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	data.DamageTakenMulti			= -1.0;
	data.DamageDealMulti			= 0.5;
	data.MovementspeedModif			= -1.0;
	data.MovementspeedModifPlayer	= -1.0;
	data.JumpBoostModifPlayer		= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive					= true;
	data.ShouldScaleWithPlayerCount	= false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Wheel Frenzy");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "FRZ");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	data.DamageTakenMulti			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.MovementspeedModifPlayer	= -1.0;
	data.JumpBoostModifPlayer		= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.AttackspeedBuff			= (1.0 / 1.5);
	data.Positive					= true;
	data.ShouldScaleWithPlayerCount	= false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Wheel Jarate");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "PISS");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	data.DamageTakenMulti			= 0.35;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.MovementspeedModifPlayer	= -1.0;
	data.JumpBoostModifPlayer		= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive					= false;
	data.ShouldScaleWithPlayerCount	= false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Wheel Tiny");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "TINY");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	data.DamageTakenMulti			= 1.2;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.MovementspeedModifPlayer	= 1.2;
	data.JumpBoostModifPlayer		= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive					= true;
	data.ShouldScaleWithPlayerCount	= false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Wheel Curse");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "CRS");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	data.DamageTakenMulti			= -1.0;
	data.DamageDealMulti			= 0.7;
	data.MovementspeedModif			= -1.0;
	data.MovementspeedModifPlayer	= -1.0;
	data.JumpBoostModifPlayer		= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive					= false;
	data.ShouldScaleWithPlayerCount	= false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	StatusEffect_AddGlobal(data);

	strcopy(data.BuffName, sizeof(data.BuffName), "Wheel Sluggish");
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "SLG");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	data.DamageTakenMulti			= -1.0;
	data.DamageDealMulti			= -1.0;
	data.MovementspeedModif			= -1.0;
	data.MovementspeedModifPlayer	= 0.65;
	data.JumpBoostModifPlayer		= -1.0;
	data.AttackspeedBuff			= -1.0;
	data.Positive					= false;
	data.ShouldScaleWithPlayerCount	= false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	StatusEffect_AddGlobal(data);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3], int team, const char[] data)
{
	return Ultrarasmus(vecPos, vecAng, team, data);
}

static any BrickSummon(int client, float vecPos[3], float vecAng[3], int team)
{
	float bounds[3] = {ULTRA_BRICK_HALF_WIDE, ULTRA_BRICK_HALF_DEEP, ULTRA_BRICK_HEIGHT};
	CClotBody npc = CClotBody(vecPos, vecAng, ULTRA_SKELETON_MODEL, "1.0", "100000000", team, false, false, _, _, bounds);

	int entity = npc.index;
	SetEntityRenderMode(entity, RENDER_NONE);
	b_NoHealthbar[entity] = 1;
	b_BoundingBoxVariant[entity] = BBV_DontAlter;
	i_NpcWeight[entity] = 999;
	b_ThisNpcIsImmuneToNuke[entity] = true;
	b_NoKnockbackFromSources[entity] = true;
	b_NoGravity[entity] = true;
	b_DoNotUnStuck[entity] = true;
	f_NoUnstuckVariousReasons[entity] = FAR_FUTURE;
	i_npcspawnprotection[entity] = NPC_SPAWNPROT_OFF;
	b_NpcIgnoresTowerDefense[entity] = true;
	npc.m_bDissapearOnDeath = true;
	npc.m_iBleedType = 0;
	npc.m_iStepNoiseType = 0;
	npc.m_iNpcStepVariation = 0;
	npc.m_flSpeed = 0.0;

	func_NPCDeath[entity] = INVALID_FUNCTION;
	func_NPCThink[entity] = Ultrarasmus_BrickThink;
	func_NPCOnTakeDamage[entity] = INVALID_FUNCTION;

	//It has no health of its own, so it takes none of the usual damage handling
	SDKUnhook(entity, SDKHook_OnTakeDamage, NPC_OnTakeDamage);
	SDKUnhook(entity, SDKHook_OnTakeDamagePost, NPC_OnTakeDamage_Post);
	SDKHook(entity, SDKHook_OnTakeDamage, Ultrarasmus_BrickDamage);

	b_ThisEntityIgnored[entity] = true;
	b_NpcIsInvulnerable[entity] = true;
	return npc;
}

//Same kind of NPC as him, traces pass through a stationary one
static void Ultrarasmus_BrickThink(int iNPC)
{
	CClotBody npc = view_as<CClotBody>(iNPC);
	npc.SetVelocity({0.0, 0.0, 0.0});
	npc.Update();
}

//Passes hits on to him untouched, so armour and bonuses only count once
static Action Ultrarasmus_BrickDamage(int victim, int &attacker, int &inflictor, float &damage, int &damagetype, int &weapon, float damageForce[3], float damagePosition[3], int damagecustom)
{
	//Map triggers must not hurt him through this
	bool passOn = Ultrarasmus_Get() != -1 && !b_NpcIsInvulnerable[victim]
		&& attacker > 0 && (attacker <= MaxClients || (attacker < MAXENTITIES && !b_NpcHasDied[attacker]));

	if(passOn)
	{
		//Only one brick counts for the same attacker at once
		int tick = GetGameTickCount();
		if(i_UltraBrickTick[attacker] != tick || i_UltraBrickUsed[attacker] == victim)
		{
			i_UltraBrickTick[attacker] = tick;
			i_UltraBrickUsed[attacker] = victim;

			//A frame later, to know whether the same hit also reached him directly
			DataPack pack = new DataPack();
			pack.WriteCell(tick);
			pack.WriteCell(EntIndexToEntRef(attacker));
			pack.WriteCell(inflictor > 0 ? EntIndexToEntRef(inflictor) : -1);
			pack.WriteCell(weapon > 0 ? EntIndexToEntRef(weapon) : -1);
			pack.WriteFloat(damage);
			pack.WriteCell(damagetype);
			pack.WriteCell(i_HexCustomDamageTypes[victim]);
			pack.WriteFloatArray(damageForce, 3);
			pack.WriteFloatArray(damagePosition, 3);
			RequestFrame(Ultrarasmus_BrickForward, pack);
		}
	}

	damage = 0.0;
	return Plugin_Handled;
}

static void Ultrarasmus_BrickForward(DataPack pack)
{
	pack.Reset();
	int tick = pack.ReadCell();
	int attacker = EntRefToEntIndex(pack.ReadCell());
	int inflictor = EntRefToEntIndex(pack.ReadCell());
	int weapon = EntRefToEntIndex(pack.ReadCell());
	float damage = pack.ReadFloat();
	int damagetype = pack.ReadCell();
	int hex = pack.ReadCell();
	float force[3], pos[3];
	pack.ReadFloatArray(force, 3);
	pack.ReadFloatArray(pos, 3);
	delete pack;

	int boss = Ultrarasmus_Get();
	if(boss == -1 || attacker <= 0 || !IsValidEntity(attacker) || i_UltraHitTick[attacker] == tick)
		return;

	//Projectiles may be gone by now
	if(inflictor <= 0 || !IsValidEntity(inflictor))
		inflictor = attacker;

	if(weapon <= 0 || !IsValidEntity(weapon))
		weapon = -1;

	int previous = i_HexCustomDamageTypes[boss];
	i_HexCustomDamageTypes[boss] = hex;
	b_UltraForwarding = true;
	SDKHooks_TakeDamage(boss, inflictor, attacker, damage, damagetype, weapon, force, pos, false);
	b_UltraForwarding = false;
	i_HexCustomDamageTypes[boss] = previous;
}

//Puts a brick on the floor by each of his faces
static void Ultrarasmus_Bricks(int entity)
{
	if(f_UltraNextBrick > GetGameTime())
		return;

	f_UltraNextBrick = GetGameTime() + 0.2;

	for(int i; i < sizeof(i_UltraBrick); i++)
	{
		//Hitboxes can't rotate, so they stay on the map's axes rather than follow his facing
		int axis = i % 2;
		float side = i < 2 ? 1.0 : -1.0;

		int brick = EntRefToEntIndex(i_UltraBrick[i]);
		if(!IsValidEntity(brick) || b_NpcHasDied[brick])
		{
			float ang[3], origin[3];
			origin = f_UltraBase[entity];
			brick = NPC_CreateByName("npc_ultrarasmus_brick", -1, origin, ang, GetTeam(entity));
			if(brick == -1)
				continue;

			i_UltraBrick[i] = EntIndexToEntRef(brick);
			Ultrarasmus_BrickBounds(brick, axis);
		}

		float point[3], ground[3];
		point = f_UltraBase[entity];
		point[axis] += side * (ULTRA_HALF_WIDTH + ULTRA_BRICK_HALF_DEEP);
		point[2] += 600.0;

		//The nav stays when the bridges leave, so both it and something solid are needed
		bool active = !b_NpcIsInvulnerable[entity] && Monoculus_AboveNav(point);
		if(active)
		{
			Monoculus_FindGround(point, ground);
			SDKCall_SetLocalOrigin(brick, ground);
		}
		else
		{
			SDKCall_SetLocalOrigin(brick, f_UltraBase[entity]);
		}

		b_ThisEntityIgnored[brick] = !active;
		b_NpcIsInvulnerable[brick] = !active;
	}
}

//axis is the one pointing away from him, the brick is thin that way
static void Ultrarasmus_BrickBounds(int brick, int axis)
{
	float maxs[3], mins[3];
	maxs[axis] = ULTRA_BRICK_HALF_DEEP;
	maxs[1 - axis] = ULTRA_BRICK_HALF_WIDE;
	maxs[2] = ULTRA_BRICK_HEIGHT;
	mins[0] = -maxs[0];
	mins[1] = -maxs[1];

	f3_CustomMinMaxBoundingBox[brick] = maxs;
	SetEntPropVector(brick, Prop_Data, "m_vecMaxsPreScaled", maxs);
	SetEntPropVector(brick, Prop_Data, "m_vecMinsPreScaled", mins);
	view_as<CClotBody>(brick).UpdateCollisionBox();
	SetEntPropVector(brick, Prop_Data, "m_vecMaxsPreScaled", view_as<float>({1.0, 1.0, 2.0}));
	SetEntPropVector(brick, Prop_Data, "m_vecMinsPreScaled", view_as<float>({-1.0, -1.0, 0.0}));
}

static void Ultrarasmus_RemoveBricks()
{
	for(int i; i < sizeof(i_UltraBrick); i++)
	{
		int brick = EntRefToEntIndex(i_UltraBrick[i]);
		if(IsValidEntity(brick) && !b_NpcHasDied[brick])
			SmiteNpcToDeath(brick);

		i_UltraBrick[i] = INVALID_ENT_REFERENCE;
	}
}

static any SkeletonSummon(int client, float vecPos[3], float vecAng[3], int team)
{
	return UltraSkeleton(vecPos, vecAng, team);
}

static int Ultrarasmus_Get()
{
	int entity = EntRefToEntIndex(i_UltraRef);
	return (IsValidEntity(entity) && !b_NpcHasDied[entity]) ? entity : -1;
}

bool Ultrarasmus_Active()
{
	return Ultrarasmus_Get() != -1;
}

bool Ultrarasmus_Is(int entity)
{
	return entity == Ultrarasmus_Get();
}

//Pushes a flyer's spot away from him
void Ultrarasmus_KeepOut(float pos[3])
{
	int entity = Ultrarasmus_Get();
	if(entity == -1)
		return;

	float x = pos[0] - f_UltraBase[entity][0];
	float y = pos[1] - f_UltraBase[entity][1];
	float length = SquareRoot(x * x + y * y);
	if(length >= ULTRA_KEEPOUT)
		return;

	if(length < 1.0)
	{
		x = 1.0;
		length = 1.0;
	}

	pos[0] = f_UltraBase[entity][0] + x * ULTRA_KEEPOUT / length;
	pos[1] = f_UltraBase[entity][1] + y * ULTRA_KEEPOUT / length;
}

static void Ultrarasmus_Say(const char[] message)
{
	CPrintToChatAll("{green}Ultrarasmus{default}: %s", message);
}

//Spoken once he's up, before the fight starts
static const char g_UltraIntro[][] =
{
	"{green}Merasmus(?){default}: I'm not done yet with you, mortal. You will pay for your insolence!",
	"{green}Ultra Merasmus{default}: Fear the wrath of {haunted}ULTRA MERASMUS{default}!",
	"{crimson}Bombinomicon{default}: Heh, that's Ultrarasmus if you will.",
	"{green}Ultrarasmus{default}: Shut up! *Ahem* Anyway, let the final battle begin!"
};
static const float g_UltraIntroTime[] = {0.1, 2.1, 4.1, 6.1};

static Action Ultrarasmus_IntroTimer(Handle timer, DataPack pack)
{
	pack.Reset();
	if(IsValidEntity(EntRefToEntIndex(pack.ReadCell())))
		CPrintToChatAll(g_UltraIntro[pack.ReadCell()]);

	return Plugin_Stop;
}

methodmap Ultrarasmus < CClotBody
{
	public Ultrarasmus(float vecPos[3], float vecAng[3], int ally, const char[] data)
	{
		float bounds[3] = {ULTRA_HALF_WIDTH, ULTRA_HALF_WIDTH, 1400.0};
		Ultrarasmus npc = view_as<Ultrarasmus>(CClotBody(vecPos, vecAng, ULTRA_MODEL, "1.0", "15000000", ally, false, true, .CustomThreeDimensions = bounds));

		int entity = npc.index;
		//Lag compensation would otherwise shrink the hull to a small box at his feet on every shot
		b_BoundingBoxVariant[entity] = BBV_DontAlter;
		//He never moves, so build the hull the engine traces against once here
		float mins[3], prescaled[3];
		mins[0] = -bounds[0];
		mins[1] = -bounds[1];
		SetEntPropVector(entity, Prop_Data, "m_vecMaxsPreScaled", bounds);
		SetEntPropVector(entity, Prop_Data, "m_vecMinsPreScaled", mins);
		npc.UpdateCollisionBox();
		prescaled = view_as<float>({1.0, 1.0, 2.0});
		SetEntPropVector(entity, Prop_Data, "m_vecMaxsPreScaled", prescaled);
		prescaled = view_as<float>({-1.0, -1.0, 0.0});
		SetEntPropVector(entity, Prop_Data, "m_vecMinsPreScaled", prescaled);
		i_NpcWeight[entity] = 999;
		//Health bar above his head rather than at his feet
		f_ExtraOffsetNpcHudAbove[entity] = ULTRA_HUD_HEIGHT;
		npc.m_iBleedType = BLEEDTYPE_NORMAL;
		npc.m_iStepNoiseType = 0;
		npc.m_iNpcStepVariation = 0;
		npc.m_bDissapearOnDeath = true;
		npc.m_bThisNpcIsABoss = true;
		b_thisNpcIsARaid[entity] = true;
		//Stands under the arena, where the out of map check would keep spawn protection on forever
		i_npcspawnprotection[entity] = NPC_SPAWNPROT_OFF;
		b_NpcIgnoresTowerDefense[entity] = true;
		npc.m_flMeleeArmor = ULTRA_MELEE_ARMOR;
		npc.m_flRangedArmor = ULTRA_RANGED_ARMOR;

		b_NoGravity[entity] = true;
		b_DoNotUnStuck[entity] = true;
		f_NoUnstuckVariousReasons[entity] = FAR_FUTURE;
		b_NoKnockbackFromSources[entity] = true;
		ApplyStatusEffect(entity, entity, "Clear Head", 999999.0);
		ApplyStatusEffect(entity, entity, "Solid Stance", 999999.0);
		ApplyStatusEffect(entity, entity, "Fluid Movement", 999999.0);

		func_NPCDeath[entity] = view_as<Function>(Ultrarasmus_NPCDeath);
		func_NPCOnTakeDamage[entity] = view_as<Function>(Ultrarasmus_OnTakeDamage);
		func_NPCThink[entity] = view_as<Function>(Ultrarasmus_ClotThink);
		func_NPCFuncWin[entity] = view_as<Function>(Ultrarasmus_Win);

		//Data: "sc45" sets the wave, "pos0,0,-608" where he stands, else the map's zr_ultrarasmus
		float wave = float(Waves_GetRoundScale()+1);
		float base[3];
		base = vecPos;
		int spot = Monoculus_FindTarget("zr_ultrarasmus");
		if(spot != -1)
			GetEntPropVector(spot, Prop_Data, "m_vecAbsOrigin", base);

		char buffers[4][64];
		int count = ExplodeString(data, ";", buffers, sizeof(buffers), sizeof(buffers[]));
		for(int i; i < count; i++)
		{
			if(!StrContains(buffers[i], "sc"))
			{
				ReplaceString(buffers[i], sizeof(buffers[]), "sc", "");
				wave = StringToFloat(buffers[i]);
			}
			else if(!StrContains(buffers[i], "pos"))
			{
				ReplaceString(buffers[i], sizeof(buffers[]), "pos", "");
				char coords[3][16];
				if(ExplodeString(buffers[i], ",", coords, sizeof(coords), sizeof(coords[])) == 3)
				{
					for(int a; a < 3; a++)
						base[a] = StringToFloat(coords[a]);
				}
			}
		}

		float gameTime = GetGameTime();
		i_UltraRef = EntIndexToEntRef(entity);
		for(int i; i < sizeof(i_UltraBrick); i++)
			i_UltraBrick[i] = INVALID_ENT_REFERENCE;
		f_UltraNextBrick = 0.0;
		f_UltraScaling[entity] = Merasmus_WaveScaling(wave);
		i_UltraWave[entity] = RoundToNearest(wave);
		f_UltraBase[entity] = base;
		f_UltraYaw[entity] = vecAng[1];
		f_UltraRiseEnd[entity] = gameTime + ULTRA_RISE_TIME;
		f_UltraIntroEnd[entity] = 0.0;
		f_UltraLastThink[entity] = gameTime;
		i_UltraPhase[entity] = 1;
		i_UltraHorsemann[entity] = INVALID_ENT_REFERENCE;
		i_UltraMonoculus[entity] = INVALID_ENT_REFERENCE;
		i_UltraFake[entity] = INVALID_ENT_REFERENCE;
		i_UltraGargoyle[entity] = INVALID_ENT_REFERENCE;
		i_UltraLaserTarget[entity] = 0;
		i_UltraSummoning[entity] = 0;
		f_UltraStunEnd[entity] = 0.0;
		f_UltraBridgeOff[entity] = 0.0;
		f_UltraSummonEnd[entity] = 0.0;
		f_UltraNextFake[entity] = 0.0;
		//Counted from when he's up, kills giving time back don't move it
		f_UltraNextWheel[entity] = gameTime + ULTRA_RISE_TIME + ULTRA_INTRO_TIME + ULTRA_WHEEL_COOLDOWN;
		f_UltraWheelResult[entity] = 0.0;
		i_UltraWheelLast[entity] = -1;
		Ultrarasmus_ResetAttacks(entity, ULTRA_RISE_TIME + ULTRA_INTRO_TIME);

		RaidBossActive = EntIndexToEntRef(entity);
		RaidModeScaling = f_UltraScaling[entity];
		RaidModeTime = gameTime + ULTRA_RAID_TIME;
		RaidAllowsBuildings = false;
		RaidAllowLastman = true;
		RemoveAllDamageAddition();

		b_NpcIsInvulnerable[entity] = true;

		//He's already in place, hidden, while a stand-in rises: a prop, so the pit's triggers don't care
		SDKCall_SetLocalOrigin(entity, base);
		SetEntityRenderMode(entity, RENDER_NONE);
		b_NoHealthbar[entity] = 1;
		b_ThisEntityIgnored[entity] = true;
		i_UltraRiser[entity] = Ultrarasmus_Riser(base, vecAng[1]);

		CreateEarthquake(base, ULTRA_RISE_TIME, 4000.0, 10.0, 5.0);

		int activity = npc.LookupActivity("ACT_MP_STAND_MELEE");
		if(activity > 0)
			npc.StartActivity(activity);

		npc.m_flSpeed = 0.0;
		npc.StopPathing();

		EmitGameSoundToAll("Halloween.MerasmusAppears");
		ExcuteRelay("arena_inwalls_start");
		return npc;
	}
}

static void Ultrarasmus_ResetAttacks(int entity, float delay)
{
	float gameTime = GetGameTime() + delay;
	f_UltraNextMelee[entity] = gameTime;
	f_UltraNextZap[entity] = gameTime + 6.0;
	f_UltraNextBomb[entity] = gameTime + 4.0;
	f_UltraNextLaser[entity] = gameTime + 12.0;
	b_UltraLaserAlerted[entity] = false;
	f_UltraNextProps[entity] = gameTime + 25.0;
	f_UltraNextSkeletons[entity] = gameTime + 3.0;
}

static void Ultrarasmus_Win(int entity)
{
	func_NPCThink[entity] = INVALID_FUNCTION;
}

//Puts one wheel effect on every player
static void Ultrarasmus_WheelApply(int effect)
{
	int boss = Ultrarasmus_Get();
	float scaling = boss == -1 ? Merasmus_WaveScaling(45.0) : f_UltraScaling[boss];

	for(int client = 1; client <= MaxClients; client++)
	{
		if(!Monoculus_ValidPlayer(client))
			continue;

		int attacker = boss == -1 ? 0 : boss;
		switch(effect)
		{
			case 0:
				ApplyStatusEffect(client, client, "Wheel Speed", ULTRA_WHEEL_TIME);

			case 1:
				ApplyStatusEffect(client, client, "Wheel Jump", ULTRA_WHEEL_TIME);

			case 2:
				ApplyStatusEffect(client, client, "Unstable Umbral Rift", ULTRA_WHEEL_TIME);

			case 3:
				ApplyStatusEffect(client, client, "Wheel Crits", ULTRA_WHEEL_TIME);

			case 4:
				ApplyStatusEffect(client, client, "UBERCHARGED", ULTRA_WHEEL_TIME);

			case 5:
				ApplyStatusEffect(client, client, "Wheel Frenzy", ULTRA_WHEEL_TIME);

			case 6:
				ApplyStatusEffect(client, client, "Wheel Jarate", ULTRA_WHEEL_TIME);

			case 7:
				NPC_Ignite(client, attacker, ULTRA_WHEEL_TIME, -1, ULTRA_WHEEL_DOT * scaling);

			case 8:
				StartBleedingTimer(client, attacker, ULTRA_WHEEL_DOT * scaling, RoundToNearest(ULTRA_WHEEL_TIME * 2.0), -1, DMG_CLUB);

			case 9:
			{
				TF2Attrib_AddCustomPlayerAttribute(client, "head scale", 3.0, ULTRA_WHEEL_TIME);
				TF2Attrib_AddCustomPlayerAttribute(client, "voice pitch scale", 0.6, ULTRA_WHEEL_TIME);
			}
			case 10:
			{
				TF2_AddCondition(client, TFCond_HalloweenTiny, ULTRA_WHEEL_TIME);
				ApplyStatusEffect(client, client, "Wheel Tiny", ULTRA_WHEEL_TIME);
			}
			case 11:
				ApplyStatusEffect(client, client, "Wheel Curse", ULTRA_WHEEL_TIME);

			case 12:
				ApplyStatusEffect(client, client, "Wheel Sluggish", ULTRA_WHEEL_TIME);
		}
	}

	//One of this effect's lines
	char prefix[64];
	FormatEx(prefix, sizeof(prefix), "sf12_wheel_%s", g_UltraWheelVoice[effect]);
	Ultrarasmus_WheelLine(prefix);
	CPrintToChatAll("{purple}The wheel{default}: %s!", g_UltraWheelNames[effect]);
}

static void Ultrarasmus_WheelLine(const char[] prefix)
{
	int matches[sizeof(g_UltraWheelLines)];
	int count;
	for(int i; i < sizeof(g_UltraWheelLines); i++)
	{
		if(StrContains(g_UltraWheelLines[i], prefix) != -1)
			matches[count++] = i;
	}

	if(count)
		EmitSoundToAll(g_UltraWheelLines[matches[GetRandomInt(0, count - 1)]]);
}

static void Ultrarasmus_WheelThink(int entity)
{
	float gameTime = GetGameTime();
	if(f_UltraWheelResult[entity])
	{
		if(f_UltraWheelResult[entity] > gameTime)
			return;

		f_UltraWheelResult[entity] = 0.0;

		//Never the same one twice in a row
		int effect;
		do
		{
			effect = GetRandomInt(0, sizeof(g_UltraWheelNames) - 1);
		}
		while(effect == i_UltraWheelLast[entity]);

		i_UltraWheelLast[entity] = effect;
		Ultrarasmus_WheelApply(effect);
		return;
	}

	if(f_UltraNextWheel[entity] > gameTime)
		return;

	f_UltraNextWheel[entity] += ULTRA_WHEEL_COOLDOWN;
	f_UltraWheelResult[entity] = gameTime + ULTRA_WHEEL_SPIN;
	Ultrarasmus_WheelLine("sf12_wheel_spin");
}

//sm_ultra_wheel 1-13
public Action Command_UltraWheel(int client, int args)
{
	if(Ultrarasmus_Get() == -1)
	{
		ReplyToCommand(client, "[SM] Spawn Ultrarasmus first.");
		return Plugin_Handled;
	}

	char buffer[8];
	GetCmdArg(1, buffer, sizeof(buffer));
	int effect = StringToInt(buffer) - 1;
	if(effect < 0 || effect >= sizeof(g_UltraWheelNames))
	{
		for(int i; i < sizeof(g_UltraWheelNames); i++)
		{
			ReplyToCommand(client, "%d: %s", i + 1, g_UltraWheelNames[i]);
		}
		return Plugin_Handled;
	}

	Ultrarasmus_WheelApply(effect);
	return Plugin_Handled;
}

static void Ultrarasmus_ClotThink(int iNPC)
{
	Ultrarasmus npc = view_as<Ultrarasmus>(iNPC);
	float gameTime = GetGameTime();
	float delta = fmin(gameTime - f_UltraLastThink[iNPC], 0.1);
	f_UltraLastThink[iNPC] = gameTime;

	if(RaidModeTime < gameTime)
	{
		DeleteAndRemoveAllNpcs = 8.0;
		mp_bonusroundtime.IntValue = (10 * 2);
		ForcePlayerLoss(false);
		RaidBossActive = INVALID_ENT_REFERENCE;
		func_NPCThink[iNPC] = INVALID_FUNCTION;
		return;
	}

	npc.SetVelocity({0.0, 0.0, 0.0});
	npc.Update();

	Ultrarasmus_Bricks(iNPC);

	if(f_UltraRiseEnd[iNPC])
	{
		Ultrarasmus_Rise(npc, delta);
		return;
	}

	SDKCall_SetLocalOrigin(iNPC, f_UltraBase[iNPC]);
	if(f_UltraIntroEnd[iNPC])
	{
		//The timer waits for him to finish talking
		RaidModeTime += delta;
		if(f_UltraIntroEnd[iNPC] < gameTime)
		{
			f_UltraIntroEnd[iNPC] = 0.0;
			b_NpcIsInvulnerable[iNPC] = false;
		}
		return;
	}

	Ultrarasmus_SummonedThink(npc);
	Ultrarasmus_WheelThink(iNPC);

	if(f_UltraStunEnd[iNPC])
	{
		Ultrarasmus_StunThink(npc);
		return;
	}

	if(f_UltraSummonEnd[iNPC])
	{
		if(f_UltraSummonEnd[iNPC] < gameTime)
			Ultrarasmus_FinishSummon(npc);

		return;
	}

	if(Ultrarasmus_PhaseThink(npc))
		return;

	Ultrarasmus_Face(npc, delta);
	Ultrarasmus_Melee(npc);
	Ultrarasmus_Skeletons(npc);
	Ultrarasmus_Props(npc);

	if(i_UltraLaserTarget[iNPC])
	{
		Ultrarasmus_LaserThink(npc);
		return;
	}

	if(!b_UltraLaserAlerted[iNPC] && f_UltraNextLaser[iNPC] - ULTRA_LASER_ALERT < gameTime)
	{
		b_UltraLaserAlerted[iNPC] = true;
		EmitSoundToAll(ULTRA_LASER_ALERT_SOUND);
	}

	if(f_UltraNextLaser[iNPC] < gameTime)
	{
		b_UltraLaserAlerted[iNPC] = false;
		Ultrarasmus_LaserStart(npc);
		return;
	}

	if(f_UltraNextZap[iNPC] < gameTime)
		Ultrarasmus_Zap(npc);

	if(f_UltraNextBomb[iNPC] < gameTime)
	{
		f_UltraNextBomb[iNPC] = gameTime + ULTRA_BOMB_COOLDOWN;
		Ultrarasmus_Bombs(npc);
	}
}

//Green tint
static void Ultrarasmus_Ghostly(int entity)
{
	SetEntityRenderMode(entity, RENDER_NORMAL);
	SetEntityRenderColor(entity, 130, 255, 130, 255);
}

static int Ultrarasmus_Riser(const float base[3], float yaw)
{
	int prop = CreateEntityByName("prop_dynamic_override");
	if(!IsValidEntity(prop))
		return INVALID_ENT_REFERENCE;

	float pos[3], angles[3];
	pos = base;
	pos[2] -= ULTRA_RISE_DEPTH;
	angles[1] = yaw;

	DispatchKeyValue(prop, "model", ULTRA_MODEL);
	DispatchKeyValue(prop, "solid", "0");
	DispatchKeyValueVector(prop, "origin", pos);
	DispatchKeyValueVector(prop, "angles", angles);
	DispatchSpawn(prop);
	//Starts outside the map, sent to everyone regardless
	SetEdictFlags(prop, GetEdictFlags(prop) | FL_EDICT_ALWAYS);

	Ultrarasmus_Ghostly(prop);

	SetVariantString("Stand_MELEE");
	AcceptEntityInput(prop, "SetAnimation");
	return EntIndexToEntRef(prop);
}

static void Ultrarasmus_RemoveRiser(int entity)
{
	int prop = EntRefToEntIndex(i_UltraRiser[entity]);
	i_UltraRiser[entity] = INVALID_ENT_REFERENCE;
	if(IsValidEntity(prop))
		RemoveEntity(prop);
}

static void Ultrarasmus_Rise(Ultrarasmus npc, float delta)
{
	int entity = npc.index;
	float left = f_UltraRiseEnd[entity] - GetGameTime();

	float pos[3];
	pos = f_UltraBase[entity];
	pos[2] -= ULTRA_RISE_DEPTH * fmax(left, 0.0) / ULTRA_RISE_TIME;
	int prop = EntRefToEntIndex(i_UltraRiser[entity]);
	if(IsValidEntity(prop))
		TeleportEntity(prop, pos, NULL_VECTOR, NULL_VECTOR);

	//The timer waits for him
	RaidModeTime += delta;

	Ultrarasmus_ClearSpot(entity);

	if(left > 0.0)
		return;

	f_UltraRiseEnd[entity] = 0.0;
	f_UltraIntroEnd[entity] = GetGameTime() + ULTRA_INTRO_TIME;
	for(int i; i < sizeof(g_UltraIntro); i++)
	{
		DataPack pack;
		CreateDataTimer(g_UltraIntroTime[i], Ultrarasmus_IntroTimer, pack, TIMER_FLAG_NO_MAPCHANGE);
		pack.WriteCell(EntIndexToEntRef(entity));
		pack.WriteCell(i);
	}
	//Swap the stand-in for the real one
	Ultrarasmus_RemoveRiser(entity);
	Ultrarasmus_Ghostly(entity);
	b_NoHealthbar[entity] = 0;
	b_ThisEntityIgnored[entity] = false;
	npc.m_iTeamGlow = TF2_CreateGlow(entity);
	npc.m_bTeamGlowDefault = false;
	SetVariantColor(view_as<int>({100, 255, 100, 200}));
	AcceptEntityInput(npc.m_iTeamGlow, "SetGlowColor");

	npc.AddGesture("ACT_SHIELD_UP");
}

static int Ultrarasmus_Players(int players[MAXPLAYERS])
{
	int count;
	for(int client = 1; client <= MaxClients; client++)
	{
		if(Monoculus_ValidPlayer(client))
			players[count++] = client;
	}
	return count;
}

static void Ultrarasmus_TurnTo(Ultrarasmus npc, const float point[3], float delta)
{
	int entity = npc.index;
	float direction[3], angles[3];
	MakeVectorFromPoints(f_UltraBase[entity], point, direction);
	GetVectorAngles(direction, angles);

	float difference = angles[1] - f_UltraYaw[entity];
	while(difference > 180.0)
		difference -= 360.0;

	while(difference < -180.0)
		difference += 360.0;

	float step = ULTRA_TURN_SPEED * delta;
	f_UltraYaw[entity] += fmax(-step, fmin(step, difference));

	angles[0] = 0.0;
	angles[1] = f_UltraYaw[entity];
	angles[2] = 0.0;
	SDKCall_SetAbsAngle(entity, angles);
}

//Looks at whoever the beam is on, else the closest
static void Ultrarasmus_Face(Ultrarasmus npc, float delta)
{
	int entity = npc.index;
	if(i_UltraLaserTarget[entity])
	{
		Ultrarasmus_TurnTo(npc, f_UltraLaserAim[entity], delta);
		return;
	}

	float best = FAR_FUTURE;
	float point[3];
	for(int client = 1; client <= MaxClients; client++)
	{
		if(!Monoculus_ValidPlayer(client))
			continue;

		float pos[3];
		GetClientAbsOrigin(client, pos);
		float distance = GetVectorDistance(pos, f_UltraBase[entity], true);
		if(distance < best)
		{
			best = distance;
			point = pos;
		}
	}

	if(best != FAR_FUTURE)
		Ultrarasmus_TurnTo(npc, point, delta);
}

//He is already solid where he rises, so nobody may be standing there once he's up
static bool Ultrarasmus_InHitbox(int entity, const float pos[3])
{
	//A player is 24 wide each way
	return FloatAbs(pos[0] - f_UltraBase[entity][0]) < ULTRA_HALF_WIDTH + 24.0
		&& FloatAbs(pos[1] - f_UltraBase[entity][1]) < ULTRA_HALF_WIDTH + 24.0;
}

//Pushing can't move someone stuck inside him, so they go to the closest nav outside
static void Ultrarasmus_Unstick(int entity, int client, const float pos[3])
{
	float best[3], bestDist = FAR_FUTURE;
	for(int face; face < 4; face++)
	{
		int axis = face % 2;
		float point[3], spot[3], ground[3];
		point = pos;
		point[axis] = f_UltraBase[entity][axis] + (face < 2 ? 1.0 : -1.0) * (ULTRA_HALF_WIDTH + 32.0);

		CNavArea area = TheNavMesh.GetNearestNavArea(point, false, 200.0, false, true);
		if(area == NULL_AREA)
			continue;

		area.GetClosestPointOnArea(point, spot);
		if(Ultrarasmus_InHitbox(entity, spot))
			continue;

		//The nav stays when the bridges leave, so it needs something solid too
		if(!Monoculus_FindGround(spot, ground) || spot[2] - ground[2] > 60.0)
			continue;

		ground[2] += 2.0;
		if(IsSpaceOccupiedWorldOnly(ground, view_as<float>({-24.0, -24.0, 0.0}), view_as<float>({24.0, 24.0, 82.0}), client))
			continue;

		float dist = GetVectorDistance(pos, ground, true);
		if(dist < bestDist)
		{
			bestDist = dist;
			best = ground;
		}
	}

	if(bestDist != FAR_FUTURE)
		TeleportEntity(client, best, NULL_VECTOR, {0.0, 0.0, 0.0});
}

static void Ultrarasmus_ClearSpot(int entity)
{
	for(int client = 1; client <= MaxClients; client++)
	{
		//Downed players too, they can get stuck just the same
		if(!IsClientInGame(client) || !IsPlayerAlive(client) || GetClientTeam(client) != view_as<int>(TFTeam_Red))
			continue;

		float pos[3];
		GetClientAbsOrigin(client, pos);
		if(Ultrarasmus_InHitbox(entity, pos))
		{
			Ultrarasmus_Unstick(entity, client, pos);
			continue;
		}

		float x = pos[0] - f_UltraBase[entity][0];
		float y = pos[1] - f_UltraBase[entity][1];
		if(FloatAbs(x) > ULTRA_HALF_WIDTH + ULTRA_RISE_MARGIN || FloatAbs(y) > ULTRA_HALF_WIDTH + ULTRA_RISE_MARGIN)
			continue;

		float length = SquareRoot(x * x + y * y);
		if(length < 1.0)
		{
			x = 1.0;
			length = 1.0;
		}

		float velocity[3];
		velocity[0] = x / length * ULTRA_RISE_PUSH;
		velocity[1] = y / length * ULTRA_RISE_PUSH;
		velocity[2] = 300.0;	//Enough to leave the ground
		TeleportEntity(client, NULL_VECTOR, NULL_VECTOR, velocity);
	}
}

static float Ultrarasmus_FlatDistance(int entity, int client)
{
	float pos[3];
	GetClientAbsOrigin(client, pos);
	float x = pos[0] - f_UltraBase[entity][0];
	float y = pos[1] - f_UltraBase[entity][1];
	return SquareRoot(x * x + y * y);
}

//Only someone who landed on or by him is this close
static void Ultrarasmus_Melee(Ultrarasmus npc)
{
	int entity = npc.index;
	if(f_UltraNextMelee[entity] > GetGameTime())
		return;

	bool hit;
	for(int client = 1; client <= MaxClients; client++)
	{
		if(!Monoculus_ValidPlayer(client))
			continue;

		float pos[3];
		GetClientAbsOrigin(client, pos);
		//His hitbox is square, so a radius from his middle would leave the corners safe
		float x = fmax(FloatAbs(pos[0] - f_UltraBase[entity][0]) - ULTRA_HALF_WIDTH, 0.0);
		float y = fmax(FloatAbs(pos[1] - f_UltraBase[entity][1]) - ULTRA_HALF_WIDTH, 0.0);
		if(x * x + y * y > ULTRA_MELEE_RANGE * ULTRA_MELEE_RANGE)
			continue;

		if(pos[2] < f_UltraBase[entity][2] + 400.0 || pos[2] > f_UltraBase[entity][2] + ULTRA_MELEE_TOP)
			continue;

		float center[3];
		WorldSpaceCenter(client, center);
		SDKHooks_TakeDamage(client, entity, entity, ULTRA_STAFF_DAMAGE * f_UltraScaling[entity], DMG_CLUB, -1, _, center);
		Custom_Knockback(entity, client, ULTRA_MELEE_KNOCKBACK, true);
		hit = true;
	}

	if(!hit)
		return;

	f_UltraNextMelee[entity] = GetGameTime() + 1.2;
	npc.AddGesture("ACT_MP_ATTACK_STAND_MELEE");
	EmitGameSoundToAll("Halloween.MerasmusStaffAttack", entity);
}

static void Ultrarasmus_Zap(Ultrarasmus npc)
{
	int entity = npc.index;
	float start[3], angles[3];
	npc.GetAttachment("effect_hand_R", start, angles);

	int hit;
	for(int client = 1; client <= MaxClients && hit < ULTRA_ZAP_TARGETS; client++)
	{
		if(!Monoculus_ValidPlayer(client) || Ultrarasmus_FlatDistance(entity, client) > ULTRA_ZAP_RANGE)
			continue;

		float end[3];
		WorldSpaceCenter(client, end);
		ShootLaser(entity, "merasmus_zap", start, end);
		SDKHooks_TakeDamage(client, entity, entity, ULTRA_ZAP_DAMAGE * f_UltraScaling[entity], DMG_BLAST, -1, _, end);
		NPC_Ignite(client, entity, MERASMUS_BURN_TIME, -1, MERASMUS_BURN_DAMAGE * f_UltraScaling[entity]);

		float velocity[3];
		GetEntPropVector(client, Prop_Data, "m_vecVelocity", velocity);
		velocity[2] = 600.0;
		TeleportEntity(client, NULL_VECTOR, NULL_VECTOR, velocity);
		hit++;
	}

	if(!hit)
		return;

	f_UltraNextZap[entity] = GetGameTime() + GetRandomFloat(8.0, 12.0);
	npc.AddGesture("ACT_RANGE_ATTACK2");
	EmitGameSoundToAll("Halloween.Merasmus_Spell");
}

//Thrown far, each near a different player where possible
static void Ultrarasmus_Bombs(Ultrarasmus npc)
{
	int entity = npc.index;
	int players[MAXPLAYERS];
	int count = Ultrarasmus_Players(players);
	if(!count)
		return;

	int amount = 3 + count / 3;
	if(amount > 8)
		amount = 8;

	float start[3], angles[3];
	npc.GetAttachment("effect_hand_R", start, angles);

	for(int i; i < amount; i++)
	{
		float spot[3];
		GetClientAbsOrigin(players[GetRandomInt(0, count - 1)], spot);
		spot[0] += GetRandomFloat(-200.0, 200.0);
		spot[1] += GetRandomFloat(-200.0, 200.0);
		spot[2] += 40.0;

		//Only where someone can stand. The bridges' nav stays when they're gone, so the floor is checked too
		CNavArea area = TheNavMesh.GetNearestNavArea(spot, true, 1000.0, false, false);
		if(area == NULL_AREA)
			continue;

		float point[3], ground[3];
		area.GetClosestPointOnArea(spot, point);
		if(!Monoculus_FindGround(point, ground) || ground[2] < point[2] - 100.0)
			continue;

		int prop = CreateEntityByName("prop_dynamic_override");
		if(!IsValidEntity(prop))
			continue;

		DispatchKeyValue(prop, "model", MERASMUS_BOMB_MODEL);
		DispatchKeyValue(prop, "solid", "0");
		DispatchSpawn(prop);
		TeleportEntity(prop, start, NULL_VECTOR, NULL_VECTOR);

		DataPack pack;
		CreateDataTimer(0.05, Ultrarasmus_Timer_Bomb, pack, TIMER_REPEAT|TIMER_FLAG_NO_MAPCHANGE);
		pack.WriteCell(EntIndexToEntRef(entity));
		pack.WriteCell(EntIndexToEntRef(prop));
		pack.WriteFloatArray(start, 3);
		pack.WriteFloatArray(ground, 3);
		pack.WriteFloat(GetGameTime());
	}

	npc.AddGesture("ACT_MP_ATTACK_STAND_ITEM1");
	EmitGameSoundToAll("Halloween.MerasmusGrenadeThrow");
}

static Action Ultrarasmus_Timer_Bomb(Handle timer, DataPack pack)
{
	pack.Reset();
	int entity = EntRefToEntIndex(pack.ReadCell());
	int prop = EntRefToEntIndex(pack.ReadCell());
	float start[3], end[3];
	pack.ReadFloatArray(start, 3);
	pack.ReadFloatArray(end, 3);
	float elapsed = GetGameTime() - pack.ReadFloat();

	if(!IsValidEntity(prop))
		return Plugin_Stop;

	if(!IsValidEntity(entity) || b_NpcHasDied[entity])
	{
		RemoveEntity(prop);
		return Plugin_Stop;
	}

	float ratio = fmin(elapsed / ULTRA_BOMB_FLIGHT, 1.0);
	float pos[3];
	for(int a; a < 3; a++)
		pos[a] = start[a] + (end[a] - start[a]) * ratio;

	pos[2] += ULTRA_BOMB_ARC * 4.0 * ratio * (1.0 - ratio);
	TeleportEntity(prop, pos, NULL_VECTOR, NULL_VECTOR);

	if(ratio < 1.0)
		return Plugin_Continue;

	if(elapsed < ULTRA_BOMB_FLIGHT + ULTRA_BOMB_FUSE)
	{
		spawnRing_Vectors(end, (MERASMUS_VOLLEY_RADIUS - 20.0) * 2.0, 0.0, 0.0, 5.0, ULTRA_BEAM_MATERIAL, 100, 255, 100, 200, 1, 0.15, 5.0, 0.0, 1);
		return Plugin_Continue;
	}

	RemoveEntity(prop);
	end[2] += 10.0;
	Merasmus_Explode(entity, end, ULTRA_BOMB_DAMAGE * f_UltraScaling[entity], MERASMUS_VOLLEY_RADIUS);
	Ultrarasmus_BombKnockback(end);
	return Plugin_Stop;
}

//Throws players away from the blast, harder the closer they are. Upwards from below them, so it can be jumped with
static void Ultrarasmus_BombKnockback(const float pos[3])
{
	for(int client = 1; client <= MaxClients; client++)
	{
		if(!IsClientInGame(client) || !IsPlayerAlive(client) || GetClientTeam(client) != view_as<int>(TFTeam_Red) || TeutonType[client] != TEUTON_NONE || dieingstate[client] != 0)
			continue;

		float center[3], push[3], velocity[3];
		WorldSpaceCenter(client, center);
		float distance = GetVectorDistance(pos, center);
		if(distance > MERASMUS_VOLLEY_RADIUS || Monoculus_Blocked(pos, center))
			continue;

		float strength = ULTRA_BOMB_KNOCKBACK * (1.0 - 0.7 * distance / MERASMUS_VOLLEY_RADIUS);
		SubtractVectors(center, pos, push);
		NormalizeVector(push, push);
		ScaleVector(push, strength);
		//Enough to leave the ground
		push[2] = fmax(push[2], strength * 0.4);

		GetEntPropVector(client, Prop_Data, "m_vecVelocity", velocity);
		AddVectors(velocity, push, velocity);
		TeleportEntity(client, NULL_VECTOR, NULL_VECTOR, velocity);
	}
}

static void Ultrarasmus_Eyes(Ultrarasmus npc, float pos[3])
{
	float angles[3];
	npc.GetAttachment("eyes", pos, angles);
}

static void Ultrarasmus_LaserStart(Ultrarasmus npc)
{
	int entity = npc.index;
	int players[MAXPLAYERS];
	int count = Ultrarasmus_Players(players);
	if(!count)
		return;

	int client = players[GetRandomInt(0, count - 1)];
	i_UltraLaserTarget[entity] = GetClientUserId(client);
	f_UltraLaserStart[entity] = GetGameTime();
	f_UltraLaserTick[entity] = 0.0;
	f_UltraLaserBlocked[entity] = 0.0;

	//Starts a bit short of them, so there's a moment to move
	float pos[3];
	GetClientAbsOrigin(client, pos);
	for(int a; a < 2; a++)
		f_UltraLaserAim[entity][a] = f_UltraBase[entity][a] + (pos[a] - f_UltraBase[entity][a]) * 0.7;

	f_UltraLaserAim[entity][2] = pos[2] + 30.0;
	PrintCenterText(client, "Ultrarasmus is looking at you!");
	f_UltraLaserSound[entity] = 0.0;
}

//Moves on to someone in sight, if there is anyone
static void Ultrarasmus_LaserRetarget(Ultrarasmus npc, const float eyes[3])
{
	int entity = npc.index;
	int players[MAXPLAYERS];
	int count = Ultrarasmus_Players(players);
	int visible;
	for(int i; i < count; i++)
	{
		float center[3];
		WorldSpaceCenter(players[i], center);
		if(!Ultrarasmus_Blocked(entity, eyes, center))
			players[visible++] = players[i];
	}

	if(!visible)
		return;

	int client = players[GetRandomInt(0, visible - 1)];
	i_UltraLaserTarget[entity] = GetClientUserId(client);
	f_UltraLaserBlocked[entity] = 0.0;
	PrintCenterText(client, "Ultrarasmus is looking at you!");
}

static bool Ultrarasmus_Blocked(int entity, const float start[3], const float end[3])
{
	Handle trace = TR_TraceRayFilterEx(start, end, MASK_SOLID, RayType_EndPoint, Monoculus_TraceSolid, entity);
	bool blocked = TR_DidHit(trace);
	delete trace;
	return blocked;
}

static void Ultrarasmus_LaserStop(int entity)
{
	i_UltraLaserTarget[entity] = 0;
	StopCustomSound(entity, SNDCHAN_STATIC, g_RuinaLaserLoop[0]);
}

static void Ultrarasmus_LaserThink(Ultrarasmus npc)
{
	int entity = npc.index;
	float gameTime = GetGameTime();
	float elapsed = gameTime - f_UltraLaserStart[entity];
	int client = GetClientOfUserId(i_UltraLaserTarget[entity]);
	if(!client || !Monoculus_ValidPlayer(client) || elapsed > ULTRA_LASER_WARNING + ULTRA_LASER_TIME)
	{
		Ultrarasmus_LaserStop(entity);
		f_UltraNextLaser[entity] = gameTime + ULTRA_LASER_COOLDOWN;
		return;
	}

	if(f_UltraLaserTick[entity] > gameTime)
		return;

	f_UltraLaserTick[entity] = gameTime + 0.1;
	//Kept up for as long as it lasts, other HUD text wipes a single one quickly
	PrintCenterText(client, "Ultrarasmus is looking at you!");

	float goal[3], direction[3], eyes[3], end[3];
	GetClientAbsOrigin(client, goal);
	goal[2] += 30.0;
	Ultrarasmus_Eyes(npc, eyes);

	//Swings at a set rate, so it's as quick to follow near as far
	float wanted[3], current[3];
	SubtractVectors(goal, eyes, wanted);
	SubtractVectors(f_UltraLaserAim[entity], eyes, current);
	float range = NormalizeVector(wanted, wanted);
	NormalizeVector(current, current);
	float angle = ArcCosine(fmax(-1.0, fmin(1.0, GetVectorDotProduct(current, wanted))));
	float step = DegToRad(ULTRA_LASER_TURN * 0.1);
	if(angle > step)
	{
		//Part of the way round, from the current direction towards theirs
		float from = Sine(angle - step) / Sine(angle);
		float to = Sine(step) / Sine(angle);
		for(int a; a < 3; a++)
			f_UltraLaserAim[entity][a] = eyes[a] + (current[a] * from + wanted[a] * to) * range;
	}
	else
	{
		f_UltraLaserAim[entity] = goal;
	}

	float chest[3];
	WorldSpaceCenter(client, chest);
	if(!Ultrarasmus_Blocked(entity, eyes, chest))
		f_UltraLaserBlocked[entity] = 0.0;
	else if(!f_UltraLaserBlocked[entity])
		f_UltraLaserBlocked[entity] = gameTime;
	else if(gameTime - f_UltraLaserBlocked[entity] > ULTRA_LASER_PATIENCE)
		Ultrarasmus_LaserRetarget(npc, eyes);

	//A bit past the aim point, walls stop it
	SubtractVectors(f_UltraLaserAim[entity], eyes, direction);
	NormalizeVector(direction, direction);
	for(int a; a < 3; a++)
		end[a] = f_UltraLaserAim[entity][a] + direction[a] * 150.0;

	Handle trace = TR_TraceRayFilterEx(eyes, end, MASK_SOLID, RayType_EndPoint, Monoculus_TraceSolid, entity);
	if(TR_DidHit(trace))
		TR_GetEndPosition(end, trace);

	delete trace;

	bool firing = elapsed > ULTRA_LASER_WARNING;
	//Faint while it warns
	int color[4] = {100, 255, 100, 255};
	if(!firing)
		color[3] = 90;

	//The clip is shorter than the beam, so it's started again
	if(firing && f_UltraLaserSound[entity] <= gameTime)
	{
		//Twice, as loud as the other raid lasers
		if(!f_UltraLaserSound[entity])
		{
			EmitSoundToAll(ULTRA_LASER_FIRE_SOUND);
			EmitSoundToAll(ULTRA_LASER_FIRE_SOUND);
		}
		f_UltraLaserSound[entity] = gameTime + 2.25;
		EmitCustomToAll(g_RuinaLaserLoop[0], entity, SNDCHAN_STATIC, SNDLEVEL_RAIDSIREN, _, RAIDBOSSBOSS_ZOMBIE_VOLUME);
	}

	float width = firing ? 30.0 : 6.0;
	//One out of each eye, both meeting at the same spot. The hit check stays on the line between them
	static const char EyeNames[][] = {"righteye", "lefteye"};
	for(int i; i < sizeof(EyeNames); i++)
	{
		float eye[3], angles[3];
		npc.GetAttachment(EyeNames[i], eye, angles);
		TE_SetupBeamPoints(eye, end, i_UltraBeam, i_UltraHalo, 0, 0, 0.12, width, width, 0, firing ? 1.0 : 0.0, color, 3);
		TE_SendToAll();
	}

	if(!firing)
		return;

	float line[3];
	SubtractVectors(end, eyes, line);
	float length = GetVectorDotProduct(line, line);
	for(int victim = 1; victim <= MaxClients; victim++)
	{
		if(!Monoculus_ValidPlayer(victim))
			continue;

		float center[3], offset[3];
		WorldSpaceCenter(victim, center);
		SubtractVectors(center, eyes, offset);
		float along = fmax(0.0, fmin(1.0, GetVectorDotProduct(offset, line) / length));
		float closest[3];
		for(int a; a < 3; a++)
			closest[a] = eyes[a] + line[a] * along;

		if(GetVectorDistance(center, closest) < ULTRA_LASER_WIDTH)
		{
			SDKHooks_TakeDamage(victim, entity, entity, ULTRA_LASER_DAMAGE * f_UltraScaling[entity], DMG_PLASMA, -1, _, center);
			Elemental_AddChaosDamage(victim, entity, RoundToNearest(ULTRA_LASER_DAMAGE * ULTRA_LASER_CHAOS * f_UltraScaling[entity]), _, true);
		}
	}
}

static void Ultrarasmus_Skeletons(Ultrarasmus npc)
{
	int entity = npc.index;
	if(f_UltraNextSkeletons[entity] > GetGameTime())
		return;

	f_UltraNextSkeletons[entity] = GetGameTime() + ULTRA_SKELETON_COOLDOWN;

	int alive;
	int car_id = NPC_GetByPlugin("npc_skeleton_bumper");
	int cursed_id = NPC_GetByPlugin("npc_skeleton_cursed");
	for(int i; i < i_MaxcountNpcTotal; i++)
	{
		int other = EntRefToEntIndexFast(i_ObjectsNpcsTotal[i]);
		if(IsValidEntity(other) && !b_NpcHasDied[other] && (i_NpcInternalId[other] == i_UltraSkeletonId || i_NpcInternalId[other] == car_id || i_NpcInternalId[other] == cursed_id))
			alive++;
	}

	int players[MAXPLAYERS];
	int cap = 3 + Ultrarasmus_Players(players);
	if(cap > ULTRA_SKELETON_MAX)
		cap = ULTRA_SKELETON_MAX;

	//Fewer while the Horsemann or Monoculus is out
	if(i_UltraHorsemann[entity] != INVALID_ENT_REFERENCE || i_UltraMonoculus[entity] != INVALID_ENT_REFERENCE)
	{
		cap -= 3;
		if(cap > ULTRA_SKELETON_BOSS_MAX)
			cap = ULTRA_SKELETON_BOSS_MAX;
	}

	float pos[3], ang[3];
	int health = ReturnEntityMaxHealth(entity) / ULTRA_SKELETON_HEALTH;
	bool car = GetRandomFloat(0.0, 1.0) < ULTRA_CAR_CHANCE;
	for(int i; i < ULTRA_SKELETON_WAVE && alive < cap; i++)
	{
		//Out of the map's usual blue spawns
		if(!Spawns_GetNextPos(pos, ang))
			break;

		bool duck = car && GetRandomFloat(0.0, 1.0) < ULTRA_DUCK_CHANCE;
		bool cursed = !car && GetRandomFloat(0.0, 1.0) < ULTRA_CURSED_CHANCE;
		int skeleton = NPC_CreateByName(car ? "npc_skeleton_bumper" : (cursed ? "npc_skeleton_cursed" : "npc_ultrarasmus_skeleton"), -1, pos, ang, GetTeam(entity), duck ? "duck" : "");
		if(skeleton == -1)
			continue;

		int life = health;
		fl_Extra_Damage[skeleton] = f_UltraScaling[entity];
		if(cursed)
			fl_Extra_Damage[skeleton] *= ULTRA_CURSED_DAMAGE;

		if(car)
		{
			car = false;
			life = RoundToNearest(float(health) * (duck ? ULTRA_DUCK_HEALTH : ULTRA_CAR_HEALTH));
			fl_Extra_Damage[skeleton] *= ULTRA_CAR_DAMAGE;
			view_as<CClotBody>(skeleton).m_iWearable2 = view_as<CClotBody>(skeleton).EquipItem("head", ULTRA_SKELETON_HAT);
		}

		SetEntProp(skeleton, Prop_Data, "m_iHealth", life);
		SetEntProp(skeleton, Prop_Data, "m_iMaxHealth", life);
		NpcAddedToZombiesLeftCurrently(skeleton, true);
		alive++;
	}
}

static void Ultrarasmus_Props(Ultrarasmus npc)
{
	int entity = npc.index;
	if(Merasmus_HasProps(entity))
	{
		f_UltraNextProps[entity] = GetGameTime() + ULTRA_PROP_COOLDOWN;
		return;
	}

	if(f_UltraNextProps[entity] > GetGameTime())
		return;

	f_UltraNextProps[entity] = GetGameTime() + ULTRA_PROP_COOLDOWN;

	//An uncollected gargoyle is lost
	int old = EntRefToEntIndex(i_UltraGargoyle[entity]);
	if(IsValidEntity(old))
		RemoveEntity(old);

	int found = GetRandomInt(0, MERASMUS_PROP_COUNT - 1);
	int traps = MERASMUS_TRAP_COUNT;
	int health = ReturnEntityMaxHealth(entity) / 50;
	for(int i; i < MERASMUS_PROP_COUNT; i++)
	{
		int outcome = MerasmusProp_Nothing;
		if(i == found)
		{
			outcome = MerasmusProp_Found;
		}
		else if(traps > 0)
		{
			outcome = MerasmusProp_Trap;
			traps--;
		}

		Merasmus_CreateProp(entity, outcome, health);
	}

	EmitSoundToAll(g_UltraGargSpawnLines[GetRandomInt(0, sizeof(g_UltraGargSpawnLines) - 1)]);
}

//Stays until someone touches it, which brings the bridges out
static Action Ultrarasmus_Timer_Gargoyle(Handle timer, DataPack pack)
{
	pack.Reset();
	int entity = EntRefToEntIndex(pack.ReadCell());
	int prop = EntRefToEntIndex(pack.ReadCell());

	if(!IsValidEntity(prop))
		return Plugin_Stop;

	if(!IsValidEntity(entity) || b_NpcHasDied[entity])
	{
		RemoveEntity(prop);
		return Plugin_Stop;
	}

	float pos[3];
	GetEntPropVector(prop, Prop_Data, "m_vecAbsOrigin", pos);
	pos[2] += 40.0;
	for(int client = 1; client <= MaxClients; client++)
	{
		if(!Monoculus_ValidPlayer(client))
			continue;

		float center[3];
		WorldSpaceCenter(client, center);
		if(GetVectorDistance(pos, center) < 60.0)
		{
			RemoveEntity(prop);
			EmitSoundToAll(g_UltraGargGoneLines[GetRandomInt(0, sizeof(g_UltraGargGoneLines) - 1)]);
			Ultrarasmus_Bridges(view_as<Ultrarasmus>(entity));
			return Plugin_Stop;
		}
	}
	return Plugin_Continue;
}

//Called by one of his props when destroyed
void Ultrarasmus_PropKilled(int entity, int outcome, float pos[3])
{
	if(outcome == MerasmusProp_Trap)
	{
		pos[2] += 30.0;
		Merasmus_Explode(entity, pos, MERASMUS_HEADBOMB_DAMAGE * f_UltraScaling[entity]);
		return;
	}

	if(outcome != MerasmusProp_Found)
	{
		EmitGameSoundToAll("Halloween.MerasmusTauntFakeProp", SOUND_FROM_WORLD, .origin = pos);
		return;
	}

	int prop = CreateEntityByName("prop_dynamic_override");
	if(IsValidEntity(prop))
	{
		DispatchKeyValue(prop, "model", ULTRA_GARGOYLE_MODEL);
		DispatchKeyValue(prop, "solid", "0");
		DispatchSpawn(prop);
		TeleportEntity(prop, pos, NULL_VECTOR, NULL_VECTOR);
		i_UltraGargoyle[entity] = EntIndexToEntRef(prop);

		DataPack pack;
		CreateDataTimer(0.1, Ultrarasmus_Timer_Gargoyle, pack, TIMER_REPEAT|TIMER_FLAG_NO_MAPCHANGE);
		pack.WriteCell(EntIndexToEntRef(entity));
		pack.WriteCell(EntIndexToEntRef(prop));
	}

	Merasmus_RemoveProps(entity);
	EmitGameSoundToAll("Halloween.MerasmusDiscovered");
}

//The bridges come out and he stands there stunned
static void Ultrarasmus_Bridges(Ultrarasmus npc)
{
	int entity = npc.index;

	//Stops a retraction still under way
	ExcuteRelay("arena_melee_off", "CancelPending");
	ExcuteRelay("arena_melee_on");

	bool stunned = f_UltraStunEnd[entity] != 0.0;
	f_UltraBridgeOff[entity] = GetGameTime() + ULTRA_BRIDGE_TIME;
	f_UltraStunEnd[entity] = GetGameTime() + ULTRA_STUN_TIME;
	Ultrarasmus_LaserStop(entity);
	npc.m_flRangedArmor = ULTRA_RANGED_MELEEPHASE;
	npc.m_flMeleeArmor = 1.0;

	if(stunned)
		return;

	EmitGameSoundToAll("Halloween.Merasmus_Stun");
	int activity = npc.LookupActivity("ACT_MP_STUN_MIDDLE");
	if(activity > 0)
		npc.StartActivity(activity);
}

static void Ultrarasmus_StunThink(Ultrarasmus npc)
{
	int entity = npc.index;
	if(f_UltraBridgeOff[entity] && f_UltraBridgeOff[entity] < GetGameTime())
	{
		f_UltraBridgeOff[entity] = 0.0;
		ExcuteRelay("arena_melee_off");
	}

	if(f_UltraStunEnd[entity] > GetGameTime())
		return;

	f_UltraStunEnd[entity] = 0.0;
	npc.m_flRangedArmor = ULTRA_RANGED_ARMOR;
	npc.m_flMeleeArmor = ULTRA_MELEE_ARMOR;

	int activity = npc.LookupActivity("ACT_MP_STAND_MELEE");
	if(activity > 0)
		npc.StartActivity(activity);

	//A short breather, props and beam keep their own pace
	float gameTime = GetGameTime();
	f_UltraNextZap[entity] = fmax(f_UltraNextZap[entity], gameTime + 2.0);
	f_UltraNextBomb[entity] = fmax(f_UltraNextBomb[entity], gameTime + 2.0);
	f_UltraNextLaser[entity] = fmax(f_UltraNextLaser[entity], gameTime + 5.0);
	b_UltraLaserAlerted[entity] = false;
}

//Watches over the bosses he summoned
static void Ultrarasmus_SummonedThink(Ultrarasmus npc)
{
	int entity = npc.index;
	float gameTime = GetGameTime();

	if(i_UltraHorsemann[entity] != INVALID_ENT_REFERENCE)
	{
		int other = EntRefToEntIndex(i_UltraHorsemann[entity]);
		if(!IsValidEntity(other) || b_NpcHasDied[other])
		{
			i_UltraHorsemann[entity] = INVALID_ENT_REFERENCE;
			RaidModeTime += ULTRA_KILL_TIME;
			ExcuteRelay("arena_inwalls_start");
			Ultrarasmus_Bridges(npc);
		}
	}

	if(i_UltraMonoculus[entity] != INVALID_ENT_REFERENCE)
	{
		int other = EntRefToEntIndex(i_UltraMonoculus[entity]);
		if(!IsValidEntity(other) || b_NpcHasDied[other])
		{
			i_UltraMonoculus[entity] = INVALID_ENT_REFERENCE;
			RaidModeTime += ULTRA_KILL_TIME;
			f_UltraNextFake[entity] = gameTime + ULTRA_FAKE_DELAY;
			Ultrarasmus_Bridges(npc);
		}
	}

	if(!f_UltraNextFake[entity])
		return;

	int fake = EntRefToEntIndex(i_UltraFake[entity]);
	if(IsValidEntity(fake) && !b_NpcHasDied[fake])
	{
		f_UltraNextFake[entity] = gameTime + ULTRA_FAKE_DELAY;
		return;
	}

	if(f_UltraNextFake[entity] > gameTime || f_UltraStunEnd[entity])
		return;

	f_UltraNextFake[entity] = gameTime + ULTRA_FAKE_DELAY;
	float pos[3], ang[3];
	pos = f_UltraBase[entity];
	char data[32];
	FormatEx(data, sizeof(data), "sc%d;fake", i_UltraWave[entity]);
	fake = NPC_CreateByName("npc_bombinomicon", -1, pos, ang, GetTeam(entity), data);
	if(fake != -1)
	{
		i_UltraFake[entity] = EntIndexToEntRef(fake);
		Ultrarasmus_Say("Bombinomicon, lend me your pages!");
	}
}

static bool Ultrarasmus_PhaseThink(Ultrarasmus npc)
{
	int entity = npc.index;
	if(i_UltraPhase[entity] >= 3)
		return false;

	float timeLeft = RaidModeTime - GetGameTime();
	float health = float(GetEntProp(entity, Prop_Data, "m_iHealth"));
	float threshold = ReturnEntityMaxHealth(entity) * (i_UltraPhase[entity] == 1 ? ULTRA_PHASE2_HEALTH : ULTRA_PHASE3_HEALTH);
	if(health > threshold + 1.0 && timeLeft > (i_UltraPhase[entity] == 1 ? ULTRA_PHASE2_TIME : ULTRA_PHASE3_TIME))
		return false;

	i_UltraPhase[entity]++;
	i_UltraSummoning[entity] = i_UltraPhase[entity];
	Ultrarasmus_LaserStop(entity);
	f_UltraSummonEnd[entity] = GetGameTime() + ULTRA_SUMMON_TIME;
	b_NpcIsInvulnerable[entity] = true;

	Ultrarasmus_SummonSpot(entity, f_UltraSummonSpot[entity]);
	ParticleEffectAt(f_UltraSummonSpot[entity], "eyeboss_tp_vortex", ULTRA_SUMMON_TIME);
	EmitSoundToAll(ULTRA_PORTAL_SOUND);
	npc.AddGesture("ACT_SHIELD_UP");
	Ultrarasmus_Say(i_UltraPhase[entity] == 2 ? "Horseman! Bring me their heads!" : "Monoculus! Keep your eye on them!");
	return true;
}

//On the outer ring, away from players and the other boss
static void Ultrarasmus_SummonSpot(int entity, float result[3])
{
	result = f_UltraBase[entity];
	int areas = TheNavAreas.Length;
	if(!areas)
		return;

	int other = EntRefToEntIndex(i_UltraHorsemann[entity]);
	float otherPos[3];
	bool hasOther = IsValidEntity(other) && !b_NpcHasDied[other];
	if(hasOther)
		GetAbsOrigin(other, otherPos);

	float best = -1.0;
	for(int i; i < 200; i++)
	{
		CNavArea area = PickRandomArea();
		if(area.GetAttributes() & NAV_MESH_AVOID)
			continue;

		float pos[3];
		area.GetCenter(pos);
		float x = pos[0] - f_UltraBase[entity][0];
		float y = pos[1] - f_UltraBase[entity][1];
		float flat = SquareRoot(x * x + y * y);
		if(flat < 1000.0 || flat > 1900.0)
			continue;

		float score = 800.0;
		for(int client = 1; client <= MaxClients; client++)
		{
			if(!Monoculus_ValidPlayer(client))
				continue;

			float vecClient[3];
			GetClientAbsOrigin(client, vecClient);
			score = fmin(score, GetVectorDistance(pos, vecClient));
		}

		if(hasOther)
			score += fmin(GetVectorDistance(pos, otherPos), 800.0);

		score += GetRandomFloat(0.0, 100.0);
		if(score > best)
		{
			best = score;
			result = pos;
		}
	}
}

static void Ultrarasmus_FinishSummon(Ultrarasmus npc)
{
	int entity = npc.index;
	f_UltraSummonEnd[entity] = 0.0;
	b_NpcIsInvulnerable[entity] = false;

	bool horsemann = i_UltraSummoning[entity] == 2;
	float pos[3], ang[3];
	pos = f_UltraSummonSpot[entity];
	char data[64];
	FormatEx(data, sizeof(data), "sc%d;pos%.0f,%.0f,%.0f%s", i_UltraWave[entity], pos[0], pos[1], pos[2], horsemann ? ";ultra" : "");

	int boss = NPC_CreateByName(horsemann ? "npc_horsemann" : "npc_monoculus", -1, pos, ang, GetTeam(entity), data);
	if(boss == -1)
		return;

	int health = RoundToNearest(ReturnEntityMaxHealth(entity) * (horsemann ? ULTRA_HHH_HEALTH : ULTRA_MONO_HEALTH));
	SetEntProp(boss, Prop_Data, "m_iHealth", health);
	SetEntProp(boss, Prop_Data, "m_iMaxHealth", health);
	b_thisNpcIsABoss[boss] = true;
	NpcAddedToZombiesLeftCurrently(boss, true);

	if(horsemann)
	{
		i_UltraHorsemann[entity] = EntIndexToEntRef(boss);
		//He needs the room
		ExcuteRelay("arena_inwalls_stop");
	}
	else
	{
		i_UltraMonoculus[entity] = EntIndexToEntRef(boss);
	}
}

static Action Ultrarasmus_OnTakeDamage(int victim, int &attacker, int &inflictor, float &damage, int &damagetype, int &weapon, float damageForce[3], float damagePosition[3], int damagecustom)
{
	if(attacker <= 0)
		return Plugin_Continue;

	//Direct hits only, the HUD also runs this to preview damage
	if(!b_UltraForwarding && attacker < MAXENTITIES && !CheckInHud())
		i_UltraHitTick[attacker] = GetGameTickCount();

	//Armor values below 1.0 never touch true damage, so this is its own multiplier
	if(damagetype & DMG_TRUEDAMAGE)
		damage *= 1.05;

	//No phase can be skipped by bursting him down
	if(i_UltraPhase[victim] < 3)
	{
		int health = GetEntProp(victim, Prop_Data, "m_iHealth");
		int threshold = RoundToNearest(ReturnEntityMaxHealth(victim) * (i_UltraPhase[victim] == 1 ? ULTRA_PHASE2_HEALTH : ULTRA_PHASE3_HEALTH));
		if(float(health) - damage < float(threshold))
			damage = fmax(float(health - threshold), 0.0);
	}

	return Plugin_Changed;
}

static void Ultrarasmus_Defeat(int ref)
{
	int other = EntRefToEntIndex(ref);
	if(IsValidEntity(other) && !b_NpcHasDied[other])
		SmiteNpcToDeath(other);
}

static void Ultrarasmus_NPCDeath(int entity)
{
	Ultrarasmus_LaserStop(entity);
	Ultrarasmus_RemoveBricks();
	Ultrarasmus npc = view_as<Ultrarasmus>(entity);
	Ultrarasmus_RemoveRiser(entity);
	float pos[3];
	pos = f_UltraBase[entity];
	pos[2] += 700.0;
	ParticleEffectAt(pos, "merasmus_spawn", 3.0);
	EmitGameSoundToAll("Halloween.MerasmusBanish");
	EmitGameSoundToAll("Halloween.Merasmus_Death");

	//His summons fall with him
	Ultrarasmus_Defeat(i_UltraHorsemann[entity]);
	Ultrarasmus_Defeat(i_UltraMonoculus[entity]);
	Ultrarasmus_Defeat(i_UltraFake[entity]);
	for(int i; i < i_MaxcountNpcTotal; i++)
	{
		int other = EntRefToEntIndexFast(i_ObjectsNpcsTotal[i]);
		if(IsValidEntity(other) && !b_NpcHasDied[other] && (i_NpcInternalId[other] == i_UltraSkeletonId || i_NpcInternalId[other] == NPC_GetByPlugin("npc_skeleton_cursed")))
			SmiteNpcToDeath(other);
	}
	//The cars too, without their dropped bomb hurting anyone
	int car_id = NPC_GetByPlugin("npc_skeleton_bumper");
	for(int i; i < i_MaxcountNpcTotal; i++)
	{
		int other = EntRefToEntIndexFast(i_ObjectsNpcsTotal[i]);
		if(IsValidEntity(other) && !b_NpcHasDied[other] && i_NpcInternalId[other] == car_id)
		{
			fl_Extra_Damage[other] = 0.0;
			SmiteNpcToDeath(other);
		}
	}
	Merasmus_RemoveProps(entity);

	if(f_UltraBridgeOff[entity])
		ExcuteRelay("arena_melee_off");

	ExcuteRelay("arena_inwalls_stop");

	if(IsValidEntity(npc.m_iTeamGlow))
		RemoveEntity(npc.m_iTeamGlow);

	i_UltraRef = INVALID_ENT_REFERENCE;
	if(EntRefToEntIndex(RaidBossActive) == entity)
		RaidBossActive = INVALID_ENT_REFERENCE;
}

methodmap UltraSkeleton < CClotBody
{
	public UltraSkeleton(float vecPos[3], float vecAng[3], int ally)
	{
		UltraSkeleton npc = view_as<UltraSkeleton>(CClotBody(vecPos, vecAng, ULTRA_SKELETON_MODEL, "1.0", "1000", ally, false));

		//Neutral skin, tinted green to tell them apart from the wave skeletons
		SetEntProp(npc.index, Prop_Send, "m_nSkin", 2);
		SetEntityRenderColor(npc.index, 125, 255, 125, 255);

		npc.m_iBleedType = BLEEDTYPE_SKELETON;
		ApplyStatusEffect(npc.index, npc.index, "Thick Blood", 999999.0);	//Immune to bleed
		npc.m_iStepNoiseType = STEPSOUND_NORMAL;
		npc.m_iNpcStepVariation = STEPTYPE_NORMAL;
		npc.m_bDissapearOnDeath = true;
		npc.m_iWearable1 = npc.EquipItem("head", ULTRA_SKELETON_HAT);

		func_NPCDeath[npc.index] = view_as<Function>(UltraSkeleton_NPCDeath);
		func_NPCOnTakeDamage[npc.index] = INVALID_FUNCTION;
		func_NPCThink[npc.index] = view_as<Function>(UltraSkeleton_ClotThink);

		int activity = npc.LookupActivity("ACT_MP_RUN_MELEE");
		if(activity > 0)
			npc.StartActivity(activity);

		npc.m_flSpeed = 280.0;
		npc.m_flGetClosestTargetTime = 0.0;
		npc.m_flAttackHappens = 0.0;
		npc.m_flNextMeleeAttack = 0.0;
		npc.StartPathing();
		return npc;
	}
}

static void UltraSkeleton_ClotThink(int iNPC)
{
	UltraSkeleton npc = view_as<UltraSkeleton>(iNPC);
	float gameTime = GetGameTime(iNPC);
	if(npc.m_flNextDelayTime > gameTime)
		return;

	npc.m_flNextDelayTime = gameTime + DEFAULT_UPDATE_DELAY_FLOAT;
	npc.Update();

	if(npc.m_flGetClosestTargetTime < gameTime)
	{
		npc.m_iTarget = GetClosestTarget(iNPC);
		npc.m_flGetClosestTargetTime = gameTime + GetRandomRetargetTime();
	}

	if(!IsValidEnemy(iNPC, npc.m_iTarget))
	{
		npc.m_flGetClosestTargetTime = 0.0;
		return;
	}

	float vecTarget[3], vecSelf[3];
	WorldSpaceCenter(npc.m_iTarget, vecTarget);
	WorldSpaceCenter(iNPC, vecSelf);
	float distance = GetVectorDistance(vecTarget, vecSelf, true);
	npc.SetGoalEntity(npc.m_iTarget);

	if(npc.m_flAttackHappens)
	{
		if(npc.m_flAttackHappens > gameTime)
			return;

		npc.m_flAttackHappens = 0.0;
		npc.FaceTowards(vecTarget, 20000.0);

		Handle swingTrace;
		if(npc.DoSwingTrace(swingTrace, npc.m_iTarget))
		{
			int target = TR_GetEntityIndex(swingTrace);
			if(target > 0)
			{
				float vecHit[3];
				TR_GetEndPosition(vecHit, swingTrace);
				SDKHooks_TakeDamage(target, iNPC, iNPC, ULTRA_SKELETON_DAMAGE, DMG_CLUB, -1, _, vecHit);
			}
		}
		delete swingTrace;
	}
	else if(npc.m_flNextMeleeAttack < gameTime && distance < 10000.0)
	{
		npc.AddGesture("ACT_MP_ATTACK_STAND_MELEE");
		npc.m_flAttackHappens = gameTime + 0.5;
		npc.m_flNextMeleeAttack = gameTime + 1.2;
	}
}

static void UltraSkeleton_NPCDeath(int entity)
{
	CClotBody npc = view_as<CClotBody>(entity);
	if(IsValidEntity(npc.m_iWearable1))
		RemoveEntity(npc.m_iWearable1);

	EmitSoundToAll(ULTRA_SKELETON_SOUND, entity);
}
