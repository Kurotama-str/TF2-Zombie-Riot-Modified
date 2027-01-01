#pragma semicolon 1
#pragma newdecls required

#define BOMBI_MODEL				"models/props_halloween/bombonomicon.mdl"
#define BOMBI_BOMB_MODEL		"models/props_lakeside_event/bomb_temp.mdl"
#define BOMBI_MISSILE_MODEL		"models/weapons/w_models/w_rocket.mdl"
#define BOMBI_EXPLODE_SOUND		"weapons/explode1.wav"
#define BOMBI_THROW_SOUND		"weapons/grenade_launcher_shoot.wav"
#define BOMBI_PORTAL_SOUND		"misc/halloween/spell_teleport.wav"
#define BOMBI_HELLO_SOUND		"vo/halloween_merasmus/sf12_bcon_held_up05.mp3"
#define BOMBI_HURT_SOUND		"vo/halloween_bombinomicon/sf13_bcon_misc02.mp3"	//Keep fighting
#define BOMBI_TAUNT_SOUND		"vo/halloween_bombinomicon/sf13_bcon_misc03.mp3"	//Fight each other, when Merasmus is hit
#define BOMBI_END_SOUND			"vo/halloween_bombinomicon/sf13_bcon_misc04.mp3"

#define BOMBI_SIZE				35.0
#define BOMBI_MODEL_SCALE		"1.5"
#define BOMBI_SPEED				120.0
#define BOMBI_HEIGHT			100.0	//Above the floor
#define BOMBI_PREFER_DISTANCE	600.0	//From the closest player
#define BOMBI_LINE_COOLDOWN		20.0

//All damage is times the Merasmus scaling
#define BOMBI_SMALL_DAMAGE		30.0	//Direct hit
#define BOMBI_SMALL_SPLASH		12.0
#define BOMBI_SMALL_RADIUS		146.0
#define BOMBI_SMALL_RANGE		500.0
#define BOMBI_SMALL_COOLDOWN	2.0
#define BOMBI_SMALL_SPEED		800.0
#define BOMBI_SMALL_FUSE		2.0

#define BOMBI_LOB_DAMAGE		21.6
#define BOMBI_LOB_RADIUS		300.0
#define BOMBI_LOB_FALLOFF		0.2		//Lost at the very edge
#define BOMBI_LOB_COOLDOWN		8.0
#define BOMBI_LOB_TIME			2.0
#define BOMBI_LOB_WARNING		1.0
#define BOMBI_LOB_ARC			350.0

#define BOMBI_MISSILE_DAMAGE	42.0
#define BOMBI_MISSILE_RADIUS	200.0
#define BOMBI_MISSILE_TIME		5.0
#define BOMBI_MISSILE_WARNING	2.0
#define BOMBI_MISSILE_SPREAD	100.0
#define BOMBI_VOLLEYS			3
#define BOMBI_VOLLEY_GAP		3.0
#define BOMBI_BARRAGE_WINDUP	1.5
#define BOMBI_BARRAGE_HEALTH	0.1		//Of max health
#define BOMBI_BARRAGE_RESIST	0.25	//Damage taken
#define BOMBI_ENRAGE_RESIST		0.7

#define BOMBI_TELEPORT_CHARGE	12.0
#define BOMBI_TELEPORT_MINIMUM	4.0
#define BOMBI_CROWD_RANGE		200.0
#define BOMBI_SAFE_DISTANCE		700.0
#define BOMBI_MERASMUS_RANGE	600.0

enum
{
	Bombi_Missile_Normal,
	Bombi_Missile_True,
	Bombi_Missile_Fire,
	Bombi_Missile_Chaos,
	Bombi_Missile_Void,
	Bombi_Missile_Max
}

static const int g_BombiColors[Bombi_Missile_Max][3] =
{
	{255, 255, 255},
	{255, 0, 0},
	{255, 130, 0},
	{0, 255, 255},
	{150, 0, 255}
};

//Effects cost some of the blast
static const float g_BombiBlast[Bombi_Missile_Max] = {1.0, 0.8, 0.75, 0.75, 0.75};

static int i_BombiCollision[MAXENTITIES];
static int i_BombiVolleys[MAXENTITIES];
static int i_BombiMerasmus[MAXENTITIES];
static bool b_BombiHidden[MAXENTITIES];
static bool b_BombiFake[MAXENTITIES];	//Only here for Ultrarasmus' barrage
static bool b_BombiBarrage[MAXENTITIES];
static bool b_BombiUsedBarrage[MAXENTITIES];
static bool b_BombiMerasmusDead[MAXENTITIES];
static bool b_BombiEnraged[MAXENTITIES];
static float f_BombiScaling[MAXENTITIES];
static float f_BombiNextVolley[MAXENTITIES];
static float f_BombiBarrageEnd[MAXENTITIES];
static float f_BombiNextSmall[MAXENTITIES];
static float f_BombiNextLob[MAXENTITIES];
static float f_BombiNextRing[MAXENTITIES];
static float f_BombiCharge[MAXENTITIES];
static float f_BombiLastTeleport[MAXENTITIES];
static float f_BombiLastThink[MAXENTITIES];
static float f_BombiNextGoal[MAXENTITIES];
static float f_BombiNextLine[MAXENTITIES];
static float f_BombiGoal[MAXENTITIES][3];
static float f_BombiCenter[MAXENTITIES][3];
static float f_BombiTop[MAXENTITIES];
static float f_BombiRadius[MAXENTITIES];

void Bombinomicon_OnMapStart_NPC()
{
	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Bombinomicon");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_bombinomicon");
	strcopy(data.Icon, sizeof(data.Icon), "bombinomicon");
	data.IconCustom = true;
	data.Flags = MVM_CLASS_FLAG_MINIBOSS|MVM_CLASS_FLAG_ALWAYSCRIT;
	data.Category = Type_Raid;
	data.Func = ClotSummon;
	data.Precache = ClotPrecache;
	NPC_Add(data);
}

static void ClotPrecache()
{
	PrecacheModel(BOMBI_MODEL);
	PrecacheModel(BOMBI_BOMB_MODEL);
	PrecacheModel(BOMBI_MISSILE_MODEL);
	PrecacheSound(BOMBI_EXPLODE_SOUND);
	PrecacheSound(BOMBI_THROW_SOUND);
	PrecacheSound(BOMBI_PORTAL_SOUND);
	PrecacheSound(BOMBI_HELLO_SOUND);
	PrecacheSound(BOMBI_HURT_SOUND);
	PrecacheSound(BOMBI_TAUNT_SOUND);
	PrecacheSound(BOMBI_END_SOUND);
	PrecacheParticleSystem("eyeboss_tp_vortex");
	PrecacheParticleSystem("merasmus_tp");
	PrecacheParticleSystem("merasmus_dazed_explosion");
	PrecacheParticleSystem("ExplosionCore_MidAir");
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3], int team, const char[] data)
{
	return Bombinomicon(vecAng, team, data);
}

methodmap Bombinomicon < CClotBody
{
	public Bombinomicon(float vecAng[3], int ally, const char[] data)
	{
		float size[3], mins[3];
		size[0] = size[1] = size[2] = BOMBI_SIZE;
		mins[0] = mins[1] = mins[2] = -BOMBI_SIZE;

		float pos[3];
		float wave;
		Bombinomicon_ReadData(data, pos, wave);

		float ground[3];
		Monoculus_FindGround(pos, ground);
		float spawn[3];
		spawn = ground;
		spawn[2] += BOMBI_HEIGHT;

		Bombinomicon npc = view_as<Bombinomicon>(CClotBody(spawn, vecAng, BOMBI_MODEL, BOMBI_MODEL_SCALE, "25000", ally, .CustomThreeDimensions = size, .CustomThreeDimensionsextra = mins));

		int entity = npc.index;
		i_NpcWeight[entity] = 999;
		npc.m_iBleedType = BLEEDTYPE_NORMAL;
		npc.m_iStepNoiseType = 0;
		npc.m_iNpcStepVariation = 0;
		npc.m_bDissapearOnDeath = true;
		npc.m_bThisNpcIsABoss = true;
		b_thisNpcIsARaid[entity] = true;
		b_NpcIgnoresTowerDefense[entity] = true;

		b_NoGravity[entity] = true;
		b_IgnoreAllCollisionNPC[entity] = true;
		b_DoNotUnStuck[entity] = true;
		f_NoUnstuckVariousReasons[entity] = FAR_FUTURE;
		b_NoKnockbackFromSources[entity] = true;
		ApplyStatusEffect(entity, entity, "Clear Head", 999999.0);
		ApplyStatusEffect(entity, entity, "Solid Stance", 999999.0);
		ApplyStatusEffect(entity, entity, "Fluid Movement", 999999.0);

		func_NPCDeath[entity] = view_as<Function>(Bombinomicon_NPCDeath);
		func_NPCOnTakeDamage[entity] = view_as<Function>(Bombinomicon_OnTakeDamage);
		func_NPCThink[entity] = view_as<Function>(Bombinomicon_ClotThink);
		func_NPCFuncWin[entity] = view_as<Function>(Bombinomicon_Win);

		float gameTime = GetGameTime();
		f_BombiScaling[entity] = Merasmus_WaveScaling(wave);
		i_BombiVolleys[entity] = 0;
		i_BombiMerasmus[entity] = INVALID_ENT_REFERENCE;
		b_BombiHidden[entity] = false;
		b_BombiFake[entity] = StrContains(data, "fake") != -1;
		if(b_BombiFake[entity])
		{
			b_NpcIsInvulnerable[entity] = true;
			b_ThisEntityIgnored[entity] = true;
			b_NoHealthbar[entity] = 1;
		}
		b_BombiBarrage[entity] = false;
		b_BombiUsedBarrage[entity] = false;
		b_BombiMerasmusDead[entity] = false;
		b_BombiEnraged[entity] = false;
		f_BombiCharge[entity] = 0.0;
		f_BombiLastTeleport[entity] = gameTime;
		f_BombiLastThink[entity] = gameTime;
		f_BombiNextGoal[entity] = 0.0;
		f_BombiNextSmall[entity] = gameTime + 3.0;
		f_BombiNextLob[entity] = gameTime + BOMBI_LOB_COOLDOWN;
		f_BombiNextLine[entity] = gameTime + BOMBI_LINE_COOLDOWN;
		f_BombiGoal[entity] = spawn;
		Bombinomicon_SetupZone(entity, ground);

		if(!IsValidEntity(EntRefToEntIndex(RaidBossActive)))
		{
			Bombinomicon_ClaimRaidSlot(entity);
			RaidModeTime = gameTime + MERASMUS_DUO_TIME;
			RaidAllowsBuildings = false;
			RaidAllowLastman = true;
			RemoveAllDamageAddition();
		}

		npc.m_iTeamGlow = TF2_CreateGlow(entity);
		npc.m_bTeamGlowDefault = false;
		SetVariantColor(view_as<int>({255, 130, 0, 200}));
		AcceptEntityInput(npc.m_iTeamGlow, "SetGlowColor");

		npc.m_flSpeed = 0.0;
		npc.StopPathing();

		Bombinomicon_Poof(spawn);
		EmitSoundToAll(BOMBI_HELLO_SOUND);

		return npc;
	}
}

//Data: "sc40" sets the wave, "pos0,0,0" where it appears, else the nav closest to the world origin
static void Bombinomicon_ReadData(const char[] data, float pos[3], float &wave)
{
	wave = float(Waves_GetRoundScale()+1);
	bool placed;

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
					pos[a] = StringToFloat(coords[a]);

				placed = true;
			}
		}
	}

	if(!placed)
	{
		float origin[3];
		CNavArea area = TheNavMesh.GetNearestNavArea(origin, false, 5000.0, false, false);
		if(area != NULL_AREA)
			area.GetCenter(pos);
		else
			pos = origin;
	}
}

static void Bombinomicon_SetupZone(int entity, const float anchor[3])
{
	int center = Monoculus_FindTarget("zr_flyer_center");
	int edge = Monoculus_FindTarget("zr_flyer_max");
	if(center != -1 && edge != -1)
	{
		float vecMax[3];
		GetEntPropVector(center, Prop_Data, "m_vecAbsOrigin", f_BombiCenter[entity]);
		GetEntPropVector(edge, Prop_Data, "m_vecAbsOrigin", vecMax);
		f_BombiRadius[entity] = vecMax[0] - f_BombiCenter[entity][0];
		f_BombiTop[entity] = vecMax[2];
		return;
	}

	f_BombiCenter[entity] = anchor;
	f_BombiRadius[entity] = 1920.0;
	f_BombiTop[entity] = anchor[2] + 1200.0;
}

static void Bombinomicon_ClaimRaidSlot(int entity)
{
	RaidBossActive = EntIndexToEntRef(entity);
	RaidModeScaling = f_BombiScaling[entity];
}

static void Bombinomicon_Poof(const float pos[3])
{
	float vec[3];
	vec = pos;
	ParticleEffectAt(vec, "merasmus_tp", 1.0);
	EmitSoundToAll(BOMBI_PORTAL_SOUND, SOUND_FROM_WORLD, .origin = vec);
}

static void Bombinomicon_Win(int entity)
{
	func_NPCThink[entity] = INVALID_FUNCTION;
}

void Bombinomicon_SetMerasmus(int entity, int merasmus)
{
	i_BombiMerasmus[entity] = EntIndexToEntRef(merasmus);
}

bool Bombinomicon_InBarrage(int entity)
{
	return b_BombiBarrage[entity];
}

//Keeps out of the way while Merasmus is hiding
void Bombinomicon_SetHidden(int entity, bool hidden)
{
	Bombinomicon npc = view_as<Bombinomicon>(entity);
	b_BombiHidden[entity] = hidden;
	b_NpcIsInvulnerable[entity] = hidden;
	b_ThisEntityIgnored[entity] = hidden;
	SetEntityRenderMode(entity, hidden ? RENDER_NONE : RENDER_NORMAL);
	if(hidden)
		i_BombiCollision[entity] = GetEntProp(entity, Prop_Send, "m_CollisionGroup");

	SetEntityCollisionGroup(entity, hidden ? 1 : i_BombiCollision[entity]);

	if(IsValidEntity(npc.m_iTeamGlow))
		AcceptEntityInput(npc.m_iTeamGlow, hidden ? "Disable" : "Enable");

	float pos[3];
	GetAbsOrigin(entity, pos);
	Bombinomicon_Poof(pos);
}

void Bombinomicon_MerasmusDied(int entity)
{
	b_BombiMerasmusDead[entity] = true;
	if(b_BombiHidden[entity])
		Bombinomicon_SetHidden(entity, false);
}

void Bombinomicon_MerasmusHurt(int entity)
{
	if(!b_BombiHidden[entity])
		Bombinomicon_Line(entity, BOMBI_TAUNT_SOUND);
}

static void Bombinomicon_Line(int entity, const char[] sound)
{
	if(f_BombiNextLine[entity] > GetGameTime())
		return;

	f_BombiNextLine[entity] = GetGameTime() + BOMBI_LINE_COOLDOWN + GetRandomFloat(0.0, 10.0);
	EmitSoundToAll(sound);
}

static int Bombinomicon_Players(int players[MAXPLAYERS])
{
	int count;
	for(int client = 1; client <= MaxClients; client++)
	{
		if(Monoculus_ValidPlayer(client))
			players[count++] = client;
	}
	return count;
}

static float Bombinomicon_ClosestPlayer(const float pos[3], int &closest)
{
	float best = FAR_FUTURE;
	closest = 0;
	for(int client = 1; client <= MaxClients; client++)
	{
		if(!Monoculus_ValidPlayer(client))
			continue;

		float vecClient[3];
		GetClientAbsOrigin(client, vecClient);
		float distance = GetVectorDistance(pos, vecClient);
		if(distance < best)
		{
			best = distance;
			closest = client;
		}
	}
	return best;
}

static void Bombinomicon_ClotThink(int iNPC)
{
	Bombinomicon npc = view_as<Bombinomicon>(iNPC);
	float gameTime = GetGameTime();
	float delta = fmin(gameTime - f_BombiLastThink[iNPC], 0.1);
	f_BombiLastThink[iNPC] = gameTime;

	if(!IsValidEntity(EntRefToEntIndex(RaidBossActive)))
	{
		Bombinomicon_ClaimRaidSlot(iNPC);
		if(RaidModeTime > gameTime + 3600.0)
			RaidModeTime = gameTime + MERASMUS_DUO_TIME;
	}

	if(EntRefToEntIndex(RaidBossActive) == iNPC && RaidModeTime < gameTime)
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

	//One barrage and gone
	if(b_BombiFake[iNPC])
	{
		if(!b_BombiUsedBarrage[iNPC])
			Bombinomicon_StartBarrage(npc);
		else if(b_BombiBarrage[iNPC])
			Bombinomicon_BarrageThink(npc);
		else
			SmiteNpcToDeath(iNPC);

		return;
	}

	if(b_BombiHidden[iNPC])
		return;

	if(b_BombiBarrage[iNPC])
	{
		Bombinomicon_BarrageThink(npc);
		return;
	}

	int health = GetEntProp(iNPC, Prop_Data, "m_iHealth");
	if(!b_BombiUsedBarrage[iNPC] && (b_BombiMerasmusDead[iNPC] || health <= RoundToNearest(ReturnEntityMaxHealth(iNPC) * BOMBI_BARRAGE_HEALTH)))
	{
		Bombinomicon_StartBarrage(npc);
		return;
	}

	b_BombiEnraged[iNPC] = b_BombiMerasmusDead[iNPC];

	float pos[3];
	GetAbsOrigin(iNPC, pos);

	if(Bombinomicon_TeleportThink(npc, pos, delta))
		return;

	Bombinomicon_Fly(npc, pos, delta);

	float haste = b_BombiEnraged[iNPC] ? 0.5 : 1.0;

	int target;
	float distance = Bombinomicon_ClosestPlayer(pos, target);
	if(!target)
		return;

	float eye[3];
	GetClientEyePosition(target, eye);
	float angles[3];
	MakeVectorFromPoints(pos, eye, angles);
	GetVectorAngles(angles, angles);
	angles[0] = 0.0;
	SDKCall_SetAbsAngle(iNPC, angles);

	if(f_BombiNextSmall[iNPC] < gameTime && distance < BOMBI_SMALL_RANGE && !Monoculus_Blocked(pos, eye))
	{
		f_BombiNextSmall[iNPC] = gameTime + BOMBI_SMALL_COOLDOWN * haste;
		Bombinomicon_ThrowSmall(npc, pos, target);
	}

	if(f_BombiNextLob[iNPC] < gameTime)
	{
		f_BombiNextLob[iNPC] = gameTime + BOMBI_LOB_COOLDOWN * haste;
		Bombinomicon_Lob(npc, pos);
	}
}

static void Bombinomicon_Fly(Bombinomicon npc, float pos[3], float delta)
{
	int entity = npc.index;
	float gameTime = GetGameTime();

	if(f_BombiNextGoal[entity] < gameTime)
	{
		f_BombiNextGoal[entity] = gameTime + 1.0;

		int closest;
		Bombinomicon_ClosestPlayer(pos, closest);
		if(closest)
		{
			float origin[3], direction[3];
			GetClientAbsOrigin(closest, origin);
			SubtractVectors(pos, origin, direction);
			direction[2] = 0.0;
			if(GetVectorLength(direction) < 1.0)
				direction[0] = 1.0;

			NormalizeVector(direction, direction);
			for(int a; a < 2; a++)
				f_BombiGoal[entity][a] = origin[a] + direction[a] * BOMBI_PREFER_DISTANCE;

			f_BombiGoal[entity][2] = origin[2];

			//Stay over the nav mesh
			CNavArea area = TheNavMesh.GetNearestNavArea(f_BombiGoal[entity], true, 1000.0, false, false);
			if(area != NULL_AREA)
			{
				float spot[3];
				area.GetClosestPointOnArea(f_BombiGoal[entity], spot);
				f_BombiGoal[entity] = spot;
			}
		}
	}

	float direction[3];
	SubtractVectors(f_BombiGoal[entity], pos, direction);
	direction[2] = 0.0;
	float remaining = GetVectorLength(direction);
	float next[3];
	next = pos;
	if(remaining > 5.0)
	{
		float step = fmin(BOMBI_SPEED * fl_Extra_Speed[entity] * delta, remaining);
		NormalizeVector(direction, direction);
		Bombinomicon_Steer(entity, pos, direction, step, next);
	}

	float ground[3];
	if(Monoculus_FindGround(next, ground))
	{
		float climb = BOMBI_SPEED * delta;
		next[2] += fmax(-climb, fmin(climb, ground[2] + BOMBI_HEIGHT - next[2]));
	}

	SDKCall_SetLocalOrigin(entity, next);
}

//Straight if it can, else around walls and gaps in the nav mesh, else waits for a teleport
static void Bombinomicon_Steer(int entity, const float pos[3], const float direction[3], float step, float next[3])
{
	static const float turns[] = {0.0, 45.0, -45.0, 90.0, -90.0};

	float mins[3], maxs[3];
	mins[0] = mins[1] = mins[2] = -BOMBI_SIZE;
	maxs[0] = maxs[1] = maxs[2] = BOMBI_SIZE;

	//Already off the mesh, it has to be allowed back
	bool onNav = Monoculus_AboveNav(pos);

	for(int i; i < sizeof(turns); i++)
	{
		float angle = DegToRad(turns[i]);
		float x = direction[0] * Cosine(angle) - direction[1] * Sine(angle);
		float y = direction[0] * Sine(angle) + direction[1] * Cosine(angle);

		float ahead[3];
		ahead = pos;
		ahead[0] += x * BOMBI_SIZE;
		ahead[1] += y * BOMBI_SIZE;
		if(onNav && !Monoculus_AboveNav(ahead))
			continue;

		Handle trace = TR_TraceHullFilterEx(pos, ahead, mins, maxs, MASK_PLAYERSOLID, Monoculus_TraceSolid, entity);
		bool blocked = TR_DidHit(trace) && !TR_StartSolid(trace);
		delete trace;
		if(blocked)
			continue;

		next[0] += x * step;
		next[1] += y * step;
		return;
	}
}

//Charges faster the more players are on it
static bool Bombinomicon_TeleportThink(Bombinomicon npc, const float pos[3], float delta)
{
	int entity = npc.index;
	int crowd;
	for(int client = 1; client <= MaxClients; client++)
	{
		if(!Monoculus_ValidPlayer(client))
			continue;

		float vecClient[3];
		GetClientAbsOrigin(client, vecClient);
		float x = vecClient[0] - pos[0];
		float y = vecClient[1] - pos[1];
		if(x * x + y * y < BOMBI_CROWD_RANGE * BOMBI_CROWD_RANGE)
			crowd++;
	}

	float rate = 1.0;
	if(crowd)
		rate += 1.0 + 0.5 * float(crowd - 1);

	f_BombiCharge[entity] += delta * rate;
	if(f_BombiCharge[entity] < BOMBI_TELEPORT_CHARGE || GetGameTime() - f_BombiLastTeleport[entity] < BOMBI_TELEPORT_MINIMUM)
		return false;

	f_BombiCharge[entity] = 0.0;
	f_BombiLastTeleport[entity] = GetGameTime();

	float spot[3];
	if(!Bombinomicon_FindSpot(npc, spot))
		return false;

	Bombinomicon_Poof(pos);
	SDKCall_SetLocalOrigin(entity, spot);
	f_BombiGoal[entity] = spot;
	f_BombiNextGoal[entity] = GetGameTime() + 1.0;
	Bombinomicon_Poof(spot);
	return true;
}

//Away from players, below half health also near Merasmus
static bool Bombinomicon_FindSpot(Bombinomicon npc, float result[3])
{
	int entity = npc.index;
	int areas = TheNavAreas.Length;
	if(!areas)
		return false;

	float merasmusPos[3];
	int merasmus = EntRefToEntIndex(i_BombiMerasmus[entity]);
	bool guard = IsValidEntity(merasmus) && !b_NpcHasDied[merasmus] && GetEntProp(entity, Prop_Data, "m_iHealth") < ReturnEntityMaxHealth(entity) / 2;
	if(guard)
		GetAbsOrigin(merasmus, merasmusPos);

	float best = -FAR_FUTURE;
	for(int i; i < 200; i++)
	{
		CNavArea area = PickRandomArea();
		if(area.GetAttributes() & NAV_MESH_AVOID)
			continue;

		float pos[3];
		area.GetCenter(pos);
		float x = pos[0] - f_BombiCenter[entity][0];
		float y = pos[1] - f_BombiCenter[entity][1];
		if(x * x + y * y > f_BombiRadius[entity] * f_BombiRadius[entity] || pos[2] > f_BombiTop[entity])
			continue;

		pos[2] += BOMBI_HEIGHT;
		float mins[3], maxs[3];
		mins[0] = mins[1] = mins[2] = -BOMBI_SIZE;
		maxs[0] = maxs[1] = maxs[2] = BOMBI_SIZE;
		if(IsSpaceOccupiedWorldOnly(pos, mins, maxs, entity))
			continue;

		//Anything far enough is as good as another
		int closest;
		float score = fmin(Bombinomicon_ClosestPlayer(pos, closest), guard ? 400.0 : BOMBI_SAFE_DISTANCE) + GetRandomFloat(0.0, 10.0);
		if(guard && GetVectorDistance(pos, merasmusPos) > BOMBI_MERASMUS_RANGE)
			score -= 10000.0;

		if(score > best)
		{
			best = score;
			result = pos;
		}
	}

	return best != -FAR_FUTURE;
}

static void Bombinomicon_ThrowSmall(Bombinomicon npc, const float pos[3], int target)
{
	float start[3], aim[3], velocity[3];
	start = pos;
	start[2] += 20.0;
	WorldSpaceCenter(target, aim);
	GetEntPropVector(target, Prop_Data, "m_vecAbsVelocity", velocity);

	float time = fmax(GetVectorDistance(start, aim) / BOMBI_SMALL_SPEED, 0.1);
	aim[0] += velocity[0] * time;
	aim[1] += velocity[1] * time;

	//Damage this high makes the pipe skip its own explosion
	int bomb = npc.FireGrenade(aim, BOMBI_SMALL_SPEED, 9999999.0, BOMBI_BOMB_MODEL);
	if(bomb == -1)
		return;

	float throwing[3];
	for(int a; a < 3; a++)
		throwing[a] = (aim[a] - start[a]) / time;

	throwing[2] += 400.0 * time;	//Half of gravity
	TeleportEntity(bomb, start, NULL_VECTOR, throwing);
	EmitSoundToAll(BOMBI_THROW_SOUND, npc.index);

	DataPack pack;
	CreateDataTimer(0.05, Bombinomicon_Timer_Small, pack, TIMER_REPEAT|TIMER_FLAG_NO_MAPCHANGE);
	pack.WriteCell(EntIndexToEntRef(npc.index));
	pack.WriteCell(EntIndexToEntRef(bomb));
	pack.WriteFloat(GetGameTime() + BOMBI_SMALL_FUSE);
	pack.WriteFloatArray(start, 3);
}

//The pipe can remove itself on contact, so its last position is tracked
static Action Bombinomicon_Timer_Small(Handle timer, DataPack pack)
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
			if(!Monoculus_ValidPlayer(client))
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

	Bombinomicon_Blast(entity, pos, BOMBI_SMALL_SPLASH * f_BombiScaling[entity], BOMBI_SMALL_RADIUS, 0.0, direct, BOMBI_SMALL_DAMAGE * f_BombiScaling[entity]);
	return Plugin_Stop;
}

//Hurts everyone on the other side within reach, a direct hit can deal its own damage
static void Bombinomicon_Blast(int entity, float pos[3], float damage, float radius, float falloff, int direct = 0, float directDamage = 0.0, int type = Bombi_Missile_Normal)
{
	ParticleEffectAt(pos, "merasmus_dazed_explosion", 1.0);
	EmitSoundToAll(BOMBI_EXPLODE_SOUND, SOUND_FROM_WORLD, .origin = pos);

	float from[3];
	from = pos;
	from[2] += 20.0;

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

		if(i_IsABuilding[victim] || !IsValidEnemy(entity, victim))
			continue;

		float vecHit[3], feet[3];
		WorldSpaceCenter(victim, vecHit);
		GetAbsOrigin(victim, feet);
		float distance = fmin(GetVectorDistance(pos, vecHit), GetVectorDistance(pos, feet));
		if(victim != direct && (distance > radius || Monoculus_Blocked(from, vecHit)))
			continue;

		float deal = victim == direct ? directDamage : damage * (1.0 - falloff * distance / radius);
		SDKHooks_TakeDamage(victim, entity, entity, deal, type == Bombi_Missile_True ? DMG_TRUEDAMAGE : DMG_BLAST, -1, _, vecHit);

		switch(type)
		{
			case Bombi_Missile_Fire:
				NPC_Ignite(victim, entity, 5.0, -1, deal * 0.02);

			case Bombi_Missile_Chaos:
				Elemental_AddChaosDamage(victim, entity, RoundToNearest(deal * 0.25), _, true);

			case Bombi_Missile_Void:
				Elemental_AddVoidDamage(victim, entity, RoundToNearest(deal * 0.25), true, true);
		}

		//A missile knocks Merasmus' bomb off
		if(victim <= MaxClients && b_BombiBarrage[entity])
			Merasmus_DropHeadBomb(victim);
	}
}

static void Bombinomicon_Ring(const float pos[3], float radius, const int color[3])
{
	float vec[3];
	vec = pos;
	spawnRing_Vectors(vec, radius * 2.0, 0.0, 0.0, 8.0, "materials/sprites/laserbeam.vmt", color[0], color[1], color[2], 220, 1, 0.15, 6.0, 0.0, 1);
}

//A prop flying from start to end, exploding when it gets there
static void Bombinomicon_Launch(int entity, const float start[3], const float end[3], float flight, float warning, float arc, int type, bool missile)
{
	int prop = CreateEntityByName("prop_dynamic_override");
	if(!IsValidEntity(prop))
		return;

	DispatchKeyValue(prop, "model", missile ? BOMBI_MISSILE_MODEL : BOMBI_BOMB_MODEL);
	DispatchKeyValue(prop, "solid", "0");
	DispatchSpawn(prop);
	if(missile)
	{
		SetEntPropFloat(prop, Prop_Send, "m_flModelScale", 3.0);
		SetEntityRenderMode(prop, RENDER_TRANSCOLOR);
		SetEntityRenderColor(prop, g_BombiColors[type][0], g_BombiColors[type][1], g_BombiColors[type][2], 255);
	}

	f_BombiNextRing[prop] = 0.0;

	float angles[3];
	MakeVectorFromPoints(start, end, angles);
	GetVectorAngles(angles, angles);
	float from[3];
	from = start;
	if(missile)
	{
		//Starts with its nose in the portal, the model points along x
		float maxs[3];
		GetEntPropVector(prop, Prop_Send, "m_vecMaxs", maxs);
		from[2] += maxs[0] * 3.0;
	}
	TeleportEntity(prop, from, angles, NULL_VECTOR);

	//Moved every frame, timers are too coarse for a smooth flight
	DataPack pack = new DataPack();
	pack.WriteCell(EntIndexToEntRef(entity));
	pack.WriteCell(EntIndexToEntRef(prop));
	pack.WriteFloatArray(from, 3);
	pack.WriteFloatArray(end, 3);
	pack.WriteFloat(GetGameTime());
	pack.WriteFloat(flight);
	pack.WriteFloat(warning);
	pack.WriteFloat(arc);
	pack.WriteCell(type);
	pack.WriteCell(missile);
	RequestFrame(Bombinomicon_Frame_Flight, pack);
}

static void Bombinomicon_Frame_Flight(DataPack pack)
{
	pack.Reset();
	int entity = EntRefToEntIndex(pack.ReadCell());
	int prop = EntRefToEntIndex(pack.ReadCell());
	float start[3], end[3];
	pack.ReadFloatArray(start, 3);
	pack.ReadFloatArray(end, 3);
	float began = pack.ReadFloat();
	float flight = pack.ReadFloat();
	float warning = pack.ReadFloat();
	float arc = pack.ReadFloat();
	int type = pack.ReadCell();
	bool missile = pack.ReadCell();

	if(!IsValidEntity(prop))
	{
		delete pack;
		return;
	}

	if(!IsValidEntity(entity) || b_NpcHasDied[entity])
	{
		RemoveEntity(prop);
		delete pack;
		return;
	}

	float elapsed = GetGameTime() - began;
	float ratio = elapsed / flight;
	if(ratio < 1.0)
	{
		float pos[3];
		for(int a; a < 3; a++)
			pos[a] = start[a] + (end[a] - start[a]) * ratio;

		pos[2] += arc * 4.0 * ratio * (1.0 - ratio);
		TeleportEntity(prop, pos, NULL_VECTOR, NULL_VECTOR);

		//The ring is redrawn at the old timer's pace, not every frame
		if(flight - elapsed <= warning && f_BombiNextRing[prop] <= GetGameTime())
		{
			f_BombiNextRing[prop] = GetGameTime() + 0.1;
			Bombinomicon_Ring(end, missile ? BOMBI_MISSILE_RADIUS : BOMBI_LOB_RADIUS, g_BombiColors[type]);
		}

		RequestFrame(Bombinomicon_Frame_Flight, pack);
		return;
	}

	delete pack;
	RemoveEntity(prop);
	if(missile)
		Bombinomicon_Blast(entity, end, BOMBI_MISSILE_DAMAGE * f_BombiScaling[entity] * g_BombiBlast[type], BOMBI_MISSILE_RADIUS, BOMBI_LOB_FALLOFF, _, _, type);
	else
		Bombinomicon_Blast(entity, end, BOMBI_LOB_DAMAGE * f_BombiScaling[entity], BOMBI_LOB_RADIUS, BOMBI_LOB_FALLOFF);
}

//The lowest arc that goes over everything in the way, else the usual one
static float Bombinomicon_ClearArc(int entity, const float start[3], const float end[3])
{
	static const float arcs[] = {BOMBI_LOB_ARC, 500.0, 700.0, 950.0, 1300.0, 1700.0, 2200.0};
	float mins[3] = {-12.0, -12.0, -12.0};
	float maxs[3] = {12.0, 12.0, 12.0};

	for(int i; i < sizeof(arcs); i++)
	{
		bool blocked;
		float last[3];
		last = start;
		for(int step = 1; step <= 16 && !blocked; step++)
		{
			float ratio = step / 16.0;
			float next[3];
			for(int a; a < 3; a++)
				next[a] = start[a] + (end[a] - start[a]) * ratio;

			next[2] += arcs[i] * 4.0 * ratio * (1.0 - ratio);
			//Keeps the box off the floor it lands on
			if(step == 16)
				next[2] += 20.0;

			Handle trace = TR_TraceHullFilterEx(last, next, mins, maxs, MASK_SOLID, Monoculus_TraceSolid, entity);
			blocked = TR_DidHit(trace);
			delete trace;
			last = next;
		}

		if(!blocked)
			return arcs[i];
	}

	return BOMBI_LOB_ARC;
}

//Half the players rounded up, each bomb at a different one
static void Bombinomicon_Lob(Bombinomicon npc, const float pos[3])
{
	int players[MAXPLAYERS];
	int count = Bombinomicon_Players(players);
	int amount = (count + 1) / 2;

	while(amount-- > 0 && count > 0)
	{
		int choose = GetRandomInt(0, count - 1);
		int client = players[choose];
		players[choose] = players[--count];

		float spot[3], velocity[3];
		GetClientAbsOrigin(client, spot);
		GetEntPropVector(client, Prop_Data, "m_vecAbsVelocity", velocity);

		float predicted[3];
		predicted = spot;
		predicted[0] += velocity[0] * BOMBI_LOB_TIME * 0.5;
		predicted[1] += velocity[1] * BOMBI_LOB_TIME * 0.5;
		predicted[2] += 40.0;
		spot[2] += 40.0;
		if(Monoculus_Blocked(spot, predicted))
			predicted = spot;

		float ground[3];
		Monoculus_FindGround(predicted, ground);
		Bombinomicon_Launch(npc.index, pos, ground, BOMBI_LOB_TIME, BOMBI_LOB_WARNING, Bombinomicon_ClearArc(npc.index, pos, ground), Bombi_Missile_Normal, false);
	}

	EmitSoundToAll(BOMBI_THROW_SOUND, npc.index);
}

static void Bombinomicon_StartBarrage(Bombinomicon npc)
{
	int entity = npc.index;
	b_BombiUsedBarrage[entity] = true;
	b_BombiBarrage[entity] = true;
	i_BombiVolleys[entity] = BOMBI_VOLLEYS;
	f_BombiNextVolley[entity] = GetGameTime() + BOMBI_BARRAGE_WINDUP;

	float pos[3];
	GetAbsOrigin(entity, pos);
	Bombinomicon_Poof(pos);

	pos = f_BombiCenter[entity];
	pos[2] = f_BombiTop[entity] - BOMBI_SIZE - 10.0;
	SDKCall_SetLocalOrigin(entity, pos);
	Bombinomicon_Poof(pos);

	int merasmus = EntRefToEntIndex(i_BombiMerasmus[entity]);
	if(IsValidEntity(merasmus) && !b_NpcHasDied[merasmus])
		Merasmus_BarrageLine();
}

static void Bombinomicon_BarrageThink(Bombinomicon npc)
{
	int entity = npc.index;
	float gameTime = GetGameTime();

	if(i_BombiVolleys[entity])
	{
		if(f_BombiNextVolley[entity] > gameTime)
			return;

		Bombinomicon_Volley(npc);
		f_BombiNextVolley[entity] = gameTime + BOMBI_VOLLEY_GAP;
		if(!--i_BombiVolleys[entity])
			f_BombiBarrageEnd[entity] = gameTime + BOMBI_MISSILE_TIME + 0.5;

		return;
	}

	if(f_BombiBarrageEnd[entity] > gameTime)
		return;

	b_BombiBarrage[entity] = false;
	float spot[3];
	if(Bombinomicon_FindSpot(npc, spot))
	{
		SDKCall_SetLocalOrigin(entity, spot);
		f_BombiGoal[entity] = spot;
		Bombinomicon_Poof(spot);
	}

	f_BombiCharge[entity] = 0.0;
	f_BombiLastTeleport[entity] = gameTime;
	f_BombiNextSmall[entity] = gameTime + 2.0;
	f_BombiNextLob[entity] = gameTime + 3.0;
}

static int Bombinomicon_PickType(int client)
{
	int types[Bombi_Missile_Max], count;
	for(int i; i < Bombi_Missile_Max; i++)
	{
		if(i == Bombi_Missile_Fire && HasSpecificBuff(client, "Hardened Aura"))
			continue;

		if(i == Bombi_Missile_Chaos && BarracksChaos_Immune(client))
			continue;

		if(i == Bombi_Missile_Void && Elemental_VoidFaction(client))
			continue;

		types[count++] = i;
	}

	return types[GetRandomInt(0, count - 1)];
}

//Where a missile lands, trying to keep its blast clear of the others
static void Bombinomicon_PickSpot(int client, bool aimed, bool exact, float placed[12][3], int total, float result[3])
{
	float origin[3];
	GetClientAbsOrigin(client, origin);
	result = origin;

	float best = -1.0;
	for(int i; i < 40; i++)
	{
		float distance = 0.0;
		if(!aimed)
			distance = BOMBI_MISSILE_RADIUS * 2.0 + GetRandomFloat(0.0, 100.0) + i * 15.0;
		else if(i || !exact)
			distance = GetRandomFloat(0.0, BOMBI_MISSILE_SPREAD) + i * 20.0;

		float angle = GetRandomFloat(0.0, 6.28318);
		float spot[3];
		spot = origin;
		spot[0] += Cosine(angle) * distance;
		spot[1] += Sine(angle) * distance;
		spot[2] += 40.0;

		//Not outside the arena
		if(distance > 0.0 && !Monoculus_AboveNav(spot))
			continue;

		float gap = FAR_FUTURE;
		for(int a; a < total; a++)
		{
			float x = spot[0] - placed[a][0];
			float y = spot[1] - placed[a][1];
			gap = fmin(gap, SquareRoot(x * x + y * y));
		}

		if(gap > best)
		{
			best = gap;
			result = spot;
			result[2] -= 40.0;
		}

		if(gap >= BOMBI_MISSILE_RADIUS * 2.0)
			break;
	}
}

//One missile per player, at least 6 and at most 12, the weakest first
static void Bombinomicon_Volley(Bombinomicon npc)
{
	int entity = npc.index;
	int players[MAXPLAYERS];
	int count = Bombinomicon_Players(players);
	if(!count)
		return;

	//Lowest health first
	for(int i = 1; i < count; i++)
	{
		int client = players[i];
		int a = i - 1;
		while(a >= 0 && GetClientHealth(players[a]) > GetClientHealth(client))
		{
			players[a + 1] = players[a];
			a--;
		}
		players[a + 1] = client;
	}

	int amount = count;
	if(amount < 6)
		amount = 6;
	else if(amount > 12)
		amount = 12;

	float placed[12][3];
	for(int i; i < amount; i++)
	{
		int client = i < count ? players[i] : players[GetRandomInt(0, count - 1)];

		//With few players, each gets one right on them and the rest land around
		float spot[3];
		Bombinomicon_PickSpot(client, i < count, count < 6, placed, i, spot);
		placed[i] = spot;
		spot[2] += 40.0;

		float ground[3];
		Monoculus_FindGround(spot, ground);

		//Just under the skybox, or any roof in the way
		float portal[3], from[3];
		portal = ground;
		portal[2] += 8000.0;
		from = ground;
		from[2] += 20.0;
		Handle trace = TR_TraceRayFilterEx(from, portal, MASK_SOLID_BRUSHONLY, RayType_EndPoint, TraceRayHitWorldOnly, entity);
		if(TR_DidHit(trace))
		{
			TR_GetEndPosition(portal, trace);
			portal[2] -= 20.0;
		}
		delete trace;

		ParticleEffectAt(portal, "eyeboss_tp_vortex", 1.5);
		Bombinomicon_Launch(entity, portal, ground, BOMBI_MISSILE_TIME, BOMBI_MISSILE_WARNING, 0.0, Bombinomicon_PickType(client), true);
	}

	EmitSoundToAll(BOMBI_PORTAL_SOUND);
}

static Action Bombinomicon_OnTakeDamage(int victim, int &attacker, int &inflictor, float &damage, int &damagetype, int &weapon, float damageForce[3], float damagePosition[3], int damagecustom)
{
	if(attacker <= 0)
		return Plugin_Continue;

	if(b_BombiBarrage[victim])
		damage *= BOMBI_BARRAGE_RESIST;
	else if(b_BombiEnraged[victim])
		damage *= BOMBI_ENRAGE_RESIST;

	//The barrage can't be skipped by bursting it down
	if(!b_BombiUsedBarrage[victim])
	{
		int health = GetEntProp(victim, Prop_Data, "m_iHealth");
		int threshold = RoundToNearest(ReturnEntityMaxHealth(victim) * BOMBI_BARRAGE_HEALTH);
		if(float(health) - damage < float(threshold))
			damage = fmax(float(health - threshold), 0.0);
	}

	if(attacker <= MaxClients && !GetRandomInt(0, 9))
		Bombinomicon_Line(victim, BOMBI_HURT_SOUND);

	return Plugin_Changed;
}

static void Bombinomicon_NPCDeath(int entity)
{
	Bombinomicon npc = view_as<Bombinomicon>(entity);

	float pos[3];
	GetAbsOrigin(entity, pos);
	Bombinomicon_Poof(pos);

	if(IsValidEntity(npc.m_iTeamGlow))
		RemoveEntity(npc.m_iTeamGlow);

	if(b_BombiFake[entity])
		return;

	EmitSoundToAll(BOMBI_END_SOUND);
	RaidModeTime += MERASMUS_DUO_KILL_TIME;

	if(EntRefToEntIndex(RaidBossActive) == entity)
		RaidBossActive = INVALID_ENT_REFERENCE;
}
