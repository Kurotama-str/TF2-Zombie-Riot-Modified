#pragma semicolon 1
#pragma newdecls required

//Pumpkin Knight, a demoknight that shouts and then charges

#define KNIGHT_DAMAGE			100.0
#define KNIGHT_GIANT_DAMAGE		250.0
#define KNIGHT_SWING_COOLDOWN	1.0
#define KNIGHT_SPEED			270.0
#define KNIGHT_CHARGE_SPEED		650.0
#define KNIGHT_CHARGE_COOLDOWN	8.0
#define KNIGHT_CHARGE_WARNING	0.8
#define KNIGHT_CHARGE_TIME		1.5
#define KNIGHT_CHARGE_MIN		300.0
#define KNIGHT_CHARGE_MAX		900.0
#define KNIGHT_SOUND			"weapons/demo_charge_windup1.wav"
#define KNIGHT_HAT				"models/player/items/all_class/pumpkin_hat_demo.mdl"
#define KNIGHT_SWORD			"models/weapons/c_models/c_claymore/c_claymore.mdl"
#define KNIGHT_SHIELD			"models/weapons/c_models/c_targe/c_targe.mdl"

static float f_KnightChargeAt[MAXENTITIES];
static float f_KnightChargeEnd[MAXENTITIES];
static bool b_KnightGiant[MAXENTITIES];

void PumpkinKnight_OnMapStart_NPC()
{
	Wizard_Precache();
	PrecacheModel("models/player/demo.mdl");
	PrecacheModel(KNIGHT_HAT);
	PrecacheModel("models/player/items/demo/demo_zombie.mdl");
	PrecacheModel(KNIGHT_SWORD);
	PrecacheModel(KNIGHT_SHIELD);
	PrecacheSound(KNIGHT_SOUND);

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Pumpkined Knight");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_pumpkin_knight");
	strcopy(data.Icon, sizeof(data.Icon), "pumpkin_knight");
	data.IconCustom = true;
	data.Flags = 0;
	data.Category = Type_Common;
	data.Func = ClotSummon;
	NPC_Add(data);

	strcopy(data.Name, sizeof(data.Name), "Giant Pumpkin Knight");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_pumpkin_knight_giant");
	data.Flags = MVM_CLASS_FLAG_MINIBOSS;
	data.Func = GiantSummon;
	NPC_Add(data);
}

static any GiantSummon(int client, float vecPos[3], float vecAng[3], int team)
{
	PumpkinKnight npc = PumpkinKnight(vecPos, vecAng, team, true);
	b_KnightGiant[npc.index] = true;
	i_NpcWeight[npc.index] = 4;
	return npc;
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3], int team)
{
	return PumpkinKnight(vecPos, vecAng, team);
}

methodmap PumpkinKnight < CClotBody
{
	public PumpkinKnight(float vecPos[3], float vecAng[3], int ally, bool giant = false)
	{
		PumpkinKnight npc = view_as<PumpkinKnight>(CClotBody(vecPos, vecAng, "models/player/demo.mdl", giant ? "1.6" : "1.0", giant ? "800000" : "3500", ally, false, giant));
		b_KnightGiant[npc.index] = false;
		Wizard_Setup(npc, "demoman", "models/player/items/demo/demo_zombie.mdl", KNIGHT_SPEED);
		func_NPCThink[npc.index] = view_as<Function>(PumpkinKnight_ClotThink);
		npc.m_flRangedArmor = 0.75;

		npc.m_iWearable2 = npc.EquipItem("head", KNIGHT_SWORD);
		npc.m_iWearable3 = npc.EquipItem("head", KNIGHT_SHIELD);
		npc.m_iWearable4 = npc.EquipItem("head", KNIGHT_HAT);
		f_KnightChargeAt[npc.index] = 0.0;
		f_KnightChargeEnd[npc.index] = 0.0;
		npc.m_flNextRangedAttack = GetGameTime(npc.index) + 3.0;
		return npc;
	}
}

static void PumpkinKnight_ClotThink(int iNPC)
{
	PumpkinKnight npc = view_as<PumpkinKnight>(iNPC);
	if(!Wizard_Think(npc))
		return;

	float gameTime = GetGameTime(iNPC);
	int target = npc.m_iTarget;
	if(!IsValidEnemy(iNPC, target))
	{
		npc.StopPathing();
		npc.m_flGetClosestTargetTime = 0.0;
		return;
	}

	if(f_KnightChargeAt[iNPC])
	{
		npc.StopPathing();
		if(f_KnightChargeAt[iNPC] > gameTime)
			return;

		f_KnightChargeAt[iNPC] = 0.0;
		f_KnightChargeEnd[iNPC] = gameTime + KNIGHT_CHARGE_TIME;
		npc.m_flSpeed = KNIGHT_CHARGE_SPEED;
	}
	else if(f_KnightChargeEnd[iNPC] && f_KnightChargeEnd[iNPC] < gameTime)
	{
		f_KnightChargeEnd[iNPC] = 0.0;
		npc.m_flSpeed = KNIGHT_SPEED;
	}

	float vecTarget[3], vecSelf[3];
	WorldSpaceCenter(target, vecTarget);
	WorldSpaceCenter(iNPC, vecSelf);
	float distance = GetVectorDistance(vecTarget, vecSelf);

	if(!f_KnightChargeEnd[iNPC] && npc.m_flNextRangedAttack < gameTime && !npc.m_flAttackHappenswillhappen
		&& distance > KNIGHT_CHARGE_MIN && distance < KNIGHT_CHARGE_MAX && Can_I_See_Enemy(iNPC, target) == target)
	{
		npc.StopPathing();
		npc.FaceTowards(vecTarget, 20000.0);
		f_KnightChargeAt[iNPC] = gameTime + KNIGHT_CHARGE_WARNING;
		npc.m_flNextRangedAttack = gameTime + KNIGHT_CHARGE_COOLDOWN;
		EmitSoundToAll(KNIGHT_SOUND, iNPC, _, NORMAL_ZOMBIE_SOUNDLEVEL);
		return;
	}

	Wizard_Chase(npc, target);
	Wizard_Melee(npc, target, b_KnightGiant[iNPC] ? KNIGHT_GIANT_DAMAGE : KNIGHT_DAMAGE, KNIGHT_SWING_COOLDOWN);
}
