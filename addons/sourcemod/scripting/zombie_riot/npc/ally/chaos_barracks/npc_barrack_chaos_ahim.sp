#pragma semicolon 1
#pragma newdecls required

static float ProjectileDamage[MAXENTITIES];

void Barracks_Chaos_Ahim_Precache()
{
	PrecacheModel("models/player/scout.mdl");

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Barracks Ahim");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_barrack_chaos_ahim");
	strcopy(data.Icon, sizeof(data.Icon), "");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Ally;
	data.Func = ClotSummon;
	NPC_Add(data);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3])
{
	return BarrackChaosAhim(client, vecPos, vecAng);
}

methodmap BarrackChaosAhim < BarrackBody
{
	public BarrackChaosAhim(int client, float vecPos[3], float vecAng[3])
	{
		BarrackChaosAhim npc = view_as<BarrackChaosAhim>(BarrackBody(client, vecPos, vecAng, "110", "models/player/scout.mdl", STEPTYPE_NORMAL, "0.575", _, "models/pickups/pickup_powerup_precision.mdl"));

		i_NpcWeight[npc.index] = 1;
		KillFeed_SetKillIcon(npc.index, "cleaver");

		npc.m_iBleedType = BLEEDTYPE_NORMAL;

		func_NPCOnTakeDamage[npc.index] = BarrackBody_OnTakeDamage;
		func_NPCDeath[npc.index] = BarrackChaosAhim_NPCDeath;
		func_NPCThink[npc.index] = BarrackChaosAhim_ClotThink;

		npc.m_flSpeed = 200.0;

		SetVariantInt(3);
		AcceptEntityInput(npc.index, "SetBodyGroup");

		npc.m_iWearable1 = npc.EquipItem("head", "models/workshop_partner/weapons/c_models/c_sd_cleaver/c_sd_cleaver.mdl");
		npc.m_iWearable2 = npc.EquipItem("head", "models/workshop/player/items/all_class/angsty_hood/angsty_hood_scout.mdl");
		npc.m_iWearable3 = npc.EquipItem("head", "models/workshop/player/items/scout/sum22_ripped_rider/sum22_ripped_rider.mdl");

		SetEntProp(npc.index, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable1, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable2, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable3, Prop_Send, "m_nSkin", 1);

		return npc;
	}
}

public void BarrackChaosAhim_ClotThink(int iNPC)
{
	BarrackChaosAhim npc = view_as<BarrackChaosAhim>(iNPC);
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

		if(flDistanceToTarget < NORMAL_ENEMY_MELEE_RANGE_FLOAT_SQUARED || npc.m_flAttackHappenswillhappen)
		{
			if(npc.m_iState != 1)
			{
				npc.m_iState = 1;
				npc.m_iChanged_WalkCycle = -1;
				if(IsValidEntity(npc.m_iWearable1))
					RemoveEntity(npc.m_iWearable1);

				npc.m_iWearable1 = npc.EquipItem("head", "models/weapons/c_models/c_wooden_bat/c_wooden_bat.mdl");
				SetEntProp(npc.m_iWearable1, Prop_Send, "m_nSkin", 1);
			}

			float vecHit[3];
			int target = BarracksChaos_Melee(npc, GameTime, flDistanceToTarget < NORMAL_ENEMY_MELEE_RANGE_FLOAT_SQUARED, 1.0, "ACT_MP_ATTACK_STAND_MELEE_ALLCLASS", "weapons/knife_swing.wav", vecHit);
			if(target)
			{
				float damage = BarracksChaos_Damage(npc.index, 200.0, 0);
				BarracksChaos_Sound(npc.index, "weapons/blade_slice_2.wav");
				BarracksChaos_Hit(npc.index, target, damage, DMG_CLUB, BARRACKS_CHAOS_CRYO_MELEE, vecHit);
			}
		}
		else
		{
			if(npc.m_iState != 0)
			{
				npc.m_iState = 0;
				npc.m_iChanged_WalkCycle = -1;
				if(IsValidEntity(npc.m_iWearable1))
					RemoveEntity(npc.m_iWearable1);

				npc.m_iWearable1 = npc.EquipItem("head", "models/workshop_partner/weapons/c_models/c_sd_cleaver/c_sd_cleaver.mdl");
				SetEntProp(npc.m_iWearable1, Prop_Send, "m_nSkin", 1);
			}

			if(flDistanceToTarget < (350.0 * 350.0) && npc.m_flNextRangedAttack < GameTime && IsValidEnemy(npc.index, Can_I_See_Enemy(npc.index, npc.m_iTarget)))
			{
				npc.m_flNextRangedAttack = GameTime + (1.0 * npc.BonusFireRate);
				npc.AddGesture("ACT_MP_ATTACK_STAND_ITEM1");
				BarracksChaos_Sound(npc.index, "weapons/cleaver_throw.wav");
				npc.FaceTowards(vecTarget, 30000.0);

				PredictSubjectPositionForProjectiles(npc, npc.m_iTarget, 1200.0, _, vecTarget);
				int projectile = npc.FireArrow(vecTarget, 0.0, 1200.0, "models/workshop_partner/weapons/c_models/c_sd_cleaver/c_sd_cleaver.mdl");
				if(projectile != -1)
				{
					ProjectileDamage[projectile] = BarracksChaos_Damage(npc.index, 200.0, 1);
					WandProjectile_ApplyFunctionToEntity(projectile, BarrackChaosAhim_Touch);
				}
			}
		}

		if(npc.m_iState == 1)
			BarrackBody_ThinkMove(npc.index, 200.0, "ACT_MP_STAND_MELEE_ALLCLASS", "ACT_MP_RUN_MELEE_ALLCLASS");
		else
			BarrackBody_ThinkMove(npc.index, 200.0, "ACT_MP_STAND_ITEM1", "ACT_MP_RUN_ITEM1", 200.0 * 200.0);
	}
}

public void BarrackChaosAhim_Touch(int entity, int target)
{
	int owner = GetEntPropEnt(entity, Prop_Send, "m_hOwnerEntity");
	if(target > 0 && target < MAXENTITIES && IsValidEntity(owner) && IsValidEnemy(owner, target, true, true))
	{
		float vecHit[3]; WorldSpaceCenter(target, vecHit);
		BarracksChaos_Hit(owner, target, ProjectileDamage[entity], DMG_BULLET, BARRACKS_CHAOS_CRYO_RANGED, vecHit);
	}

	RemoveEntity(entity);
}

void BarrackChaosAhim_NPCDeath(int entity)
{
	BarrackChaosAhim npc = view_as<BarrackChaosAhim>(entity);
	BarrackBody_NPCDeath(npc.index);
}
