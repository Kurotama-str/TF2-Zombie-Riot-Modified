#pragma semicolon 1
#pragma newdecls required

//Shared by the zombified wizards, skeletons and pumpkin zombies: body, sounds, hurt and death.
//Body setup and attack flow follow npc/normal/npc_zombie_scout_grave.sp, zombie skin and all

static const char g_WizardClasses[][] = { "sniper", "pyro", "demoman", "medic", "heavy", "soldier" };
static char c_WizardClass[MAXENTITIES][16];

void Wizard_Precache()
{
	for(int i; i < sizeof(g_WizardClasses); i++)
	{
		char buffer[PLATFORM_MAX_PATH];
		for(int a = 1; a <= 3; a++)
		{
			FormatEx(buffer, sizeof(buffer), "vo/%s_paincrticialdeath0%d.mp3", g_WizardClasses[i], a);
			PrecacheSound(buffer);
			FormatEx(buffer, sizeof(buffer), "vo/%s_painsharp0%d.mp3", g_WizardClasses[i], a);
			PrecacheSound(buffer);
		}
	}
}

//"voice" is the class in voice file names, the skin model uses "demo" instead of "demoman"
void Wizard_Setup(CClotBody npc, const char[] voice, const char[] skinModel, float speed)
{
	int entity = npc.index;
	strcopy(c_WizardClass[entity], sizeof(c_WizardClass[]), voice);
	i_NpcWeight[entity] = 1;
	FormatEx(c_HeadPlaceAttachmentGibName[entity], sizeof(c_HeadPlaceAttachmentGibName[]), "head");

	int activity = npc.LookupActivity("ACT_MP_RUN_MELEE");
	if(activity > 0)
		npc.StartActivity(activity);

	npc.m_flNextMeleeAttack = 0.0;
	npc.m_iBleedType = BLEEDTYPE_NORMAL;
	npc.m_iStepNoiseType = STEPSOUND_NORMAL;
	npc.m_iNpcStepVariation = STEPTYPE_NORMAL;
	npc.m_flAttackHappenswillhappen = false;

	func_NPCOnTakeDamage[entity] = view_as<Function>(Wizard_OnTakeDamage);
	func_NPCDeath[entity] = view_as<Function>(Wizard_NPCDeath);

	npc.m_flSpeed = speed;
	npc.m_flGetClosestTargetTime = 0.0;
	npc.StartPathing();

	SetEntProp(entity, Prop_Send, "m_nSkin", 5);
	npc.m_iWearable1 = npc.EquipItem("head", skinModel);
}

//False when there is nothing to do this tick, else the target is up to date
bool Wizard_Think(CClotBody npc)
{
	int entity = npc.index;
	if(npc.m_flNextDelayTime > GetGameTime(entity))
		return false;

	npc.m_flNextDelayTime = GetGameTime(entity) + DEFAULT_UPDATE_DELAY_FLOAT;
	npc.Update();

	if(npc.m_blPlayHurtAnimation)
	{
		npc.AddGesture("ACT_MP_GESTURE_FLINCH_CHEST", false);
		npc.m_blPlayHurtAnimation = false;
		if(npc.m_flNextHurtSound <= GetGameTime(entity))
		{
			npc.m_flNextHurtSound = GetGameTime(entity) + 0.4;
			Wizard_Voice(entity, "painsharp");
		}
	}

	if(npc.m_flNextThinkTime > GetGameTime(entity))
		return false;

	npc.m_flNextThinkTime = GetGameTime(entity) + 0.1;

	if(npc.m_flGetClosestTargetTime < GetGameTime(entity))
	{
		npc.m_iTarget = GetClosestTarget(entity);
		npc.m_flGetClosestTargetTime = GetGameTime(entity) + GetRandomRetargetTime();
	}
	return true;
}

//Walk up and swing, true when a hit lands
bool Wizard_Melee(CClotBody npc, int target, float damage, float cooldown, const char[] sequence = "", float windup = 0.4, float range = 0.0)
{
	int entity = npc.index;
	float gameTime = GetGameTime(entity);

	float vecTarget[3], vecSelf[3];
	WorldSpaceCenter(target, vecTarget);
	WorldSpaceCenter(entity, vecSelf);

	if(GetVectorDistance(vecTarget, vecSelf, true) >= NORMAL_ENEMY_MELEE_RANGE_FLOAT_SQUARED && !npc.m_flAttackHappenswillhappen)
		return false;

	//Shorter reach than usual
	if(range > 0.0 && !npc.m_flAttackHappenswillhappen && GetVectorDistance(vecTarget, vecSelf) > range)
		return false;

	if(npc.m_flNextMeleeAttack >= gameTime)
		return false;

	if(!npc.m_flAttackHappenswillhappen)
	{
		if(sequence[0])
		{
			int layer = npc.AddGestureViaSequence(sequence);
			if(layer != -1)
				npc.SetLayerPlaybackRate(layer, 1.0 / ReturnEntityAttackspeed(entity));
		}
		else
		{
			npc.AddGesture("ACT_MP_ATTACK_STAND_MELEE");
		}

		npc.m_flAttackHappens = gameTime + windup;
		npc.m_flAttackHappens_bullshit = gameTime + windup + 0.14;
		npc.m_flAttackHappenswillhappen = true;
		return false;
	}

	if(npc.m_flAttackHappens >= gameTime)
		return false;

	bool hit;
	if(npc.m_flAttackHappens_bullshit >= gameTime)
	{
		Handle swingTrace;
		npc.FaceTowards(vecTarget, 20000.0);
		if((range <= 0.0 || GetVectorDistance(vecTarget, vecSelf) <= range + 20.0) && npc.DoSwingTrace(swingTrace, target))
		{
			int victim = TR_GetEntityIndex(swingTrace);
			float vecHit[3];
			TR_GetEndPosition(vecHit, swingTrace);
			if(victim > 0)
			{
				SDKHooks_TakeDamage(victim, entity, entity, damage, DMG_CLUB, -1, _, vecHit);
				hit = true;
			}
		}
		delete swingTrace;
	}

	npc.m_flAttackHappenswillhappen = false;
	npc.m_flNextMeleeAttack = gameTime + cooldown;
	return hit;
}

//False if walking to the goal would take them off the nav, or onto a blocked part of it
bool Wizard_GroundAt(CClotBody npc, const float goal[3])
{
	float self[3], point[3], direction[3];
	GetEntPropVector(npc.index, Prop_Data, "m_vecAbsOrigin", self);
	MakeVectorFromPoints(self, goal, direction);
	direction[2] = 0.0;
	NormalizeVector(direction, direction);

	//Checked a little past the goal too, as momentum carries them on
	point = goal;
	point[2] = self[2] + 50.0;
	for(int i; i < 2; i++)
	{
		CNavArea area = TheNavMesh.GetNavArea(point, 150.0);
		if(area == NULL_AREA || area.IsBlocked(GetTeam(npc.index)))
			return false;

		point[0] += direction[0] * 40.0;
		point[1] += direction[1] * 40.0;
	}
	return true;
}

//Path to the target, leading it when close
void Wizard_Chase(CClotBody npc, int target)
{
	float vecTarget[3], vecSelf[3];
	WorldSpaceCenter(target, vecTarget);
	WorldSpaceCenter(npc.index, vecSelf);

	if(GetVectorDistance(vecTarget, vecSelf, true) < npc.GetLeadRadius())
	{
		float predicted[3];
		PredictSubjectPosition(npc, target, _, _, predicted);
		npc.SetGoalVector(predicted);
	}
	else
	{
		npc.SetGoalEntity(target);
	}
	npc.StartPathing();
}

static void Wizard_Voice(int entity, const char[] kind)
{
	char buffer[PLATFORM_MAX_PATH];
	FormatEx(buffer, sizeof(buffer), "vo/%s_%s0%d.mp3", c_WizardClass[entity], kind, GetRandomInt(1, 3));
	EmitSoundToAll(buffer, entity, SNDCHAN_VOICE, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME, 80);
}

static Action Wizard_OnTakeDamage(int victim, int &attacker, int &inflictor, float &damage, int &damagetype, int &weapon, float damageForce[3], float damagePosition[3], int damagecustom)
{
	CClotBody npc = view_as<CClotBody>(victim);
	if(attacker <= 0)
		return Plugin_Continue;

	if(npc.m_flHeadshotCooldown < GetGameTime(victim))
	{
		npc.m_flHeadshotCooldown = GetGameTime(victim) + DEFAULT_HURTDELAY;
		npc.m_blPlayHurtAnimation = true;
	}
	return Plugin_Changed;
}

static void Wizard_NPCDeath(int entity)
{
	CClotBody npc = view_as<CClotBody>(entity);
	if(!npc.m_bGib)
		Wizard_Voice(entity, "paincrticialdeath");

	if(IsValidEntity(npc.m_iWearable1))
		RemoveEntity(npc.m_iWearable1);

	if(IsValidEntity(npc.m_iWearable2))
		RemoveEntity(npc.m_iWearable2);

	if(IsValidEntity(npc.m_iWearable3))
		RemoveEntity(npc.m_iWearable3);

	if(IsValidEntity(npc.m_iWearable4))
		RemoveEntity(npc.m_iWearable4);
}
