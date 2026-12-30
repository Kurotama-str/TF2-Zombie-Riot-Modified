#pragma semicolon 1
#pragma newdecls required

//Zombie Hexer, a warned cast that throws a cursing bolt
//Borrowed: the warning beam from Ruina's Laz (npc/ruina/stage1), the bolt from the Eyed Colossus.
//The curse is the existing "Weakening Hex" status. Body from the zombie mercenaries (npc/normal)

#define HEXER_DAMAGE		75.0
#define HEXER_BOLT_SPEED	1000.0
#define HEXER_BOLT_RADIUS	120.0
#define HEXER_AIM_DROP		20.0	//Aims this far below their middle, out of their eyes
#define HEXER_COOLDOWN		4.5
#define HEXER_WARNING		1.5
#define HEXER_RANGE			700.0
#define HEXER_HEX_TIME		4.0
#define HEXER_CAST_SOUND	"misc/halloween/spell_overheal.wav"
#define HEXER_HIT_SOUND		"misc/halloween/spell_lightning_ball_impact.wav"
#define HEXER_HAT			"models/workshop/player/items/all_class/witchhat/witchhat_demo.mdl"

static int i_HexerBeam;
static int i_HexerHalo;
static float f_HexerCast[MAXENTITIES];
static bool b_HexerClosing[MAXENTITIES];

void Hexer_OnMapStart_NPC()
{
	Wizard_Precache();
	PrecacheModel("models/player/demo.mdl");
	PrecacheModel("models/player/items/demo/demo_zombie.mdl");
	PrecacheModel(HEXER_HAT);
	PrecacheSound(HEXER_CAST_SOUND);
	PrecacheSound(HEXER_HIT_SOUND);
	i_HexerBeam = PrecacheModel("materials/sprites/laser.vmt");
	i_HexerHalo = PrecacheModel("materials/sprites/halo01.vmt");

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Zombie Hexer");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_wizard_hexer");
	strcopy(data.Icon, sizeof(data.Icon), "demo");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Common;
	data.Func = ClotSummon;
	NPC_Add(data);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3], int team)
{
	return Hexer(vecPos, vecAng, team);
}

methodmap Hexer < CClotBody
{
	public Hexer(float vecPos[3], float vecAng[3], int ally)
	{
		Hexer npc = view_as<Hexer>(CClotBody(vecPos, vecAng, "models/player/demo.mdl", "1.0", "1000", ally));
		Wizard_Setup(npc, "demoman", "models/player/items/demo/demo_zombie.mdl", 220.0);
		func_NPCThink[npc.index] = view_as<Function>(Hexer_ClotThink);

		npc.m_iWearable2 = npc.EquipItem("head", HEXER_HAT);
		f_HexerCast[npc.index] = 0.0;
		b_HexerClosing[npc.index] = false;
		npc.m_flNextRangedAttack = GetGameTime(npc.index) + 2.0;
		return npc;
	}
}

static void Hexer_ClotThink(int iNPC)
{
	Hexer npc = view_as<Hexer>(iNPC);
	if(!Wizard_Think(npc))
		return;

	float gameTime = GetGameTime(iNPC);
	//Stays on whoever the cast started on
	int target = f_HexerCast[iNPC] ? npc.m_iTargetAlly : npc.m_iTarget;
	if(!IsValidEnemy(iNPC, target))
	{
		f_HexerCast[iNPC] = 0.0;
		npc.StopPathing();
		npc.m_flGetClosestTargetTime = 0.0;
		return;
	}

	float vecTarget[3], vecSelf[3];
	WorldSpaceCenter(target, vecTarget);
	WorldSpaceCenter(iNPC, vecSelf);
	float distance = GetVectorDistance(vecTarget, vecSelf);
	bool visible = Can_I_See_Enemy(iNPC, target) == target;

	if(f_HexerCast[iNPC])
	{
		npc.StopPathing();
		npc.FaceTowards(vecTarget, 2000.0);

		float eyes[3];
		eyes = vecSelf;
		eyes[2] += 25.0;

		if(f_HexerCast[iNPC] > gameTime)
		{
			if(visible)
			{
				float aim[3];
				aim = vecTarget;
				aim[2] -= HEXER_AIM_DROP;
				TE_SetupBeamPoints(eyes, aim, i_HexerBeam, i_HexerHalo, 0, 0, 0.12, 1.0, 1.0, 0, 0.0, {100, 255, 100, 120}, 0);
				TE_SendToAll();
			}
			return;
		}

		f_HexerCast[iNPC] = 0.0;
		npc.m_flNextRangedAttack = gameTime + HEXER_COOLDOWN;

		//Leads them
		PredictSubjectPositionForProjectiles(npc, target, HEXER_BOLT_SPEED, _, vecTarget);
		vecTarget[2] -= HEXER_AIM_DROP;
		npc.FaceTowards(vecTarget, 15000.0);
		Hexer_Bolt(npc, vecTarget);
		return;
	}

	//Once moving, goes well inside the range, so it doesn't stop and start at the edge
	bool inRange = visible && distance <= HEXER_RANGE;
	if(!inRange)
		b_HexerClosing[iNPC] = true;
	else if(distance < HEXER_RANGE - 200.0)
		b_HexerClosing[iNPC] = false;

	if(inRange && npc.m_flNextRangedAttack < gameTime)
	{
		npc.StopPathing();
		f_HexerCast[iNPC] = gameTime + HEXER_WARNING;
		npc.m_iTargetAlly = target;
		npc.AddGesture("ACT_MP_ATTACK_STAND_MELEE");
		EmitSoundToAll(HEXER_CAST_SOUND, iNPC, _, NORMAL_ZOMBIE_SOUNDLEVEL);
		return;
	}

	if(b_HexerClosing[iNPC])
	{
		Wizard_Chase(npc, target);
	}
	else
	{
		npc.StopPathing();
		npc.FaceTowards(vecTarget, 2000.0);
	}
}

static void Hexer_Bolt(Hexer npc, float vecTarget[3])
{
	float start[3], angles[3];
	npc.GetAttachment("eyes", start, angles);
	int bolt = npc.FireParticleRocket(vecTarget, HEXER_DAMAGE, HEXER_BOLT_SPEED, HEXER_BOLT_RADIUS, "raygun_projectile_blue_crit", true, true, true, start);
	if(bolt == -1)
		return;

	WandProjectile_ApplyFunctionToEntity(bolt, Hexer_BoltTouch);
}

static void Hexer_BoltTouch(int entity, int target)
{
	if(target > 0 && target < MAXENTITIES)
	{
		int owner = GetEntPropEnt(entity, Prop_Send, "m_hOwnerEntity");
		if(IsValidEntity(owner))
		{
			float pos[3];
			GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", pos);
			EmitSoundToAll(HEXER_HIT_SOUND, entity, _, NORMAL_ZOMBIE_SOUNDLEVEL);
			Explode_Logic_Custom(fl_rocket_particle_dmg[entity], owner, owner, -1, pos, HEXER_BOLT_RADIUS, _, _, b_rocket_particle_from_blue_npc[entity], .FunctionToCallOnHit = Hexer_BoltHit, .inflictor = owner);
		}
	}

	int particle = EntRefToEntIndex(i_WandParticle[entity]);
	if(IsValidEntity(particle))
		RemoveEntity(particle);

	RemoveEntity(entity);
}

static void Hexer_BoltHit(int attacker, int victim, float damage, int weapon)
{
	if(victim <= MaxClients)
		ApplyStatusEffect(attacker, victim, "Weakening Hex", HEXER_HEX_TIME);
}
