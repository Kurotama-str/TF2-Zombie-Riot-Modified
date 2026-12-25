#pragma semicolon 1
#pragma newdecls required

static float ProjectileDamage[MAXENTITIES];
static float DeathAt[MAXENTITIES];
static int ShotsFired[MAXENTITIES];
static int ReloadsLeft[MAXENTITIES];
static float NextReload[MAXENTITIES];

void Barracks_Chaos_MajorSteam_Precache()
{
	PrecacheModel("models/bots/soldier_boss/bot_soldier_boss.mdl");

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Barracks Minor Steam");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_barrack_chaos_majorsteam");
	strcopy(data.Icon, sizeof(data.Icon), "");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Ally;
	data.Func = ClotSummon;
	NPC_Add(data);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3])
{
	return BarrackChaosMajorSteam(client, vecPos, vecAng);
}

methodmap BarrackChaosMajorSteam < BarrackBody
{
	public BarrackChaosMajorSteam(int client, float vecPos[3], float vecAng[3])
	{
		BarrackChaosMajorSteam npc = view_as<BarrackChaosMajorSteam>(BarrackBody(client, vecPos, vecAng, "2200", "models/bots/soldier_boss/bot_soldier_boss.mdl", STEPTYPE_PANZER, "0.7", _, "models/pickups/pickup_powerup_strength_arm.mdl"));

		i_NpcWeight[npc.index] = 3;
		KillFeed_SetKillIcon(npc.index, "tf_projectile_rocket");

		npc.m_iBleedType = BLEEDTYPE_METAL;

		func_NPCOnTakeDamage[npc.index] = BarrackChaosMajorSteam_OnTakeDamage;
		func_NPCDeath[npc.index] = BarrackChaosMajorSteam_NPCDeath;
		func_NPCThink[npc.index] = BarrackChaosMajorSteam_ClotThink;
		func_NPCAnimEvent[npc.index] = BarrackChaosMajorSteam_HandleAnimEvent;

		npc.m_flSpeed = 100.0;

		npc.m_iWearable1 = npc.EquipItem("head", "models/weapons/c_models/c_rocketlauncher/c_rocketlauncher.mdl");
		npc.m_iWearable2 = npc.EquipItem("head", "models/workshop/player/items/soldier/robo_soldier_fullmetaldrillhat/robo_soldier_fullmetaldrillhat.mdl");

		SetEntProp(npc.index, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable1, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable2, Prop_Send, "m_nSkin", 1);

		DeathAt[npc.index] = 0.0;
		ShotsFired[npc.index] = 0;
		ReloadsLeft[npc.index] = 0;
		b_NpcUnableToDie[npc.index] = true;

		return npc;
	}
}

// Giant footsteps, pitched up and quieter to match its size
void BarrackChaosMajorSteam_HandleAnimEvent(int entity, int event)
{
	if(IsWalkEvent(event))
		EmitSoundToAll(g_PanzerStepSound[GetRandomInt(0, sizeof(g_PanzerStepSound) - 1)], entity, SNDCHAN_AUTO, 70, _, 0.45, 130);
}

public void BarrackChaosMajorSteam_ClotThink(int iNPC)
{
	BarrackChaosMajorSteam npc = view_as<BarrackChaosMajorSteam>(iNPC);
	float GameTime = GetGameTime(iNPC);
	if(DeathAt[npc.index])
	{
		npc.Update();
		if(DeathAt[npc.index] < GameTime)
		{
			BarracksChaos_SelfExplode(npc.index, BarracksChaos_Damage(npc.index, 10000.0, 1), 250.0, 0.1, 0.5, "asplode_hoodoo");
			b_NpcUnableToDie[npc.index] = false;
			b_NpcIsInvulnerable[npc.index] = false;
			SmiteNpcToDeath(npc.index);
		}
		return;
	}

	if(BarrackBody_ThinkStart(npc.index, GameTime))
	{
		BarrackBody_ThinkTarget(npc.index, true, GameTime);

		float flDistanceToTarget = FAR_FUTURE;
		float vecTarget[3];
		if(npc.m_iTarget > 0)
		{
			WorldSpaceCenter(npc.m_iTarget, vecTarget);
			float VecSelfNpc[3]; WorldSpaceCenter(npc.index, VecSelfNpc);
			flDistanceToTarget = GetVectorDistance(vecTarget, VecSelfNpc, true);
		}

		if(flDistanceToTarget < (600.0 * 600.0) && npc.m_flNextRangedAttack < GameTime && IsValidEnemy(npc.index, Can_I_See_Enemy(npc.index, npc.m_iTarget)))
		{
			npc.AddGesture("ACT_MP_ATTACK_STAND_PRIMARY");
			BarracksChaos_Sound(npc.index, "weapons/rocket_shoot.wav");
			npc.FaceTowards(vecTarget, 30000.0);

			PredictSubjectPositionForProjectiles(npc, npc.m_iTarget, 900.0, _, vecTarget);
			int projectile = npc.FireParticleRocket(vecTarget, 0.0, 900.0, 0.0, "rockettrail");
			if(projectile != -1)
			{
				ApplyCustomModelToWandProjectile(projectile, "models/weapons/w_models/w_rocket.mdl", 1.0, "");
				ProjectileDamage[projectile] = BarracksChaos_Damage(npc.index, 10000.0, 1);
				WandProjectile_ApplyFunctionToEntity(projectile, BarrackChaosMajorSteam_Touch);
			}

			if(++ShotsFired[npc.index] < 4)
			{
				npc.m_flNextRangedAttack = GameTime + (1.0 * npc.BonusFireRate);
			}
			else
			{
				ShotsFired[npc.index] = 0;
				npc.m_flNextRangedAttack = GameTime + (8.0 * npc.BonusFireRate);
				ReloadsLeft[npc.index] = 4;
				NextReload[npc.index] = GameTime + (0.5 * npc.BonusFireRate);
			}
		}

		// One reload motion per rocket over the downtime
		if(ReloadsLeft[npc.index] && NextReload[npc.index] < GameTime)
		{
			ReloadsLeft[npc.index]--;
			NextReload[npc.index] = GameTime + (1.8 * npc.BonusFireRate);
			npc.AddGesture("ACT_MP_RELOAD_STAND_PRIMARY", _, _, _, 0.5);
		}

		// Keeps 300 at full health, down to 100 as it gets hurt
		float keep = 100.0 + (200.0 * BarracksChaos_HealthRatio(npc.index));
		BarrackBody_ThinkMove(npc.index, 100.0, "ACT_MP_STAND_PRIMARY", "ACT_MP_RUN_PRIMARY", keep * keep);
	}
}

public void BarrackChaosMajorSteam_Touch(int entity, int target)
{
	int owner = GetEntPropEnt(entity, Prop_Send, "m_hOwnerEntity");
	if(IsValidEntity(owner))
	{
		float pos[3]; GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", pos);
		TE_Particle("ExplosionCore_MidAir", pos, NULL_VECTOR, NULL_VECTOR, _, _, _, _, _, _, _, _, _, _, 0.0);
		EmitAmbientSound("weapons/explode1.wav", pos);
		BarracksChaos_Explode(owner, pos, ProjectileDamage[entity], 150.0, BARRACKS_CHAOS_RANGED, 0.25, 0.25);
	}

	int particle = EntRefToEntIndex(i_WandParticle[entity]);
	if(particle > 0)
		RemoveEntity(particle);

	RemoveEntity(entity);
}

public Action BarrackChaosMajorSteam_OnTakeDamage(int victim, int &attacker, int &inflictor, float &damage, int &damagetype, int &weapon, float damageForce[3], float damagePosition[3], int damagecustom)
{
	if(attacker <= 0)
		return Plugin_Continue;

	if(DeathAt[victim])
	{
		damage = 0.0;
		return Plugin_Changed;
	}

	BarrackBody_OnTakeDamage(victim, attacker, inflictor, damage, damagetype, weapon, damageForce, damagePosition, damagecustom);

	if(damage >= GetEntProp(victim, Prop_Data, "m_iHealth"))
	{
		damage = 0.0;
		SetEntProp(victim, Prop_Data, "m_iHealth", 1);

		BarrackChaosMajorSteam npc = view_as<BarrackChaosMajorSteam>(victim);
		DeathAt[victim] = GetGameTime(victim) + 2.0;
		b_ThisEntityIgnored[victim] = true;
		b_NpcIsInvulnerable[victim] = true;
		npc.m_flSpeed = 0.0;
		npc.StopPathing();
		npc.SetActivity("ACT_MP_STUN_MIDDLE");
		BarracksChaos_Sound(victim, "mvm/sentrybuster/mvm_sentrybuster_spin.wav");
	}

	return Plugin_Changed;
}

void BarrackChaosMajorSteam_NPCDeath(int entity)
{
	BarrackChaosMajorSteam npc = view_as<BarrackChaosMajorSteam>(entity);
	DeathAt[entity] = 0.0;
	b_ThisEntityIgnored[entity] = false;
	BarrackBody_NPCDeath(npc.index);
}
