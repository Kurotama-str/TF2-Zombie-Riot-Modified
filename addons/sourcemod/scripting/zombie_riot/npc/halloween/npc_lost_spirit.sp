#pragma semicolon 1
#pragma newdecls required

//The Wandering Spirit as a regular enemy: hits hard once, then drifts off somewhere else
//Based on npc/special/npc_wandering_spirit.sp

#define SPIRIT_DAMAGE			500.0
#define SPIRIT_COOLDOWN			2.0
#define SPIRIT_MODEL			"models/stalker.mdl"
#define SPIRIT_HIT_SOUND		"npc/stalker/go_alert2a.wav"
#define SPIRIT_DEATH_SOUND		"npc/zombie/zombie_die1.wav"

void LostSpirit_OnMapStart_NPC()
{
	PrecacheModel(SPIRIT_MODEL);
	PrecacheSound(SPIRIT_HIT_SOUND);
	PrecacheSound(SPIRIT_DEATH_SOUND);

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Lost Spirit");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_lost_spirit");
	strcopy(data.Icon, sizeof(data.Icon), "mb_spirit");
	data.IconCustom = true;
	data.Flags = 0;
	data.Category = Type_Common;
	data.Func = LostSpiritSummon;
	NPC_Add(data);
}

static any LostSpiritSummon(int client, float vecPos[3], float vecAng[3], int team)
{
	CClotBody npc = CClotBody(vecPos, vecAng, SPIRIT_MODEL, "1.15", "12000", team);
	int entity = npc.index;
	i_NpcWeight[entity] = 1;
	FormatEx(c_HeadPlaceAttachmentGibName[entity], sizeof(c_HeadPlaceAttachmentGibName[]), "head");

	int activity = npc.LookupActivity("ACT_WALK");
	if(activity > 0)
		npc.StartActivity(activity);

	npc.m_iBleedType = STEPTYPE_NONE;
	npc.m_iStepNoiseType = STEPSOUND_NORMAL;
	npc.m_iNpcStepVariation = STEPTYPE_NORMAL;
	npc.m_flNextMeleeAttack = 0.0;
	npc.m_flGetClosestTargetTime = 0.0;
	npc.m_bCamo = true;
	npc.m_flMeleeArmor = 2.0;
	npc.m_flRangedArmor = 0.5;

	func_NPCThink[entity] = view_as<Function>(LostSpirit_ClotThink);
	func_NPCDeath[entity] = view_as<Function>(LostSpirit_NPCDeath);
	func_NPCOnTakeDamage[entity] = INVALID_FUNCTION;

	SetEntityRenderMode(entity, RENDER_TRANSCOLOR);
	SetEntityRenderColor(entity, 0, 0, 0, 150);
	SetEntPropFloat(entity, Prop_Send, "m_fadeMinDist", 600.0);
	SetEntPropFloat(entity, Prop_Send, "m_fadeMaxDist", 700.0);

	b_NoHealthbar[entity] = 1;
	GiveNpcOutLineLastOrBoss(entity, false);
	b_thisNpcHasAnOutline[entity] = true;

	npc.m_flSpeed = 100.0;
	npc.StartPathing();
	return npc;
}

static void LostSpirit_ClotThink(int iNPC)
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

	float vecTarget[3], vecSelf[3];
	WorldSpaceCenter(target, vecTarget);
	WorldSpaceCenter(iNPC, vecSelf);
	float distance = GetVectorDistance(vecTarget, vecSelf, true);

	//Drifts until someone is near
	npc.m_flSpeed = distance < (700.0 * 700.0) ? 220.0 : 100.0;
	Wizard_Chase(npc, target);

	if(distance >= NORMAL_ENEMY_MELEE_RANGE_FLOAT_SQUARED || npc.m_flNextMeleeAttack > GetGameTime(iNPC))
		return;

	if(Can_I_See_Enemy(iNPC, target) != target)
		return;

	npc.m_flNextMeleeAttack = GetGameTime(iNPC) + SPIRIT_COOLDOWN;
	npc.AddGesture("ACT_MELEE_ATTACK1");
	SDKHooks_TakeDamage(target, iNPC, iNPC, SPIRIT_DAMAGE, DMG_CLUB, -1, _, vecTarget);
	EmitSoundToAll(SPIRIT_HIT_SOUND, target, _, NORMAL_ZOMBIE_SOUNDLEVEL);
	if(target <= MaxClients)
	{
		Client_Shake(target, 0, 50.0, 50.0, 0.5, false);
		UTIL_ScreenFade(target, 66, 1, FFADE_OUT, 0, 0, 0, 200);
	}
	TeleportDiversioToRandLocation(iNPC, _, 1250.0, 500.0);
}

static void LostSpirit_NPCDeath(int entity)
{
	EmitSoundToAll(SPIRIT_DEATH_SOUND, entity, SNDCHAN_VOICE, NORMAL_ZOMBIE_SOUNDLEVEL);
}
