#pragma semicolon 1
#pragma newdecls required

//Zombie Acolyte, a support caster that shields and heals the zombies around it
//Borrowed: the healer and buffer roles from Ruina's Helia and Malius (npc/ruina/stage1),
//without their energy or mana systems. Healing goes through HealEntityGlobal like the zombie
//Medic Supporter. Body from the zombie mercenaries (npc/normal)

#define ACOLYTE_DAMAGE			30.0
#define ACOLYTE_SWING_COOLDOWN	0.6
#define ACOLYTE_RADIUS			300.0
#define ACOLYTE_HEAL_TICK		0.5
#define ACOLYTE_HEAL			0.01	//Of max health each tick, 2% a second
#define ACOLYTE_HAT				"models/workshop/player/items/all_class/hwn2022_starlight_sorcerer/hwn2022_starlight_sorcerer_medic.mdl"
#define ACOLYTE_WEAPON			"models/weapons/c_models/c_bonesaw/c_bonesaw.mdl"

static int i_AcolyteId;
static float f_AcolyteHealed[MAXENTITIES];	//So several don't stack
static float f_AcolytePulse[MAXENTITIES];
static bool b_AcolyteMoving[MAXENTITIES];

void Acolyte_OnMapStart_NPC()
{
	Wizard_Precache();
	PrecacheModel("models/player/medic.mdl");
	PrecacheModel("models/player/items/medic/medic_zombie.mdl");
	PrecacheModel(ACOLYTE_HAT);
	PrecacheModel(ACOLYTE_WEAPON);
	PrecacheModel("materials/sprites/laserbeam.vmt");

	for(int i; i < MAXENTITIES; i++)
	{
		f_AcolyteHealed[i] = 0.0;
	}

	StatusEffect status;
	strcopy(status.BuffName, sizeof(status.BuffName), "Acolyte Ward");
	strcopy(status.HudDisplay, sizeof(status.HudDisplay), "AW");
	strcopy(status.AboveEnemyDisplay, sizeof(status.AboveEnemyDisplay), "");
	status.DamageTakenMulti			= 0.8;
	status.DamageDealMulti			= -1.0;
	status.MovementspeedModif		= -1.0;
	status.MovementspeedModifPlayer	= -1.0;
	status.JumpBoostModifPlayer		= -1.0;
	status.AttackspeedBuff			= -1.0;
	status.Positive					= true;
	status.ShouldScaleWithPlayerCount = false;
	status.Slot						= 0;
	status.SlotPriority				= 0;
	StatusEffect_AddGlobal(status);

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Zombie Acolyte");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_wizard_acolyte");
	strcopy(data.Icon, sizeof(data.Icon), "acolyte");
	data.IconCustom = true;
	data.Flags = 0;
	data.Category = Type_Common;
	data.Func = ClotSummon;
	i_AcolyteId = NPC_Add(data);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3], int team)
{
	return Acolyte(vecPos, vecAng, team);
}

methodmap Acolyte < CClotBody
{
	public Acolyte(float vecPos[3], float vecAng[3], int ally)
	{
		Acolyte npc = view_as<Acolyte>(CClotBody(vecPos, vecAng, "models/player/medic.mdl", "1.0", "1200", ally));
		Wizard_Setup(npc, "medic", "models/player/items/medic/medic_zombie.mdl", 250.0);
		func_NPCThink[npc.index] = view_as<Function>(Acolyte_ClotThink);

		npc.m_iWearable2 = npc.EquipItem("head", ACOLYTE_HAT);
		npc.m_iWearable3 = npc.EquipItem("head", ACOLYTE_WEAPON);
		f_AcolytePulse[npc.index] = 0.0;
		b_AcolyteMoving[npc.index] = false;
		return npc;
	}
}

//Shields and heals nearby zombies, returns the closest one to stay with
//Healers and buffers follow allies themselves, pairing up with one leaves both standing still
static bool Acolyte_IsSupport(int entity)
{
	static const char Supports[][] = {
		"npc_medic_healer",
		"npc_xeno_medic_healer",
		"npc_alt_medic_healer_3",
		"npc_aperture_supporter",
		"npc_aperture_supporter_v2",
		"npc_aperture_supporter_perfected",
		"npc_hia_rejuvinator",
		"npc_void_rejuvinator",
		"npc_caffeinator",
		"npc_booster",
		"npc_hardener"
	};

	char plugin[64];
	NPC_GetPluginById(i_NpcInternalId[entity], plugin, sizeof(plugin));
	for(int i; i < sizeof(Supports); i++)
	{
		if(StrEqual(plugin, Supports[i]))
			return true;
	}
	return false;
}

static int Acolyte_Aura(int entity)
{
	float gameTime = GetGameTime();
	float vecSelf[3];
	GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", vecSelf);

	int closest = -1;
	float best;
	for(int i; i < i_MaxcountNpcTotal; i++)
	{
		int ally = EntRefToEntIndexFast(i_ObjectsNpcsTotal[i]);
		if(ally == entity || !IsValidEntity(ally) || b_NpcHasDied[ally])
			continue;

		//Bosses and raids included, other Acolytes and supports aren't
		if(GetTeam(ally) != GetTeam(entity) || i_NpcInternalId[ally] == i_AcolyteId || Acolyte_IsSupport(ally))
			continue;

		float pos[3];
		GetEntPropVector(ally, Prop_Data, "m_vecAbsOrigin", pos);
		float distance = GetVectorDistance(vecSelf, pos);
		if(closest == -1 || distance < best)
		{
			closest = ally;
			best = distance;
		}

		if(distance > ACOLYTE_RADIUS)
			continue;

		ApplyStatusEffect(entity, ally, "Acolyte Ward", 1.0);
		if(f_AcolyteHealed[ally] <= gameTime)
		{
			f_AcolyteHealed[ally] = gameTime + ACOLYTE_HEAL_TICK;
			HealEntityGlobal(entity, ally, ReturnEntityMaxHealth(ally) * ACOLYTE_HEAL, 1.0);
		}
	}

	if(f_AcolytePulse[entity] <= gameTime)
	{
		f_AcolytePulse[entity] = gameTime + 1.0;
		vecSelf[2] += 10.0;
		spawnRing_Vectors(vecSelf, ACOLYTE_RADIUS * 2.0, 0.0, 0.0, 0.0, "materials/sprites/laserbeam.vmt", 100, 255, 100, 120, 1, 0.9, 3.0, 0.0, 1);
	}
	return closest;
}

static void Acolyte_ClotThink(int iNPC)
{
	Acolyte npc = view_as<Acolyte>(iNPC);
	if(!Wizard_Think(npc))
		return;

	int ally = Acolyte_Aura(iNPC);
	int target = npc.m_iTarget;
	bool enemy = IsValidEnemy(iNPC, target);
	if(!enemy)
		npc.m_flGetClosestTargetTime = 0.0;

	if(ally != -1)
	{
		//Behind its friend, away from the enemy
		float goal[3];
		GetEntPropVector(ally, Prop_Data, "m_vecAbsOrigin", goal);
		if(enemy)
		{
			float vecTarget[3], away[3];
			GetEntPropVector(target, Prop_Data, "m_vecAbsOrigin", vecTarget);
			MakeVectorFromPoints(vecTarget, goal, away);
			away[2] = 0.0;
			NormalizeVector(away, away);
			goal[0] += away[0] * 120.0;
			goal[1] += away[1] * 120.0;
		}
		//Sets off when left well behind, stops once there
		float vecSelf[3];
		GetEntPropVector(iNPC, Prop_Data, "m_vecAbsOrigin", vecSelf);
		float gap = GetVectorDistance(vecSelf, goal);
		if(gap > 200.0)
			b_AcolyteMoving[iNPC] = true;
		else if(gap < 60.0)
			b_AcolyteMoving[iNPC] = false;

		if(b_AcolyteMoving[iNPC] && Wizard_GroundAt(npc, goal))
		{
			npc.SetGoalVector(goal);
			npc.StartPathing();
		}
		else
		{
			npc.StopPathing();
		}
	}
	else if(enemy)
	{
		Wizard_Chase(npc, target);
	}
	else
	{
		npc.StopPathing();
	}

	if(enemy)
		Wizard_Melee(npc, target, ACOLYTE_DAMAGE, ACOLYTE_SWING_COOLDOWN);
}
