#pragma semicolon 1
#pragma newdecls required

//Skeleton, Giant Skeleton and Skeleton King
//The giant slaps three times with its own head, the king gives two big slaps and raises more skeletons

#define SKELETON_MODEL			"models/bots/skeleton_sniper/skeleton_sniper.mdl"
#define SKELETON_CROWN			"models/player/items/demo/crown.mdl"
#define SKELETON_BREAK_SOUND	"misc/halloween/skeleton_break.wav"
#define SKELETON_SUMMON_SOUND	"misc/halloween/spell_skeleton_horde_cast.wav"

#define SKELETON_DAMAGE			45.0
#define SKELETON_SPEED			350.0

#define GIANT_DAMAGE			250.0	//Per hit
#define GIANT_SPEED				210.0
#define GIANT_SWING				"MELEE_swing3"	//Takes the head off and hits with it twice
#define GIANT_SWING_TIME		3.0
#define GIANT_REST_TIME			0.5		//Stands idle once the head is back on
#define GIANT_SWING_SPEED		1.4		//Plays the swing and rest this much faster, timings are at 1.0
#define GIANT_HIT_ONE			1.1
#define GIANT_HIT_TWO			1.53
#define GIANT_HIT_THREE			2.02
#define GIANT_BLAST_DAMAGE		500.0	//Replaces the third hit when the first two land
#define GIANT_BLAST_RADIUS		150.0
#define GIANT_BLAST_SOUND		"weapons/explode1.wav"
#define GIANT_BLAST_PARTICLE	"ExplosionCore_MidAir"

#define KING_DAMAGE				500.0	//Per slap
#define KING_SWING				"MELEE_swing2"	//One hand, then the other
#define KING_HIT_ONE			0.33
#define KING_HIT_TWO			1.05
#define KING_SWING_TIME			1.4
#define KING_REST_TIME			0.4
#define KING_SPEED				240.0
#define KING_SUMMON_COOLDOWN	12.0
#define KING_SUMMON_COUNT		4
#define KING_SUMMON_MAX			12
#define KING_SUMMON_HEALTH		20		//Each has this fraction of the king's health
#define KING_SUMMON_MULTI		1.2		//Raised skeletons' damage, on top of the king's
#define KING_RAISE_ANIM			"MELEE_swing4"	//Arm held high
#define KING_RAISE_AT			0.5
#define KING_RAISE_TIME			1.3

static const char g_SkeletonHitSounds[][] =
{
	"weapons/boxing_gloves_hit1.wav",
	"weapons/boxing_gloves_hit2.wav",
	"weapons/boxing_gloves_hit3.wav",
	"weapons/boxing_gloves_hit4.wav",
};

static int i_SkeletonId;
static float f_KingSwing[MAXENTITIES];		//When the slap began, 0 when idle
static float f_KingRaise[MAXENTITIES];		//When the summon began, 0 when idle
static bool b_KingRaised[MAXENTITIES];
static int i_KingSwung[MAXENTITIES];		//Slaps already dealt this swing
static float f_SkeletonNextSummon[MAXENTITIES];
static float f_GiantSwing[MAXENTITIES];		//When the swing began, 0 when idle
static int i_GiantSwung[MAXENTITIES];		//Hits already dealt this swing
static int i_GiantLanded[MAXENTITIES];		//Hits that connected this swing
static bool b_GiantResting[MAXENTITIES];

void Skeleton_OnMapStart_NPC()
{
	PrecacheModel(SKELETON_MODEL);
	PrecacheModel(SKELETON_CROWN);
	PrecacheModel("materials/sprites/laserbeam.vmt");
	PrecacheSound(SKELETON_BREAK_SOUND);
	for(int i; i < sizeof(g_SkeletonHitSounds); i++)
	{
		PrecacheSound(g_SkeletonHitSounds[i]);
	}
	PrecacheSound(SKELETON_SUMMON_SOUND);
	PrecacheSound(GIANT_BLAST_SOUND);
	PrecacheParticleSystem(GIANT_BLAST_PARTICLE);

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Skeleton");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_skeleton");
	strcopy(data.Icon, sizeof(data.Icon), "skeleton");
	data.IconCustom = true;
	data.Flags = 0;
	data.Category = Type_Common;
	data.Func = SkeletonSummon;
	i_SkeletonId = NPC_Add(data);

	NPCData giant;
	strcopy(giant.Name, sizeof(giant.Name), "Giant Skeleton");
	strcopy(giant.Plugin, sizeof(giant.Plugin), "npc_skeleton_giant");
	strcopy(giant.Icon, sizeof(giant.Icon), "skeleton");
	giant.IconCustom = true;
	giant.Flags = MVM_CLASS_FLAG_MINIBOSS;
	giant.Category = Type_Common;
	giant.Func = GiantSummon;
	NPC_Add(giant);

	NPCData king;
	strcopy(king.Name, sizeof(king.Name), "Skeleton King");
	strcopy(king.Plugin, sizeof(king.Plugin), "npc_skeleton_king");
	strcopy(king.Icon, sizeof(king.Icon), "skeleton_king");
	king.IconCustom = true;
	king.Flags = MVM_CLASS_FLAG_MINIBOSS;
	king.Category = Type_Common;
	king.Func = KingSummon;
	NPC_Add(king);
}

static any SkeletonSummon(int client, float vecPos[3], float vecAng[3], int team)
{
	return Skeleton(vecPos, vecAng, team);
}

static any GiantSummon(int client, float vecPos[3], float vecAng[3], int team)
{
	return SkeletonGiant(vecPos, vecAng, team);
}

static any KingSummon(int client, float vecPos[3], float vecAng[3], int team)
{
	return SkeletonKing(vecPos, vecAng, team);
}

static void Skeleton_Setup(CClotBody npc, float speed)
{
	int entity = npc.index;
	npc.m_iBleedType = BLEEDTYPE_SKELETON;
	ApplyStatusEffect(npc.index, npc.index, "Thick Blood", 999999.0);	//Immune to bleed
	npc.m_iStepNoiseType = STEPSOUND_NORMAL;
	npc.m_iNpcStepVariation = STEPTYPE_NORMAL;
	npc.m_bDissapearOnDeath = true;
	npc.m_flAttackHappenswillhappen = false;
	npc.m_flNextMeleeAttack = 0.0;
	SetEntProp(entity, Prop_Send, "m_nSkin", 1);	//BLU

	func_NPCDeath[entity] = view_as<Function>(Skeleton_NPCDeath);
	func_NPCOnTakeDamage[entity] = INVALID_FUNCTION;

	int activity = npc.LookupActivity("ACT_MP_RUN_MELEE");
	if(activity > 0)
		npc.StartActivity(activity);

	npc.m_flSpeed = speed;
	npc.m_flGetClosestTargetTime = 0.0;
	npc.StartPathing();

	f_GiantSwing[entity] = 0.0;
	b_GiantResting[entity] = false;
}

methodmap Skeleton < CClotBody
{
	public Skeleton(float vecPos[3], float vecAng[3], int ally)
	{
		Skeleton npc = view_as<Skeleton>(CClotBody(vecPos, vecAng, SKELETON_MODEL, "1.0", "800", ally, false));
		i_NpcWeight[npc.index] = 1;
		npc.m_flRangedArmor = 0.85;
		Skeleton_Setup(npc, SKELETON_SPEED);
		func_NPCThink[npc.index] = view_as<Function>(Skeleton_ClotThink);
		return npc;
	}
}

methodmap SkeletonGiant < CClotBody
{
	public SkeletonGiant(float vecPos[3], float vecAng[3], int ally)
	{
		SkeletonGiant npc = view_as<SkeletonGiant>(CClotBody(vecPos, vecAng, SKELETON_MODEL, "1.6", "15000", ally, false, true));
		i_NpcWeight[npc.index] = 3;
		npc.m_flRangedArmor = 0.7;
		Skeleton_Setup(npc, GIANT_SPEED);
		func_NPCThink[npc.index] = view_as<Function>(SkeletonGiant_ClotThink);
		return npc;
	}
}

methodmap SkeletonKing < CClotBody
{
	public SkeletonKing(float vecPos[3], float vecAng[3], int ally)
	{
		SkeletonKing npc = view_as<SkeletonKing>(CClotBody(vecPos, vecAng, SKELETON_MODEL, "2.0", "75000", ally, false, true));
		i_NpcWeight[npc.index] = 4;
		npc.m_flRangedArmor = 0.6;
		Skeleton_Setup(npc, KING_SPEED);
		func_NPCThink[npc.index] = view_as<Function>(SkeletonKing_ClotThink);

		npc.m_iWearable1 = npc.EquipItem("head", SKELETON_CROWN);
		f_SkeletonNextSummon[npc.index] = GetGameTime(npc.index) + 3.0;
		f_KingRaise[npc.index] = 0.0;
		f_KingSwing[npc.index] = 0.0;
		return npc;
	}
}

static void Skeleton_ClotThink(int iNPC)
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

	Wizard_Chase(npc, target);
	if(Wizard_Melee(npc, target, SKELETON_DAMAGE, 0.6, "MELEE_swing4", 0.7))
		Skeleton_HitSound(iNPC);
}

static void SkeletonGiant_ClotThink(int iNPC)
{
	CClotBody npc = view_as<CClotBody>(iNPC);
	if(Wizard_Think(npc))
		Skeleton_HeadSlap(npc, GIANT_DAMAGE, GIANT_BLAST_DAMAGE);
}

static void SkeletonKing_ClotThink(int iNPC)
{
	CClotBody npc = view_as<CClotBody>(iNPC);
	if(!Wizard_Think(npc))
		return;

	float gameTime = GetGameTime(iNPC);
	//Only starts between swings, so neither animation cuts the other off
	if(!f_KingRaise[iNPC] && !f_KingSwing[iNPC] && f_SkeletonNextSummon[iNPC] <= gameTime)
	{
		f_SkeletonNextSummon[iNPC] = gameTime + KING_SUMMON_COOLDOWN;
		f_KingRaise[iNPC] = gameTime;
		b_KingRaised[iNPC] = false;
		npc.AddGestureViaSequence(KING_RAISE_ANIM);
	}

	if(f_KingRaise[iNPC])
	{
		float elapsed = gameTime - f_KingRaise[iNPC];
		SkeletonGiant_Rest(npc, true);
		if(!b_KingRaised[iNPC] && elapsed >= KING_RAISE_AT)
		{
			b_KingRaised[iNPC] = true;
			SkeletonKing_Raise(npc);
		}

		if(elapsed >= KING_RAISE_TIME)
			f_KingRaise[iNPC] = 0.0;

		return;
	}

	SkeletonKing_Slap(npc);
}

//Chase and give two big slaps
static void SkeletonKing_Slap(CClotBody npc)
{
	int entity = npc.index;
	float gameTime = GetGameTime(entity);
	int target = npc.m_iTarget;
	if(!IsValidEnemy(entity, target))
	{
		npc.StopPathing();
		npc.m_flGetClosestTargetTime = 0.0;
		f_KingSwing[entity] = 0.0;
		SkeletonGiant_Rest(npc, false);
		return;
	}

	float vecTarget[3], vecSelf[3];
	WorldSpaceCenter(target, vecTarget);
	WorldSpaceCenter(entity, vecSelf);

	float elapsed = gameTime - f_KingSwing[entity];
	if(f_KingSwing[entity] && elapsed >= KING_SWING_TIME)
	{
		if(elapsed < KING_SWING_TIME + KING_REST_TIME)
		{
			SkeletonGiant_Rest(npc, true);
			return;
		}
		f_KingSwing[entity] = 0.0;
	}
	SkeletonGiant_Rest(npc, false);
	Wizard_Chase(npc, target);

	if(!f_KingSwing[entity])
	{
		if(npc.m_flNextMeleeAttack < gameTime && GetVectorDistance(vecTarget, vecSelf, true) < NORMAL_ENEMY_MELEE_RANGE_FLOAT_SQUARED)
		{
			npc.AddGestureViaSequence(KING_SWING);
			f_KingSwing[entity] = gameTime;
			i_KingSwung[entity] = 0;
			npc.m_flNextMeleeAttack = gameTime + KING_SWING_TIME + KING_REST_TIME;
		}
		return;
	}

	if(i_KingSwung[entity] >= 2 || elapsed < (i_KingSwung[entity] ? KING_HIT_TWO : KING_HIT_ONE))
		return;

	i_KingSwung[entity]++;
	npc.FaceTowards(vecTarget, 20000.0);

	Handle swingTrace;
	if(npc.DoSwingTrace(swingTrace, target))
	{
		int victim = TR_GetEntityIndex(swingTrace);
		if(victim > 0)
		{
			float vecHit[3];
			TR_GetEndPosition(vecHit, swingTrace);
			SDKHooks_TakeDamage(victim, entity, entity, KING_DAMAGE, DMG_CLUB, -1, _, vecHit);
			Skeleton_HitSound(entity);
		}
	}
	delete swingTrace;
}

//Chase and slap three times with the head, a blast instead of the last hit when the others land
static void Skeleton_HeadSlap(CClotBody npc, float damage, float blast)
{
	int iNPC = npc.index;
	float gameTime = GetGameTime(iNPC);
	int target = npc.m_iTarget;
	if(!IsValidEnemy(iNPC, target))
	{
		npc.StopPathing();
		npc.m_flGetClosestTargetTime = 0.0;
		f_GiantSwing[iNPC] = 0.0;
		SkeletonGiant_Rest(npc, false);
		return;
	}

	float vecTarget[3], vecSelf[3];
	WorldSpaceCenter(target, vecTarget);
	WorldSpaceCenter(iNPC, vecSelf);

	float elapsed = (gameTime - f_GiantSwing[iNPC]) * GIANT_SWING_SPEED;
	if(f_GiantSwing[iNPC] && elapsed >= GIANT_SWING_TIME)
	{
		if(elapsed < GIANT_SWING_TIME + GIANT_REST_TIME)
		{
			SkeletonGiant_Rest(npc, true);
			return;
		}
		f_GiantSwing[iNPC] = 0.0;
	}
	SkeletonGiant_Rest(npc, false);
	Wizard_Chase(npc, target);

	if(!f_GiantSwing[iNPC])
	{
		if(npc.m_flNextMeleeAttack < gameTime && GetVectorDistance(vecTarget, vecSelf, true) < NORMAL_ENEMY_MELEE_RANGE_FLOAT_SQUARED)
		{
			int layer = npc.AddGestureViaSequence(GIANT_SWING);
			if(layer != -1)
				npc.SetLayerPlaybackRate(layer, GIANT_SWING_SPEED);

			f_GiantSwing[iNPC] = gameTime;
			i_GiantSwung[iNPC] = 0;
			i_GiantLanded[iNPC] = 0;
			npc.m_flNextMeleeAttack = gameTime + (GIANT_SWING_TIME + GIANT_REST_TIME) / GIANT_SWING_SPEED;
		}
		return;
	}

	static const float HitTimes[] = {GIANT_HIT_ONE, GIANT_HIT_TWO, GIANT_HIT_THREE};
	if(i_GiantSwung[iNPC] >= sizeof(HitTimes) || elapsed < HitTimes[i_GiantSwung[iNPC]])
		return;

	i_GiantSwung[iNPC]++;
	npc.FaceTowards(vecTarget, 20000.0);

	Handle swingTrace;
	if(npc.DoSwingTrace(swingTrace, target))
	{
		int victim = TR_GetEntityIndex(swingTrace);
		if(victim > 0)
		{
			float vecHit[3];
			TR_GetEndPosition(vecHit, swingTrace);
			if(i_GiantSwung[iNPC] == 3 && i_GiantLanded[iNPC] == 2)
			{
				ParticleEffectAt(vecHit, GIANT_BLAST_PARTICLE, 1.0);
				EmitSoundToAll(GIANT_BLAST_SOUND, SOUND_FROM_WORLD, .origin = vecHit);
				Explode_Logic_Custom(blast, iNPC, iNPC, -1, vecHit, GIANT_BLAST_RADIUS, 1.0, _, true, 20);
			}
			else
			{
				i_GiantLanded[iNPC]++;
				SDKHooks_TakeDamage(victim, iNPC, iNPC, damage, DMG_CLUB, -1, _, vecHit);
				Skeleton_HitSound(iNPC);
			}
		}
	}
	delete swingTrace;
}

static void SkeletonGiant_Rest(CClotBody npc, bool rest)
{
	if(rest)
		npc.StopPathing();

	if(b_GiantResting[npc.index] == rest)
		return;

	b_GiantResting[npc.index] = rest;
	int activity = npc.LookupActivity(rest ? "ACT_MP_STAND_MELEE" : "ACT_MP_RUN_MELEE");
	if(activity > 0)
		npc.StartActivity(activity);
}

static void SkeletonKing_Raise(CClotBody npc)
{
	int entity = npc.index;
	int alive;
	for(int i; i < i_MaxcountNpcTotal; i++)
	{
		int other = EntRefToEntIndexFast(i_ObjectsNpcsTotal[i]);
		if(IsValidEntity(other) && !b_NpcHasDied[other] && i_NpcInternalId[other] == i_SkeletonId && GetTeam(other) == GetTeam(entity))
			alive++;
	}

	float pos[3], ang[3];
	GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", pos);
	GetEntPropVector(entity, Prop_Data, "m_angRotation", ang);
	int health = ReturnEntityMaxHealth(entity) / KING_SUMMON_HEALTH;

	bool raised;
	for(int i; i < KING_SUMMON_COUNT && alive < KING_SUMMON_MAX; i++)
	{
		int skeleton = NPC_CreateByName("npc_skeleton", -1, pos, ang, GetTeam(entity));
		if(skeleton == -1)
			continue;

		SetEntProp(skeleton, Prop_Data, "m_iHealth", health);
		SetEntProp(skeleton, Prop_Data, "m_iMaxHealth", health);
		fl_Extra_Damage[skeleton] = fl_Extra_Damage[entity] * KING_SUMMON_MULTI;
		NpcAddedToZombiesLeftCurrently(skeleton, true);
		alive++;
		raised = true;
	}

	if(raised)
		EmitSoundToAll(SKELETON_SUMMON_SOUND, entity, _, RAIDBOSS_ZOMBIE_SOUNDLEVEL);
}

static void Skeleton_HitSound(int entity)
{
	EmitSoundToAll(g_SkeletonHitSounds[GetRandomInt(0, sizeof(g_SkeletonHitSounds) - 1)], entity, _, RAIDBOSS_ZOMBIE_SOUNDLEVEL);
}

static void Skeleton_NPCDeath(int entity)
{
	EmitSoundToAll(SKELETON_BREAK_SOUND, entity);

	CClotBody npc = view_as<CClotBody>(entity);
	if(IsValidEntity(npc.m_iWearable1))
		RemoveEntity(npc.m_iWearable1);
}
