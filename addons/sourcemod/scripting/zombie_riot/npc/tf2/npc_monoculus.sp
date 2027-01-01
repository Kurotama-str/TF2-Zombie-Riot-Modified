#pragma semicolon 1
#pragma newdecls required

#define MONOCULUS_MODEL				"models/props_halloween/halloween_demoeye.mdl"
#define MONOCULUS_ROCKET_MODEL		"models/props_halloween/eyeball_projectile.mdl"
#define MONOCULUS_ROCKET_SOUND		"weapons/rocket_shoot_crit.wav"
#define MONOCULUS_HIT_SOUND			"weapons/explode1.wav"
#define MONOCULUS_CRIT_SOUND		"player/crit_received1.wav"
#define MONOCULUS_POP_SOUND			"ambient/explosions/explode_4.wav"
#define MONOCULUS_SMOKE_SOUND		"misc/halloween/spell_teleport.wav"
#define MONOCULUS_SPAWN_SOUND		"ui/halloween_boss_summoned_monoculus.wav"
#define MONOCULUS_RIFT				"Helljump"

#define MONOCULUS_RAID_TIME			200.0
#define MONOCULUS_ROCKET_DAMAGE		39.6	//Times the Messenger scaling, 50 for the original
#define MONOCULUS_ROCKET_RADIUS		146.0
#define MONOCULUS_ROCKET_SPEED		900.0
#define MONOCULUS_ROCKET_SPEED_RAGE	1000.0
#define MONOCULUS_RIFT_TIME			4.0
#define MONOCULUS_FLY_SPEED			250.0	//Horizontal
#define MONOCULUS_FLEE_SPEED		450.0	//Horizontal, after a melee hit
#define MONOCULUS_VERTICAL_SPEED	250.0
#define MONOCULUS_MOVE_DISTANCE		400.0	//How far it likes to go for its next spot
#define MONOCULUS_MOVE_TIME			4.0		//Longest before picking another one
#define MONOCULUS_LINGER_TIME		2.0		//Longest it stays once there
#define MONOCULUS_PHASE_TIME		50.0	//Added to the raid timer after a phase change
#define MONOCULUS_PHASE_TIME_CAP	150.0	//Never adds past this much time left
#define MONOCULUS_SIZE				50.0
#define MONOCULUS_SHIELD_OFFSET		95.0	//The shield expects an origin at the feet

#define MONOCULUS_HEIGHT			200.0	//Above the zone's center, 328 above the floor in merasmus arena
#define MONOCULUS_CENTER_HEIGHT		128.0	//Zone center above the floor
#define MONOCULUS_ZONE_RADIUS		1920.0	//Used without info_targets
#define MONOCULUS_ZONE_TOP			1408.0	//Same, above the center
#define MONOCULUS_CLIMB_HEIGHT		500.0	//Above the floor, after a melee hit
#define MONOCULUS_CLIMB_TIME		8.0
#define MONOCULUS_MIN_DISTANCE		200.0	//Horizontal
#define MONOCULUS_RAGE_HOLD			350.0	//Raging, keeps to a player this close, horizontal
#define MONOCULUS_MELEE_ARMOR		1.4		//Melee damage taken
#define MONOCULUS_RAGE_ARMOR		1.1		//Same, raging
#define MONOCULUS_CHARGE_ARMOR		0.8		//Same, during a charge

#define MONOCULUS_CHARGE_FIRST		30.0	//Also after a phase change
#define MONOCULUS_CHARGE_RAGE_CUT	5.0		//Off the cooldown each time it enrages
#define MONOCULUS_CHARGE_WINDUP		2.0
#define MONOCULUS_CHARGE_LOCK		0.2		//Horizontal aim is set this long before it goes, vertical only as it goes
#define MONOCULUS_CHARGE_TURN		20.0	//Degrees a second it can steer by while charging
#define MONOCULUS_CHARGE_HEIGHT		130.0	//Its middle above the target's ground, within melee reach
#define MONOCULUS_CHARGE_RANGE		1500.0	//Also how far it goes
#define MONOCULUS_CHARGE_START		1000.0	//Waits for someone this near before starting one
#define MONOCULUS_CHARGE_CLOSE		500.0	//Winding up, hovers in until this near, horizontal
#define MONOCULUS_CHARGE_CREEP		200.0	//At this speed
#define MONOCULUS_CHARGE_DAMAGE		101.9	//Per hit, times the scaling, 325 on wave 30 with up to 8 players
#define MONOCULUS_CHARGE_TRUE		0.5		//Added as true damage when raging
#define MONOCULUS_CHARGE_TICK		0.1
#define MONOCULUS_CHARGE_RADIUS		100.0	//Horizontal
#define MONOCULUS_CHARGE_CORE		10.0	//Half size of the part that has to be inside something for him to portal
#define MONOCULUS_CHARGE_SPEED		700.0
#define MONOCULUS_CHARGE_SPEED_RAGE	800.0
#define MONOCULUS_CHARGE_TRAIL		"materials/sprites/laserbeam.vmt"
#define MONOCULUS_CHARGE_WARN_SOUND	"mvm/mvm_cpoint_klaxon.wav"
#define MONOCULUS_CHARGE_SOUND		"weapons/demo_charge_windup1.wav"
#define MONOCULUS_CHARGE_HIT_SOUND	"weapons/demo_charge_hit_flesh1.wav"
#define MONOCULUS_MAX_DISTANCE		700.0	//Line of sight
#define MONOCULUS_MAX_DISTANCE_RAGE	1200.0
#define MONOCULUS_WALL_PENALTY		600.0

#define MONOCULUS_TELEPORT_COOLDOWN	10.0
#define MONOCULUS_TELEPORT_WARN		0.6

#define MONOCULUS_SALVO_DELAY		1.0
#define MONOCULUS_RAGE_TIME			5.0
#define MONOCULUS_RAGE_COOLDOWN		15.0	//Per effect

#define MONOCULUS_RISE_TIME			4.0
#define MONOCULUS_TURN_TIME			0.8		//Each glance of the entrance
#define MONOCULUS_PAUSE_TIME		0.5
#define MONOCULUS_LOOK_ANGLE		70.0	//Used when there is nobody to look at
#define MONOCULUS_LAUGH_TIME		2.0

#define MONOCULUS_PORTAL_HEIGHT		600.0	//Above the player
#define MONOCULUS_PORTAL_DELAY		0.8
#define MONOCULUS_BARRAGE_TIME		10.0

enum
{
	Monoculus_Entering,
	Monoculus_Fighting,
	Monoculus_Vanishing,	//Puff of smoke before the portals open
	Monoculus_Portals,		//Portals are open, about to fire
	Monoculus_Barrage		//Waiting for the rockets to land
}

enum
{
	Charge_None,
	Charge_Windup,
	Charge_Going
}

static int i_MonoState[MAXENTITIES];
static int i_MonoPhase[MAXENTITIES];
static bool b_MonoPhasePending[MAXENTITIES];
static int i_MonoShots[MAXENTITIES];
static int i_MonoCollision[MAXENTITIES];
static int i_MonoEntranceStep[MAXENTITIES];
static float f_MonoEnterYaw[MAXENTITIES];
static float f_MonoTurnFrom[MAXENTITIES][3];
static float f_MonoTurnYaw[MAXENTITIES];
static int i_MonoLookAt[MAXENTITIES];
static float f_MonoScaling[MAXENTITIES];
static float f_MonoStateEnd[MAXENTITIES];
static float f_MonoLastThink[MAXENTITIES];
static float f_MonoRageEnd[MAXENTITIES];
static float f_MonoClimbEnd[MAXENTITIES];
static float f_MonoClimbZ[MAXENTITIES];
static float f_MonoNextShot[MAXENTITIES];
static float f_MonoNextSalvo[MAXENTITIES];
static float f_MonoNextTarget[MAXENTITIES];
static float f_MonoNextGoal[MAXENTITIES];
static bool b_MonoArrived[MAXENTITIES];
static float f_MonoNextTeleport[MAXENTITIES];
static float f_MonoTeleportAt[MAXENTITIES];
static float f_MonoNextSound[MAXENTITIES];
static float f_MonoBestDistance[MAXENTITIES];
static float f_MonoProgressTime[MAXENTITIES];
static float f_MonoPhaseThrough[MAXENTITIES];
static float f_MonoZone[MAXENTITIES][3];
static float f_MonoZoneRadius[MAXENTITIES];
static float f_MonoZoneTop[MAXENTITIES];
static float f_MonoGoal[MAXENTITIES][3];
static float f_MonoTeleportPos[MAXENTITIES][3];
static float f_MonoEnterFrom[MAXENTITIES][3];
static float f_MonoPhaseDamage[MAXPLAYERS + 1];
static int i_MonoCharge[MAXENTITIES];
static float f_MonoNextCharge[MAXENTITIES];
static float f_MonoChargeGo[MAXENTITIES];
static float f_MonoChargeDir[MAXENTITIES][3];
static float f_MonoChargeLeft[MAXENTITIES];
static bool b_MonoChargeLocked[MAXENTITIES];
static bool b_MonoChargeRage[MAXENTITIES];
static bool b_MonoInWall[MAXENTITIES];
static int i_MonoTrail[MAXENTITIES];
static float f_MonoChargeHitAt[MAXENTITIES][MAXPLAYERS + 1];
static float f_MonoRocketBonus[MAXENTITIES];
static float f_MonoRocketLast[MAXENTITIES][3];
static StringMap h_MonoRageCooldown[MAXENTITIES];
static ArrayList h_MonoPortals[MAXENTITIES];
static ArrayList h_MonoRockets[MAXENTITIES];

void Monoculus_OnMapStart_NPC()
{
	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Monoculus");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_monoculus");
	strcopy(data.Icon, sizeof(data.Icon), "monoculus");
	data.IconCustom = true;
	data.Flags = MVM_CLASS_FLAG_MINIBOSS|MVM_CLASS_FLAG_ALWAYSCRIT;
	data.Category = Type_Raid;
	data.Func = ClotSummon;
	data.Precache = ClotPrecache;
	NPC_Add(data);
}

static void ClotPrecache()
{
	PrecacheSound("#ui/holiday/gamestartup_halloween.mp3");
	PrecacheModel(MONOCULUS_MODEL);
	PrecacheModel(MONOCULUS_ROCKET_MODEL);
	PrecacheSound(MONOCULUS_ROCKET_SOUND);
	PrecacheSound(MONOCULUS_HIT_SOUND);
	PrecacheSound(MONOCULUS_CRIT_SOUND);
	PrecacheSound(MONOCULUS_POP_SOUND);
	PrecacheSound(MONOCULUS_SMOKE_SOUND);
	PrecacheSound(MONOCULUS_SPAWN_SOUND);
	PrecacheModel(MONOCULUS_CHARGE_TRAIL);
	PrecacheSound(MONOCULUS_CHARGE_WARN_SOUND);
	PrecacheSound(MONOCULUS_CHARGE_SOUND);
	PrecacheSound(MONOCULUS_CHARGE_HIT_SOUND);
	PrecacheScriptSound("Halloween.EyeballBossIdle");
	PrecacheScriptSound("Halloween.EyeballBossRage");
	PrecacheScriptSound("Halloween.EyeballBossBecomeEnraged");
	PrecacheScriptSound("Halloween.EyeballBossLaugh");
	PrecacheScriptSound("Halloween.EyeballBossStunned");
	PrecacheScriptSound("Halloween.EyeballBossDie");
	PrecacheScriptSound("Halloween.EyeballBossTeleport");
	PrecacheScriptSound("Halloween.HeadlessBossSpawnRumble");
	PrecacheParticleSystem("eyeboss_projectile");
	PrecacheParticleSystem("eyeboss_tp_vortex");
	PrecacheParticleSystem("eyeboss_tp_normal");
	PrecacheParticleSystem("eyeboss_death");
	PrecacheParticleSystem("ghost_appearation");
	PrecacheParticleSystem("crit_text");
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3], int team, const char[] data)
{
	return Monoculus(vecPos, vecAng, team, data);
}

methodmap Monoculus < CClotBody
{
	public void Animate(const char[] name)
	{
		int sequence = this.LookupSequence(name);
		if(sequence < 0)
			return;

		this.SetSequence(sequence);
		this.SetCycle(0.0);
		this.ResetSequenceInfo();
		this.SetPlaybackRate(1.0, true);
	}
	public void Voice(const char[] sound)
	{
		EmitGameSoundToAll(sound, this.index);
	}
	property bool m_bRaging
	{
		public get()	{ return f_MonoRageEnd[this.index] > GetGameTime(); }
	}
	property int m_iPhase
	{
		public get()				{ return i_MonoPhase[this.index]; }
		public set(int value)		{ i_MonoPhase[this.index] = value; }
	}
	property float m_flMaxDistance
	{
		public get()	{ return (this.m_bRaging || this.m_iPhase >= 3) ? MONOCULUS_MAX_DISTANCE_RAGE : MONOCULUS_MAX_DISTANCE; }
	}
	property float m_flShootRange
	{
		public get()
		{
			float range = this.m_iPhase >= 3 ? 1500.0 : (this.m_iPhase == 2 ? 1100.0 : 750.0);
			return this.m_bRaging ? range + 250.0 : range;
		}
	}

	public Monoculus(float vecPos[3], float vecAng[3], int ally, const char[] data)
	{
		float size[3], mins[3];
		size[0] = size[1] = size[2] = MONOCULUS_SIZE;
		mins[0] = mins[1] = mins[2] = -MONOCULUS_SIZE;

		//The model's origin is the middle of the eye
		Monoculus npc = view_as<Monoculus>(CClotBody(vecPos, vecAng, MONOCULUS_MODEL, "1.0", "25000", ally, .isGiant = true, .CustomThreeDimensions = size, .CustomThreeDimensionsextra = mins));

		int entity = npc.index;
		i_NpcWeight[entity] = 999;
		npc.m_iBleedType = BLEEDTYPE_NORMAL;
		npc.m_iStepNoiseType = 0;
		npc.m_iNpcStepVariation = 0;
		npc.m_bDissapearOnDeath = true;
		npc.m_bThisNpcIsABoss = true;
		b_thisNpcIsARaid[entity] = true;
		//Flies too high for the out of map check, which would keep spawn protection on forever
		i_npcspawnprotection[entity] = NPC_SPAWNPROT_OFF;
		b_NpcIgnoresTowerDefense[entity] = true;
		npc.m_flMeleeArmor = MONOCULUS_MELEE_ARMOR;
		npc.m_flRangedArmor = 0.7;

		b_NoGravity[entity] = true;
		b_IgnoreAllCollisionNPC[entity] = true;
		b_DoNotUnStuck[entity] = true;
		f_NoUnstuckVariousReasons[entity] = FAR_FUTURE;
		b_NoKnockbackFromSources[entity] = true;
		ApplyStatusEffect(entity, entity, "Clear Head", 999999.0);
		ApplyStatusEffect(entity, entity, "Solid Stance", 999999.0);
		ApplyStatusEffect(entity, entity, "Fluid Movement", 999999.0);

		func_NPCDeath[entity] = view_as<Function>(Monoculus_NPCDeath);
		func_NPCOnTakeDamage[entity] = view_as<Function>(Monoculus_OnTakeDamage);
		func_NPCThink[entity] = view_as<Function>(Monoculus_ClotThink);
		func_NPCFuncWin[entity] = view_as<Function>(Monoculus_Win);

		float pos[3];
		bool portal;
		f_MonoScaling[entity] = Monoculus_ReadData(data, pos, portal);

		i_MonoState[entity] = Monoculus_Entering;
		i_MonoPhase[entity] = 1;
		b_MonoPhasePending[entity] = false;
		i_MonoShots[entity] = 0;
		i_MonoCharge[entity] = Charge_None;
		b_MonoInWall[entity] = false;
		i_MonoTrail[entity] = INVALID_ENT_REFERENCE;
		i_MonoEntranceStep[entity] = 0;
		f_MonoRageEnd[entity] = 0.0;
		f_MonoClimbEnd[entity] = 0.0;
		f_MonoNextTarget[entity] = 0.0;
		f_MonoNextGoal[entity] = 0.0;
		f_MonoTeleportAt[entity] = 0.0;
		f_MonoPhaseThrough[entity] = 0.0;
		f_MonoLastThink[entity] = GetGameTime();
		delete h_MonoRageCooldown[entity];
		h_MonoRageCooldown[entity] = new StringMap();
		delete h_MonoPortals[entity];
		delete h_MonoRockets[entity];
		Zero(f_MonoPhaseDamage);

		if(!portal)
			GetAbsOrigin(entity, pos);

		Monoculus_SetupZone(entity, pos);

		if(!IsValidEntity(EntRefToEntIndex(RaidBossActive)))
		{
			Monoculus_ClaimRaidSlot(entity);
			RaidModeTime = GetGameTime() + MONOCULUS_RAID_TIME;
			RaidAllowsBuildings = false;
			RaidAllowLastman = true;
			RemoveAllDamageAddition();
		}

		KillFeed_SetKillIcon(entity, "eyeball_rocket");

		npc.m_iTeamGlow = TF2_CreateGlow(entity);
		npc.m_bTeamGlowDefault = false;
		SetVariantColor(view_as<int>({155, 0, 155, 200}));
		AcceptEntityInput(npc.m_iTeamGlow, "SetGlowColor");

		npc.m_flSpeed = 0.0;
		npc.m_iTarget = 0;
		npc.StopPathing();
		i_MonoCollision[entity] = GetEntProp(entity, Prop_Send, "m_CollisionGroup");

		b_NpcIsInvulnerable[entity] = true;
		EmitSoundToAll(MONOCULUS_SPAWN_SOUND);

		//Data "music" brings the boss theme, without it the current music carries on
		if(StrContains(data, "music") != -1)
		{
			MusicEnum music;
			strcopy(music.Path, sizeof(music.Path), "#ui/holiday/gamestartup_halloween.mp3");
			music.Time = 81;
			music.Volume = 2.0;
			music.Custom = false;
			strcopy(music.Name, sizeof(music.Name), "Haunted Fortress 2");
			strcopy(music.Artist, sizeof(music.Artist), "Mike Morasky");
			Music_SetRaidMusic(music);
		}

		//The wave music makes way for the jingle, and comes back after
		for(int client = 1; client <= MaxClients; client++)
		{
			if(IsClientInGame(client))
			{
				Music_Stop_All(client);
				SetMusicTimer(client, GetTime() + 10);
			}
		}

		float ground[3];
		Monoculus_FindGround(pos, ground);
		f_MonoEnterFrom[entity] = ground;
		if(portal)
		{
			f_MonoEnterFrom[entity][2] -= MONOCULUS_SIZE + 20.0;
			ParticleEffectAt(ground, "eyeboss_tp_vortex", MONOCULUS_RISE_TIME);
			CreateEarthquake(ground, MONOCULUS_RISE_TIME, 1000.0, 15.0, 5.0);
			npc.Voice("Halloween.HeadlessBossSpawnRumble");
		}
		else
		{
			f_MonoEnterFrom[entity][2] = f_MonoZone[entity][2] + MONOCULUS_HEIGHT;
			ParticleEffectAt(f_MonoEnterFrom[entity], "ghost_appearation", 2.0);
			EmitSoundToAll(MONOCULUS_SMOKE_SOUND, entity, SNDCHAN_STATIC, RAIDBOSS_ZOMBIE_SOUNDLEVEL, _, BOSS_ZOMBIE_VOLUME);
		}

		SDKCall_SetLocalOrigin(entity, f_MonoEnterFrom[entity]);
		f_MonoStateEnd[entity] = GetGameTime() + MONOCULUS_RISE_TIME;
		npc.Animate("lookaround1");
		f_MonoEnterYaw[entity] = vecAng[1];

		return npc;
	}
}

//Data: "sc30" sets the wave, "pos0,0,0" opens the entrance portal there
static float Monoculus_ReadData(const char[] data, float pos[3], bool &portal)
{
	float wave = float(Waves_GetRoundScale()+1);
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
			char coords[3][16];
			ReplaceString(buffers[i], sizeof(buffers[]), "pos", "");
			if(ExplodeString(buffers[i], ",", coords, sizeof(coords), sizeof(coords[])) == 3)
			{
				for(int a; a < 3; a++)
					pos[a] = StringToFloat(coords[a]);

				portal = true;
			}
		}
	}

	//Same formula as the Messenger's
	float scaling = wave;
	scaling *= (scaling < 35.0) ? 0.25 : 0.5;

	float people = ZRStocks_PlayerScalingDynamic();
	if(people > 12.0)
		people = 12.0;

	people *= 0.12;
	if(people < 1.0)
		people = 1.0;

	scaling *= people;

	if(wave > 35.0)
		scaling *= 0.7;
	else if(wave > 25.0)
		scaling *= 0.85;

	return scaling * 0.5;
}

int Monoculus_FindTarget(const char[] name)
{
	int entity = -1;
	char buffer[64];
	while((entity = FindEntityByClassname(entity, "info_target")) != -1)
	{
		GetEntPropString(entity, Prop_Data, "m_iName", buffer, sizeof(buffer));
		if(StrEqual(buffer, name, false))
			return entity;
	}
	return -1;
}

static void Monoculus_SetupZone(int entity, const float anchor[3])
{
	int center = Monoculus_FindTarget("zr_flyer_center");
	int edge = Monoculus_FindTarget("zr_flyer_max");
	if(center != -1 && edge != -1)
	{
		float vecMax[3];
		GetEntPropVector(center, Prop_Data, "m_vecAbsOrigin", f_MonoZone[entity]);
		GetEntPropVector(edge, Prop_Data, "m_vecAbsOrigin", vecMax);
		f_MonoZoneRadius[entity] = vecMax[0] - f_MonoZone[entity][0];
		f_MonoZoneTop[entity] = vecMax[2];
		return;
	}

	f_MonoZone[entity][0] = anchor[0];
	f_MonoZone[entity][1] = anchor[1];
	f_MonoZone[entity][2] = anchor[2] + MONOCULUS_CENTER_HEIGHT;
	f_MonoZoneRadius[entity] = MONOCULUS_ZONE_RADIUS;
	f_MonoZoneTop[entity] = f_MonoZone[entity][2] + MONOCULUS_ZONE_TOP;
}

static void Monoculus_ClaimRaidSlot(int entity)
{
	RaidBossActive = EntIndexToEntRef(entity);
	RaidModeScaling = f_MonoScaling[entity];
}

bool Monoculus_ValidPlayer(int client)
{
	return IsClientInGame(client) && IsPlayerAlive(client) && GetClientTeam(client) == view_as<int>(TFTeam_Red) && TeutonType[client] == TEUTON_NONE && dieingstate[client] == 0;
}

bool Monoculus_TraceSolid(int entity, int contentsMask)
{
	if(entity == 0)
		return true;

	return entity > MaxClients && !b_ThisWasAnNpc[entity] && !i_IsABuilding[entity];
}

static bool Monoculus_TraceAnything(int entity, int contentsMask, int self)
{
	return entity != self;
}

bool Monoculus_Blocked(const float from[3], const float to[3])
{
	Handle trace = TR_TraceRayFilterEx(from, to, MASK_SOLID, RayType_EndPoint, Monoculus_TraceSolid);
	bool hit = TR_DidHit(trace);
	delete trace;
	return hit;
}

static bool Monoculus_HullBlocked(const float from[3], const float to[3])
{
	float mins[3], maxs[3];
	mins[0] = mins[1] = mins[2] = -MONOCULUS_SIZE;
	maxs[0] = maxs[1] = maxs[2] = MONOCULUS_SIZE;
	Handle trace = TR_TraceHullFilterEx(from, to, mins, maxs, MASK_PLAYERSOLID, Monoculus_TraceSolid);
	bool hit = TR_DidHit(trace);
	delete trace;
	return hit;
}

//Also counts players and npcs
static bool Monoculus_Occupied(int entity, const float pos[3])
{
	float mins[3], maxs[3];
	mins[0] = mins[1] = mins[2] = -MONOCULUS_SIZE;
	maxs[0] = maxs[1] = maxs[2] = MONOCULUS_SIZE;
	Handle trace = TR_TraceHullFilterEx(pos, pos, mins, maxs, MASK_PLAYERSOLID, Monoculus_TraceAnything, entity);
	bool hit = TR_DidHit(trace);
	delete trace;
	return hit;
}

bool Monoculus_FindGround(const float pos[3], float ground[3])
{
	float start[3], end[3];
	start = pos;
	start[2] += 50.0;
	end = pos;
	end[2] -= 2000.0;

	Handle trace = TR_TraceRayFilterEx(start, end, MASK_PLAYERSOLID, RayType_EndPoint, Monoculus_TraceSolid);
	bool hit = TR_DidHit(trace);
	if(hit)
		TR_GetEndPosition(ground, trace);
	else
		ground = pos;

	delete trace;
	return hit;
}

bool Monoculus_AboveNav(const float pos[3])
{
	float ground[3];
	if(!Monoculus_FindGround(pos, ground))
		return false;

	return TheNavMesh.GetNearestNavArea(ground, false, 100.0, false, true) != NULL_AREA;
}

static void Monoculus_ClampZone(int entity, float pos[3])
{
	float x = pos[0] - f_MonoZone[entity][0];
	float y = pos[1] - f_MonoZone[entity][1];
	float length = SquareRoot(x * x + y * y);
	float radius = f_MonoZoneRadius[entity] - MONOCULUS_SIZE;
	if(length > radius)
	{
		pos[0] = f_MonoZone[entity][0] + x * radius / length;
		pos[1] = f_MonoZone[entity][1] + y * radius / length;
	}

	if(pos[2] > f_MonoZoneTop[entity] - MONOCULUS_SIZE)
		pos[2] = f_MonoZoneTop[entity] - MONOCULUS_SIZE;

	Ultrarasmus_KeepOut(pos);
}

//Line of sight distance, anything solid in the way counts as extra
static float Monoculus_Distance(const float from[3], int target, bool &visible)
{
	float vecTarget[3];
	WorldSpaceCenter(target, vecTarget);
	visible = !Monoculus_Blocked(from, vecTarget);
	float distance = GetVectorDistance(from, vecTarget);
	return visible ? distance : distance + MONOCULUS_WALL_PENALTY;
}

//Most healing done within range, else the closest
static int Monoculus_PickTarget(Monoculus npc)
{
	float pos[3];
	GetAbsOrigin(npc.index, pos);

	int healer, closest, bestHealing;
	float closestDistance = FAR_FUTURE;
	float range = npc.m_flShootRange;
	int total = MaxClients + i_MaxcountNpcTotal;
	for(int i = 1; i <= total; i++)
	{
		int target = i <= MaxClients ? i : EntRefToEntIndexFast(i_ObjectsNpcsTotal[i - MaxClients - 1]);
		if(target <= MaxClients)
		{
			if(i > MaxClients || !Monoculus_ValidPlayer(target))
				continue;
		}
		else if(!IsValidEntity(target) || b_NpcHasDied[target])
		{
			continue;
		}

		if(i_IsABuilding[target] || !IsValidEnemy(npc.index, target))
			continue;

		bool visible;
		float distance = Monoculus_Distance(pos, target, visible);
		if(distance < closestDistance)
		{
			closestDistance = distance;
			closest = target;
		}

		if(distance <= range && Healing_done_in_total[target] > bestHealing)
		{
			bestHealing = Healing_done_in_total[target];
			healer = target;
		}
	}

	return healer ? healer : closest;
}

static float Monoculus_DesiredHeight(Monoculus npc)
{
	float base = f_MonoZone[npc.index][2] + MONOCULUS_HEIGHT;
	if(f_MonoClimbEnd[npc.index] > GetGameTime())
		return fmax(f_MonoClimbZ[npc.index], base);

	return base;
}

//Picks a spot around the target, returns false when nothing fits
//The closest player within reach horizontally, 0 if none
static int Monoculus_PlayerNear(const float pos[3])
{
	int closest;
	float best = MONOCULUS_RAGE_HOLD * MONOCULUS_RAGE_HOLD;
	for(int client = 1; client <= MaxClients; client++)
	{
		if(!Monoculus_ValidPlayer(client))
			continue;

		float vecClient[3];
		GetClientAbsOrigin(client, vecClient);
		float x = vecClient[0] - pos[0];
		float y = vecClient[1] - pos[1];
		if(x * x + y * y < best)
		{
			best = x * x + y * y;
			closest = client;
		}
	}
	return closest;
}

//Somewhere else that is still close to them
static void Monoculus_RageSpot(Monoculus npc, int client, float result[3])
{
	int entity = npc.index;
	float current[3], origin[3];
	GetAbsOrigin(entity, current);
	GetClientAbsOrigin(client, origin);

	result = current;
	result[2] = Monoculus_DesiredHeight(npc);
	for(int i; i < 16; i++)
	{
		float pos[3];
		float angle = GetRandomFloat(0.0, 6.28318);
		float distance = GetRandomFloat(50.0, MONOCULUS_RAGE_HOLD - 50.0);
		pos[0] = origin[0] + Cosine(angle) * distance;
		pos[1] = origin[1] + Sine(angle) * distance;
		pos[2] = result[2];
		Monoculus_ClampZone(entity, pos);

		float x = pos[0] - current[0];
		float y = pos[1] - current[1];
		if(x * x + y * y < 150.0 * 150.0 || Monoculus_HullBlocked(pos, pos) || TR_PointOutsideWorld(pos))
			continue;

		result = pos;
		return;
	}
}

static bool Monoculus_FindSpot(Monoculus npc, int target, bool teleport, float result[3])
{
	int entity = npc.index;
	float current[3], origin[3], eye[3];
	GetAbsOrigin(entity, current);
	GetAbsOrigin(target, origin);
	WorldSpaceCenter(target, eye);

	float height = Monoculus_DesiredHeight(npc);
	float maxDistance = fmin(npc.m_flMaxDistance, npc.m_flShootRange);
	float rise = fabs(height - eye[2]);
	float reach = maxDistance > rise ? SquareRoot(maxDistance * maxDistance - rise * rise) : MONOCULUS_MIN_DISTANCE;
	reach = fmax(reach - 50.0, MONOCULUS_MIN_DISTANCE + 20.0);

	float best = FAR_FUTURE;
	float yaw = GetRandomFloat(0.0, 360.0);

	for(int i; i < 32; i++)
	{
		float pos[3];
		float angle = DegToRad(yaw + i * 22.5);
		float distance = i < 16 ? reach : (MONOCULUS_MIN_DISTANCE + 20.0 + reach) * 0.5;
		pos = origin;
		pos[0] += Cosine(angle) * distance;
		pos[1] += Sine(angle) * distance;
		pos[2] = height;
		Monoculus_ClampZone(entity, pos);

		//Go over whatever is there
		bool free = !Monoculus_HullBlocked(pos, pos);
		while(!free && pos[2] + 64.0 < f_MonoZoneTop[entity] - MONOCULUS_SIZE)
		{
			pos[2] += 64.0;
			free = !Monoculus_HullBlocked(pos, pos);
		}

		if(!free || TR_PointOutsideWorld(pos))
			continue;

		bool visible = !Monoculus_Blocked(pos, eye);
		bool nav = Monoculus_AboveNav(pos);
		float x = pos[0] - origin[0];
		float y = pos[1] - origin[1];
		bool spaced = x * x + y * y >= MONOCULUS_MIN_DISTANCE * MONOCULUS_MIN_DISTANCE && GetVectorDistance(pos, eye) <= maxDistance;

		if(teleport && (!visible || !spaced || !nav || Monoculus_Occupied(entity, pos)))
			continue;

		//Teleports are random, flying keeps it on the move
		float score = GetRandomFloat(0.0, 150.0);
		if(!teleport)
			score += fabs(GetVectorDistance(current, pos) - MONOCULUS_MOVE_DISTANCE);

		score += (pos[2] - height) * 2.0;
		if(!visible)
			score += 3000.0;

		if(!nav)
			score += 1500.0;

		if(!spaced)
			score += 5000.0;

		if(score < best)
		{
			best = score;
			result = pos;
		}
	}

	return best != FAR_FUTURE;
}

static void Monoculus_Fly(Monoculus npc, float delta)
{
	int entity = npc.index;
	float pos[3];
	GetAbsOrigin(entity, pos);

	float direction[3];
	SubtractVectors(f_MonoGoal[entity], pos, direction);
	float remaining = GetVectorLength(direction);
	float gameTime = GetGameTime();

	if(remaining < 20.0 || remaining < f_MonoBestDistance[entity] - 20.0)
	{
		f_MonoBestDistance[entity] = remaining;
		f_MonoProgressTime[entity] = gameTime;
	}
	else if(gameTime - f_MonoProgressTime[entity] > 1.5)
	{
		//Better through a wall than stuck
		f_MonoPhaseThrough[entity] = gameTime + 2.0;
		f_MonoProgressTime[entity] = gameTime;
	}

	if(remaining < 5.0)
		return;

	float flat = SquareRoot(direction[0] * direction[0] + direction[1] * direction[1]);
	float x = flat > 0.01 ? direction[0] / flat : 0.0;
	float y = flat > 0.01 ? direction[1] / flat : 0.0;
	float speed = f_MonoClimbEnd[entity] > gameTime ? MONOCULUS_FLEE_SPEED : MONOCULUS_FLY_SPEED;
	float step = fmin(speed * fl_Extra_Speed[entity] * delta, flat);
	float climb = MONOCULUS_VERTICAL_SPEED * fl_Extra_Speed[entity] * delta;

	float next[3];
	next = pos;
	next[0] += x * step;
	next[1] += y * step;
	next[2] += fmax(-climb, fmin(climb, direction[2]));

	if(f_MonoPhaseThrough[entity] < gameTime && !Monoculus_HullBlocked(pos, pos) && Monoculus_HullBlocked(pos, next))
	{
		//Level flight, then up, then either side
		float options[4][3];
		for(int i; i < 4; i++)
			options[i] = pos;

		options[0][0] += x * step;
		options[0][1] += y * step;
		options[1][2] += climb;
		options[2][0] -= y * step;
		options[2][1] += x * step;
		options[3][0] += y * step;
		options[3][1] -= x * step;

		int i;
		while(i < 4 && (GetVectorDistance(pos, options[i]) < 1.0 || Monoculus_HullBlocked(pos, options[i])))
			i++;

		if(i == 4)
			return;

		next = options[i];
	}

	SDKCall_SetLocalOrigin(entity, next);
}

static void Monoculus_Face(Monoculus npc, int target)
{
	float pos[3], vecTarget[3], angles[3];
	GetAbsOrigin(npc.index, pos);
	WorldSpaceCenter(target, vecTarget);
	MakeVectorFromPoints(pos, vecTarget, angles);
	GetVectorAngles(angles, angles);
	SDKCall_SetAbsAngle(npc.index, angles);
}

static void Monoculus_Win(int entity)
{
	func_NPCThink[entity] = INVALID_FUNCTION;
}

//Bonemerging would put it at the eye's middle
static void Monoculus_LowerShield(int entity)
{
	int shield = EntRefToEntIndex(i_InvincibleParticle[entity]);
	if(!IsValidEntity(shield))
		return;

	//None during the entrance, it's removed once that's over
	if(i_MonoState[entity] == Monoculus_Entering)
		SetEntityRenderMode(shield, RENDER_NONE);

	int effects = GetEntProp(shield, Prop_Send, "m_fEffects");
	if(!(effects & EF_BONEMERGE))
		return;

	SetEntProp(shield, Prop_Send, "m_fEffects", effects & ~EF_BONEMERGE);
	float offset[3];
	offset[2] = -MONOCULUS_SHIELD_OFFSET;
	SDKCall_SetLocalOrigin(shield, offset);
}

static void Monoculus_ClotThink(int iNPC)
{
	Monoculus npc = view_as<Monoculus>(iNPC);
	float gameTime = GetGameTime();
	float delta = fmin(gameTime - f_MonoLastThink[iNPC], 0.1);
	f_MonoLastThink[iNPC] = gameTime;

	//Nothing shoots at Teutons, so they get the rift for free to be able to reach it
	for(int client = 1; client <= MaxClients; client++)
	{
		if(IsClientInGame(client) && TeutonType[client] != TEUTON_NONE)
			ApplyStatusEffect(iNPC, client, MONOCULUS_RIFT, 0.5);
	}

	//A freed raid slot is taken over, the timer is shared
	if(!IsValidEntity(EntRefToEntIndex(RaidBossActive)))
	{
		Monoculus_ClaimRaidSlot(iNPC);
		if(RaidModeTime > gameTime + 3600.0)
			RaidModeTime = gameTime + MONOCULUS_RAID_TIME;
	}

	//The timer waits during the entrance and phase changes
	if(i_MonoState[iNPC] != Monoculus_Fighting && EntRefToEntIndex(RaidBossActive) == iNPC)
		RaidModeTime += delta;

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
	Monoculus_LowerShield(iNPC);
	//Set on the armor itself so the health HUD shows it
	npc.m_flMeleeArmor = i_MonoCharge[iNPC] ? MONOCULUS_CHARGE_ARMOR : (npc.m_bRaging ? MONOCULUS_RAGE_ARMOR : MONOCULUS_MELEE_ARMOR);

	switch(i_MonoState[iNPC])
	{
		case Monoculus_Entering:
			Monoculus_Entrance(npc);

		case Monoculus_Fighting:
			Monoculus_Fight(npc, delta);

		default:
			Monoculus_PhaseChange(npc);
	}
}

//The closest player first, then the second, then whoever it is going to attack
static void Monoculus_StartTurn(Monoculus npc, int glance)
{
	int entity = npc.index;
	float pos[3];
	GetAbsOrigin(entity, pos);

	int first, second;
	float firstDistance = FAR_FUTURE, secondDistance = FAR_FUTURE;
	for(int client = 1; client <= MaxClients; client++)
	{
		if(!Monoculus_ValidPlayer(client))
			continue;

		float vecClient[3];
		GetClientAbsOrigin(client, vecClient);
		float distance = GetVectorDistance(pos, vecClient, true);
		if(distance < firstDistance)
		{
			second = first;
			secondDistance = firstDistance;
			first = client;
			firstDistance = distance;
		}
		else if(distance < secondDistance)
		{
			second = client;
			secondDistance = distance;
		}
	}

	int target = glance == 0 ? first : (glance == 1 ? second : Monoculus_PickTarget(npc));
	i_MonoLookAt[entity] = target > 0 ? EntIndexToEntRef(target) : INVALID_ENT_REFERENCE;
	f_MonoTurnYaw[entity] = f_MonoEnterYaw[entity] + (glance == 0 ? MONOCULUS_LOOK_ANGLE : (glance == 1 ? -MONOCULUS_LOOK_ANGLE : 0.0));
	GetEntPropVector(entity, Prop_Data, "m_angRotation", f_MonoTurnFrom[entity]);
}

//Slow start, fast middle, slow stop
static void Monoculus_Turn(Monoculus npc, float ratio)
{
	int entity = npc.index;
	float angles[3];
	angles[1] = f_MonoTurnYaw[entity];

	int target = EntRefToEntIndex(i_MonoLookAt[entity]);
	if(IsValidEntity(target))
	{
		float pos[3], vecTarget[3];
		GetAbsOrigin(entity, pos);
		WorldSpaceCenter(target, vecTarget);
		MakeVectorFromPoints(pos, vecTarget, angles);
		GetVectorAngles(angles, angles);
	}

	float ease = ratio * ratio * (3.0 - 2.0 * ratio);
	for(int a; a < 2; a++)
	{
		//Shortest way round
		float difference = angles[a] - f_MonoTurnFrom[entity][a];
		while(difference > 180.0)
			difference -= 360.0;

		while(difference < -180.0)
			difference += 360.0;

		angles[a] = f_MonoTurnFrom[entity][a] + difference * ease;
	}

	angles[2] = 0.0;
	SDKCall_SetAbsAngle(entity, angles);
}

//Rise, three glances with a pause after the first two, laugh
static void Monoculus_Entrance(Monoculus npc)
{
	int entity = npc.index;
	float gameTime = GetGameTime();
	float left = f_MonoStateEnd[entity] - gameTime;
	int step = i_MonoEntranceStep[entity];

	if(step == 0)
	{
		float pos[3];
		pos = f_MonoEnterFrom[entity];
		float ratio = 1.0 - fmax(left, 0.0) / MONOCULUS_RISE_TIME;
		pos[2] += (f_MonoZone[entity][2] + MONOCULUS_HEIGHT - pos[2]) * ratio;
		SDKCall_SetLocalOrigin(entity, pos);
	}
	else if(step == 1 || step == 3 || step == 5)
	{
		Monoculus_Turn(npc, 1.0 - fmax(left, 0.0) / MONOCULUS_TURN_TIME);
	}

	if(left > 0.0)
		return;

	switch(i_MonoEntranceStep[entity]++)
	{
		case 0, 2, 4:
		{
			Monoculus_StartTurn(npc, step / 2);
			f_MonoStateEnd[entity] = gameTime + MONOCULUS_TURN_TIME;
		}
		case 1, 3:
		{
			f_MonoStateEnd[entity] = gameTime + MONOCULUS_PAUSE_TIME;
		}
		case 5:
		{
			npc.Animate("laugh");
			npc.Voice("Halloween.EyeballBossLaugh");
			f_MonoStateEnd[entity] = gameTime + MONOCULUS_LAUGH_TIME;
		}
		default:
		{
			Monoculus_StartFighting(npc);
		}
	}
}

static void Monoculus_StartFighting(Monoculus npc)
{
	int entity = npc.index;
	float gameTime = GetGameTime();
	i_MonoState[entity] = Monoculus_Fighting;
	b_NpcIsInvulnerable[entity] = false;
	i_MonoShots[entity] = 0;
	i_MonoCharge[entity] = Charge_None;
	f_MonoNextCharge[entity] = gameTime + MONOCULUS_CHARGE_FIRST;
	npc.m_iTarget = 0;
	f_MonoNextTarget[entity] = 0.0;
	f_MonoNextGoal[entity] = 0.0;
	f_MonoNextSalvo[entity] = gameTime + 1.0;
	f_MonoNextTeleport[entity] = gameTime + MONOCULUS_TELEPORT_COOLDOWN;
	f_MonoProgressTime[entity] = gameTime;
	f_MonoBestDistance[entity] = FAR_FUTURE;
	GetAbsOrigin(entity, f_MonoGoal[entity]);
	npc.Animate("lookaround1");
}

//Any new debuff enrages, each one only once per cooldown
static void Monoculus_TryRage(Monoculus npc, const char[] key)
{
	float ready;
	if(h_MonoRageCooldown[npc.index].GetValue(key, ready) && ready > GetGameTime())
		return;

	h_MonoRageCooldown[npc.index].SetValue(key, GetGameTime() + MONOCULUS_RAGE_COOLDOWN);
	if(!npc.m_bRaging)
	{
		npc.Voice("Halloween.EyeballBossBecomeEnraged");
		f_MonoNextCharge[npc.index] -= MONOCULUS_CHARGE_RAGE_CUT;
	}

	f_MonoRageEnd[npc.index] = GetGameTime() + MONOCULUS_RAGE_TIME;
}

static void Monoculus_CheckDebuffs(Monoculus npc)
{
	if(IgniteFor[npc.index] > 0)
		Monoculus_TryRage(npc, "burn");

	if(BleedAmountCountStack[npc.index] > 0)
		Monoculus_TryRage(npc, "bleed");

	char key[16];
	for(int i; i < 12; i++)	//Every element
	{
		if(Elemental_HasDamage(npc.index, i))
		{
			FormatEx(key, sizeof(key), "element%d", i);
			Monoculus_TryRage(npc, key);
		}
	}

	int debuffs[32];
	int count = StatusEffects_GetDebuffs(npc.index, debuffs, sizeof(debuffs));
	for(int i; i < count; i++)
	{
		FormatEx(key, sizeof(key), "effect%d", debuffs[i]);
		Monoculus_TryRage(npc, key);
	}
}

static void Monoculus_Looks(Monoculus npc)
{
	bool raging = npc.m_bRaging || npc.m_iPhase >= 3;
	SetEntProp(npc.index, Prop_Send, "m_nSkin", raging ? 1 : 0);
	npc.SetPoseParameter_Easy("anger", raging ? 1.0 : (npc.m_iPhase == 2 ? 0.4 : 0.0));
}

static void Monoculus_Fight(Monoculus npc, float delta)
{
	int entity = npc.index;
	float gameTime = GetGameTime();

	if(b_MonoPhasePending[entity])
	{
		Monoculus_Vanish(npc);
		return;
	}

	Monoculus_CheckDebuffs(npc);
	Monoculus_Looks(npc);

	if(f_MonoNextSound[entity] < gameTime)
	{
		f_MonoNextSound[entity] = gameTime + (npc.m_bRaging ? GetRandomFloat(1.0, 2.0) : GetRandomFloat(3.0, 5.0));
		npc.Voice(npc.m_bRaging ? "Halloween.EyeballBossRage" : "Halloween.EyeballBossIdle");
	}

	if(i_MonoCharge[entity])
	{
		Monoculus_Charge(npc, delta);
		return;
	}

	if(f_MonoNextCharge[entity] < gameTime && !f_MonoTeleportAt[entity] && !i_MonoShots[entity] && Monoculus_StartCharge(npc))
		return;

	if(f_MonoTeleportAt[entity])
	{
		if(f_MonoTeleportAt[entity] < gameTime)
		{
			f_MonoTeleportAt[entity] = 0.0;
			float pos[3];
			GetAbsOrigin(entity, pos);
			ParticleEffectAt(pos, "eyeboss_tp_normal", 1.0);
			SDKCall_SetLocalOrigin(entity, f_MonoTeleportPos[entity]);
			f_MonoGoal[entity] = f_MonoTeleportPos[entity];
			npc.Voice("Halloween.EyeballBossTeleport");
			npc.Animate("teleport_in");
			f_MonoNextSalvo[entity] = gameTime + 0.5;
			f_MonoNextGoal[entity] = gameTime + 0.5;
		}
		return;
	}

	int target = npc.m_iTarget;
	bool valid = target > 0 && IsValidEnemy(entity, target);
	bool visible;
	float distance;
	float pos[3];
	GetAbsOrigin(entity, pos);

	if(!valid || f_MonoNextTarget[entity] < gameTime)
	{
		f_MonoNextTarget[entity] = gameTime + 1.0;

		if(valid && f_MonoNextTeleport[entity] < gameTime && !i_MonoShots[entity] && Monoculus_Distance(pos, target, visible) > npc.m_flShootRange)
		{
			if(Monoculus_FindSpot(npc, target, true, f_MonoTeleportPos[entity]))
			{
				f_MonoNextTeleport[entity] = gameTime + MONOCULUS_TELEPORT_COOLDOWN;
				f_MonoTeleportAt[entity] = gameTime + MONOCULUS_TELEPORT_WARN;
				ParticleEffectAt(f_MonoTeleportPos[entity], "ghost_appearation", 1.0);
				EmitSoundToAll(MONOCULUS_SMOKE_SOUND, SOUND_FROM_WORLD, .origin = f_MonoTeleportPos[entity], .level = RAIDBOSS_ZOMBIE_SOUNDLEVEL);
				npc.Animate("teleport_out");
				return;
			}
		}

		int previous = target;
		target = Monoculus_PickTarget(npc);
		npc.m_iTarget = target;
		if(target != previous)
			f_MonoNextGoal[entity] = 0.0;

		valid = target > 0;
	}

	if(valid)
		distance = Monoculus_Distance(pos, target, visible);

	if(!b_MonoArrived[entity] && GetVectorDistance(pos, f_MonoGoal[entity]) < 60.0)
	{
		b_MonoArrived[entity] = true;
		f_MonoNextGoal[entity] = fmin(f_MonoNextGoal[entity], gameTime + MONOCULUS_LINGER_TIME);
	}

	//Too angry to run from anyone who comes up to it, only circles around them
	int nearby;
	if(npc.m_bRaging)
	{
		f_MonoClimbEnd[entity] = 0.0;
		nearby = Monoculus_PlayerNear(pos);

		//Drops a spot that would take it away
		if(nearby)
		{
			float vecClient[3];
			GetClientAbsOrigin(nearby, vecClient);
			float x = vecClient[0] - f_MonoGoal[entity][0];
			float y = vecClient[1] - f_MonoGoal[entity][1];
			if(x * x + y * y > MONOCULUS_RAGE_HOLD * MONOCULUS_RAGE_HOLD)
				f_MonoNextGoal[entity] = 0.0;
		}
	}

	if(valid && f_MonoNextGoal[entity] < gameTime)
	{
		f_MonoNextGoal[entity] = gameTime + MONOCULUS_MOVE_TIME;
		b_MonoArrived[entity] = false;

		float goal[3];
		if(nearby)
		{
			Monoculus_RageSpot(npc, nearby, f_MonoGoal[entity]);
			f_MonoBestDistance[entity] = FAR_FUTURE;
			f_MonoProgressTime[entity] = gameTime;
		}
		else if(Monoculus_FindSpot(npc, target, false, goal))
		{
			if(GetVectorDistance(goal, f_MonoGoal[entity]) > 100.0)
			{
				f_MonoBestDistance[entity] = FAR_FUTURE;
				f_MonoProgressTime[entity] = gameTime;
			}
			f_MonoGoal[entity] = goal;
		}
		else
		{
			//Nothing fits, head straight for it
			GetAbsOrigin(target, f_MonoGoal[entity]);
			f_MonoGoal[entity][2] = Monoculus_DesiredHeight(npc);
			Monoculus_ClampZone(entity, f_MonoGoal[entity]);
		}
	}

	Monoculus_Fly(npc, delta);

	if(!valid)
		return;

	Monoculus_Face(npc, target);

	if(i_MonoShots[entity])
	{
		if(f_MonoNextShot[entity] > gameTime)
			return;

		float start[3];
		GetAbsOrigin(entity, start);
		Monoculus_Shoot(npc, start, target, npc.m_bRaging);

		if(--i_MonoShots[entity])
		{
			f_MonoNextShot[entity] = gameTime + 1.0 / npc.m_iPhase;
		}
		else
		{
			float delay = MONOCULUS_SALVO_DELAY;
			if(npc.m_bRaging)
				delay *= 1.0 - 0.1 * npc.m_iPhase;

			f_MonoNextSalvo[entity] = gameTime + delay;
		}
	}
	else if(f_MonoNextSalvo[entity] < gameTime && visible && distance <= npc.m_flShootRange)
	{
		i_MonoShots[entity] = npc.m_iPhase;
		f_MonoNextShot[entity] = gameTime + 0.25;
		npc.Animate(npc.m_bRaging ? "firing3" : (npc.m_iPhase == 1 ? "firing1" : "firing2"));
	}
}

static float Monoculus_Flat(const float from[3], int client)
{
	float pos[3];
	GetClientAbsOrigin(client, pos);
	float x = pos[0] - from[0];
	float y = pos[1] - from[1];
	return SquareRoot(x * x + y * y);
}

//The current target if it can reach them, else the closest it can
static int Monoculus_ChargeTarget(Monoculus npc, float range)
{
	float pos[3];
	GetAbsOrigin(npc.index, pos);

	int current = npc.m_iTarget;
	if(current > 0 && current <= MaxClients && Monoculus_ValidPlayer(current) && Monoculus_Flat(pos, current) <= range)
		return current;

	int closest;
	float best = range;
	for(int client = 1; client <= MaxClients; client++)
	{
		if(!Monoculus_ValidPlayer(client))
			continue;

		float distance = Monoculus_Flat(pos, client);
		if(distance <= best)
		{
			best = distance;
			closest = client;
		}
	}
	return closest;
}

static bool Monoculus_StartCharge(Monoculus npc)
{
	int target = Monoculus_ChargeTarget(npc, MONOCULUS_CHARGE_START);
	if(!target)
		return false;

	int entity = npc.index;
	npc.m_iTarget = target;
	i_MonoCharge[entity] = Charge_Windup;
	f_MonoChargeGo[entity] = GetGameTime() + MONOCULUS_CHARGE_WINDUP;
	b_MonoChargeLocked[entity] = false;
	f_MonoClimbEnd[entity] = 0.0;
	EmitSoundToAll(MONOCULUS_CHARGE_WARN_SOUND);
	return true;
}

static void Monoculus_Charge(Monoculus npc, float delta)
{
	int entity = npc.index;
	float gameTime = GetGameTime();
	float pos[3];
	GetAbsOrigin(entity, pos);

	if(i_MonoCharge[entity] == Charge_Windup)
	{
		float left = f_MonoChargeGo[entity] - gameTime;
		if(!b_MonoChargeLocked[entity])
		{
			int target = Monoculus_ChargeTarget(npc, MONOCULUS_CHARGE_RANGE);
			if(target)
				npc.m_iTarget = target;
			else
				target = npc.m_iTarget;

			if(target <= 0 || !IsValidEnemy(entity, target))
			{
				i_MonoCharge[entity] = Charge_None;
				f_MonoNextCharge[entity] = gameTime + 2.0;
				return;
			}

			Monoculus_Face(npc, target);

			float vecTarget[3], ground[3];
			GetAbsOrigin(target, vecTarget);
			Monoculus_FindGround(vecTarget, ground);
			//Gets down to melee height by the time it locks on
			float ratio = fmin(1.0, delta / fmax(left - MONOCULUS_CHARGE_LOCK, delta));
			pos[2] += (ground[2] + MONOCULUS_CHARGE_HEIGHT - pos[2]) * ratio;
			float flat = Monoculus_Flat(pos, target);
			if(flat > MONOCULUS_CHARGE_CLOSE)
			{
				float step = fmin(MONOCULUS_CHARGE_CREEP * fl_Extra_Speed[entity] * delta, flat - MONOCULUS_CHARGE_CLOSE);
				float next[3];
				next = pos;
				next[0] += (vecTarget[0] - pos[0]) * step / flat;
				next[1] += (vecTarget[1] - pos[1]) * step / flat;
				if(!Monoculus_HullBlocked(pos, next))
					pos = next;
			}
			SDKCall_SetLocalOrigin(entity, pos);

			if(left <= MONOCULUS_CHARGE_LOCK)
			{
				b_MonoChargeLocked[entity] = true;
				float direction[3], center[3];
				WorldSpaceCenter(target, center);
				SubtractVectors(center, pos, direction);
				direction[2] = 0.0;
				NormalizeVector(direction, direction);
				f_MonoChargeDir[entity] = direction;

				float angles[3];
				GetVectorAngles(direction, angles);
				SDKCall_SetAbsAngle(entity, angles);
			}
			return;
		}

		if(left > 0.0)
			return;

		//Up or down to wherever they are now
		int aimed = npc.m_iTarget;
		if(aimed > 0 && IsValidEnemy(entity, aimed))
		{
			float center[3];
			WorldSpaceCenter(aimed, center);
			float flat = Monoculus_Flat(pos, aimed);
			if(flat > 1.0)
			{
				f_MonoChargeDir[entity][2] = (center[2] - pos[2]) / flat;
			}
			else
			{
				f_MonoChargeDir[entity][0] = 0.0;
				f_MonoChargeDir[entity][1] = 0.0;
				f_MonoChargeDir[entity][2] = center[2] > pos[2] ? 1.0 : -1.0;
			}

			float direction[3], angles[3];
			direction = f_MonoChargeDir[entity];
			NormalizeVector(direction, direction);
			f_MonoChargeDir[entity] = direction;
			GetVectorAngles(direction, angles);
			SDKCall_SetAbsAngle(entity, angles);
		}

		i_MonoCharge[entity] = Charge_Going;
		f_MonoChargeLeft[entity] = MONOCULUS_CHARGE_RANGE;
		b_MonoChargeRage[entity] = npc.m_bRaging;
		b_MonoInWall[entity] = false;
		for(int client = 1; client <= MaxClients; client++)
		{
			f_MonoChargeHitAt[entity][client] = 0.0;
		}
		Monoculus_StartTrail(entity);
		EmitSoundToAll(MONOCULUS_CHARGE_SOUND, entity, SNDCHAN_STATIC, RAIDBOSS_ZOMBIE_SOUNDLEVEL, _, 1.0);
		EmitSoundToAll(MONOCULUS_CHARGE_SOUND, entity, SNDCHAN_AUTO, RAIDBOSS_ZOMBIE_SOUNDLEVEL, _, 1.0);
	}

	float speed = (b_MonoChargeRage[entity] ? MONOCULUS_CHARGE_SPEED_RAGE : MONOCULUS_CHARGE_SPEED);
	Monoculus_Steer(npc, pos, delta);
	float step = fmin(speed * fl_Extra_Speed[entity] * delta, f_MonoChargeLeft[entity]);
	f_MonoChargeLeft[entity] -= step;

	float next[3];
	next = pos;
	for(int a; a < 3; a++)
		next[a] += f_MonoChargeDir[entity][a] * step;

	//Goes through anything solid by way of a portal on each side
	//Small enough that skimming the floor to reach someone doesn't count
	bool inWall = Monoculus_InSolid(next);
	if(inWall != b_MonoInWall[entity])
	{
		b_MonoInWall[entity] = inWall;
		if(inWall)
			Monoculus_ChargePortal(pos, f_MonoChargeDir[entity], 1.0);
		else
			Monoculus_ChargePortal(next, f_MonoChargeDir[entity], -1.0);

		Monoculus_SetHidden(npc, inWall);
	}

	SDKCall_SetLocalOrigin(entity, next);
	if(!inWall)
		Monoculus_Trample(npc, next);

	if(f_MonoChargeLeft[entity] > 0.0)
		return;

	Monoculus_EndCharge(npc, next);
}

static bool Monoculus_InSolid(float pos[3])
{
	if(TR_PointOutsideWorld(pos))
		return true;

	float mins[3], maxs[3];
	mins[0] = mins[1] = mins[2] = -MONOCULUS_CHARGE_CORE;
	maxs[0] = maxs[1] = maxs[2] = MONOCULUS_CHARGE_CORE;
	Handle trace = TR_TraceHullFilterEx(pos, pos, mins, maxs, MASK_PLAYERSOLID, Monoculus_TraceSolid);
	bool hit = TR_DidHit(trace);
	delete trace;
	return hit;
}

//A slight turn towards the target, never back around once past them
static void Monoculus_Steer(Monoculus npc, const float pos[3], float delta)
{
	int entity = npc.index;
	int target = npc.m_iTarget;
	if(target <= 0 || !IsValidEnemy(entity, target))
		return;

	float direction[3], wanted[3];
	direction = f_MonoChargeDir[entity];
	WorldSpaceCenter(target, wanted);
	SubtractVectors(wanted, pos, wanted);
	NormalizeVector(wanted, wanted);

	float dot = fmin(1.0, GetVectorDotProduct(direction, wanted));
	if(dot <= 0.0)
		return;

	float limit = DegToRad(MONOCULUS_CHARGE_TURN * delta);
	if(ArcCosine(dot) <= limit)
	{
		direction = wanted;
	}
	else
	{
		float side[3];
		for(int a; a < 3; a++)
			side[a] = wanted[a] - direction[a] * dot;

		NormalizeVector(side, side);
		for(int a; a < 3; a++)
			direction[a] += side[a] * Tangent(limit);

		NormalizeVector(direction, direction);
	}

	f_MonoChargeDir[entity] = direction;

	float angles[3];
	GetVectorAngles(direction, angles);
	SDKCall_SetAbsAngle(entity, angles);
}

static void Monoculus_StartTrail(int entity)
{
	Monoculus_StopTrail(entity);

	int trail = CreateEntityByName("env_spritetrail");
	if(trail == -1)
		return;

	DispatchKeyValue(trail, "spritename", MONOCULUS_CHARGE_TRAIL);
	DispatchKeyValue(trail, "lifetime", "0.6");
	DispatchKeyValue(trail, "startwidth", "70.0");
	DispatchKeyValue(trail, "endwidth", "1.0");
	DispatchKeyValue(trail, "rendermode", "5");
	DispatchKeyValue(trail, "rendercolor", "155 0 155");
	DispatchKeyValue(trail, "renderamt", "255");
	DispatchSpawn(trail);

	float pos[3];
	GetAbsOrigin(entity, pos);
	TeleportEntity(trail, pos, NULL_VECTOR, NULL_VECTOR);
	SetVariantString("!activator");
	AcceptEntityInput(trail, "SetParent", entity);
	i_MonoTrail[entity] = EntIndexToEntRef(trail);
}

static void Monoculus_StopTrail(int entity)
{
	int trail = EntRefToEntIndex(i_MonoTrail[entity]);
	if(trail > MaxClients && IsValidEntity(trail))
		RemoveEntity(trail);

	i_MonoTrail[entity] = INVALID_ENT_REFERENCE;
}

//On the surface ahead of or behind the position
static void Monoculus_ChargePortal(const float pos[3], const float direction[3], float side)
{
	float end[3], spot[3], angles[3];
	for(int a; a < 3; a++)
		end[a] = pos[a] + direction[a] * side * 200.0;

	spot = pos;
	float normal[3];
	for(int a; a < 3; a++)
		normal[a] = -direction[a] * side;

	Handle trace = TR_TraceRayFilterEx(pos, end, MASK_PLAYERSOLID, RayType_EndPoint, Monoculus_TraceSolid);
	if(TR_DidHit(trace))
	{
		TR_GetEndPosition(spot, trace);
		TR_GetPlaneNormal(trace, normal);
	}
	delete trace;

	for(int a; a < 3; a++)
		spot[a] += normal[a] * 5.0;

	//The vortex lies flat, this stands it up against the surface
	GetVectorAngles(normal, angles);
	angles[0] += 90.0;
	ParticleEffectAtWithRotation(spot, angles, "eyeboss_tp_vortex", 1.5);
	EmitSoundToAll(MONOCULUS_SMOKE_SOUND, SOUND_FROM_WORLD, .origin = spot, .level = RAIDBOSS_ZOMBIE_SOUNDLEVEL);
}

static void Monoculus_Trample(Monoculus npc, const float pos[3])
{
	int entity = npc.index;
	float gameTime = GetGameTime();
	for(int client = 1; client <= MaxClients; client++)
	{
		if(!Monoculus_ValidPlayer(client) || f_MonoChargeHitAt[entity][client] > gameTime)
			continue;

		float center[3];
		WorldSpaceCenter(client, center);
		if(Monoculus_Flat(pos, client) > MONOCULUS_CHARGE_RADIUS || FloatAbs(center[2] - pos[2]) > MONOCULUS_CHARGE_HEIGHT || Monoculus_Blocked(pos, center))
			continue;

		f_MonoChargeHitAt[entity][client] = gameTime + MONOCULUS_CHARGE_TICK;

		float damage = MONOCULUS_CHARGE_DAMAGE * f_MonoScaling[entity];
		SDKHooks_TakeDamage(client, entity, entity, damage, DMG_CLUB, -1, _, center);
		if(b_MonoChargeRage[entity])
			SDKHooks_TakeDamage(client, entity, entity, damage * MONOCULUS_CHARGE_TRUE, DMG_TRUEDAMAGE, -1, _, center);

		EmitSoundToAll(MONOCULUS_CHARGE_HIT_SOUND, client, _, NORMAL_ZOMBIE_SOUNDLEVEL);

		//Carried along with him, so standing still keeps them in the way
		float velocity[3];
		velocity = f_MonoChargeDir[entity];
		ScaleVector(velocity, (b_MonoChargeRage[entity] ? MONOCULUS_CHARGE_SPEED_RAGE : MONOCULUS_CHARGE_SPEED) * fl_Extra_Speed[entity]);
		velocity[2] = fmax(velocity[2], 100.0);
		TeleportEntity(client, NULL_VECTOR, NULL_VECTOR, velocity);
	}
}

static void Monoculus_EndCharge(Monoculus npc, float pos[3])
{
	int entity = npc.index;
	float gameTime = GetGameTime();

	//Before any teleport, which would streak it across the map
	Monoculus_StopTrail(entity);

	if(b_MonoInWall[entity])
		Monoculus_SetHidden(npc, false);

	//Teleports back if it ended up somewhere it can't fly
	float clamped[3];
	clamped = pos;
	Monoculus_ClampZone(entity, clamped);
	if(b_MonoInWall[entity] || GetVectorDistance(pos, clamped) > 1.0 || !Monoculus_AboveNav(pos))
	{
		float spot[3];
		int target = Monoculus_PickTarget(npc);
		if(target <= 0 || !Monoculus_FindSpot(npc, target, true, spot))
		{
			spot = f_MonoZone[entity];
			spot[2] += MONOCULUS_HEIGHT;
		}

		SDKCall_SetLocalOrigin(entity, spot);
		ParticleEffectAt(spot, "ghost_appearation", 2.0);
		npc.Voice("Halloween.EyeballBossTeleport");
		npc.Animate("teleport_in");
		pos = spot;
	}

	b_MonoInWall[entity] = false;
	i_MonoCharge[entity] = Charge_None;
	f_MonoNextCharge[entity] = gameTime + (npc.m_iPhase >= 3 ? 30.0 : (npc.m_iPhase == 2 ? 45.0 : 60.0));
	f_MonoNextSalvo[entity] = gameTime + 1.0;
	f_MonoNextGoal[entity] = 0.0;
	f_MonoGoal[entity] = pos;
	f_MonoBestDistance[entity] = FAR_FUTURE;
	f_MonoProgressTime[entity] = gameTime;
}

static int Monoculus_Shoot(Monoculus npc, float start[3], int target, bool raging)
{
	float speed = raging ? MONOCULUS_ROCKET_SPEED_RAGE : MONOCULUS_ROCKET_SPEED;

	float aim[3];
	WorldSpaceCenter(target, aim);
	float velocity[3];
	GetEntPropVector(target, Prop_Data, "m_vecAbsVelocity", velocity);
	float travel = GetVectorDistance(start, aim) / speed;
	float predicted[3];
	predicted = aim;
	predicted[0] += velocity[0] * travel;
	predicted[1] += velocity[1] * travel;

	//Never lead into a wall
	if(!Monoculus_Blocked(aim, predicted))
		aim = predicted;

	float angles[3];
	MakeVectorFromPoints(start, aim, angles);
	GetVectorAngles(angles, angles);

	//Start outside the eye, and never at exactly 0 0, the spawner would ignore it
	float forwards[3], from[3];
	GetAngleVectors(angles, forwards, NULL_VECTOR, NULL_VECTOR);
	from = start;
	for(int a; a < 3; a++)
		from[a] += forwards[a] * 40.0;

	if(from[0] == 0.0 && from[1] == 0.0)
		from[0] = 0.1;

	float damage = MONOCULUS_ROCKET_DAMAGE * f_MonoScaling[npc.index];
	int projectile = Wand_Projectile_Spawn(npc.index, speed, MONOCULUS_BARRAGE_TIME, damage, -1, -1, "eyeboss_projectile", angles, false, from);
	if(!IsValidEntity(projectile))
		return -1;

	SetEntityModel(projectile, MONOCULUS_ROCKET_MODEL);
	f_MonoRocketBonus[projectile] = raging ? 0.1 * npc.m_iPhase : 0.0;
	WandProjectile_ApplyFunctionToEntity(projectile, Monoculus_RocketTouch);
	f_MonoRocketLast[projectile] = from;
	CreateTimer(0.1, Monoculus_Timer_Stuck, EntIndexToEntRef(projectile), TIMER_REPEAT|TIMER_FLAG_NO_MAPCHANGE);
	EmitSoundToAll(MONOCULUS_ROCKET_SOUND, npc.index, SNDCHAN_STATIC, RAIDBOSS_ZOMBIE_SOUNDLEVEL, _, BOSS_ZOMBIE_VOLUME);
	return projectile;
}

//Some walls can hold one in place without it ever counting as a hit
static Action Monoculus_Timer_Stuck(Handle timer, int ref)
{
	int entity = EntRefToEntIndex(ref);
	if(!IsValidEntity(entity))
		return Plugin_Stop;

	float pos[3];
	GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", pos);
	if(GetVectorDistance(pos, f_MonoRocketLast[entity]) < 20.0)
	{
		Monoculus_RocketTouch(entity, 0);
		return Plugin_Stop;
	}

	f_MonoRocketLast[entity] = pos;
	return Plugin_Continue;
}

static void Monoculus_RocketTouch(int entity, int target)
{
	int owner = EntRefToEntIndex(i_WandOwner[entity]);
	float pos[3];
	GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", pos);

	if(IsValidEntity(owner) && !b_NpcHasDied[owner])
	{
		ParticleEffectAt(pos, "ExplosionCore_MidAir", 0.5);
		EmitSoundToAll(MONOCULUS_HIT_SOUND, SOUND_FROM_WORLD, .origin = pos);

		int total = MaxClients + i_MaxcountNpcTotal;
		for(int i = 1; i <= total; i++)
		{
			int victim = i <= MaxClients ? i : EntRefToEntIndexFast(i_ObjectsNpcsTotal[i - MaxClients - 1]);
			if(i <= MaxClients)
			{
				if(!Monoculus_ValidPlayer(victim))
					continue;
			}
			else if(victim <= MaxClients || !IsValidEntity(victim) || b_NpcHasDied[victim])
			{
				continue;
			}

			if(i_IsABuilding[victim] || !IsValidEnemy(owner, victim))
				continue;

			float vecHit[3], feet[3];
			WorldSpaceCenter(victim, vecHit);
			GetAbsOrigin(victim, feet);
			if(victim != target && GetVectorDistance(pos, vecHit) > MONOCULUS_ROCKET_RADIUS && GetVectorDistance(pos, feet) > MONOCULUS_ROCKET_RADIUS)
				continue;

			//Pulled off the surface it hit
			float from[3];
			from = pos;
			from[2] += 5.0;
			if(victim != target && Monoculus_Blocked(from, vecHit))
				continue;

			SDKHooks_TakeDamage(victim, owner, owner, f_WandDamage[entity], DMG_BLAST, -1, _, vecHit);
			if(f_MonoRocketBonus[entity])
			{
				SDKHooks_TakeDamage(victim, owner, owner, f_WandDamage[entity] * f_MonoRocketBonus[entity], DMG_TRUEDAMAGE, -1, _, vecHit);
				vecHit[2] += 40.0;
				ParticleEffectAt(vecHit, "crit_text", 1.0);
				if(victim <= MaxClients)
					EmitSoundToClient(victim, MONOCULUS_CRIT_SOUND);
			}

			//A way up to reach it with melee. After the damage, so one eye is safe and the next ones hit harder
			ApplyStatusEffect(owner, victim, MONOCULUS_RIFT, MONOCULUS_RIFT_TIME);
		}
	}

	int particle = EntRefToEntIndex(i_WandParticle[entity]);
	if(IsValidEntity(particle))
		RemoveEntity(particle);

	RemoveEntity(entity);
}

static void Monoculus_SetHidden(Monoculus npc, bool hidden)
{
	int entity = npc.index;
	b_ThisEntityIgnored[entity] = hidden;
	SetEntityRenderMode(entity, hidden ? RENDER_NONE : RENDER_NORMAL);
	SetEntityCollisionGroup(entity, hidden ? 1 : i_MonoCollision[entity]);

	if(IsValidEntity(npc.m_iTeamGlow))
		AcceptEntityInput(npc.m_iTeamGlow, hidden ? "Disable" : "Enable");
}

static void Monoculus_Vanish(Monoculus npc)
{
	int entity = npc.index;
	b_MonoPhasePending[entity] = false;
	i_MonoShots[entity] = 0;
	f_MonoTeleportAt[entity] = 0.0;
	f_MonoRageEnd[entity] = 0.0;
	f_MonoClimbEnd[entity] = 0.0;
	i_MonoCharge[entity] = Charge_None;
	b_MonoInWall[entity] = false;
	Monoculus_StopTrail(entity);
	Monoculus_Looks(npc);

	float pos[3];
	GetAbsOrigin(entity, pos);
	ParticleEffectAt(pos, "ghost_appearation", 2.0);
	EmitSoundToAll(MONOCULUS_SMOKE_SOUND, entity, SNDCHAN_STATIC, RAIDBOSS_ZOMBIE_SOUNDLEVEL, _, BOSS_ZOMBIE_VOLUME);
	Monoculus_SetHidden(npc, true);

	i_MonoState[entity] = Monoculus_Vanishing;
	f_MonoStateEnd[entity] = GetGameTime() + 1.0;
}

static void Monoculus_PhaseChange(Monoculus npc)
{
	int entity = npc.index;
	float gameTime = GetGameTime();

	if(i_MonoState[entity] == Monoculus_Vanishing)
	{
		if(f_MonoStateEnd[entity] > gameTime)
			return;

		Monoculus_OpenPortals(npc);
		i_MonoState[entity] = Monoculus_Portals;
		f_MonoStateEnd[entity] = gameTime + MONOCULUS_PORTAL_DELAY;
	}
	else if(i_MonoState[entity] == Monoculus_Portals)
	{
		if(f_MonoStateEnd[entity] > gameTime)
			return;

		delete h_MonoRockets[entity];
		h_MonoRockets[entity] = new ArrayList();
		i_MonoShots[entity] = Monoculus_BarrageShots(npc);
		f_MonoNextShot[entity] = gameTime;
		i_MonoState[entity] = Monoculus_Barrage;
		f_MonoStateEnd[entity] = gameTime + MONOCULUS_BARRAGE_TIME;
	}
	else
	{
		if(i_MonoShots[entity])
		{
			if(f_MonoNextShot[entity] > gameTime)
				return;

			Monoculus_FireBarrage(npc);
			f_MonoNextShot[entity] = gameTime + Monoculus_BarrageInterval(npc);
			if(!--i_MonoShots[entity])
				delete h_MonoPortals[entity];

			return;
		}

		if(f_MonoStateEnd[entity] > gameTime)
		{
			int length = h_MonoRockets[entity].Length;
			for(int i; i < length; i++)
			{
				if(IsValidEntity(EntRefToEntIndex(h_MonoRockets[entity].Get(i))))
					return;
			}
		}

		delete h_MonoRockets[entity];

		if(Ultrarasmus_Active())
			RaidModeTime += 15.0;
		else if(EntRefToEntIndex(RaidBossActive) == entity)
			RaidModeTime += fmax(0.0, fmin(MONOCULUS_PHASE_TIME, MONOCULUS_PHASE_TIME_CAP - (RaidModeTime - gameTime)));

		float pos[3];
		int target = Monoculus_PickTarget(npc);
		if(target > 0 && Monoculus_FindSpot(npc, target, true, pos))
			SDKCall_SetLocalOrigin(entity, pos);

		GetAbsOrigin(entity, pos);
		ParticleEffectAt(pos, "ghost_appearation", 2.0);
		npc.Voice("Halloween.EyeballBossTeleport");
		Monoculus_SetHidden(npc, false);
		Monoculus_StartFighting(npc);
		npc.Animate("teleport_in");
	}
}

//Per portal, the second phase change is the bigger one
static int Monoculus_BarrageShots(Monoculus npc)
{
	return npc.m_iPhase >= 3 ? 8 : 4;
}

static float Monoculus_BarrageInterval(Monoculus npc)
{
	return npc.m_iPhase >= 3 ? 0.75 : 1.5;
}

//One above each player, always with a clear line to them
static void Monoculus_OpenPortals(Monoculus npc)
{
	int entity = npc.index;
	delete h_MonoPortals[entity];
	h_MonoPortals[entity] = new ArrayList(4);

	//Who hurt it the most this phase
	int top;
	float most;
	for(int client = 1; client <= MaxClients; client++)
	{
		if(Monoculus_ValidPlayer(client) && f_MonoPhaseDamage[client] > most)
		{
			most = f_MonoPhaseDamage[client];
			top = client;
		}
	}
	Zero(f_MonoPhaseDamage);

	for(int client = 1; client <= MaxClients; client++)
	{
		if(!Monoculus_ValidPlayer(client))
			continue;

		float eye[3], pos[3];
		GetClientEyePosition(client, eye);
		pos = eye;
		pos[0] += GetRandomFloat(-300.0, 300.0);
		pos[1] += GetRandomFloat(-300.0, 300.0);
		pos[2] += MONOCULUS_PORTAL_HEIGHT;
		Monoculus_ClampZone(entity, pos);

		Handle trace = TR_TraceRayFilterEx(eye, pos, MASK_SOLID, RayType_EndPoint, Monoculus_TraceSolid);
		if(TR_DidHit(trace))
		{
			TR_GetEndPosition(pos, trace);
			for(int a; a < 3; a++)
				pos[a] += (eye[a] - pos[a]) * 0.15;
		}
		delete trace;

		ParticleEffectAt(pos, "eyeboss_tp_vortex", MONOCULUS_PORTAL_DELAY + (Monoculus_BarrageShots(npc) - 1) * Monoculus_BarrageInterval(npc) + 0.5);
		EmitSoundToAll(MONOCULUS_SMOKE_SOUND, SOUND_FROM_WORLD, .origin = pos, .level = RAIDBOSS_ZOMBIE_SOUNDLEVEL);

		any data[4];
		data[0] = pos[0];
		data[1] = pos[1];
		data[2] = pos[2];
		data[3] = GetClientUserId(client) * (client == top ? -1 : 1);
		h_MonoPortals[entity].PushArray(data);
	}
}

static void Monoculus_FireBarrage(Monoculus npc)
{
	int entity = npc.index;
	int length = h_MonoPortals[entity].Length;
	for(int i; i < length; i++)
	{
		any data[4];
		h_MonoPortals[entity].GetArray(i, data);

		int userid = data[3];
		int client = GetClientOfUserId(userid < 0 ? -userid : userid);
		if(!client || !Monoculus_ValidPlayer(client))
			continue;

		float pos[3];
		pos[0] = data[0];
		pos[1] = data[1];
		pos[2] = data[2];

		int projectile = Monoculus_Shoot(npc, pos, client, userid < 0);
		if(projectile != -1)
			h_MonoRockets[entity].Push(EntIndexToEntRef(projectile));
	}
}

static Action Monoculus_OnTakeDamage(int victim, int &attacker, int &inflictor, float &damage, int &damagetype, int &weapon, float damageForce[3], float damagePosition[3], int damagecustom)
{
	if(attacker <= 0)
		return Plugin_Continue;

	bool raging = view_as<Monoculus>(victim).m_bRaging;

	//Phases can't be skipped
	int phase = i_MonoPhase[victim];
	if(phase < 3 && !b_MonoPhasePending[victim])
	{
		int health = GetEntProp(victim, Prop_Data, "m_iHealth");
		int threshold = ReturnEntityMaxHealth(victim) / 3 * (3 - phase);
		if(float(health) - damage <= float(threshold))
		{
			damage = fmax(float(health - threshold), 0.0);
			i_MonoPhase[victim] = phase + 1;
			b_MonoPhasePending[victim] = true;
			b_NpcIsInvulnerable[victim] = true;
		}
	}

	if(attacker <= MaxClients)
	{
		f_MonoPhaseDamage[attacker] += damage;

		if(!raging && !i_MonoCharge[victim] && (damagetype & DMG_CLUB) && !(i_HexCustomDamageTypes[victim] & ZR_DAMAGE_DO_NOT_APPLY_BURN_OR_BLEED))
		{
			float pos[3];
			GetClientAbsOrigin(attacker, pos);
			f_MonoClimbZ[victim] = fmax(f_MonoZone[victim][2] - MONOCULUS_CENTER_HEIGHT + MONOCULUS_CLIMB_HEIGHT, pos[2] + MONOCULUS_CENTER_HEIGHT + MONOCULUS_HEIGHT);
			f_MonoClimbEnd[victim] = GetGameTime() + MONOCULUS_CLIMB_TIME;
			//Only goes up, the spot it was heading to stays
			f_MonoGoal[victim][2] = fmin(f_MonoClimbZ[victim], f_MonoZoneTop[victim] - MONOCULUS_SIZE);
		}
	}

	return Plugin_Changed;
}

static void Monoculus_NPCDeath(int entity)
{
	Monoculus npc = view_as<Monoculus>(entity);
	npc.Voice("Halloween.EyeballBossStunned");

	float pos[3], angles[3];
	GetAbsOrigin(entity, pos);
	GetEntPropVector(entity, Prop_Data, "m_angRotation", angles);

	//Falls, then pops
	int prop = CreateEntityByName("prop_dynamic_override");
	if(IsValidEntity(prop))
	{
		DispatchKeyValue(prop, "model", MONOCULUS_MODEL);
		DispatchKeyValue(prop, "solid", "0");
		DispatchKeyValue(prop, "DefaultAnim", "death");
		DispatchSpawn(prop);
		angles[0] = 0.0;
		TeleportEntity(prop, pos, angles, NULL_VECTOR);
		SetVariantString("death");
		AcceptEntityInput(prop, "SetAnimation");

		float ground[3];
		Monoculus_FindGround(pos, ground);

		DataPack pack;
		CreateDataTimer(0.05, Monoculus_Timer_Death, pack, TIMER_REPEAT|TIMER_FLAG_NO_MAPCHANGE);
		pack.WriteCell(EntIndexToEntRef(prop));
		pack.WriteFloat(ground[2] + MONOCULUS_SIZE);
		pack.WriteFloat(GetGameTime() + 3.0);
	}

	if(IsValidEntity(npc.m_iTeamGlow))
		RemoveEntity(npc.m_iTeamGlow);

	delete h_MonoRageCooldown[entity];
	delete h_MonoPortals[entity];
	delete h_MonoRockets[entity];

	if(EntRefToEntIndex(RaidBossActive) == entity)
		RaidBossActive = INVALID_ENT_REFERENCE;
}

static Action Monoculus_Timer_Death(Handle timer, DataPack pack)
{
	pack.Reset();
	int prop = EntRefToEntIndex(pack.ReadCell());
	float floorZ = pack.ReadFloat();
	float endAt = pack.ReadFloat();

	if(!IsValidEntity(prop))
		return Plugin_Stop;

	float pos[3];
	GetEntPropVector(prop, Prop_Data, "m_vecAbsOrigin", pos);
	if(pos[2] > floorZ && endAt > GetGameTime())
	{
		pos[2] -= 8.0;
		TeleportEntity(prop, pos, NULL_VECTOR, NULL_VECTOR);
		return Plugin_Continue;
	}

	ParticleEffectAt(pos, "eyeboss_death", 2.0);
	EmitSoundToAll(MONOCULUS_POP_SOUND, SOUND_FROM_WORLD, .origin = pos);
	EmitGameSoundToAll("Halloween.EyeballBossDie");
	CreateEarthquake(pos, 1.0, 1000.0, 15.0, 5.0);
	RemoveEntity(prop);
	return Plugin_Stop;
}
