#pragma semicolon 1
#pragma newdecls required

//The explosive units: rocket sniper, bumper skeleton and the bomb it carries, bomb caster, bomber soldier

#define BOMBZ_BOMB_MODEL		"models/props_lakeside_event/bomb_temp.mdl"
#define BOMBZ_HEAD_MODEL		"models/props_lakeside_event/bomb_temp_hat.mdl"
#define BOMBZ_CAR_MODEL			"models/player/items/taunts/bumpercar/parts/bumpercar.mdl"
#define BOMBZ_ROCKET_MODEL		"models/weapons/w_models/w_rocket.mdl"
#define BOMBZ_CASTER_HAT		"models/workshop/player/items/all_class/witchhat/witchhat_soldier.mdl"
#define BOMBZ_EXPLODE_SOUND		"weapons/explode1.wav"
#define BOMBZ_BEEP_SOUND		"buttons/button17.wav"
#define BOMBZ_THROW_SOUND		"weapons/grenade_launcher_shoot.wav"
#define BOMBZ_CAST_SOUND		"misc/halloween/spell_overheal.wav"
#define BOMBZ_LASER_SOUND		"ambient/energy/zap9.wav"

#define SNIPER_ROCKET_DAMAGE	150.0
#define SNIPER_ROCKET_RADIUS	80.0
#define SNIPER_ROCKET_SPEED		1800.0
#define SNIPER_ROCKETS			3
#define SNIPER_ROCKET_GAP		0.15
#define SNIPER_COOLDOWN			2.5
#define SNIPER_WARNING			1.5
#define SNIPER_LOCK				0.4
#define SNIPER_DROP				20.0	//Aims this far below their middle
#define SNIPER_HEIGHT			68.0

#define BUMPER_SPEED			250.0
#define BUMPER_TRAMPLE_DAMAGE	25.0
#define BUMPER_TRAMPLE_RADIUS	80.0
#define BUMPER_TRAMPLE_COOLDOWN	0.2		//Per player, 5 hits a second
#define BUMPER_APART			110.0	//Cars closer than this steer away from each other
#define BUMPER_FUSE_HEALTH		0.3		//Of max health
#define BUMPER_FUSE				1.5
#define KINGCAR_TRAMPLE_DAMAGE	50.0
#define KINGCAR_TRAMPLE_RADIUS	130.0
#define KINGCAR_SUMMON_COOLDOWN	12.0
#define KINGCAR_SUMMON_COUNT	2
#define KINGCAR_SUMMON_MAX		4
#define KINGCAR_SUMMON_HEALTH	30		//Each has this fraction of the king's health
#define KINGCAR_SUMMON_MULTI	1.2		//Their damage, on top of the king's
#define KINGCAR_BUFF			"Backstab SpeedBonus"	//Movement speed only
#define KINGCAR_BUFF_RADIUS		400.0
#define KINGCAR_BUFF_TIME		2.0		//Lasts this long after leaving the radius

//Fodder that keeps coming while the last wave's bosses live
#define SUPPORT_INTERVAL		6.0
#define SUPPORT_PER_TICK		3
#define SUPPORT_MAX				12
#define ARENA_WALLS_DELAY		10.0	//After the disc starts to fall, which warns for about 8s

#define DUCK_FUSE_HEALTH		0.1		//A car carrying a duck only goes off this low

#define DUCK_MODEL				"models/workshop/player/items/pyro/eotl_ducky/eotl_bonus_duck.mdl"
#define DUCK_SOUND				"misc/halloween/duck_pickup_pos_01.wav"
#define DUCK_VOICE				"vo/halloween_merasmus/sf14_merasmus_minigame_duckhunt_bonusducks_03.mp3"
#define DUCK_LIFETIME			30.0
#define DUCK_PICKUP_RANGE		60.0
#define DUCK_BUFF_TIME			10.0

#define CARBOMB_DAMAGE			600.0	//To players, also what the car's own blast does
#define BOMB_NPC_HEALTH			0.1		//A passed or dropped bomb hurts its own side for this much of its carrier's max health
#define CARBOMB_RADIUS			250.0
#define CARBOMB_FUSE			2.5
#define CARBOMB_SHORT_FUSE		1.5		//The car was already beeping
#define CARBOMB_KNOCK			550.0
#define CARBOMB_KNOCK_UP		250.0

#define CASTER_RANGE			350.0
#define CASTER_COOLDOWN			4.5
#define CASTER_FUSE				3.0
#define CASTER_PASSED_FUSE		0.5
#define CASTER_DAMAGE			240.0	//To whoever carries it, about 800 with the multiplier it has around wave 39
#define CASTER_SPLASH_RADIUS	200.0	//Their teammates
#define CASTER_SPLASH_FALLOFF	0.7		//Lost at the edge
#define CASTER_STUN				0.5
#define CASTER_TOUCH_RANGE		80.0
#define CASTER_PASS_DOT			0.707	//45 degrees either way
#define CASTER_MELEE_DAMAGE		30.0
#define CASTER_HIDE_DISTANCE	150.0	//Close enough to the ally it fell back to

#define BOMBER_DAMAGE			120.0
#define BOMBER_DIRECT_DAMAGE	250.0
#define BOMBER_RADIUS			146.0
#define BOMBER_SPEED			800.0
#define BOMBER_FUSE				2.0
#define BOMBER_RANGE			500.0
#define BOMBER_COOLDOWN			1.5
#define BOMBER_MELEE_DAMAGE		30.0

static float f_SniperAimStart[MAXENTITIES];
static float f_SniperAim[MAXENTITIES][3];
static int i_SniperRockets[MAXENTITIES];
static float f_SniperNextRocket[MAXENTITIES];
static float f_SniperAnnounce;
static bool b_CasterCast[MAXENTITIES];	//Has thrown one, falls back until the next is ready
static int i_BombZBeam;

static float f_BumperFuse[MAXENTITIES];
static float f_BumperNextBeep[MAXENTITIES];
static bool b_BumperBlown[MAXENTITIES];
static bool b_BumperDuck[MAXENTITIES];
static float f_CarBombDamage[MAXENTITIES];	//To hostiles
static bool b_BumperKing[MAXENTITIES];
static float f_KingCarSummon[MAXENTITIES];
static int i_KingCarMinion[MAXENTITIES][KINGCAR_SUMMON_MAX];
static int i_SupportAlive[SUPPORT_MAX];
static int i_SupportRun;
static float f_BumperNextHit[MAXENTITIES][MAXPLAYERS + 1];
static int i_BumperCar[MAXENTITIES];
static int i_BumperBomb[MAXENTITIES];

static float f_CarBombAt[MAXENTITIES];
static float f_CarBombVelocity[MAXENTITIES][3];
static float f_CarBombLast[MAXENTITIES];
static float f_CarBombNextBeep[MAXENTITIES];

//The bomb on a player's head, or on the enemy it was passed to
static int i_HeadHat[MAXPLAYERS + 1] = {INVALID_ENT_REFERENCE, ...};
static int i_HeadCaster[MAXPLAYERS + 1];
static int i_HeadEnemy[MAXPLAYERS + 1] = {INVALID_ENT_REFERENCE, ...};
static float f_HeadAt[MAXPLAYERS + 1];
static float f_HeadNextBeep[MAXPLAYERS + 1];

void BombZombies_OnMapStart_NPC()
{
	Wizard_Precache();
	f_SniperAnnounce = 0.0;
	for(int i; i <= MaxClients; i++)
	{
		i_HeadHat[i] = INVALID_ENT_REFERENCE;
		i_HeadEnemy[i] = INVALID_ENT_REFERENCE;
	}
	PrecacheModel(BOMBZ_BOMB_MODEL);
	PrecacheModel(BOMBZ_HEAD_MODEL);
	PrecacheModel(BOMBZ_CAR_MODEL);
	PrecacheModel(BOMBZ_ROCKET_MODEL);
	PrecacheModel(BOMBZ_CASTER_HAT);
	PrecacheModel("models/player/sniper.mdl");
	PrecacheModel("models/player/soldier.mdl");
	PrecacheModel("models/player/items/sniper/sniper_zombie.mdl");
	PrecacheModel("models/player/items/soldier/soldier_zombie.mdl");
	PrecacheModel("models/weapons/c_models/c_sniperrifle/c_sniperrifle.mdl");
	PrecacheModel("models/weapons/c_models/c_shovel/c_shovel.mdl");
	PrecacheModel("models/weapons/c_models/c_dumpster_device/c_dumpster_device.mdl");
	PrecacheModel("models/workshop/player/items/soldier/dec15_diplomat/dec15_diplomat.mdl");
	PrecacheModel(SKELETON_MODEL);
	PrecacheModel(DUCK_MODEL);
	PrecacheModel(SKELETON_CROWN);
	PrecacheSound(DUCK_SOUND);
	PrecacheSound(DUCK_VOICE);
	PrecacheSound(BOMBZ_EXPLODE_SOUND);
	PrecacheSound(BOMBZ_BEEP_SOUND);
	PrecacheSound(BOMBZ_THROW_SOUND);
	PrecacheSound(BOMBZ_CAST_SOUND);
	PrecacheSound(BOMBZ_LASER_SOUND);
	PrecacheSound("weapons/sniper_railgun_world_reload.wav");
	PrecacheSound("weapons/rocket_shoot.wav");
	PrecacheSound(SKELETON_BREAK_SOUND);
	i_BombZBeam = PrecacheModel("materials/sprites/laserbeam.vmt");

	BombZombies_Add("Long Range Boomer", "npc_bomb_sniper", "long_range_boomer", Type_Common, BombSniperSummon);
	BombZombies_Add("Bumpered Skeleton", "npc_skeleton_bumper", "bumper_skeleton", Type_Common, BumperSummon);
	BombZombies_Add("Bumpered Skeleton King", "npc_bumper_king", "bumper_skeleton_king", Type_Common, KingCarSummon);
	BombZombies_Add("Dropped Bomb", "npc_car_bomb", "dropped_bomb", Type_Hidden, CarBombSummon);
	BombZombies_Add("Headbomb Castbomber", "npc_bomb_caster", "headbomb_castbomber", Type_Common, CasterSummon);
	BombZombies_Add("Headbomb Bomber", "npc_bomb_soldier", "headbomb_bomber", Type_Common, BomberSummon);
}

static void BombZombies_Add(const char[] name, const char[] plugin, const char[] icon, int category, Function func)
{
	NPCData data;
	strcopy(data.Name, sizeof(data.Name), name);
	strcopy(data.Plugin, sizeof(data.Plugin), plugin);
	strcopy(data.Icon, sizeof(data.Icon), icon);
	data.IconCustom = true;
	data.Flags = 0;
	data.Category = category;
	data.Func = func;
	NPC_Add(data);
}

static void BombZ_Effect(float pos[3])
{
	ParticleEffectAt(pos, "ExplosionCore_MidAir", 0.5);
	EmitSoundToAll(BOMBZ_EXPLODE_SOUND, SOUND_FROM_WORLD, .origin = pos);
}

//Hurts the other side and buildings
static void BombZ_Explode(int owner, float pos[3], float damage, float radius)
{
	BombZ_Effect(pos);
	Explode_Logic_Custom(damage, owner, owner, -1, pos, radius, _, _, GetTeam(owner) != TFTeam_Red, .inflictor = owner);
}

static bool BombZ_ValidPlayer(int client)
{
	return Monoculus_ValidPlayer(client);
}

//A bomb in place of the hat, on anything with a head
static int BombZ_HeadBomb(int parent)
{
	int hat = CreateEntityByName("prop_dynamic_override");
	if(!IsValidEntity(hat))
		return INVALID_ENT_REFERENCE;

	DispatchKeyValue(hat, "model", BOMBZ_HEAD_MODEL);
	DispatchKeyValue(hat, "solid", "0");
	DispatchSpawn(hat);
	SetVariantString("!activator");
	AcceptEntityInput(hat, "SetParent", parent);
	SetVariantString("head");
	AcceptEntityInput(hat, "SetParentAttachment", parent);
	return EntIndexToEntRef(hat);
}

static void BombZ_Remove(int ref)
{
	int entity = EntRefToEntIndex(ref);
	if(entity > MaxClients && IsValidEntity(entity))
		RemoveEntity(entity);
}

//Keeps between the two ranges, true when in place with a clear shot
static bool BombZ_Kite(CClotBody npc, int target, float minRange, float maxRange)
{
	float vecTarget[3], vecSelf[3];
	WorldSpaceCenter(target, vecTarget);
	WorldSpaceCenter(npc.index, vecSelf);
	float distance = GetVectorDistance(vecTarget, vecSelf);
	bool visible = Can_I_See_Enemy(npc.index, target) == target;

	if(!visible || distance > maxRange)
	{
		Wizard_Chase(npc, target);
		return false;
	}

	if(distance < minRange)
	{
		float away[3];
		BackoffFromOwnPositionAndAwayFromEnemy(npc, target, _, away);
		if(Wizard_GroundAt(npc, away))
		{
			npc.SetGoalVector(away, true);
			npc.StartPathing();
			return true;
		}
	}

	npc.StopPathing();
	npc.FaceTowards(vecTarget, 2000.0);
	return true;
}

/*
	Rocket Sniper
*/
static any BombSniperSummon(int client, float vecPos[3], float vecAng[3], int team)
{
	CClotBody npc = CClotBody(vecPos, vecAng, "models/player/sniper.mdl", "1.0", "3500", team);
	Wizard_Setup(npc, "sniper", "models/player/items/sniper/sniper_zombie.mdl", 230.0);
	int entity = npc.index;
	int activity = npc.LookupActivity("ACT_MP_RUN_PRIMARY");
	if(activity > 0)
		npc.StartActivity(activity);

	func_NPCThink[entity] = view_as<Function>(BombSniper_ClotThink);
	npc.m_iWearable2 = npc.EquipItem("head", "models/weapons/c_models/c_sniperrifle/c_sniperrifle.mdl");
	npc.m_iWearable3 = EntRefToEntIndex(BombZ_HeadBomb(entity));
	npc.m_flNextRangedAttack = GetGameTime(entity) + 3.0;
	f_SniperAimStart[entity] = 0.0;
	i_SniperRockets[entity] = 0;

	//Arrives announced and far away, like the Eye Sniper
	if(team != TFTeam_Red)
	{
		if(f_SniperAnnounce < GetGameTime())
		{
			EmitSoundToAll("weapons/sniper_railgun_world_reload.wav", _, _, _, _, 1.0);
			EmitSoundToAll("weapons/sniper_railgun_world_reload.wav", _, _, _, _, 1.0);
			for(int player = 1; player <= MaxClients; player++)
			{
				if(IsClientInGame(player) && !IsFakeClient(player))
				{
					SetGlobalTransTarget(player);
					ShowGameText(player, "voice_player", 1, "%t", "Snipers Appear");
				}
			}
		}
		f_SniperAnnounce = GetGameTime() + 20.0;
		TeleportDiversioToRandLocation(entity, _, 1750.0, 1250.0);
	}
	return npc;
}

static void BombSniper_ClotThink(int iNPC)
{
	CClotBody npc = view_as<CClotBody>(iNPC);
	if(!Wizard_Think(npc))
	{
		if(!IsValidEnemy(iNPC, npc.m_iTarget))
		{
			f_SniperAimStart[iNPC] = 0.0;
			i_SniperRockets[iNPC] = 0;
		}
		return;
	}

	int target = npc.m_iTarget;
	if(!IsValidEnemy(iNPC, target))
	{
		npc.StopPathing();
		npc.m_flGetClosestTargetTime = 0.0;
		f_SniperAimStart[iNPC] = 0.0;
		i_SniperRockets[iNPC] = 0;
		return;
	}

	float gameTime = GetGameTime(iNPC);
	float eyes[3];
	GetEntPropVector(iNPC, Prop_Data, "m_vecAbsOrigin", eyes);
	eyes[2] += SNIPER_HEIGHT;

	//The volley, all at the same spot
	if(i_SniperRockets[iNPC])
	{
		npc.StopPathing();
		npc.FaceTowards(f_SniperAim[iNPC], 15000.0);
		if(f_SniperNextRocket[iNPC] > gameTime)
			return;

		f_SniperNextRocket[iNPC] = gameTime + SNIPER_ROCKET_GAP;
		BombSniper_Fire(npc, eyes);
		if(!--i_SniperRockets[iNPC])
			npc.m_flNextRangedAttack = gameTime + SNIPER_COOLDOWN;

		return;
	}

	if(!f_SniperAimStart[iNPC])
	{
		if(!BombZ_Kite(npc, target, 500.0, 9999.0) || npc.m_flNextRangedAttack > gameTime)
			return;

		f_SniperAimStart[iNPC] = gameTime;
		WorldSpaceCenter(target, f_SniperAim[iNPC]);
		f_SniperAim[iNPC][2] -= SNIPER_DROP;
	}

	npc.StopPathing();
	float elapsed = gameTime - f_SniperAimStart[iNPC];
	if(elapsed < SNIPER_WARNING - SNIPER_LOCK)
	{
		WorldSpaceCenter(target, f_SniperAim[iNPC]);
		f_SniperAim[iNPC][2] -= SNIPER_DROP;
	}
	npc.FaceTowards(f_SniperAim[iNPC], 15000.0);

	if(elapsed < SNIPER_WARNING)
	{
		TE_SetupBeamPoints(eyes, f_SniperAim[iNPC], i_BombZBeam, 0, 0, 0, 0.12, 1.0, 1.0, 0, 0.0, {255, 140, 0, 50}, 3);
		TE_SendToAll();
		return;
	}

	f_SniperAimStart[iNPC] = 0.0;
	i_SniperRockets[iNPC] = SNIPER_ROCKETS;
	f_SniperNextRocket[iNPC] = gameTime;
}

static void BombSniper_Fire(CClotBody npc, float start[3])
{
	int rocket = npc.FireParticleRocket(f_SniperAim[npc.index], SNIPER_ROCKET_DAMAGE, SNIPER_ROCKET_SPEED, SNIPER_ROCKET_RADIUS, "rockettrail", true, GetTeam(npc.index) != TFTeam_Red, true, start, .hide_projectile = false);
	if(rocket == -1)
		return;

	SetEntityModel(rocket, BOMBZ_ROCKET_MODEL);
	SetEntPropFloat(rocket, Prop_Send, "m_flModelScale", 0.6);
	WandProjectile_ApplyFunctionToEntity(rocket, BombSniper_RocketTouch);
	EmitSoundToAll("weapons/rocket_shoot.wav", npc.index, _, NORMAL_ZOMBIE_SOUNDLEVEL, _, 0.8, 130);
	npc.AddGesture("ACT_MP_ATTACK_STAND_PRIMARY");
}

static void BombSniper_RocketTouch(int entity, int target)
{
	if(target >= 0 && target < MAXENTITIES)
	{
		int owner = GetEntPropEnt(entity, Prop_Send, "m_hOwnerEntity");
		if(IsValidEntity(owner) && owner > MaxClients)
		{
			float pos[3];
			GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", pos);
			BombZ_Explode(owner, pos, fl_rocket_particle_dmg[entity], SNIPER_ROCKET_RADIUS);
		}
	}

	BombZ_Remove(i_WandParticle[entity]);
	RemoveEntity(entity);
}

/*
	Bumper Skeleton
*/
static any BumperSummon(int client, float vecPos[3], float vecAng[3], int team, const char[] data)
{
	CClotBody npc = CClotBody(vecPos, vecAng, SKELETON_MODEL, "1.0", "9000", team, false);
	int entity = npc.index;
	i_NpcWeight[entity] = 2;
	npc.m_iBleedType = BLEEDTYPE_SKELETON;
	ApplyStatusEffect(npc.index, npc.index, "Thick Blood", 999999.0);	//Immune to bleed
	npc.m_iStepNoiseType = 0;
	npc.m_iNpcStepVariation = 0;
	npc.m_bDissapearOnDeath = true;
	npc.m_flRangedArmor = 0.7;
	SetEntProp(entity, Prop_Send, "m_nSkin", team == TFTeam_Red ? 0 : 1);

	func_NPCDeath[entity] = view_as<Function>(Bumper_NPCDeath);
	func_NPCOnTakeDamage[entity] = INVALID_FUNCTION;
	func_NPCThink[entity] = view_as<Function>(Bumper_ClotThink);

	Bumper_Drive(npc);

	b_BumperKing[entity] = false;
	b_BumperDuck[entity] = StrEqual(data, "duck");
	int bomb = npc.EquipItemSeperate(b_BumperDuck[entity] ? DUCK_MODEL : BOMBZ_BOMB_MODEL);
	float offset[3] = {-45.0, 0.0, 30.0};
	TeleportEntity(bomb, offset, {0.0, 0.0, 0.0}, NULL_VECTOR);
	i_BumperBomb[entity] = EntIndexToEntRef(bomb);

	f_BumperFuse[entity] = 0.0;
	b_BumperBlown[entity] = false;
	return npc;
}

static any KingCarSummon(int client, float vecPos[3], float vecAng[3], int team, const char[] data)
{
	CClotBody npc = CClotBody(vecPos, vecAng, SKELETON_MODEL, "2.0", "1000000", team, false, true);
	int entity = npc.index;
	i_NpcWeight[entity] = 4;
	npc.m_iBleedType = BLEEDTYPE_SKELETON;
	ApplyStatusEffect(npc.index, npc.index, "Thick Blood", 999999.0);	//Immune to bleed
	npc.m_iStepNoiseType = 0;
	npc.m_iNpcStepVariation = 0;
	npc.m_bDissapearOnDeath = true;
	npc.m_flRangedArmor = 0.6;
	SetEntProp(entity, Prop_Send, "m_nSkin", team == TFTeam_Red ? 0 : 1);

	func_NPCDeath[entity] = view_as<Function>(Bumper_NPCDeath);
	func_NPCOnTakeDamage[entity] = INVALID_FUNCTION;
	func_NPCThink[entity] = view_as<Function>(Bumper_ClotThink);
	Bumper_Drive(npc);

	b_BumperKing[entity] = true;
	b_BumperDuck[entity] = false;
	b_BumperBlown[entity] = true;	//Never goes off, nor leaves a bomb
	f_BumperFuse[entity] = 0.0;
	i_BumperBomb[entity] = INVALID_ENT_REFERENCE;
	npc.m_iWearable2 = npc.EquipItem("head", SKELETON_CROWN);
	f_KingCarSummon[entity] = GetGameTime(entity) + 3.0;
	for(int i; i < KINGCAR_SUMMON_MAX; i++)
	{
		i_KingCarMinion[entity][i] = INVALID_ENT_REFERENCE;
	}

	if(StrContains(data, "support") != -1)
	{
		for(int i; i < SUPPORT_MAX; i++)
		{
			i_SupportAlive[i] = INVALID_ENT_REFERENCE;
		}
		CreateTimer(SUPPORT_INTERVAL, BombZ_SupportTimer, ++i_SupportRun, TIMER_REPEAT | TIMER_FLAG_NO_MAPCHANGE);

		DataPack pack;
		CreateDataTimer(1.0, BombZ_ArenaTimer, pack, TIMER_REPEAT | TIMER_FLAG_NO_MAPCHANGE);
		pack.WriteCell(i_SupportRun);
		pack.WriteCell(Waves_GetRoundScale());
	}
	return npc;
}

//Sat in the car, shared by the bumpers and their king
static void Bumper_Drive(CClotBody npc)
{
	int entity = npc.index;

	//Driving pose if the model has one, else sat down
	if(npc.LookupSequence("kart_idle") > 0)
	{
		npc.AddActivityViaSequence("kart_idle");
	}
	else
	{
		int activity = npc.LookupActivity("ACT_MP_CROUCH_MELEE");
		if(activity > 0)
			npc.StartActivity(activity);
	}

	npc.m_iWearable1 = npc.EquipItemSeperate(BOMBZ_CAR_MODEL);
	i_BumperCar[entity] = EntIndexToEntRef(npc.m_iWearable1);

	npc.m_flSpeed = BUMPER_SPEED;
	npc.m_flGetClosestTargetTime = 0.0;
	npc.StartPathing();

	for(int i; i <= MaxClients; i++)
	{
		f_BumperNextHit[entity][i] = 0.0;
	}
}

//The closest clear spot on the nav to one side of him, level, ahead or behind, else where he is
static void KingCar_SideSpot(const float self[3], const float forwards[3], const float right[3], float side, float spot[3])
{
	static const float mins[3] = {-30.0, -30.0, 0.0};
	static const float maxs[3] = {30.0, 30.0, 82.0};
	static const float Along[] = {0.0, 110.0, -110.0};
	for(int i; i < 7 * sizeof(Along); i++)
	{
		float distance = 130.0 + float(i / sizeof(Along)) * 40.0;
		float wanted[3];
		for(int a; a < 3; a++)
			wanted[a] = self[a] + right[a] * side * distance + forwards[a] * Along[i % sizeof(Along)];

		CNavArea area = TheNavMesh.GetNearestNavArea(wanted, false, 150.0, false, true);
		if(area == NULL_AREA)
			continue;

		area.GetClosestPointOnArea(wanted, spot);
		//Snapped too far off, so there's no nav at that spot itself
		if(FloatAbs(spot[0] - wanted[0]) > 40.0 || FloatAbs(spot[1] - wanted[1]) > 40.0)
			continue;

		float raised[3];
		raised = spot;
		raised[2] += 18.0;
		//Nothing between him and it either, so none end up behind a wall
		Handle trace = TR_TraceHullFilterEx(raised, raised, mins, maxs, MASK_PLAYERSOLID, Monoculus_TraceSolid);
		bool blocked = TR_DidHit(trace);
		delete trace;
		if(blocked)
			continue;

		float chest[3];
		chest = self;
		chest[2] += 60.0;
		raised[2] += 42.0;
		trace = TR_TraceRayFilterEx(chest, raised, MASK_PLAYERSOLID, RayType_EndPoint, Monoculus_TraceSolid);
		blocked = TR_DidHit(trace);
		delete trace;
		if(!blocked)
			return;
	}

	spot[0] = self[0];
	spot[1] = self[1];
	spot[2] = self[2];
}

static void KingCar_Think(CClotBody npc)
{
	int entity = npc.index;
	float self[3], pos[3], ang[3];
	GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", self);

	int slots = 0;
	for(int i; i < KINGCAR_SUMMON_MAX; i++)
	{
		int minion = EntRefToEntIndex(i_KingCarMinion[entity][i]);
		if(minion <= MaxClients || !IsValidEntity(minion) || b_NpcHasDied[minion])
		{
			slots++;
			continue;
		}

		GetEntPropVector(minion, Prop_Data, "m_vecAbsOrigin", pos);
		if(GetVectorDistance(self, pos) < KINGCAR_BUFF_RADIUS)
			ApplyStatusEffect(entity, minion, KINGCAR_BUFF, KINGCAR_BUFF_TIME);
	}

	if(!slots || f_KingCarSummon[entity] > GetGameTime(entity))
		return;

	f_KingCarSummon[entity] = GetGameTime(entity) + KINGCAR_SUMMON_COOLDOWN;
	GetEntPropVector(entity, Prop_Data, "m_angRotation", ang);
	int health = ReturnEntityMaxHealth(entity) / KINGCAR_SUMMON_HEALTH;
	float forwards[3], right[3], up[3];
	GetAngleVectors(ang, forwards, right, up);
	int made;
	for(int i; i < KINGCAR_SUMMON_MAX && made < KINGCAR_SUMMON_COUNT; i++)
	{
		int minion = EntRefToEntIndex(i_KingCarMinion[entity][i]);
		if(minion > MaxClients && IsValidEntity(minion) && !b_NpcHasDied[minion])
			continue;

		float spot[3];
		KingCar_SideSpot(self, forwards, right, made % 2 ? 1.0 : -1.0, spot);
		minion = NPC_CreateByName("npc_skeleton_bumper", -1, spot, ang, GetTeam(entity));
		if(minion == -1)
			continue;

		SetEntProp(minion, Prop_Data, "m_iHealth", health);
		SetEntProp(minion, Prop_Data, "m_iMaxHealth", health);
		fl_Extra_Damage[minion] = fl_Extra_Damage[entity] * KINGCAR_SUMMON_MULTI;
		NpcAddedToZombiesLeftCurrently(minion, true);
		i_KingCarMinion[entity][i] = EntIndexToEntRef(minion);
		made++;
	}

	if(made)
		EmitSoundToAll(SKELETON_SUMMON_SOUND, entity, _, RAIDBOSS_ZOMBIE_SOUNDLEVEL);
}

static bool BombZ_SupportBossAlive()
{
	static const char Bosses[][] = {"npc_bumper_king", "npc_skeleton_colossus", "npc_pumpkin_knight_giant", "npc_spy_boss"};
	int ids[sizeof(Bosses)];
	for(int b; b < sizeof(Bosses); b++)
	{
		ids[b] = NPC_GetByPlugin(Bosses[b]);
	}

	for(int i; i < i_MaxcountNpcTotal; i++)
	{
		int other = EntRefToEntIndexFast(i_ObjectsNpcsTotal[i]);
		if(!IsValidEntity(other) || b_NpcHasDied[other] || GetTeam(other) == TFTeam_Red)
			continue;

		for(int b; b < sizeof(Bosses); b++)
		{
			if(i_NpcInternalId[other] == ids[b])
				return true;
		}
	}
	return false;
}

static Action BombZ_SupportTimer(Handle timer, int run)
{
	if(run != i_SupportRun || !BombZ_SupportBossAlive())
		return Plugin_Stop;

	//Small eye heavies, scouts and skeletons
	static const char SupportPlugins[][] = {"npc_eye_heavy", "npc_zombie_scout_grave", "npc_skeleton"};
	static const int SupportHealth[] = {40000, 20000, 20000};
	static const float SupportDamage[] = {2.3, 1.6, 2.5};

	int made;
	for(int i; i < SUPPORT_MAX && made < SUPPORT_PER_TICK; i++)
	{
		int old = EntRefToEntIndex(i_SupportAlive[i]);
		if(old > MaxClients && IsValidEntity(old) && !b_NpcHasDied[old])
			continue;

		float pos[3], ang[3];
		if(!Spawns_GetNextPos(pos, ang))
			break;

		int type = GetRandomInt(0, sizeof(SupportPlugins) - 1);
		int npc = NPC_CreateByName(SupportPlugins[type], -1, pos, ang, TFTeam_Blue);
		if(npc == -1)
			continue;

		SetEntProp(npc, Prop_Data, "m_iHealth", SupportHealth[type]);
		SetEntProp(npc, Prop_Data, "m_iMaxHealth", SupportHealth[type]);
		fl_Extra_Damage[npc] = SupportDamage[type];
		NpcAddedToZombiesLeftCurrently(npc, true);
		i_SupportAlive[i] = EntIndexToEntRef(npc);
		made++;
	}
	return Plugin_Continue;
}

//Once this wave is beaten, the arena opens up for Ultrarasmus
static Action BombZ_ArenaTimer(Handle timer, DataPack pack)
{
	pack.Reset();
	int run = pack.ReadCell();
	int wave = pack.ReadCell();
	int now = Waves_GetRoundScale();
	//A newer run, or the game was lost and went back
	if(run != i_SupportRun || now < wave)
		return Plugin_Stop;

	if(now == wave)
		return Plugin_Continue;

	ExcuteRelay("arena_collapse");
	CreateTimer(ARENA_WALLS_DELAY, BombZ_WallsTimer, run, TIMER_FLAG_NO_MAPCHANGE);
	return Plugin_Stop;
}

static Action BombZ_WallsTimer(Handle timer, int run)
{
	if(run == i_SupportRun)
		ExcuteRelay("arena_inwalls_start");

	return Plugin_Stop;
}

static void Bumper_ClotThink(int iNPC)
{
	CClotBody npc = view_as<CClotBody>(iNPC);
	if(npc.m_flNextDelayTime > GetGameTime(iNPC))
		return;

	npc.m_flNextDelayTime = GetGameTime(iNPC) + DEFAULT_UPDATE_DELAY_FLOAT;
	npc.Update();

	float gameTime = GetGameTime(iNPC);
	float self[3];
	GetEntPropVector(iNPC, Prop_Data, "m_vecAbsOrigin", self);

	for(int client = 1; client <= MaxClients; client++)
	{
		if(!IsValidEnemy(iNPC, client) || f_BumperNextHit[iNPC][client] > gameTime)
			continue;

		float pos[3];
		GetClientAbsOrigin(client, pos);
		if(FloatAbs(pos[2] - self[2]) > (b_BumperKing[iNPC] ? 150.0 : 80.0))
			continue;

		float flat[3];
		MakeVectorFromPoints(self, pos, flat);
		flat[2] = 0.0;
		if(GetVectorLength(flat) > (b_BumperKing[iNPC] ? KINGCAR_TRAMPLE_RADIUS : BUMPER_TRAMPLE_RADIUS))
			continue;

		f_BumperNextHit[iNPC][client] = gameTime + BUMPER_TRAMPLE_COOLDOWN;
		SDKHooks_TakeDamage(client, iNPC, iNPC, b_BumperKing[iNPC] ? KINGCAR_TRAMPLE_DAMAGE : BUMPER_TRAMPLE_DAMAGE, DMG_CLUB, -1);
		EmitSoundToAll("weapons/bumper_car_hit_ball.wav", client, _, NORMAL_ZOMBIE_SOUNDLEVEL);
		NormalizeVector(flat, flat);
		ScaleVector(flat, 200.0);
		flat[2] = 120.0;
		TeleportEntity(client, NULL_VECTOR, NULL_VECTOR, flat);
	}

	if(b_BumperKing[iNPC])
	{
		KingCar_Think(npc);
	}
	else if(!f_BumperFuse[iNPC])
	{
		if(float(GetEntProp(iNPC, Prop_Data, "m_iHealth")) <= float(ReturnEntityMaxHealth(iNPC)) * (b_BumperDuck[iNPC] ? DUCK_FUSE_HEALTH : BUMPER_FUSE_HEALTH))
		{
			f_BumperFuse[iNPC] = gameTime + BUMPER_FUSE;
			f_BumperNextBeep[iNPC] = 0.0;
		}
	}
	else
	{
		if(f_BumperNextBeep[iNPC] < gameTime)
		{
			f_BumperNextBeep[iNPC] = gameTime + 0.25;
			EmitSoundToAll(BOMBZ_BEEP_SOUND, iNPC, _, RAIDBOSS_ZOMBIE_SOUNDLEVEL, _, 1.0, 120);
			spawnRing_Vectors(self, CARBOMB_RADIUS * 2.0, 0.0, 0.0, 5.0, "materials/sprites/laserbeam.vmt", 255, 100, 0, 220, 1, 0.3, 5.0, 0.0, 1);
		}

		if(f_BumperFuse[iNPC] < gameTime)
		{
			b_BumperBlown[iNPC] = true;
			float pos[3];
			WorldSpaceCenter(iNPC, pos);
			BombZ_Explode(iNPC, pos, CARBOMB_DAMAGE, CARBOMB_RADIUS);
			SmiteNpcToDeath(iNPC);
			return;
		}
	}

	if(npc.m_flGetClosestTargetTime < gameTime)
	{
		npc.m_iTarget = GetClosestTarget(iNPC);
		npc.m_flGetClosestTargetTime = gameTime + GetRandomRetargetTime();
	}

	int target = npc.m_iTarget;
	if(!IsValidEnemy(iNPC, target))
	{
		npc.StopPathing();
		npc.m_flGetClosestTargetTime = 0.0;
		return;
	}
	Bumper_Chase(npc, target);
}

//Chases, but swerves off other cars so they don't sit inside one another
static void Bumper_Chase(CClotBody npc, int target)
{
	int entity = npc.index;
	float self[3], vecTarget[3];
	GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", self);
	GetEntPropVector(target, Prop_Data, "m_vecAbsOrigin", vecTarget);

	float away[3];
	//Close in or out of sight, the path matters more than the spacing
	if(!b_BumperKing[entity] && GetVectorDistance(self, vecTarget) > BUMPER_APART && Can_I_See_Enemy(entity, target) == target)
	{
		int bumper = NPC_GetByPlugin("npc_skeleton_bumper");
		int king = NPC_GetByPlugin("npc_bumper_king");
		for(int i; i < i_MaxcountNpcTotal; i++)
		{
			int other = EntRefToEntIndexFast(i_ObjectsNpcsTotal[i]);
			if(other == entity || !IsValidEntity(other) || b_NpcHasDied[other] || (i_NpcInternalId[other] != bumper && i_NpcInternalId[other] != king))
				continue;

			float pos[3], push[3];
			GetEntPropVector(other, Prop_Data, "m_vecAbsOrigin", pos);
			SubtractVectors(self, pos, push);
			push[2] = 0.0;
			float distance = NormalizeVector(push, push);
			if(distance > BUMPER_APART)
				continue;

			//Right on top of each other, so each picks its own way
			if(distance < 1.0)
			{
				push[0] = Cosine(float(entity));
				push[1] = Sine(float(entity));
			}

			ScaleVector(push, 1.0 - distance / BUMPER_APART);
			AddVectors(away, push, away);
		}
	}

	if(!away[0] && !away[1])
	{
		Wizard_Chase(npc, target);
		return;
	}

	float goal[3];
	SubtractVectors(vecTarget, self, goal);
	goal[2] = 0.0;
	NormalizeVector(goal, goal);
	ScaleVector(away, 1.5);
	AddVectors(goal, away, goal);
	NormalizeVector(goal, goal);
	ScaleVector(goal, 150.0);
	AddVectors(self, goal, goal);
	npc.SetGoalVector(goal);
	npc.StartPathing();
}

static void Bumper_NPCDeath(int entity)
{
	EmitSoundToAll(SKELETON_BREAK_SOUND, entity);
	BombZ_Remove(i_BumperCar[entity]);
	BombZ_Remove(i_BumperBomb[entity]);
	//The skull hat Ultrarasmus gives his
	CClotBody npc = view_as<CClotBody>(entity);
	if(IsValidEntity(npc.m_iWearable2))
		RemoveEntity(npc.m_iWearable2);

	//Killed before going off, the bomb stays behind
	if(b_BumperBlown[entity])
		return;

	float pos[3], angles[3];
	GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", pos);
	GetEntPropVector(entity, Prop_Data, "m_angRotation", angles);
	pos[2] += 30.0;
	if(b_BumperDuck[entity])
	{
		BombZ_DropDuck(pos);
		return;
	}

	char data[8];
	if(f_BumperFuse[entity])
		strcopy(data, sizeof(data), "short");

	int bomb = NPC_CreateByName("npc_car_bomb", -1, pos, angles, GetTeam(entity), data);
	if(bomb > MaxClients)
	{
		fl_Extra_Damage[bomb] = fl_Extra_Damage[entity];
		f_CarBombDamage[bomb] = float(ReturnEntityMaxHealth(entity)) * BOMB_NPC_HEALTH;
	}
}

static void BombZ_DropDuck(const float pos[3])
{
	int duck = CreateEntityByName("prop_dynamic_override");
	if(!IsValidEntity(duck))
		return;

	DispatchKeyValue(duck, "model", DUCK_MODEL);
	DispatchKeyValue(duck, "solid", "0");
	DispatchKeyValue(duck, "modelscale", "1.5");
	DispatchSpawn(duck);
	TeleportEntity(duck, pos, NULL_VECTOR, NULL_VECTOR);

	int glow = TF2_CreateGlow(duck);
	SetVariantColor(view_as<int>({0, 255, 0, 255}));
	AcceptEntityInput(glow, "SetGlowColor");

	DataPack pack;
	CreateDataTimer(0.1, BombZ_DuckThink, pack, TIMER_REPEAT | TIMER_FLAG_NO_MAPCHANGE);
	pack.WriteCell(EntIndexToEntRef(duck));
	pack.WriteCell(EntIndexToEntRef(glow));
	pack.WriteFloat(GetGameTime() + DUCK_LIFETIME);
}

static Action BombZ_DuckThink(Handle timer, DataPack pack)
{
	pack.Reset();
	int duck = EntRefToEntIndex(pack.ReadCell());
	int glow = pack.ReadCell();
	float expires = pack.ReadFloat();
	if(duck <= MaxClients || !IsValidEntity(duck))
	{
		BombZ_Remove(glow);
		return Plugin_Stop;
	}

	float pos[3];
	GetEntPropVector(duck, Prop_Data, "m_vecAbsOrigin", pos);
	for(int client = 1; client <= MaxClients; client++)
	{
		if(!IsClientInGame(client) || !IsPlayerAlive(client) || GetTeam(client) != TFTeam_Red || TeutonType[client] != TEUTON_NONE || dieingstate[client] != 0)
			continue;

		float self[3];
		WorldSpaceCenter(client, self);
		if(GetVectorDistance(pos, self) > DUCK_PICKUP_RANGE)
			continue;

		ApplyStatusEffect(client, client, "Godly Motivation", DUCK_BUFF_TIME);
		EmitSoundToAll(DUCK_SOUND, client);
		EmitSoundToClient(client, DUCK_VOICE);
		expires = 0.0;
		break;
	}

	if(expires > GetGameTime())
		return Plugin_Continue;

	BombZ_Remove(glow);
	RemoveEntity(duck);
	return Plugin_Stop;
}

/*
	Dropped Bomb, can't be killed but any hit knocks it away
*/
static any CarBombSummon(int client, float vecPos[3], float vecAng[3], int team, const char[] data)
{
	float size[3] = {15.0, 15.0, 15.0};
	float mins[3] = {-15.0, -15.0, -15.0};
	CClotBody npc = CClotBody(vecPos, vecAng, BOMBZ_BOMB_MODEL, "1.3", "100000", team, false, .CustomThreeDimensions = size, .CustomThreeDimensionsextra = mins);
	int entity = npc.index;
	AddNpcToAliveList(entity, 1);	//Doesn't hold up the wave's spawns
	i_NpcWeight[entity] = 999;
	npc.m_iBleedType = 0;
	npc.m_iStepNoiseType = 0;
	npc.m_iNpcStepVariation = 0;
	npc.m_bDissapearOnDeath = true;
	i_npcspawnprotection[entity] = NPC_SPAWNPROT_OFF;
	b_NoGravity[entity] = true;
	b_IgnoreAllCollisionNPC[entity] = true;
	b_DoNotUnStuck[entity] = true;
	f_NoUnstuckVariousReasons[entity] = FAR_FUTURE;
	b_NoKnockbackFromSources[entity] = true;

	func_NPCDeath[entity] = INVALID_FUNCTION;
	func_NPCOnTakeDamage[entity] = view_as<Function>(CarBomb_OnTakeDamage);
	func_NPCThink[entity] = view_as<Function>(CarBomb_ClotThink);
	npc.StopPathing();

	f_CarBombAt[entity] = GetGameTime() + (StrEqual(data, "short") ? CARBOMB_SHORT_FUSE : CARBOMB_FUSE);
	f_CarBombLast[entity] = GetGameTime();
	f_CarBombNextBeep[entity] = 0.0;
	f_CarBombDamage[entity] = 900.0;	//Spawned on its own
	f_CarBombVelocity[entity][0] = 0.0;
	f_CarBombVelocity[entity][1] = 0.0;
	f_CarBombVelocity[entity][2] = 0.0;
	return npc;
}

static Action CarBomb_OnTakeDamage(int victim, int &attacker, int &inflictor, float &damage, int &damagetype, int &weapon, float damageForce[3], float damagePosition[3], int damagecustom)
{
	if(attacker <= 0)
		return Plugin_Continue;

	if(attacker <= MaxClients)
	{
		float from[3], pos[3], push[3];
		GetClientAbsOrigin(attacker, from);
		GetEntPropVector(victim, Prop_Data, "m_vecAbsOrigin", pos);
		MakeVectorFromPoints(from, pos, push);
		push[2] = 0.0;
		NormalizeVector(push, push);
		ScaleVector(push, CARBOMB_KNOCK);
		push[2] = CARBOMB_KNOCK_UP;
		f_CarBombVelocity[victim] = push;
	}

	damage = 0.0;
	return Plugin_Changed;
}

static void CarBomb_ClotThink(int iNPC)
{
	CClotBody npc = view_as<CClotBody>(iNPC);
	float gameTime = GetGameTime();
	float delta = fmin(gameTime - f_CarBombLast[iNPC], 0.1);
	f_CarBombLast[iNPC] = gameTime;

	npc.SetVelocity({0.0, 0.0, 0.0});
	npc.Update();

	float pos[3], next[3];
	GetEntPropVector(iNPC, Prop_Data, "m_vecAbsOrigin", pos);

	f_CarBombVelocity[iNPC][2] -= 800.0 * delta;
	for(int a; a < 3; a++)
		next[a] = pos[a] + f_CarBombVelocity[iNPC][a] * delta;

	float mins[3] = {-12.0, -12.0, -12.0};
	float maxs[3] = {12.0, 12.0, 12.0};
	Handle trace = TR_TraceHullFilterEx(pos, next, mins, maxs, MASK_PLAYERSOLID, Monoculus_TraceSolid);
	if(TR_DidHit(trace))
	{
		float normal[3];
		TR_GetPlaneNormal(trace, normal);
		TR_GetEndPosition(next, trace);
		if(normal[2] > 0.7)
		{
			//Rests on the floor, rolling to a stop
			f_CarBombVelocity[iNPC][0] *= 0.9;
			f_CarBombVelocity[iNPC][1] *= 0.9;
			f_CarBombVelocity[iNPC][2] = 0.0;
			next[0] = pos[0] + f_CarBombVelocity[iNPC][0] * delta;
			next[1] = pos[1] + f_CarBombVelocity[iNPC][1] * delta;
		}
		else
		{
			f_CarBombVelocity[iNPC][0] *= -0.4;
			f_CarBombVelocity[iNPC][1] *= -0.4;
		}
	}
	delete trace;
	SDKCall_SetLocalOrigin(iNPC, next);

	if(f_CarBombNextBeep[iNPC] < gameTime)
	{
		f_CarBombNextBeep[iNPC] = gameTime + 0.3;
		EmitSoundToAll(BOMBZ_BEEP_SOUND, iNPC, _, NORMAL_ZOMBIE_SOUNDLEVEL);
		spawnRing_Vectors(next, CARBOMB_RADIUS * 2.0, 0.0, 0.0, 5.0, "materials/sprites/laserbeam.vmt", 255, 100, 0, 220, 1, 0.35, 5.0, 0.0, 1);
	}

	if(f_CarBombAt[iNPC] > gameTime)
		return;

	func_NPCThink[iNPC] = INVALID_FUNCTION;
	next[2] += 10.0;
	BombZ_Effect(next);
	BombZ_HurtPlayers(iNPC, next, CARBOMB_DAMAGE, CARBOMB_RADIUS, 0.3);
	BombZ_HurtNpcs(iNPC, iNPC, next, f_CarBombDamage[iNPC], CARBOMB_RADIUS, 0.0);
	SmiteNpcToDeath(iNPC);
}

static void BombZ_HurtPlayers(int attacker, const float pos[3], float damage, float radius, float falloff, int skip = 0)
{
	for(int client = 1; client <= MaxClients; client++)
	{
		if(client == skip || !BombZ_ValidPlayer(client))
			continue;

		float center[3];
		WorldSpaceCenter(client, center);
		float distance = GetVectorDistance(pos, center);
		if(distance > radius || Monoculus_Blocked(pos, center))
			continue;

		SDKHooks_TakeDamage(client, attacker, attacker, damage * (1.0 - falloff * distance / radius), DMG_BLAST, -1, _, center);
	}
}

//The enemies of the players, stunned too if a time is given. Exactly this much before resistances
//An NPC can't damage itself, self is who the source's own share is credited to
static void BombZ_HurtNpcs(int source, int ignore, const float pos[3], float damage, float radius, float stun, int self = 0)
{
	for(int i; i < i_MaxcountNpcTotal; i++)
	{
		int victim = EntRefToEntIndexFast(i_ObjectsNpcsTotal[i]);
		if(victim == ignore || !IsValidEntity(victim) || b_NpcHasDied[victim] || GetTeam(victim) == TFTeam_Red)
			continue;

		float center[3];
		WorldSpaceCenter(victim, center);
		if(GetVectorDistance(pos, center) > radius || Monoculus_Blocked(pos, center))
			continue;

		if(stun > 0.0)
			FreezeNpcInTime(victim, stun);

		int attacker = (victim == source && self > 0) ? self : source;
		//Same team damage is dropped otherwise, and NPC attackers have their multiplier applied
		bool teamkiller = b_NpcIsTeamkiller[attacker];
		b_NpcIsTeamkiller[attacker] = true;
		float dealt = attacker > MaxClients ? damage / fmax(fl_Extra_Damage[attacker], 0.01) : damage;
		SDKHooks_TakeDamage(victim, attacker, attacker, dealt, DMG_BLAST, -1, _, center);
		b_NpcIsTeamkiller[attacker] = teamkiller;
	}
}

/*
	Bomb Caster
*/
static any CasterSummon(int client, float vecPos[3], float vecAng[3], int team)
{
	CClotBody npc = CClotBody(vecPos, vecAng, "models/player/soldier.mdl", "1.0", "4000", team);
	Wizard_Setup(npc, "soldier", "models/player/items/soldier/soldier_zombie.mdl", 240.0);
	int entity = npc.index;
	func_NPCThink[entity] = view_as<Function>(Caster_ClotThink);
	npc.m_iWearable2 = npc.EquipItem("head", BOMBZ_CASTER_HAT);
	npc.m_iWearable3 = EntRefToEntIndex(BombZ_HeadBomb(entity));
	npc.m_iWearable4 = npc.EquipItem("head", "models/weapons/c_models/c_shovel/c_shovel.mdl");
	npc.m_flNextRangedAttack = GetGameTime(entity) + 2.0;
	b_CasterCast[entity] = false;
	return npc;
}

//The nearest one on its side that isn't another caster, 0 if none
static int Caster_Ally(int entity)
{
	float self[3];
	GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", self);

	int closest;
	float best;
	for(int i; i < i_MaxcountNpcTotal; i++)
	{
		int ally = EntRefToEntIndexFast(i_ObjectsNpcsTotal[i]);
		if(ally == entity || !IsValidEntity(ally) || b_NpcHasDied[ally] || GetTeam(ally) != GetTeam(entity))
			continue;

		if(func_NPCThink[ally] == view_as<Function>(Caster_ClotThink) || func_NPCThink[ally] == view_as<Function>(CarBomb_ClotThink))
			continue;

		float pos[3];
		GetEntPropVector(ally, Prop_Data, "m_vecAbsOrigin", pos);
		float distance = GetVectorDistance(self, pos, true);
		if(!closest || distance < best)
		{
			closest = ally;
			best = distance;
		}
	}
	return closest;
}

static void Caster_ClotThink(int iNPC)
{
	CClotBody npc = view_as<CClotBody>(iNPC);
	if(!Wizard_Think(npc))
		return;

	int target = npc.m_iTarget;
	if(!IsValidEnemy(iNPC, target))
	{
		npc.StopPathing();
		npc.m_flGetClosestTargetTime = 0.0;
		return;
	}

	float gameTime = GetGameTime(iNPC);
	int ally;
	if(b_CasterCast[iNPC] && npc.m_flNextRangedAttack > gameTime)
		ally = Caster_Ally(iNPC);

	if(ally)
	{
		float vecAlly[3], vecOwn[3];
		WorldSpaceCenter(ally, vecAlly);
		WorldSpaceCenter(iNPC, vecOwn);
		if(GetVectorDistance(vecAlly, vecOwn) > CASTER_HIDE_DISTANCE)
		{
			npc.SetGoalEntity(ally);
			npc.StartPathing();
		}
		else
		{
			npc.StopPathing();
		}

		Wizard_Melee(npc, target, CASTER_MELEE_DAMAGE, 1.0, .range = 85.0);
		return;
	}

	Wizard_Chase(npc, target);

	if(target <= MaxClients && npc.m_flNextRangedAttack < gameTime && i_HeadHat[target] == INVALID_ENT_REFERENCE && i_HeadEnemy[target] == INVALID_ENT_REFERENCE)
	{
		float vecTarget[3], vecSelf[3];
		WorldSpaceCenter(target, vecTarget);
		WorldSpaceCenter(iNPC, vecSelf);
		if(GetVectorDistance(vecTarget, vecSelf) <= CASTER_RANGE && Can_I_See_Enemy(iNPC, target) == target)
		{
			npc.m_flNextRangedAttack = gameTime + CASTER_COOLDOWN;
			npc.AddGesture("ACT_MP_GESTURE_VC_FINGERPOINT_MELEE");
			EmitSoundToAll(BOMBZ_CAST_SOUND, iNPC, _, NORMAL_ZOMBIE_SOUNDLEVEL);
			b_CasterCast[iNPC] = true;
			Caster_GiveBomb(iNPC, target);
			return;
		}
	}

	Wizard_Melee(npc, target, CASTER_MELEE_DAMAGE, 1.0, .range = 85.0);
}

static void Caster_GiveBomb(int caster, int client)
{
	//ZR shows a bonemerged wearable instead of the real player model
	int parent = EntRefToEntIndex(i_Viewmodel_PlayerModel[client]);
	if(!IsValidEntity(parent))
		parent = client;

	i_HeadHat[client] = BombZ_HeadBomb(parent);
	i_HeadCaster[client] = EntIndexToEntRef(caster);
	i_HeadEnemy[client] = INVALID_ENT_REFERENCE;
	f_HeadAt[client] = GetGameTime() + CASTER_FUSE;
	f_HeadNextBeep[client] = 0.0;
	PrintCenterText(client, "Bomb on your head! Attack an enemy up close, or melee one!");
	CreateTimer(0.05, Caster_Timer_Bomb, client, TIMER_REPEAT|TIMER_FLAG_NO_MAPCHANGE);
}

static void Caster_EndBomb(int client)
{
	BombZ_Remove(i_HeadHat[client]);
	i_HeadHat[client] = INVALID_ENT_REFERENCE;
	i_HeadEnemy[client] = INVALID_ENT_REFERENCE;

	for(int i; i < i_MaxcountNpcTotal; i++)
	{
		int victim = EntRefToEntIndexFast(i_ObjectsNpcsTotal[i]);
		if(IsValidEntity(victim))
			SDKUnhook(victim, SDKHook_OnTakeDamagePost, Caster_EnemyHit);
	}
}

static void Caster_Pass(int client, int enemy)
{
	BombZ_Remove(i_HeadHat[client]);
	i_HeadHat[client] = BombZ_HeadBomb(enemy);
	i_HeadEnemy[client] = EntIndexToEntRef(enemy);
	f_HeadAt[client] = GetGameTime() + CASTER_PASSED_FUSE;
	EmitSoundToAll(BOMBZ_BEEP_SOUND, enemy, _, RAIDBOSS_ZOMBIE_SOUNDLEVEL, _, 1.0, 160);
}

//A melee hit passes it on too
static void Caster_EnemyHit(int victim, int attacker, int inflictor, float damage, int damagetype)
{
	if(attacker <= 0 || attacker > MaxClients || !(damagetype & DMG_CLUB))
		return;

	if(i_HeadHat[attacker] != INVALID_ENT_REFERENCE && i_HeadEnemy[attacker] == INVALID_ENT_REFERENCE)
		Caster_Pass(attacker, victim);
}

static bool Caster_LookingAt(int client, const float target[3])
{
	float eye[3], angles[3], forwards[3], direction[3];
	GetClientEyePosition(client, eye);
	GetClientEyeAngles(client, angles);
	GetAngleVectors(angles, forwards, NULL_VECTOR, NULL_VECTOR);
	MakeVectorFromPoints(eye, target, direction);
	NormalizeVector(direction, direction);
	return GetVectorDotProduct(forwards, direction) >= CASTER_PASS_DOT;
}

static Action Caster_Timer_Bomb(Handle timer, int client)
{
	int caster = EntRefToEntIndex(i_HeadCaster[client]);
	float gameTime = GetGameTime();

	//Fizzles with its caster, or if the carrier is out before passing it on
	if(!IsValidEntity(caster) || b_NpcHasDied[caster] || (i_HeadEnemy[client] == INVALID_ENT_REFERENCE && !BombZ_ValidPlayer(client)))
	{
		Caster_EndBomb(client);
		return Plugin_Stop;
	}

	if(i_HeadEnemy[client] != INVALID_ENT_REFERENCE)
	{
		if(f_HeadAt[client] > gameTime)
			return Plugin_Continue;

		int enemy = EntRefToEntIndex(i_HeadEnemy[client]);
		if(IsValidEntity(enemy) && !b_NpcHasDied[enemy])
		{
			float pos[3];
			WorldSpaceCenter(enemy, pos);
			BombZ_Effect(pos);
			int credit = IsClientInGame(client) ? client : caster;
			float damage = float(ReturnEntityMaxHealth(caster)) * BOMB_NPC_HEALTH;
			BombZ_HurtNpcs(caster, -1, pos, damage, CASTER_SPLASH_RADIUS, CASTER_STUN, credit);
		}
		Caster_EndBomb(client);
		return Plugin_Stop;
	}

	float center[3];
	WorldSpaceCenter(client, center);
	bool attacking = (GetClientButtons(client) & IN_ATTACK) != 0;
	for(int i; i < i_MaxcountNpcTotal; i++)
	{
		int victim = EntRefToEntIndexFast(i_ObjectsNpcsTotal[i]);
		if(!IsValidEntity(victim) || b_NpcHasDied[victim] || GetTeam(victim) == TFTeam_Red)
			continue;

		//Hooked again each pass, to catch ones that spawned during the fuse
		SDKUnhook(victim, SDKHook_OnTakeDamagePost, Caster_EnemyHit);
		SDKHook(victim, SDKHook_OnTakeDamagePost, Caster_EnemyHit);

		float other[3];
		WorldSpaceCenter(victim, other);
		if(attacking && GetVectorDistance(center, other) < (b_IsGiant[victim] ? CASTER_TOUCH_RANGE * 1.5 : CASTER_TOUCH_RANGE)
			&& Caster_LookingAt(client, other) && Can_I_See_Enemy_Only(client, victim))
		{
			Caster_Pass(client, victim);
			return Plugin_Continue;
		}
	}

	if(f_HeadNextBeep[client] < gameTime)
	{
		f_HeadNextBeep[client] = gameTime + 0.5;
		EmitSoundToAll(BOMBZ_BEEP_SOUND, client, _, NORMAL_ZOMBIE_SOUNDLEVEL);
		float feet[3];
		GetClientAbsOrigin(client, feet);
		spawnRing_Vectors(feet, CASTER_SPLASH_RADIUS * 2.0, 0.0, 0.0, 5.0, "materials/sprites/laserbeam.vmt", 255, 60, 60, 200, 1, 0.5, 4.0, 0.0, 1);
	}

	if(f_HeadAt[client] > gameTime)
		return Plugin_Continue;

	//No stun on players
	BombZ_Effect(center);
	//Never less than half their health once the multiplier is applied
	float carried = fmax(CASTER_DAMAGE, float(SDKCall_GetMaxHealth(client)) * 0.5 / fmax(fl_Extra_Damage[caster], 0.01));
	SDKHooks_TakeDamage(client, caster, caster, carried, DMG_TRUEDAMAGE, -1, _, center);
	BombZ_HurtPlayers(caster, center, CASTER_DAMAGE * 0.6, CASTER_SPLASH_RADIUS, CASTER_SPLASH_FALLOFF, client);
	Caster_EndBomb(client);
	return Plugin_Stop;
}

/*
	Headbomb Bomber
*/
static any BomberSummon(int client, float vecPos[3], float vecAng[3], int team)
{
	CClotBody npc = CClotBody(vecPos, vecAng, "models/player/soldier.mdl", "1.0", "3500", team);
	Wizard_Setup(npc, "soldier", "models/player/items/soldier/soldier_zombie.mdl", 260.0);
	int entity = npc.index;
	int activity = npc.LookupActivity("ACT_MP_RUN_PRIMARY");
	if(activity > 0)
		npc.StartActivity(activity);

	func_NPCThink[entity] = view_as<Function>(Bomber_ClotThink);
	npc.m_iWearable2 = npc.EquipItem("head", "models/weapons/c_models/c_dumpster_device/c_dumpster_device.mdl");
	npc.m_iWearable3 = EntRefToEntIndex(BombZ_HeadBomb(entity));
	npc.m_iWearable4 = npc.EquipItem("head", "models/workshop/player/items/soldier/dec15_diplomat/dec15_diplomat.mdl");
	SetEntProp(npc.m_iWearable4, Prop_Send, "m_nSkin", 1);
	npc.m_flNextRangedAttack = GetGameTime(entity) + 2.0;
	return npc;
}

static void Bomber_ClotThink(int iNPC)
{
	CClotBody npc = view_as<CClotBody>(iNPC);
	if(!Wizard_Think(npc))
		return;

	int target = npc.m_iTarget;
	if(!IsValidEnemy(iNPC, target))
	{
		npc.StopPathing();
		npc.m_flGetClosestTargetTime = 0.0;
		return;
	}

	bool ready = BombZ_Kite(npc, target, 250.0, BOMBER_RANGE);
	float gameTime = GetGameTime(iNPC);
	if(!ready || npc.m_flNextRangedAttack > gameTime)
	{
		Wizard_Melee(npc, target, BOMBER_MELEE_DAMAGE, 1.0, .range = 85.0);
		return;
	}

	npc.m_flNextRangedAttack = gameTime + BOMBER_COOLDOWN;
	Bomber_Throw(npc, target);
}

//The Bombinomicon's short throw
static void Bomber_Throw(CClotBody npc, int target)
{
	float start[3], aim[3], velocity[3];
	GetEntPropVector(npc.index, Prop_Data, "m_vecAbsOrigin", start);
	start[2] += 70.0;
	WorldSpaceCenter(target, aim);
	GetEntPropVector(target, Prop_Data, "m_vecAbsVelocity", velocity);

	float time = fmax(GetVectorDistance(start, aim) / BOMBER_SPEED, 0.1);
	aim[0] += velocity[0] * time;
	aim[1] += velocity[1] * time;

	//Damage this high makes the pipe skip its own explosion
	int bomb = npc.FireGrenade(aim, BOMBER_SPEED, 9999999.0, BOMBZ_BOMB_MODEL);
	if(bomb == -1)
		return;

	float throwing[3];
	for(int a; a < 3; a++)
		throwing[a] = (aim[a] - start[a]) / time;

	throwing[2] += 400.0 * time;	//Half of gravity
	TeleportEntity(bomb, start, NULL_VECTOR, throwing);
	EmitSoundToAll(BOMBZ_THROW_SOUND, npc.index);
	npc.AddGesture("ACT_MP_ATTACK_STAND_PRIMARY");

	DataPack pack;
	CreateDataTimer(0.05, Bomber_Timer_Bomb, pack, TIMER_REPEAT|TIMER_FLAG_NO_MAPCHANGE);
	pack.WriteCell(EntIndexToEntRef(npc.index));
	pack.WriteCell(EntIndexToEntRef(bomb));
	pack.WriteFloat(GetGameTime() + BOMBER_FUSE);
	pack.WriteFloatArray(start, 3);
}

//The pipe can remove itself on contact, so its last position is tracked
static Action Bomber_Timer_Bomb(Handle timer, DataPack pack)
{
	pack.Reset();
	int entity = EntRefToEntIndex(pack.ReadCell());
	int bomb = EntRefToEntIndex(pack.ReadCell());
	float explodeAt = pack.ReadFloat();
	DataPackPos posLast = pack.Position;
	float pos[3];
	pack.ReadFloatArray(pos, 3);

	if(!IsValidEntity(entity) || b_NpcHasDied[entity])
	{
		if(IsValidEntity(bomb))
			RemoveEntity(bomb);

		return Plugin_Stop;
	}

	int direct;
	if(IsValidEntity(bomb))
	{
		GetEntPropVector(bomb, Prop_Data, "m_vecAbsOrigin", pos);
		for(int client = 1; client <= MaxClients; client++)
		{
			if(!IsValidEnemy(entity, client))
				continue;

			float center[3];
			WorldSpaceCenter(client, center);
			if(GetVectorDistance(pos, center) < 55.0)
			{
				direct = client;
				break;
			}
		}

		if(!direct && explodeAt > GetGameTime())
		{
			pack.Position = posLast;
			pack.WriteFloatArray(pos, 3);
			return Plugin_Continue;
		}
		RemoveEntity(bomb);
	}

	if(direct)
		SDKHooks_TakeDamage(direct, entity, entity, BOMBER_DIRECT_DAMAGE - BOMBER_DAMAGE, DMG_BLAST, -1);

	BombZ_Explode(entity, pos, BOMBER_DAMAGE, BOMBER_RADIUS);
	return Plugin_Stop;
}
