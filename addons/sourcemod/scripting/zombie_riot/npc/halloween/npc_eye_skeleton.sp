#pragma semicolon 1
#pragma newdecls required

//Red cursed skeletons, and the giant eye skeleton that tramples the weakest player

#define CURSED_DAMAGE			30.0
#define CURSED_MELEE_RANGE		85.0
#define CURSED_MIN_RANGE		350.0	//Backs off when a player is closer
#define CURSED_SPEED			300.0
#define CURSE_RANGE				700.0
#define CURSE_RADIUS			150.0
#define CURSE_COOLDOWN			6.0		//Same as it lasts, the next takes hold as this one ends
#define CURSE_WARNING			1.0
#define CURSE_TIME				6.0
#define CURSE_LINGER			0.5		//Hex left after stepping out
#define CURSE_DAMAGE			15.0	//Every half second inside, curses don't add up
#define CURSE_VOID				3		//Void damage with each of those
#define CURSE_CAST_SOUND		"misc/halloween/spell_meteor_cast.wav"

#define COLOSSUS_TRAMPLE_DAMAGE		86.0
#define COLOSSUS_TRAMPLE_RADIUS		110.0
#define COLOSSUS_TRAMPLE_COOLDOWN	0.2		//Per player, 5 hits a second
#define COLOSSUS_SPEED				160.0
#define COLOSSUS_RETARGET			3.0
#define COLOSSUS_BEAM_DAMAGE		250.0
#define COLOSSUS_BEAM_SPEED			1100.0
#define COLOSSUS_BEAM_RADIUS		120.0
#define COLOSSUS_BEAM_RANGE			600.0
#define COLOSSUS_BEAM_WINDUP		0.5
#define COLOSSUS_BEAM_COOLDOWN		3.5
#define COLOSSUS_HAT				"models/player/items/all_class/haunted_eyeball_hat_sniper.mdl"

#define CURSED_HAT				"models/workshop/player/items/all_class/hwn2022_starlight_sorcerer/hwn2022_starlight_sorcerer_sniper.mdl"
static const char g_CursedWeapons[][] =
{
	"models/weapons/c_models/c_skullbat/c_skullbat.mdl",
	"models/weapons/c_models/c_bonesaw/c_bonesaw.mdl",
};

static bool b_CursedClosing[MAXENTITIES];
static float f_CurseNext[MAXENTITIES];
static float f_CurseStart[MAXENTITIES][2];	//When it takes hold, 0 when there is none
static float f_CurseDraw[MAXENTITIES][2];
static float f_CursePos[MAXENTITIES][2][3];	//Two, the next is marked while the last still burns
static int i_CurseSlot[MAXENTITIES];
static float f_CurseHurt[MAXPLAYERS + 1];
static float f_ColossusNextTrample[MAXENTITIES][MAXPLAYERS + 1];
static float f_ColossusNextTarget[MAXENTITIES];
static float f_ColossusBeamAt[MAXENTITIES];		//When the beam fires, 0 when idle
static float f_ColossusAim[MAXENTITIES][3];

void EyeSkeleton_OnMapStart_NPC()
{
	PrecacheModel(SKELETON_MODEL);
	PrecacheModel(COLOSSUS_HAT);
	PrecacheModel(CURSED_HAT);
	for(int i; i < sizeof(g_CursedWeapons); i++)
	{
		PrecacheModel(g_CursedWeapons[i]);
	}
	PrecacheSound(SKELETON_BREAK_SOUND);
	PrecacheSound(CURSE_CAST_SOUND);
	PrecacheModel("materials/sprites/laserbeam.vmt");
	Zero(f_CurseHurt);
	PrecacheSoundArray(g_DefaultLaserLaunchSound);

	NPCData cursed;
	strcopy(cursed.Name, sizeof(cursed.Name), "Cursed Cursing Skully");
	strcopy(cursed.Plugin, sizeof(cursed.Plugin), "npc_skeleton_cursed");
	strcopy(cursed.Icon, sizeof(cursed.Icon), "cursed_skully");
	cursed.IconCustom = true;
	cursed.Flags = 0;
	cursed.Category = Type_Common;
	cursed.Func = CursedSummon;
	NPC_Add(cursed);

	NPCData colossus;
	strcopy(colossus.Name, sizeof(colossus.Name), "Eyed Colossus");
	strcopy(colossus.Plugin, sizeof(colossus.Plugin), "npc_skeleton_colossus");
	strcopy(colossus.Icon, sizeof(colossus.Icon), "eyed_colossus");
	colossus.IconCustom = true;
	colossus.Flags = MVM_CLASS_FLAG_MINIBOSS;
	colossus.Category = Type_Common;
	colossus.Func = ColossusSummon;
	NPC_Add(colossus);
}

static void EyeSkeleton_Setup(CClotBody npc, float speed, const char[] run)
{
	int entity = npc.index;
	npc.m_iBleedType = BLEEDTYPE_SKELETON;
	ApplyStatusEffect(npc.index, npc.index, "Thick Blood", 999999.0);	//Immune to bleed
	npc.m_iStepNoiseType = STEPSOUND_NORMAL;
	npc.m_iNpcStepVariation = STEPTYPE_NORMAL;
	npc.m_bDissapearOnDeath = true;
	npc.m_flAttackHappenswillhappen = false;
	npc.m_flNextMeleeAttack = 0.0;
	SetEntProp(entity, Prop_Send, "m_nSkin", 0);	//RED, the magic ones

	func_NPCDeath[entity] = view_as<Function>(EyeSkeleton_NPCDeath);
	func_NPCOnTakeDamage[entity] = INVALID_FUNCTION;

	int activity = npc.LookupActivity(run);
	if(activity > 0)
		npc.StartActivity(activity);

	npc.m_flSpeed = speed;
	npc.m_flGetClosestTargetTime = 0.0;
	npc.StartPathing();
}

static any CursedSummon(int client, float vecPos[3], float vecAng[3], int team)
{
	CClotBody npc = CClotBody(vecPos, vecAng, SKELETON_MODEL, "1.0", "2000", team, false);
	i_NpcWeight[npc.index] = 1;
	npc.m_flRangedArmor = 0.85;
	EyeSkeleton_Setup(npc, CURSED_SPEED, "ACT_MP_RUN_MELEE");
	func_NPCThink[npc.index] = view_as<Function>(Cursed_ClotThink);
	npc.m_iWearable1 = npc.EquipItem("head", CURSED_HAT);
	npc.m_iWearable2 = npc.EquipItem("head", g_CursedWeapons[GetRandomInt(0, sizeof(g_CursedWeapons) - 1)]);
	f_CurseNext[npc.index] = 0.0;
	f_CurseStart[npc.index][0] = 0.0;
	f_CurseStart[npc.index][1] = 0.0;
	b_CursedClosing[npc.index] = false;
	return npc;
}

static any ColossusSummon(int client, float vecPos[3], float vecAng[3], int team)
{
	CClotBody npc = CClotBody(vecPos, vecAng, SKELETON_MODEL, "2.2", "200000", team, false, true);
	int entity = npc.index;
	i_NpcWeight[entity] = 5;
	npc.m_flRangedArmor = 0.55;
	EyeSkeleton_Setup(npc, COLOSSUS_SPEED, "ACT_MP_RUN_MELEE");
	func_NPCThink[entity] = view_as<Function>(Colossus_ClotThink);
	npc.m_iWearable1 = npc.EquipItem("head", COLOSSUS_HAT);
	b_IgnorePlayerCollisionNPC[entity] = true;

	for(int i; i <= MaxClients; i++)
	{
		f_ColossusNextTrample[entity][i] = 0.0;
	}
	f_ColossusNextTarget[entity] = 0.0;
	f_ColossusBeamAt[entity] = 0.0;
	npc.m_flNextRangedAttack = GetGameTime(entity) + 3.0;
	return npc;
}

static void Cursed_ClotThink(int iNPC)
{
	CClotBody npc = view_as<CClotBody>(iNPC);
	if(!Wizard_Think(npc))
		return;

	Cursed_Curse(npc);

	int target = npc.m_iTarget;
	if(!IsValidEnemy(iNPC, target))
	{
		npc.StopPathing();
		npc.m_flGetClosestTargetTime = 0.0;
		return;
	}

	float vecTarget[3], vecSelf[3];
	WorldSpaceCenter(target, vecTarget);
	WorldSpaceCenter(iNPC, vecSelf);
	float distance = GetVectorDistance(vecTarget, vecSelf);

	//Stays within casting range, but out of reach
	if(distance > CURSE_RANGE || Can_I_See_Enemy(iNPC, target) != target)
		b_CursedClosing[iNPC] = true;
	else if(distance < CURSE_RANGE - 200.0)
		b_CursedClosing[iNPC] = false;

	float backoff[3];
	if(!b_CursedClosing[iNPC] && distance < CURSED_MIN_RANGE)
		BackoffFromOwnPositionAndAwayFromEnemy(npc, target, _, backoff);

	if(b_CursedClosing[iNPC])
	{
		Wizard_Chase(npc, target);
	}
	else if(distance < CURSED_MIN_RANGE && Wizard_GroundAt(npc, backoff))
	{
		npc.SetGoalVector(backoff, true);
		npc.StartPathing();
	}
	else
	{
		npc.StopPathing();
		npc.FaceTowards(vecTarget, 2000.0);
	}

	if(Wizard_Melee(npc, target, CURSED_DAMAGE, 0.6, "MELEE_swing4", 0.7, CURSED_MELEE_RANGE))
		EmitSoundToAll("weapons/boxing_gloves_hit2.wav", iNPC, _, NORMAL_ZOMBIE_SOUNDLEVEL);
}

//Marks the floor under the target, anyone standing in it is cursed. Ends if the caster dies
static void Cursed_Curse(CClotBody npc)
{
	int entity = npc.index;
	float gameTime = GetGameTime(entity);
	int target = npc.m_iTarget;

	for(int slot; slot < 2; slot++)
		Cursed_Zone(entity, slot);

	if(f_CurseNext[entity] > gameTime || npc.m_flAttackHappenswillhappen || !IsValidEnemy(entity, target))
		return;

	float vecTarget[3], vecSelf[3];
	WorldSpaceCenter(target, vecTarget);
	WorldSpaceCenter(entity, vecSelf);
	if(GetVectorDistance(vecTarget, vecSelf) > CURSE_RANGE || Can_I_See_Enemy(entity, target) != target)
		return;

	int slot = i_CurseSlot[entity];
	i_CurseSlot[entity] = !slot;
	GetEntPropVector(target, Prop_Data, "m_vecAbsOrigin", f_CursePos[entity][slot]);
	f_CurseStart[entity][slot] = gameTime + CURSE_WARNING;
	f_CurseDraw[entity][slot] = 0.0;
	f_CurseNext[entity] = gameTime + CURSE_COOLDOWN;
	npc.AddGesture("ACT_MP_GESTURE_VC_FINGERPOINT_MELEE");
	//No swing over the cast
	npc.m_flNextMeleeAttack = gameTime + CURSE_WARNING;
	EmitSoundToAll(CURSE_CAST_SOUND, entity, _, NORMAL_ZOMBIE_SOUNDLEVEL);
}

static void Cursed_Zone(int entity, int slot)
{
	if(!f_CurseStart[entity][slot])
		return;

	float gameTime = GetGameTime(entity);
	bool active = gameTime >= f_CurseStart[entity][slot];
	if(gameTime >= f_CurseStart[entity][slot] + CURSE_TIME)
	{
		f_CurseStart[entity][slot] = 0.0;
		return;
	}

	if(f_CurseDraw[entity][slot] <= gameTime)
	{
		f_CurseDraw[entity][slot] = gameTime + 0.3;
		spawnRing_Vectors(f_CursePos[entity][slot], CURSE_RADIUS * 2.0, 0.0, 0.0, 5.0, "materials/sprites/laserbeam.vmt", 160, 0, 220, active ? 255 : 80, 1, 0.35, active ? 10.0 : 3.0, 0.0, 1);
	}

	if(!active)
		return;

	for(int client = 1; client <= MaxClients; client++)
	{
		if(!IsValidEnemy(entity, client))
			continue;

		float pos[3];
		GetClientAbsOrigin(client, pos);
		if(GetVectorDistance(pos, f_CursePos[entity][slot]) > CURSE_RADIUS)
			continue;

		ApplyStatusEffect(entity, client, "Vulnerability Hex", CURSE_LINGER);
		if(f_CurseHurt[client] > GetGameTime())
			continue;

		f_CurseHurt[client] = GetGameTime() + 0.5;
		SDKHooks_TakeDamage(client, entity, entity, CURSE_DAMAGE, DMG_PLASMA, -1);
		Elemental_AddVoidDamage(client, entity, CURSE_VOID, false, true);
	}
}

static void Colossus_ClotThink(int iNPC)
{
	CClotBody npc = view_as<CClotBody>(iNPC);
	if(!Wizard_Think(npc))
		return;

	float gameTime = GetGameTime(iNPC);
	int underfoot = Colossus_Trample(npc);

	//Whoever has the least health, unless someone is underfoot
	if(f_ColossusNextTarget[iNPC] < gameTime)
	{
		f_ColossusNextTarget[iNPC] = gameTime + COLOSSUS_RETARGET;
		int weakest, lowest;
		for(int client = 1; client <= MaxClients; client++)
		{
			if(!IsValidEnemy(iNPC, client))
				continue;

			int health = GetClientHealth(client);
			if(!weakest || health < lowest)
			{
				weakest = client;
				lowest = health;
			}
		}
		if(weakest)
			npc.m_iTarget = weakest;
	}
	//The shared retargeting would take the closest instead
	npc.m_flGetClosestTargetTime = gameTime + 1.0;

	if(underfoot)
		npc.m_iTarget = underfoot;

	int target = npc.m_iTarget;
	if(!IsValidEnemy(iNPC, target))
	{
		npc.StopPathing();
		npc.m_iTarget = GetClosestTarget(iNPC);
		f_ColossusBeamAt[iNPC] = 0.0;
		return;
	}

	if(f_ColossusBeamAt[iNPC])
	{
		npc.StopPathing();
		//Follows them until it fires
		WorldSpaceCenter(target, f_ColossusAim[iNPC]);
		npc.FaceTowards(f_ColossusAim[iNPC], 15000.0);
		if(f_ColossusBeamAt[iNPC] <= gameTime)
		{
			f_ColossusBeamAt[iNPC] = 0.0;
			//Leads them
			PredictSubjectPositionForProjectiles(npc, target, COLOSSUS_BEAM_SPEED, _, f_ColossusAim[iNPC]);
			npc.FaceTowards(f_ColossusAim[iNPC], 15000.0);
			Colossus_Beam(npc);
		}
		return;
	}

	Wizard_Chase(npc, target);
	if(underfoot || npc.m_flNextRangedAttack > gameTime)
		return;

	float vecTarget[3], vecSelf[3];
	WorldSpaceCenter(target, vecTarget);
	WorldSpaceCenter(iNPC, vecSelf);
	if(GetVectorDistance(vecTarget, vecSelf) > COLOSSUS_BEAM_RANGE || Can_I_See_Enemy(iNPC, target) != target)
		return;

	npc.m_flNextRangedAttack = gameTime + COLOSSUS_BEAM_COOLDOWN;
	f_ColossusBeamAt[iNPC] = gameTime + COLOSSUS_BEAM_WINDUP;
	f_ColossusAim[iNPC] = vecTarget;
	npc.AddGesture("ACT_MP_GESTURE_VC_FINGERPOINT_MELEE");
	int sound = GetRandomInt(0, sizeof(g_DefaultLaserLaunchSound) - 1);
	EmitSoundToAll(g_DefaultLaserLaunchSound[sound], iNPC, _, RAIDBOSS_ZOMBIE_SOUNDLEVEL);
}

//Returns someone underfoot, 0 if nobody is
static int Colossus_Trample(CClotBody npc)
{
	int entity = npc.index;
	float self[3], pos[3];
	GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", self);

	int touching;
	for(int client = 1; client <= MaxClients; client++)
	{
		if(!IsValidEnemy(entity, client))
			continue;

		GetClientAbsOrigin(client, pos);
		if(FloatAbs(pos[2] - self[2]) > 150.0)
			continue;

		float flat[3];
		MakeVectorFromPoints(self, pos, flat);
		flat[2] = 0.0;
		if(GetVectorLength(flat) > COLOSSUS_TRAMPLE_RADIUS)
			continue;

		touching = client;
		if(f_ColossusNextTrample[entity][client] > GetGameTime(entity))
			continue;

		f_ColossusNextTrample[entity][client] = GetGameTime(entity) + COLOSSUS_TRAMPLE_COOLDOWN;
		SDKHooks_TakeDamage(client, entity, entity, COLOSSUS_TRAMPLE_DAMAGE, DMG_CLUB, -1);
		EmitSoundToAll("weapons/boxing_gloves_hit4.wav", client, _, NORMAL_ZOMBIE_SOUNDLEVEL);

		NormalizeVector(flat, flat);
		ScaleVector(flat, 150.0);
		flat[2] = 100.0;
		TeleportEntity(client, NULL_VECTOR, NULL_VECTOR, flat);
	}
	return touching;
}

//A magic bolt, like the barracks Ikunagae's
static void Colossus_Beam(CClotBody npc)
{
	float start[3], angles[3];
	npc.GetAttachment("eyes", start, angles);
	int bolt = npc.FireParticleRocket(f_ColossusAim[npc.index], COLOSSUS_BEAM_DAMAGE, COLOSSUS_BEAM_SPEED, COLOSSUS_BEAM_RADIUS, "raygun_projectile_red_crit", true, true, true, start);
	if(bolt != -1)
		Colossus_BoltBeam(EntIndexToEntRef(bolt));
}

//Drawn every frame, so the beam only reaches as far as the bolt has flown
static void Colossus_BoltBeam(int ref)
{
	int bolt = EntRefToEntIndex(ref);
	if(!IsValidEntity(bolt))
		return;

	int owner = GetEntPropEnt(bolt, Prop_Send, "m_hOwnerEntity");
	if(!IsValidEntity(owner) || b_NpcHasDied[owner])
		return;

	float start[3], angles[3], end[3];
	view_as<CClotBody>(owner).GetAttachment("eyes", start, angles);
	GetEntPropVector(bolt, Prop_Data, "m_vecAbsOrigin", end);
	TE_SetupBeamPoints(start, end, g_Ruina_BEAM_lightning, 0, 0, 0, 0.1, 10.0, 6.0, 0, 3.0, {220, 0, 100, 255}, 3);
	TE_SendToAll();
	RequestFrame(Colossus_BoltBeam, ref);
}

static void EyeSkeleton_NPCDeath(int entity)
{
	EmitSoundToAll(SKELETON_BREAK_SOUND, entity);

	CClotBody npc = view_as<CClotBody>(entity);
	if(IsValidEntity(npc.m_iWearable1))
		RemoveEntity(npc.m_iWearable1);

	if(IsValidEntity(npc.m_iWearable2))
		RemoveEntity(npc.m_iWearable2);
}
