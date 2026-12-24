#pragma semicolon 1
#pragma newdecls required

static float ProjectileDamage[MAXENTITIES];

void Barracks_Chaos_Mage_Precache()
{
	PrecacheModel(COMBINE_CUSTOM_MODEL);

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Barracks Chaos Mage");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_barrack_chaos_mage");
	strcopy(data.Icon, sizeof(data.Icon), "");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Ally;
	data.Func = ClotSummon;
	NPC_Add(data);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3])
{
	return BarrackChaosMage(client, vecPos, vecAng);
}

methodmap BarrackChaosMage < BarrackBody
{
	public BarrackChaosMage(int client, float vecPos[3], float vecAng[3])
	{
		BarrackChaosMage npc = view_as<BarrackChaosMage>(BarrackBody(client, vecPos, vecAng, "450", COMBINE_CUSTOM_MODEL, STEPTYPE_COMBINE, "0.575", _, "models/pickups/pickup_powerup_precision.mdl"));

		i_NpcWeight[npc.index] = 1;
		KillFeed_SetKillIcon(npc.index, "the_capper");

		npc.m_iBleedType = BLEEDTYPE_NORMAL;

		func_NPCOnTakeDamage[npc.index] = BarrackBody_OnTakeDamage;
		func_NPCDeath[npc.index] = BarrackChaosMage_NPCDeath;
		func_NPCThink[npc.index] = BarrackChaosMage_ClotThink;

		npc.m_flSpeed = 275.0;

		npc.m_iWearable1 = npc.EquipItem("head", "models/player/items/sniper/desert_marauder.mdl");
		SetEntProp(npc.index, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable1, Prop_Send, "m_nSkin", 1);
		SetEntityRenderColor(npc.index, 150, 150, 150, 255);
		SetEntityRenderColor(npc.m_iWearable1, 150, 150, 150, 255);

		float flPos[3], flAng[3];
		npc.GetAttachment("head", flPos, flAng);
		npc.m_iWearable2 = ParticleEffectAt_Parent(flPos, "unusual_smoking", npc.index, "head", {0.0,-5.0,-10.0});
		npc.m_iWearable3 = ParticleEffectAt_Parent(flPos, "unusual_psychic_eye_white_glow", npc.index, "head", {0.0,5.0,-15.0});

		return npc;
	}
}

public void BarrackChaosMage_ClotThink(int iNPC)
{
	BarrackChaosMage npc = view_as<BarrackChaosMage>(iNPC);
	float GameTime = GetGameTime(iNPC);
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

		if(flDistanceToTarget < (450.0 * 450.0) && npc.m_flNextRangedAttack < GameTime && IsValidEnemy(npc.index, Can_I_See_Enemy(npc.index, npc.m_iTarget)))
		{
			npc.m_flNextRangedAttack = GameTime + (1.0 * npc.BonusFireRate);
			npc.AddGesture("ACT_ROGUE2_CHAOS_MAGE_ATTACK");
			BarracksChaos_Sound(npc.index, "player/souls_receive1.wav");
			npc.FaceTowards(vecTarget, 30000.0);

			PredictSubjectPositionForProjectiles(npc, npc.m_iTarget, 900.0, _, vecTarget);
			int projectile = npc.FireParticleRocket(vecTarget, 0.0, 900.0, 0.0, "flaregun_energyfield_blue");
			if(projectile != -1)
			{
				ProjectileDamage[projectile] = BarracksChaos_Damage(npc.index, 3000.0, 1);
				WandProjectile_ApplyFunctionToEntity(projectile, BarrackChaosMage_Touch);
			}
		}

		BarrackBody_ThinkMove(npc.index, 275.0, "ACT_ROGUE2_CHAOS_MAGE_WALK", "ACT_ROGUE2_CHAOS_MAGE_WALK", 250.0 * 250.0);
	}
}

public void BarrackChaosMage_Touch(int entity, int target)
{
	int owner = GetEntPropEnt(entity, Prop_Send, "m_hOwnerEntity");
	if(target > 0 && target < MAXENTITIES && IsValidEntity(owner) && IsValidEnemy(owner, target, true, true))
	{
		float vecHit[3]; WorldSpaceCenter(target, vecHit);
		BarracksChaos_Hit(owner, target, ProjectileDamage[entity], DMG_BULLET, BARRACKS_CHAOS_CRYO_RANGED, vecHit);
	}

	int particle = EntRefToEntIndex(i_WandParticle[entity]);
	if(particle > 0)
		RemoveEntity(particle);

	RemoveEntity(entity);
}

void BarrackChaosMage_NPCDeath(int entity)
{
	BarrackChaosMage npc = view_as<BarrackChaosMage>(entity);
	BarrackBody_NPCDeath(npc.index);
}
