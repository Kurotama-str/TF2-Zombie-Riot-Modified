#pragma semicolon 1
#pragma newdecls required

//Pumpkin Arsonist, runs in with a gas can, lights it and explodes on contact or death

#define ARSONIST_DAMAGE			130.0
#define ARSONIST_RADIUS			220.0
#define ARSONIST_LIGHT_RANGE	500.0
#define ARSONIST_CONTACT		100.0
#define ARSONIST_SOUND			"misc/halloween/spell_fireball_cast.wav"
#define ARSONIST_HAT			"models/player/items/all_class/pumpkin_hat_pyro.mdl"
#define ARSONIST_CAN			"models/weapons/c_models/c_gascan/c_gascan.mdl"

static bool b_ArsonistLit[MAXENTITIES];
static float f_ArsonistRing[MAXENTITIES];

void PumpkinPyro_OnMapStart_NPC()
{
	Wizard_Precache();
	Pumpkin_Precache();
	PrecacheModel("models/player/pyro.mdl");
	PrecacheModel("models/player/items/pyro/pyro_zombie.mdl");
	PrecacheModel(ARSONIST_HAT);
	PrecacheModel(ARSONIST_CAN);
	PrecacheSound(ARSONIST_SOUND);

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Pumpkined Arsonist");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_pumpkin_pyro");
	strcopy(data.Icon, sizeof(data.Icon), "pumpkin_arsonist");
	data.IconCustom = true;
	data.Flags = 0;
	data.Category = Type_Common;
	data.Func = ClotSummon;
	NPC_Add(data);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3], int team)
{
	return PumpkinPyro(vecPos, vecAng, team);
}

methodmap PumpkinPyro < CClotBody
{
	public PumpkinPyro(float vecPos[3], float vecAng[3], int ally)
	{
		PumpkinPyro npc = view_as<PumpkinPyro>(CClotBody(vecPos, vecAng, "models/player/pyro.mdl", "1.0", "1500", ally));
		Wizard_Setup(npc, "pyro", "models/player/items/pyro/pyro_zombie.mdl", 330.0);
		func_NPCThink[npc.index] = view_as<Function>(PumpkinPyro_ClotThink);
		func_NPCDeath[npc.index] = view_as<Function>(PumpkinPyro_NPCDeath);

		npc.m_iWearable2 = npc.EquipItem("head", ARSONIST_HAT);
		npc.m_iWearable3 = npc.EquipItem("head", ARSONIST_CAN);
		b_ArsonistLit[npc.index] = false;
		f_ArsonistRing[npc.index] = 0.0;
		return npc;
	}
}

static void PumpkinPyro_ClotThink(int iNPC)
{
	PumpkinPyro npc = view_as<PumpkinPyro>(iNPC);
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
	float distance = GetVectorDistance(vecTarget, vecSelf);

	Wizard_Chase(npc, target);

	if(!b_ArsonistLit[iNPC])
	{
		if(distance > ARSONIST_LIGHT_RANGE)
			return;

		b_ArsonistLit[iNPC] = true;
		IgniteTargetEffect(npc.m_iWearable3);
		EmitSoundToAll(ARSONIST_SOUND, iNPC, _, NORMAL_ZOMBIE_SOUNDLEVEL);
	}

	if(f_ArsonistRing[iNPC] <= GetGameTime())
	{
		f_ArsonistRing[iNPC] = GetGameTime() + 0.2;
		float pos[3];
		GetEntPropVector(iNPC, Prop_Data, "m_vecAbsOrigin", pos);
		Pumpkin_Ring(pos, ARSONIST_RADIUS, 0.25);
	}

	//The death handles the blast
	if(distance < ARSONIST_CONTACT)
		SmiteNpcToDeath(iNPC);
}

static void PumpkinPyro_NPCDeath(int entity)
{
	if(!NpcStats_IsEnemySilenced(entity))
	{
		float pos[3];
		GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", pos);
		Pumpkin_Blast(entity, pos, ARSONIST_RADIUS, ARSONIST_DAMAGE, true);
	}

	CClotBody npc = view_as<CClotBody>(entity);
	if(IsValidEntity(npc.m_iWearable3))
		ExtinguishTarget(npc.m_iWearable3);

	if(IsValidEntity(npc.m_iWearable1))
		RemoveEntity(npc.m_iWearable1);

	if(IsValidEntity(npc.m_iWearable2))
		RemoveEntity(npc.m_iWearable2);

	if(IsValidEntity(npc.m_iWearable3))
		RemoveEntity(npc.m_iWearable3);
}
