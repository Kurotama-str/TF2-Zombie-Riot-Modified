#pragma semicolon 1
#pragma newdecls required

//Zombie Conjurer, a ranged caster
//Borrowed: the keep-your-distance ranged behaviour from Ruina's Aether and Magia (npc/ruina/stage1),
//without their energy or mana systems. Body from the zombie mercenaries (npc/normal)

#define CONJURER_DAMAGE			40.0
#define CONJURER_COOLDOWN		1.5
#define CONJURER_BOLT_SPEED		700.0
#define CONJURER_MIN_RANGE		500.0
#define CONJURER_MAX_RANGE		800.0
#define CONJURER_PARTICLE		"unusual_meteor_fireball_small_green"
#define CONJURER_SOUND			"misc/halloween/spell_fireball_cast.wav"
#define CONJURER_HAT			"models/workshop/player/items/all_class/hwn2022_starlight_sorcerer/hwn2022_starlight_sorcerer_sniper.mdl"

static int i_ConjurerMove[MAXENTITIES];	//1 closing in, -1 backing off, 0 standing

void Conjurer_OnMapStart_NPC()
{
	Wizard_Precache();
	PrecacheModel("models/player/sniper.mdl");
	PrecacheModel("models/player/items/sniper/sniper_zombie.mdl");
	PrecacheModel(CONJURER_HAT);
	PrecacheSound(CONJURER_SOUND);
	PrecacheParticleSystem(CONJURER_PARTICLE);

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Zombie Conjurer");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_wizard_conjurer");
	strcopy(data.Icon, sizeof(data.Icon), "conjurer");
	data.IconCustom = true;
	data.Flags = 0;
	data.Category = Type_Common;
	data.Func = ClotSummon;
	NPC_Add(data);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3], int team)
{
	return Conjurer(vecPos, vecAng, team);
}

methodmap Conjurer < CClotBody
{
	public Conjurer(float vecPos[3], float vecAng[3], int ally)
	{
		Conjurer npc = view_as<Conjurer>(CClotBody(vecPos, vecAng, "models/player/sniper.mdl", "1.0", "600", ally));
		Wizard_Setup(npc, "sniper", "models/player/items/sniper/sniper_zombie.mdl", 260.0);
		func_NPCThink[npc.index] = view_as<Function>(Conjurer_ClotThink);

		npc.m_iWearable2 = npc.EquipItem("head", CONJURER_HAT);
		SetEntityRenderColor(npc.m_iWearable2, 80, 140, 255, 255);
		npc.m_flNextRangedAttack = GetGameTime(npc.index) + 1.0;
		i_ConjurerMove[npc.index] = 0;
		return npc;
	}
}

static void Conjurer_ClotThink(int iNPC)
{
	Conjurer npc = view_as<Conjurer>(iNPC);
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

	//Once moving, goes well inside the range, so it doesn't stop and start at the edge
	if(!visible || distance > CONJURER_MAX_RANGE)
		i_ConjurerMove[iNPC] = 1;
	else if(distance < CONJURER_MIN_RANGE)
		i_ConjurerMove[iNPC] = -1;
	else if((i_ConjurerMove[iNPC] == 1 && distance < CONJURER_MAX_RANGE - 200.0) || (i_ConjurerMove[iNPC] == -1 && distance > CONJURER_MIN_RANGE + 100.0))
		i_ConjurerMove[iNPC] = 0;

	if(i_ConjurerMove[iNPC] == 1)
	{
		Wizard_Chase(npc, target);
	}
	else if(i_ConjurerMove[iNPC] == -1)
	{
		float backoff[3];
		BackoffFromOwnPositionAndAwayFromEnemy(npc, target, _, backoff);
		if(Wizard_GroundAt(npc, backoff))
		{
			npc.SetGoalVector(backoff, true);
			npc.StartPathing();
		}
		else
		{
			//Cornered at an edge, stands its ground
			npc.StopPathing();
			npc.FaceTowards(vecTarget, 2000.0);
		}
	}
	else
	{
		npc.StopPathing();
		npc.FaceTowards(vecTarget, 2000.0);
	}

	if(visible && distance <= CONJURER_MAX_RANGE && npc.m_flNextRangedAttack < GetGameTime(iNPC))
	{
		npc.m_flNextRangedAttack = GetGameTime(iNPC) + CONJURER_COOLDOWN;
		npc.AddGesture("ACT_MP_ATTACK_STAND_MELEE");
		EmitSoundToAll(CONJURER_SOUND, iNPC, _, NORMAL_ZOMBIE_SOUNDLEVEL);
		//Aimed where they are now, so moving aside avoids it
		npc.FireParticleRocket(vecTarget, CONJURER_DAMAGE, CONJURER_BOLT_SPEED, 80.0, CONJURER_PARTICLE, false, GetTeam(iNPC) != TFTeam_Red);
	}
}
