#pragma semicolon 1
#pragma newdecls required

//Eye Trapper, leaves eyeball bombs near players and buildings, and sets them off all at once

#define TRAPPER_MELEE_DAMAGE	40.0
#define TRAPPER_BOMB_DAMAGE		600.0
#define TRAPPER_BOMB_RADIUS		220.0
#define TRAPPER_BUILDING_MULTI	6.0
#define TRAPPER_MAX_BOMBS		4
#define TRAPPER_BOMB_SPACING	200.0
#define TRAPPER_ARM_TIME		1.5			//A bomb this new can't be set off yet
#define TRAPPER_RELOAD_TIME		1.5			//After setting one off
#define TRAPPER_RELOAD_EXTRA	1.0			//More for each further one
#define TRAPPER_GIVE_UP			2.0			//Mining buildings, sets them off if the next isn't down by then
#define TRAPPER_ON_BOMB			80.0		//Counts as standing on one
#define TRAPPER_LAUNCH_SPEED	450.0		//Thrown by his own bomb, mostly upwards
#define TRAPPER_FLEE_RANGE		500.0		//Runs when a player gets this close
#define TRAPPER_HOLD_RANGE		700.0		//Stops running, and comes no closer
#define TRAPPER_PLACE_GAP		1.0			//Least time between two bombs
#define TRAPPER_BUILDING_SPACING	50.0	//Bombs can sit much closer around buildings
#define TRAPPER_REACH			130.0		//How close he walks to a spot by a building
#define TRAPPER_HAT				"models/player/items/all_class/haunted_eyeball_hat_demo.mdl"
#define TRAPPER_WEAPON			"models/weapons/c_models/c_stickybomb_launcher/c_stickybomb_launcher.mdl"
#define TRAPPER_BOMB_MODEL		"models/props_halloween/eyeball_projectile.mdl"
#define TRAPPER_PLACE_SOUND		"weapons/stickybomblauncher_shoot.wav"
#define TRAPPER_DET_SOUND		"weapons/stickybomblauncher_det.wav"
#define TRAPPER_BOOM_SOUND		"weapons/explode1.wav"
#define TRAPPER_BOOM_PARTICLE	"ExplosionCore_MidAir"

static int i_TrapperBombs[MAXENTITIES][TRAPPER_MAX_BOMBS];
static float f_TrapperBombAt[MAXENTITIES][TRAPPER_MAX_BOMBS];
static float f_TrapperSpot[MAXENTITIES][3];
static float f_TrapperSpotUntil[MAXENTITIES];
static float f_TrapperRest[MAXENTITIES];
static bool b_TrapperTriggered[MAXENTITIES];
static bool b_TrapperFleeing[MAXENTITIES];
static float f_TrapperPlaced[MAXENTITIES];	//When the last one went down
static bool b_TrapperMining[MAXENTITIES];	//The last one went down by a building
static int i_TrapperBlown[MAXENTITIES];
static int i_TrapperReloads[MAXENTITIES];
static float f_TrapperReloadAt[MAXENTITIES];

void EyeTrapper_OnMapStart_NPC()
{
	Wizard_Precache();
	PrecacheModel("models/player/demo.mdl");
	PrecacheModel("models/player/items/demo/demo_zombie.mdl");
	PrecacheModel(TRAPPER_HAT);
	PrecacheModel(TRAPPER_WEAPON);
	PrecacheModel(TRAPPER_BOMB_MODEL);
	PrecacheSound(TRAPPER_PLACE_SOUND);
	PrecacheSound(TRAPPER_DET_SOUND);
	PrecacheSound(TRAPPER_BOOM_SOUND);
	PrecacheParticleSystem(TRAPPER_BOOM_PARTICLE);

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Visual Trapper");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_eye_trapper");
	strcopy(data.Icon, sizeof(data.Icon), "visual_trapper");
	data.IconCustom = true;
	data.Flags = 0;
	data.Category = Type_Common;
	data.Func = EyeTrapperSummon;
	NPC_Add(data);
}

static any EyeTrapperSummon(int client, float vecPos[3], float vecAng[3], int team)
{
	CClotBody npc = CClotBody(vecPos, vecAng, "models/player/demo.mdl", "1.0", "9000", team);
	int entity = npc.index;
	Wizard_Setup(npc, "demoman", "models/player/items/demo/demo_zombie.mdl", 270.0);
	func_NPCThink[entity] = view_as<Function>(EyeTrapper_ClotThink);
	func_NPCOnTakeDamage[entity] = view_as<Function>(EyeTrapper_OnTakeDamage);
	func_NPCDeath[entity] = view_as<Function>(EyeTrapper_NPCDeath);

	int activity = npc.LookupActivity("ACT_MP_RUN_SECONDARY");
	if(activity > 0)
		npc.StartActivity(activity);

	npc.m_iWearable2 = npc.EquipItem("head", TRAPPER_HAT);
	npc.m_iWearable3 = npc.EquipItem("head", TRAPPER_WEAPON);

	for(int i; i < TRAPPER_MAX_BOMBS; i++)
	{
		i_TrapperBombs[entity][i] = INVALID_ENT_REFERENCE;
	}
	f_TrapperSpotUntil[entity] = 0.0;
	f_TrapperRest[entity] = GetGameTime(entity) + 1.0;
	b_TrapperTriggered[entity] = false;
	b_TrapperFleeing[entity] = false;
	f_TrapperPlaced[entity] = 0.0;
	b_TrapperMining[entity] = false;
	i_TrapperBlown[entity] = 0;
	i_TrapperReloads[entity] = 0;
	return npc;
}

static void EyeTrapper_ClotThink(int iNPC)
{
	CClotBody npc = view_as<CClotBody>(iNPC);
	if(!Wizard_Think(npc))
		return;

	float gameTime = GetGameTime(iNPC);
	//One more loop for each further bomb that went off
	if(i_TrapperReloads[iNPC] && f_TrapperReloadAt[iNPC] <= gameTime)
	{
		i_TrapperReloads[iNPC]--;
		f_TrapperReloadAt[iNPC] = gameTime + TRAPPER_RELOAD_EXTRA;
		npc.AddGesture("ACT_MP_RELOAD_STAND_SECONDARY_LOOP");
	}

	if(EyeTrapper_Count(iNPC) >= TRAPPER_MAX_BOMBS)
		b_TrapperTriggered[iNPC] = true;

	if(b_TrapperTriggered[iNPC])
		EyeTrapper_Detonate(iNPC);

	float self[3];
	GetEntPropVector(iNPC, Prop_Data, "m_vecAbsOrigin", self);

	int player;
	float nearest;
	for(int client = 1; client <= MaxClients; client++)
	{
		if(!IsValidEnemy(iNPC, client))
			continue;

		float pos[3];
		GetClientAbsOrigin(client, pos);
		float distance = GetVectorDistance(self, pos);
		if(!player || distance < nearest)
		{
			player = client;
			nearest = distance;
		}
	}

	if(player && nearest < TRAPPER_FLEE_RANGE)
		b_TrapperFleeing[iNPC] = true;
	else if(!player || nearest > TRAPPER_HOLD_RANGE)
		b_TrapperFleeing[iNPC] = false;

	bool canPlace = !b_TrapperTriggered[iNPC] && f_TrapperRest[iNPC] <= gameTime;

	if(b_TrapperFleeing[iNPC])
	{
		Wizard_Melee(npc, player, TRAPPER_MELEE_DAMAGE, 1.0);

		//Leaves them in the path of whoever follows
		if(canPlace && gameTime - f_TrapperPlaced[iNPC] >= TRAPPER_PLACE_GAP && !EyeTrapper_NearBomb(self, TRAPPER_BOMB_SPACING))
		{
			b_TrapperMining[iNPC] = false;
			EyeTrapper_Place(npc, self);
		}

		float backoff[3];
		BackoffFromOwnPositionAndAwayFromEnemy(npc, player, _, backoff);
		if(Wizard_GroundAt(npc, backoff))
		{
			npc.SetGoalVector(backoff, true);
			npc.StartPathing();
		}
		else
		{
			npc.StopPathing();
		}
		return;
	}

	if(!canPlace)
	{
		EyeTrapper_Stand(npc, player);
		return;
	}

	//Too long finding room for the next
	if(b_TrapperMining[iNPC] && EyeTrapper_Count(iNPC) && gameTime - f_TrapperPlaced[iNPC] >= TRAPPER_GIVE_UP)
	{
		b_TrapperTriggered[iNPC] = true;
		return;
	}

	bool buildings;
	if(f_TrapperSpotUntil[iNPC] < gameTime)
	{
		if(EyeTrapper_PickSpot(iNPC, f_TrapperSpot[iNPC], buildings))
		{
			//Gives up on a spot it can't get to
			f_TrapperSpotUntil[iNPC] = gameTime + 8.0;
		}
		//No room left around the buildings, so what is there goes off together
		else if(buildings && EyeTrapper_Count(iNPC) && EyeTrapper_Armed(iNPC))
		{
			b_TrapperTriggered[iNPC] = true;
		}
	}

	if(f_TrapperSpotUntil[iNPC] >= gameTime)
	{
		if(GetVectorDistance(self, f_TrapperSpot[iNPC]) > TRAPPER_REACH)
		{
			npc.SetGoalVector(f_TrapperSpot[iNPC]);
			npc.StartPathing();
		}
		else if(gameTime - f_TrapperPlaced[iNPC] >= TRAPPER_PLACE_GAP)
		{
			b_TrapperMining[iNPC] = true;
			EyeTrapper_Place(npc, f_TrapperSpot[iNPC]);
			f_TrapperSpotUntil[iNPC] = 0.0;
		}
		else
		{
			EyeTrapper_Stand(npc, player);
		}
		return;
	}

	//No buildings to mine, waits at range for someone to give chase
	if(player && nearest > TRAPPER_HOLD_RANGE)
	{
		Wizard_Chase(npc, player);
	}
	else
	{
		EyeTrapper_Stand(npc, player);
	}
}

//Waits where it is, but not on top of one of its bombs
static void EyeTrapper_Stand(CClotBody npc, int player)
{
	int entity = npc.index;
	float self[3], pos[3];
	GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", self);

	for(int i; i < TRAPPER_MAX_BOMBS; i++)
	{
		int bomb = EntRefToEntIndex(i_TrapperBombs[entity][i]);
		if(!IsValidEntity(bomb))
			continue;

		GetEntPropVector(bomb, Prop_Data, "m_vecAbsOrigin", pos);
		if(GetVectorDistance(self, pos) >= TRAPPER_ON_BOMB)
			continue;

		//Steps straight off it, or any way if it's right underneath
		float away[3];
		MakeVectorFromPoints(pos, self, away);
		away[2] = 0.0;
		if(GetVectorLength(away) < 5.0)
		{
			float angle = GetRandomFloat(0.0, 6.28318);
			away[0] = Cosine(angle);
			away[1] = Sine(angle);
		}
		NormalizeVector(away, away);
		ScaleVector(away, TRAPPER_ON_BOMB * 2.0);
		AddVectors(self, away, away);
		if(!Wizard_GroundAt(npc, away))
			break;

		npc.SetGoalVector(away, true);
		npc.StartPathing();
		return;
	}

	npc.StopPathing();
	if(player)
	{
		float vecTarget[3];
		WorldSpaceCenter(player, vecTarget);
		npc.FaceTowards(vecTarget, 2000.0);
	}
}

//The free spot closest to it around any building, "buildings" is set if there are any at all
static bool EyeTrapper_PickSpot(int entity, float spot[3], bool &buildings)
{
	float self[3];
	GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", self);

	bool found;
	float best;
	for(int i; i < i_MaxcountBuilding; i++)
	{
		int building = EntRefToEntIndexFast(i_ObjectsBuilding[i]);
		if(!IsValidEntity(building) || !IsValidEnemy(entity, building))
			continue;

		buildings = true;

		float origin[3];
		GetEntPropVector(building, Prop_Data, "m_vecAbsOrigin", origin);
		for(int attempt; attempt < 20; attempt++)
		{
			float point[3];
			point = origin;
			float angle = GetRandomFloat(0.0, 6.28318);
			float distance = GetRandomFloat(30.0, 110.0);
			point[0] += Cosine(angle) * distance;
			point[1] += Sine(angle) * distance;
			point[2] += 30.0;

			CNavArea area = TheNavMesh.GetNavArea(point, 150.0);
			if(area == NULL_AREA || area.IsBlocked(GetTeam(entity)))
				continue;

			point[2] -= 30.0;
			if(EyeTrapper_NearBomb(point, TRAPPER_BUILDING_SPACING))
				continue;

			float away = GetVectorDistance(self, point);
			if(!found || away < best)
			{
				found = true;
				best = away;
				spot = point;
			}
			break;
		}
	}
	return found;
}

//Whether every bomb it has out can be set off
static bool EyeTrapper_Armed(int entity)
{
	for(int i; i < TRAPPER_MAX_BOMBS; i++)
	{
		if(IsValidEntity(EntRefToEntIndex(i_TrapperBombs[entity][i])) && GetGameTime(entity) - f_TrapperBombAt[entity][i] < TRAPPER_ARM_TIME)
			return false;
	}
	return true;
}

//Any trapper's bombs, so they don't stack up
static bool EyeTrapper_NearBomb(const float spot[3], float spacing)
{
	for(int i; i < i_MaxcountNpcTotal; i++)
	{
		int other = EntRefToEntIndexFast(i_ObjectsNpcsTotal[i]);
		if(!IsValidEntity(other) || b_NpcHasDied[other] || func_NPCThink[other] != view_as<Function>(EyeTrapper_ClotThink))
			continue;

		for(int b; b < TRAPPER_MAX_BOMBS; b++)
		{
			int bomb = EntRefToEntIndex(i_TrapperBombs[other][b]);
			if(!IsValidEntity(bomb))
				continue;

			float pos[3];
			GetEntPropVector(bomb, Prop_Data, "m_vecAbsOrigin", pos);
			if(GetVectorDistance(pos, spot) < spacing)
				return true;
		}
	}
	return false;
}

static int EyeTrapper_Count(int entity)
{
	int count;
	for(int i; i < TRAPPER_MAX_BOMBS; i++)
	{
		if(IsValidEntity(EntRefToEntIndex(i_TrapperBombs[entity][i])))
			count++;
	}
	return count;
}

static void EyeTrapper_Place(CClotBody npc, const float spot[3])
{
	int entity = npc.index;
	for(int i; i < TRAPPER_MAX_BOMBS; i++)
	{
		if(IsValidEntity(EntRefToEntIndex(i_TrapperBombs[entity][i])))
			continue;

		int bomb = CreateEntityByName("prop_dynamic_override");
		if(!IsValidEntity(bomb))
			return;

		DispatchKeyValue(bomb, "model", TRAPPER_BOMB_MODEL);
		DispatchKeyValue(bomb, "solid", "0");
		DispatchSpawn(bomb);
		b_ThisEntityIgnored[bomb] = true;

		float pos[3];
		pos = spot;
		pos[2] += 10.0;
		TeleportEntity(bomb, pos, NULL_VECTOR, NULL_VECTOR);

		i_TrapperBombs[entity][i] = EntIndexToEntRef(bomb);
		f_TrapperBombAt[entity][i] = GetGameTime(entity);
		f_TrapperPlaced[entity] = GetGameTime(entity);
		npc.AddGesture("ACT_MP_ATTACK_STAND_SECONDARY");
		EmitSoundToAll(TRAPPER_PLACE_SOUND, bomb, _, NORMAL_ZOMBIE_SOUNDLEVEL);
		return;
	}
}

//Sets off every armed bomb, newer ones follow once armed
//Up and a little away from his target
static void EyeTrapper_Launch(int entity)
{
	float self[3], away[3];
	GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", self);

	CClotBody npc = view_as<CClotBody>(entity);
	if(IsValidEnemy(entity, npc.m_iTarget))
	{
		float vecTarget[3];
		WorldSpaceCenter(npc.m_iTarget, vecTarget);
		MakeVectorFromPoints(vecTarget, self, away);
		away[2] = 0.0;
		NormalizeVector(away, away);
		ScaleVector(away, 100.0);
	}

	AddVectors(self, away, away);
	away[2] += 150.0;
	PluginBot_Jump(entity, away, TRAPPER_LAUNCH_SPEED, true);
}

static void EyeTrapper_Detonate(int entity)
{
	int left;
	bool any, underfoot;
	float self[3];
	GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", self);
	for(int i; i < TRAPPER_MAX_BOMBS; i++)
	{
		int bomb = EntRefToEntIndex(i_TrapperBombs[entity][i]);
		if(!IsValidEntity(bomb))
			continue;

		if(GetGameTime(entity) - f_TrapperBombAt[entity][i] < TRAPPER_ARM_TIME)
		{
			left++;
			continue;
		}

		float pos[3];
		GetEntPropVector(bomb, Prop_Data, "m_vecAbsOrigin", pos);
		if(GetVectorDistance(self, pos) < TRAPPER_ON_BOMB)
			underfoot = true;

		pos[2] += 20.0;
		ParticleEffectAt(pos, TRAPPER_BOOM_PARTICLE, 1.0);
		EmitSoundToAll(TRAPPER_BOOM_SOUND, SOUND_FROM_WORLD, .origin = pos);
		Explode_Logic_Custom(TRAPPER_BOMB_DAMAGE, entity, entity, -1, pos, TRAPPER_BOMB_RADIUS, 1.0, _, true, 20, _, TRAPPER_BUILDING_MULTI);
		RemoveEntity(bomb);
		i_TrapperBombs[entity][i] = INVALID_ENT_REFERENCE;
		i_TrapperBlown[entity]++;
		any = true;
	}

	if(underfoot)
		EyeTrapper_Launch(entity);

	if(any)
		EmitSoundToAll(TRAPPER_DET_SOUND, entity, _, NORMAL_ZOMBIE_SOUNDLEVEL);

	if(!left)
	{
		b_TrapperTriggered[entity] = false;
		f_TrapperSpotUntil[entity] = 0.0;
		b_TrapperMining[entity] = false;

		//Reloads what was set off before placing again
		if(i_TrapperBlown[entity])
		{
			int extra = i_TrapperBlown[entity] - 1;
			i_TrapperBlown[entity] = 0;
			f_TrapperRest[entity] = GetGameTime(entity) + TRAPPER_RELOAD_TIME + float(extra) * TRAPPER_RELOAD_EXTRA;
			i_TrapperReloads[entity] = extra;
			f_TrapperReloadAt[entity] = GetGameTime(entity) + TRAPPER_RELOAD_TIME;
			view_as<CClotBody>(entity).AddGesture("ACT_MP_RELOAD_STAND_SECONDARY");
		}
	}
}

static Action EyeTrapper_OnTakeDamage(int victim, int &attacker, int &inflictor, float &damage, int &damagetype, int &weapon, float damageForce[3], float damagePosition[3], int damagecustom)
{
	CClotBody npc = view_as<CClotBody>(victim);
	if(attacker <= 0)
		return Plugin_Continue;

	if(EyeTrapper_Count(victim))
		b_TrapperTriggered[victim] = true;

	if(npc.m_flHeadshotCooldown < GetGameTime(victim))
	{
		npc.m_flHeadshotCooldown = GetGameTime(victim) + DEFAULT_HURTDELAY;
		npc.m_blPlayHurtAnimation = true;
	}
	return Plugin_Changed;
}

//Killing it takes the bombs away unexploded
static void EyeTrapper_NPCDeath(int entity)
{
	for(int i; i < TRAPPER_MAX_BOMBS; i++)
	{
		int bomb = EntRefToEntIndex(i_TrapperBombs[entity][i]);
		if(IsValidEntity(bomb))
			RemoveEntity(bomb);

		i_TrapperBombs[entity][i] = INVALID_ENT_REFERENCE;
	}

	CClotBody npc = view_as<CClotBody>(entity);
	if(IsValidEntity(npc.m_iWearable1))
		RemoveEntity(npc.m_iWearable1);

	if(IsValidEntity(npc.m_iWearable2))
		RemoveEntity(npc.m_iWearable2);

	if(IsValidEntity(npc.m_iWearable3))
		RemoveEntity(npc.m_iWearable3);
}
