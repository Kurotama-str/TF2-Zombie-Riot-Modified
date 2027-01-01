#pragma semicolon 1
#pragma newdecls required

//Pumpkinhead, a tough brawler that leaves a timed bomb where it dies

#define PUMPKINHEAD_DAMAGE			90.0
#define PUMPKINHEAD_SWING_COOLDOWN	0.9
#define PUMPKINHEAD_BOMB_DAMAGE		150.0
#define PUMPKINHEAD_BOMB_RADIUS		250.0
#define PUMPKINHEAD_BOMB_FUSE		2.0
#define PUMPKINHEAD_HAT				"models/player/items/all_class/pumpkin_hat_heavy.mdl"

void Pumpkinhead_OnMapStart_NPC()
{
	Wizard_Precache();
	Pumpkin_Precache();
	PrecacheModel("models/player/heavy.mdl");
	PrecacheModel("models/player/items/heavy/heavy_zombie.mdl");
	PrecacheModel(PUMPKINHEAD_HAT);

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Pumpkinhead Bomber");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_pumpkinhead");
	strcopy(data.Icon, sizeof(data.Icon), "pumpkinhead");
	data.IconCustom = true;
	data.Flags = 0;
	data.Category = Type_Common;
	data.Func = ClotSummon;
	NPC_Add(data);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3], int team)
{
	return Pumpkinhead(vecPos, vecAng, team);
}

methodmap Pumpkinhead < CClotBody
{
	public Pumpkinhead(float vecPos[3], float vecAng[3], int ally)
	{
		Pumpkinhead npc = view_as<Pumpkinhead>(CClotBody(vecPos, vecAng, "models/player/heavy.mdl", "1.1", "6000", ally));
		Wizard_Setup(npc, "heavy", "models/player/items/heavy/heavy_zombie.mdl", 230.0);
		func_NPCThink[npc.index] = view_as<Function>(Pumpkinhead_ClotThink);
		npc.m_flRangedArmor = 0.85;
		func_NPCDeath[npc.index] = view_as<Function>(Pumpkinhead_NPCDeath);

		npc.m_iWearable2 = npc.EquipItem("head", PUMPKINHEAD_HAT);
		return npc;
	}
}

static void Pumpkinhead_ClotThink(int iNPC)
{
	Pumpkinhead npc = view_as<Pumpkinhead>(iNPC);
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
	Wizard_Melee(npc, target, PUMPKINHEAD_DAMAGE, PUMPKINHEAD_SWING_COOLDOWN);
}

static void Pumpkinhead_NPCDeath(int entity)
{
	if(!NpcStats_IsEnemySilenced(entity))
	{
		float pos[3];
		GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", pos);
		Pumpkin_Bomb(entity, pos, pos, 0.0, PUMPKINHEAD_BOMB_FUSE, PUMPKINHEAD_BOMB_RADIUS, PUMPKINHEAD_BOMB_DAMAGE, true);
	}

	CClotBody npc = view_as<CClotBody>(entity);
	if(IsValidEntity(npc.m_iWearable1))
		RemoveEntity(npc.m_iWearable1);

	if(IsValidEntity(npc.m_iWearable2))
		RemoveEntity(npc.m_iWearable2);
}
