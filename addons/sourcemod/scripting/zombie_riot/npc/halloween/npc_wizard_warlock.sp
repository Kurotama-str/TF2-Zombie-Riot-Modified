#pragma semicolon 1
#pragma newdecls required

//Zombie Warlock, a melee caster that teleports to close in
//Borrowed: the teleporting melee idea from Ruina's Lanius (npc/ruina/stage1),
//without its energy or mana systems. Body from the zombie mercenaries (npc/normal)

#define WARLOCK_DAMAGE			40.0
#define WARLOCK_SWING_COOLDOWN	0.6		//About a swing a second with the wind up
#define WARLOCK_TP_COOLDOWN		8.0
#define WARLOCK_TP_WARNING		0.6
#define WARLOCK_TP_MIN			300.0
#define WARLOCK_TP_MAX			750.0
#define WARLOCK_PARTICLE		"eyeboss_tp_vortex"
#define WARLOCK_SOUND			"misc/halloween/spell_teleport.wav"
#define WARLOCK_HAT				"models/workshop/player/items/pyro/hwn2020_seared_sorcerer/hwn2020_seared_sorcerer.mdl"
#define WARLOCK_WEAPON			"models/weapons/c_models/c_skullbat/c_skullbat.mdl"

static float f_WarlockSpot[MAXENTITIES][3];
static float f_WarlockArrive[MAXENTITIES];

void Warlock_OnMapStart_NPC()
{
	Wizard_Precache();
	PrecacheModel("models/player/pyro.mdl");
	PrecacheModel("models/player/items/pyro/pyro_zombie.mdl");
	PrecacheModel(WARLOCK_HAT);
	PrecacheModel(WARLOCK_WEAPON);
	PrecacheSound(WARLOCK_SOUND);
	PrecacheParticleSystem(WARLOCK_PARTICLE);

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Zombie Warlock");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_wizard_warlock");
	strcopy(data.Icon, sizeof(data.Icon), "warlock");
	data.IconCustom = true;
	data.Flags = 0;
	data.Category = Type_Common;
	data.Func = ClotSummon;
	NPC_Add(data);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3], int team)
{
	return Warlock(vecPos, vecAng, team);
}

methodmap Warlock < CClotBody
{
	public Warlock(float vecPos[3], float vecAng[3], int ally)
	{
		Warlock npc = view_as<Warlock>(CClotBody(vecPos, vecAng, "models/player/pyro.mdl", "1.0", "800", ally));
		Wizard_Setup(npc, "pyro", "models/player/items/pyro/pyro_zombie.mdl", 300.0);
		func_NPCThink[npc.index] = view_as<Function>(Warlock_ClotThink);

		npc.m_iWearable2 = npc.EquipItem("head", WARLOCK_HAT);
		npc.m_iWearable3 = npc.EquipItem("head", WARLOCK_WEAPON);
		f_WarlockArrive[npc.index] = 0.0;
		npc.m_flNextRangedAttack = GetGameTime(npc.index) + 3.0;
		return npc;
	}
}

static void Warlock_ClotThink(int iNPC)
{
	Warlock npc = view_as<Warlock>(iNPC);
	if(!Wizard_Think(npc))
		return;

	float gameTime = GetGameTime(iNPC);
	static const float Mins[3] = {-24.0, -24.0, 0.0};
	static const float Maxs[3] = {24.0, 24.0, 82.0};

	//Committed to the marked spot
	if(f_WarlockArrive[iNPC])
	{
		npc.StopPathing();
		if(f_WarlockArrive[iNPC] > gameTime)
			return;

		f_WarlockArrive[iNPC] = 0.0;
		float spot[3], mins[3], maxs[3];
		spot = f_WarlockSpot[iNPC];
		mins = Mins;
		maxs = Maxs;
		if(Npc_Teleport_Safe(iNPC, spot, mins, maxs, true))
			EmitSoundToAll(WARLOCK_SOUND, iNPC, _, NORMAL_ZOMBIE_SOUNDLEVEL);

		return;
	}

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

	if(npc.m_flNextRangedAttack < gameTime && !npc.m_flAttackHappenswillhappen
		&& distance > WARLOCK_TP_MIN && distance < WARLOCK_TP_MAX && Can_I_See_Enemy(iNPC, target) == target)
	{
		float origin[3], spot[3], mins[3], maxs[3];
		GetEntPropVector(target, Prop_Data, "m_vecAbsOrigin", origin);
		float angle = GetRandomFloat(0.0, 6.283);
		spot = origin;
		spot[0] += Cosine(angle) * 90.0;
		spot[1] += Sine(angle) * 90.0;
		mins = Mins;
		maxs = Maxs;

		//Only checked for now, the move comes after the warning
		if(Npc_Teleport_Safe(iNPC, spot, mins, maxs, true, false))
		{
			f_WarlockSpot[iNPC] = spot;
			f_WarlockArrive[iNPC] = gameTime + WARLOCK_TP_WARNING;
			npc.m_flNextRangedAttack = gameTime + WARLOCK_TP_COOLDOWN;
			ParticleEffectAt(spot, WARLOCK_PARTICLE, WARLOCK_TP_WARNING);
			return;
		}
		npc.m_flNextRangedAttack = gameTime + 1.0;
	}

	Wizard_Chase(npc, target);
	Wizard_Melee(npc, target, WARLOCK_DAMAGE, WARLOCK_SWING_COOLDOWN);
}
