#pragma semicolon 1
#pragma newdecls required

//Pumpkin Bombardier, keeps its distance and lobs pumpkin bombs

#define BOMBARDIER_DAMAGE		90.0
#define BOMBARDIER_RADIUS		200.0
#define BOMBARDIER_COOLDOWN		2.5
#define BOMBARDIER_FLIGHT		1.2
#define BOMBARDIER_FUSE			0.6
#define BOMBARDIER_MIN_RANGE	400.0
#define BOMBARDIER_MAX_RANGE	900.0
#define BOMBARDIER_SOUND		"weapons/grenade_launcher_shoot.wav"
#define BOMBARDIER_HAT			"models/player/items/all_class/pumpkin_hat_demo.mdl"
#define BOMBARDIER_WEAPON		"models/weapons/c_models/c_demo_cannon/c_demo_cannon.mdl"

static bool b_BombardierClosing[MAXENTITIES];

void PumpkinDemo_OnMapStart_NPC()
{
	Wizard_Precache();
	Pumpkin_Precache();
	PrecacheModel("models/player/demo.mdl");
	PrecacheModel("models/player/items/demo/demo_zombie.mdl");
	PrecacheModel(BOMBARDIER_HAT);
	PrecacheModel(BOMBARDIER_WEAPON);
	PrecacheSound(BOMBARDIER_SOUND);

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Pumpkinbomb Lobber");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_pumpkin_demo");
	strcopy(data.Icon, sizeof(data.Icon), "pumpkin_lobber");
	data.IconCustom = true;
	data.Flags = 0;
	data.Category = Type_Common;
	data.Func = ClotSummon;
	NPC_Add(data);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3], int team)
{
	return PumpkinDemo(vecPos, vecAng, team);
}

methodmap PumpkinDemo < CClotBody
{
	public PumpkinDemo(float vecPos[3], float vecAng[3], int ally)
	{
		PumpkinDemo npc = view_as<PumpkinDemo>(CClotBody(vecPos, vecAng, "models/player/demo.mdl", "1.0", "1800", ally));
		Wizard_Setup(npc, "demoman", "models/player/items/demo/demo_zombie.mdl", 250.0);
		func_NPCThink[npc.index] = view_as<Function>(PumpkinDemo_ClotThink);

		//Holds it like a launcher, not like the melee the shared setup assumes
		int activity = npc.LookupActivity("ACT_MP_RUN_SECONDARY");
		if(activity > 0)
			npc.StartActivity(activity);


		npc.m_iWearable2 = npc.EquipItem("head", BOMBARDIER_HAT);
		npc.m_iWearable3 = npc.EquipItem("head", BOMBARDIER_WEAPON);
		npc.m_flNextRangedAttack = GetGameTime(npc.index) + 2.0;
		b_BombardierClosing[npc.index] = false;
		return npc;
	}
}

static void PumpkinDemo_ClotThink(int iNPC)
{
	PumpkinDemo npc = view_as<PumpkinDemo>(iNPC);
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
	bool visible = Can_I_See_Enemy(iNPC, target) == target;

	if(!visible || distance > BOMBARDIER_MAX_RANGE)
		b_BombardierClosing[iNPC] = true;
	else if(distance < BOMBARDIER_MAX_RANGE - 200.0)
		b_BombardierClosing[iNPC] = false;

	float backoff[3];
	if(!b_BombardierClosing[iNPC] && distance < BOMBARDIER_MIN_RANGE)
		BackoffFromOwnPositionAndAwayFromEnemy(npc, target, _, backoff);

	if(b_BombardierClosing[iNPC])
	{
		Wizard_Chase(npc, target);
	}
	else if(distance < BOMBARDIER_MIN_RANGE && Wizard_GroundAt(npc, backoff))
	{
		npc.SetGoalVector(backoff, true);
		npc.StartPathing();
	}
	else
	{
		npc.StopPathing();
		npc.FaceTowards(vecTarget, 2000.0);
	}

	if(visible && distance <= BOMBARDIER_MAX_RANGE && npc.m_flNextRangedAttack < GetGameTime(iNPC))
	{
		npc.m_flNextRangedAttack = GetGameTime(iNPC) + BOMBARDIER_COOLDOWN;
		npc.AddGesture("ACT_MP_ATTACK_STAND_SECONDARY");
		EmitSoundToAll(BOMBARDIER_SOUND, iNPC, _, NORMAL_ZOMBIE_SOUNDLEVEL);

		//From above the shoulder, clear of the body
		float muzzle[3];
		muzzle = vecSelf;
		muzzle[2] += 40.0;

		float land[3];
		GetEntPropVector(target, Prop_Data, "m_vecAbsOrigin", land);
		Pumpkin_Bomb(iNPC, muzzle, land, BOMBARDIER_FLIGHT, BOMBARDIER_FUSE, BOMBARDIER_RADIUS, BOMBARDIER_DAMAGE, true);
	}
}
