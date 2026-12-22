#pragma semicolon 1
#pragma newdecls required

static const char g_DeathSounds[][] =
{
	"npc/zombie/zombie_die1.wav",
	"npc/zombie/zombie_die2.wav",
	"npc/zombie/zombie_die3.wav"
};

static int BeamRef[MAXENTITIES];
static int PatientRef[MAXENTITIES];
static int BeamTarget[MAXENTITIES];
static float PatientUntil[MAXENTITIES];
static float ReviveProgress[MAXENTITIES];
static float LastHoldTime[MAXENTITIES];

void Barracks_Void_Rejuvinator_Precache()
{
	PrecacheSoundArray(g_DeathSounds);
	PrecacheModel("models/player/medic.mdl");
	PrecacheModel(LASERBEAM);

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Barracks Voided Expidonsan Rejuvinator");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_barrack_void_rejuvinator");
	strcopy(data.Icon, sizeof(data.Icon), "");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Ally;
	data.Func = ClotSummon;
	NPC_Add(data);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3])
{
	return BarrackVoidRejuvinator(client, vecPos, vecAng);
}

methodmap BarrackVoidRejuvinator < BarrackBody
{
	public void PlayDeathSound()
	{
		EmitSoundToAll(g_DeathSounds[GetRandomInt(0, sizeof(g_DeathSounds) - 1)], this.index, SNDCHAN_VOICE, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
	}
	
	public BarrackVoidRejuvinator(int client, float vecPos[3], float vecAng[3])
	{
		BarrackVoidRejuvinator npc = view_as<BarrackVoidRejuvinator>(BarrackBody(client, vecPos, vecAng, "400", "models/player/medic.mdl", STEPTYPE_NORMAL, "0.575", _, "models/pickups/pickup_powerup_supernova.mdl"));

		i_NpcWeight[npc.index] = 1;
		KillFeed_SetKillIcon(npc.index, "kritzkrieg");

		npc.m_iBleedType = BLEEDTYPE_VOID;

		func_NPCOnTakeDamage[npc.index] = BarrackBody_OnTakeDamage;
		func_NPCDeath[npc.index] = BarrackVoidRejuvinator_NPCDeath;
		func_NPCThink[npc.index] = BarrackVoidRejuvinator_ClotThink;

		npc.m_flSpeed = 300.0;

		npc.m_iWearable1 = npc.EquipItem("head", "models/weapons/c_models/c_proto_backpack/c_proto_backpack.mdl");
		npc.m_iWearable2 = npc.EquipItem("head", "models/workshop/player/items/medic/robo_medic_physician_mask/robo_medic_physician_mask.mdl");
		npc.m_iWearable3 = npc.EquipItem("head", "models/weapons/c_models/c_proto_medigun/c_proto_medigun.mdl");
		npc.m_iWearable4 = npc.EquipItem("head", "models/workshop/player/items/pyro/robo_pyro_electric_escorter/robo_pyro_electric_escorter.mdl");
		npc.m_iWearable5 = npc.EquipItem("head", "models/workshop/player/items/medic/sf14_medic_kriegsmaschine_9000/sf14_medic_kriegsmaschine_9000.mdl");

		SetEntProp(npc.index, Prop_Send, "m_nSkin", 1);
		SetEntityRenderColor(npc.index, 200, 0, 200, 255);
		SetEntProp(npc.m_iWearable1, Prop_Send, "m_nSkin", 1);
		SetEntityRenderColor(npc.m_iWearable1, 200, 0, 200, 255);
		SetEntProp(npc.m_iWearable2, Prop_Send, "m_nSkin", 1);
		SetEntityRenderColor(npc.m_iWearable2, 200, 0, 200, 255);
		SetEntProp(npc.m_iWearable3, Prop_Send, "m_nSkin", 1);
		SetEntityRenderColor(npc.m_iWearable3, 200, 0, 200, 255);
		SetEntProp(npc.m_iWearable4, Prop_Send, "m_nSkin", 1);
		SetEntityRenderColor(npc.m_iWearable4, 200, 0, 200, 255);
		SetEntProp(npc.m_iWearable5, Prop_Send, "m_nSkin", 1);
		SetEntityRenderColor(npc.m_iWearable5, 200, 0, 200, 255);

		BeamRef[npc.index] = INVALID_ENT_REFERENCE;
		PatientRef[npc.index] = INVALID_ENT_REFERENCE;
		BeamTarget[npc.index] = INVALID_ENT_REFERENCE;

		return npc;
	}
}

public void BarrackVoidRejuvinator_ClotThink(int iNPC)
{
	BarrackVoidRejuvinator npc = view_as<BarrackVoidRejuvinator>(iNPC);
	float GameTime = GetGameTime(iNPC);
	if(BarrackBody_ThinkStart(npc.index, GameTime))
	{
		int client = BarrackBody_ThinkTarget(npc.index, true, GameTime, true);

		int command = Command_Aggressive;
		if(client)
			command = npc.CmdOverride == Command_Default ? Building_GetFollowerCommand(client) : npc.CmdOverride;

		// Commands that walk up to patients, the others only heal what is already in reach
		bool seek = command == Command_Aggressive || command == Command_Defensive || command == Command_DefensivePlayer;

		int anchor;
		float area;
		if(client && command == Command_Defensive)
		{
			anchor = Building_GetFollowerEntity(client);
			area = 900.0;
		}
		else if(client && (command == Command_DefensivePlayer || command == Command_RetreatPlayer))
		{
			anchor = client;
			area = 400.0;
		}

		float VecSelfNpc[3]; WorldSpaceCenter(npc.index, VecSelfNpc);

		int patient = EntRefToEntIndex(PatientRef[npc.index]);
		if(patient <= 0 || PatientUntil[npc.index] < GameTime || !BarrackVoidRejuvinator_Eligible(npc.index, patient, anchor, area)
		 || (!seek && !BarrackVoidRejuvinator_InReach(npc.index, patient, VecSelfNpc)))
		{
			patient = BarrackVoidRejuvinator_FindPatient(npc.index, VecSelfNpc, seek, anchor, area);
			PatientRef[npc.index] = patient ? EntIndexToEntRef(patient) : INVALID_ENT_REFERENCE;
			PatientUntil[npc.index] = GameTime + 3.0;
		}

		bool healing = patient && BarrackVoidRejuvinator_InReach(npc.index, patient, VecSelfNpc);
		if(healing && BarrackVoidRejuvinator_IsDowned(patient))
		{
			BarrackVoidRejuvinator_Hold(npc.index, patient, GameTime);
		}
		else if(healing)
		{
			float amount = float(ReturnEntityMaxHealth(npc.index)) * 0.02;
			float cap = float(ReturnEntityMaxHealth(patient)) * 0.1;
			if(amount > cap)
				amount = cap;

			HealEntityGlobal(npc.index, patient, amount, 1.5);

			if(GetRandomFloat(0.0, 1.0) < 0.05)
				BarracksVoid_Shield(patient, 1);
		}
		BarrackVoidRejuvinator_Beam(npc, healing ? patient : 0);

		npc.m_iTargetRally = 0;
		if(seek && patient)
		{
			float vecPatient[3]; WorldSpaceCenter(patient, vecPatient);
			if(!healing || GetVectorDistance(vecPatient, VecSelfNpc, true) > (250.0 * 250.0))
				npc.m_iTargetRally = patient;
		}

		BarrackBody_ThinkMove(npc.index, 305.0, "ACT_MP_STAND_SECONDARY", "ACT_MP_RUN_SECONDARY");
	}
}

static float BarrackVoidRejuvinator_HealthRatio(int entity)
{
	return float(GetEntProp(entity, Prop_Data, "m_iHealth")) / float(ReturnEntityMaxHealth(entity));
}

static bool BarrackVoidRejuvinator_IsDowned(int entity)
{
	if(entity <= MaxClients)
		return dieingstate[entity] > 0;

	return Citizen_ThatIsDowned(entity);
}

// Pauses a downed player's bleedout, slowly revives a downed rebel
static void BarrackVoidRejuvinator_Hold(int healer, int patient, float GameTime)
{
	if(patient <= MaxClients)
	{
		f_DisableDyingTimer[patient] = GetGameTime() + 0.15;
		return;
	}

	// 250 revive ticks in 30 seconds, counting what rebels already revive on their own (~6.67/s until 50 left)
	float rate = 250.0 / 30.0;
	if(b_IsAloneOnServer || view_as<Citizen>(patient).m_iReviveTicks > 50)
		rate -= 1.0 / 0.15;

	float delta = GameTime - LastHoldTime[healer];
	LastHoldTime[healer] = GameTime;
	if(delta > 0.2)
		return;

	ReviveProgress[healer] += rate * delta;
	int ticks = RoundToFloor(ReviveProgress[healer]);
	if(ticks > 0)
	{
		ReviveProgress[healer] -= float(ticks);
		Citizen_ReviveTicks(patient, ticks, patient);
	}
}

static bool BarrackVoidRejuvinator_NeedsHeal(int healer, int entity)
{
	if(entity == healer || !IsValidEntity(entity) || GetTeam(entity) != TFTeam_Red)
		return false;

	if(entity <= MaxClients)
	{
		if(!IsClientInGame(entity) || !IsPlayerAlive(entity) || TeutonType[entity] != TEUTON_NONE)
			return false;

		// Left for dead revives on its own, FAR_FUTURE means bleedout is already frozen
		if(dieingstate[entity] > 0)
			return !b_LeftForDead[entity] && f_DisableDyingTimer[entity] != FAR_FUTURE;
	}
	else
	{
		if(!b_ThisWasAnNpc[entity] || b_NpcHasDied[entity] || i_NpcIsABuilding[entity])
			return false;

		// 2 is dead, only 1 can be revived
		if(Citizen_ThatIsDowned(entity))
			return view_as<Citizen>(entity).m_nDowned == 1;

		if(b_ThisEntityIgnored[entity])
			return false;
	}

	return BarrackVoidRejuvinator_HealthRatio(entity) < 1.49 || BarrackVoidRejuvinator_NeedsShield(entity);
}

static bool BarrackVoidRejuvinator_NeedsShield(int entity)
{
	return VausMagicaShieldLeft(entity) < 1 && ExpidonsanShieldBroke(entity) < GetGameTime();
}

static bool BarrackVoidRejuvinator_Eligible(int healer, int entity, int anchor, float area)
{
	if(!BarrackVoidRejuvinator_NeedsHeal(healer, entity))
		return false;

	if(!anchor || entity == anchor)
		return true;

	float vecAlly[3]; WorldSpaceCenter(entity, vecAlly);
	float vecAnchor[3]; WorldSpaceCenter(anchor, vecAnchor);
	return GetVectorDistance(vecAlly, vecAnchor, true) < (area * area);
}

static bool BarrackVoidRejuvinator_InReach(int healer, int entity, const float VecSelfNpc[3])
{
	float vecAlly[3]; WorldSpaceCenter(entity, vecAlly);
	return GetVectorDistance(vecAlly, VecSelfNpc, true) < 160000.0 && Can_I_See_Enemy_Only(healer, entity);
}

static float BarrackVoidRejuvinator_Score(int healer, int entity, const float VecSelfNpc[3], bool seek, int anchor, float area)
{
	if(!BarrackVoidRejuvinator_Eligible(healer, entity, anchor, area))
		return FAR_FUTURE;

	// Downed allies first, then injured, then unshielded ones, then those only left to overheal
	float ratio = BarrackVoidRejuvinator_HealthRatio(entity);
	int tier = 2;
	if(BarrackVoidRejuvinator_IsDowned(entity))
		tier = -1;
	else if(ratio < 1.0)
		tier = 0;
	else if(BarrackVoidRejuvinator_NeedsShield(entity))
		tier = 1;

	if(!seek)
		return BarrackVoidRejuvinator_InReach(healer, entity, VecSelfNpc) ? float(tier * 10) + ratio : FAR_FUTURE;

	// Closest of the tier
	float vecAlly[3]; WorldSpaceCenter(entity, vecAlly);
	return GetVectorDistance(vecAlly, VecSelfNpc) + float(tier) * 1000000.0;
}

static int BarrackVoidRejuvinator_FindPatient(int healer, const float VecSelfNpc[3], bool seek, int anchor, float area)
{
	float lowest = FAR_FUTURE;
	int best;

	for(int client = 1; client <= MaxClients; client++)
	{
		if(!IsClientInGame(client))
			continue;

		float score = BarrackVoidRejuvinator_Score(healer, client, VecSelfNpc, seek, anchor, area);
		if(score < lowest)
		{
			lowest = score;
			best = client;
		}
	}

	int ally, a;
	while((ally = FindEntityByNPC(a)) != -1)
	{
		float score = BarrackVoidRejuvinator_Score(healer, ally, VecSelfNpc, seek, anchor, area);
		if(score < lowest)
		{
			lowest = score;
			best = ally;
		}
	}

	return best;
}

static void BarrackVoidRejuvinator_Beam(BarrackVoidRejuvinator npc, int patient)
{
	int ref = patient ? EntIndexToEntRef(patient) : INVALID_ENT_REFERENCE;
	if(ref == BeamTarget[npc.index] && (!patient || IsValidEntity(BeamRef[npc.index])))
		return;

	if(IsValidEntity(BeamRef[npc.index]))
		RemoveEntity(EntRefToEntIndex(BeamRef[npc.index]));

	BeamRef[npc.index] = INVALID_ENT_REFERENCE;
	BeamTarget[npc.index] = ref;

	if(patient)
	{
		int beam = ConnectWithBeam(npc.m_iWearable3, patient, 125, 0, 125, 3.0, 3.0, 1.35, LASERBEAM);
		BeamRef[npc.index] = EntIndexToEntRef(beam);
	}
}

void BarrackVoidRejuvinator_NPCDeath(int entity)
{
	BarrackVoidRejuvinator npc = view_as<BarrackVoidRejuvinator>(entity);
	BarrackVoidRejuvinator_Beam(npc, 0);
	BarrackBody_NPCDeath(npc.index);
}
