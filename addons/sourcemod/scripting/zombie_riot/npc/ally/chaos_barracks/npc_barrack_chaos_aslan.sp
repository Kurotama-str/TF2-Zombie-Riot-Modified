#pragma semicolon 1
#pragma newdecls required

void Barracks_Chaos_Aslan_Precache()
{
	PrecacheModel("models/player/scout.mdl");

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Barracks Aslan");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_barrack_chaos_aslan");
	strcopy(data.Icon, sizeof(data.Icon), "");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Ally;
	data.Func = ClotSummon;
	NPC_Add(data);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3])
{
	return BarrackChaosAslan(client, vecPos, vecAng);
}

methodmap BarrackChaosAslan < BarrackBody
{
	public BarrackChaosAslan(int client, float vecPos[3], float vecAng[3])
	{
		BarrackChaosAslan npc = view_as<BarrackChaosAslan>(BarrackBody(client, vecPos, vecAng, "125", "models/player/scout.mdl", STEPTYPE_NORMAL, "0.575", _, "models/pickups/pickup_powerup_strength_arm.mdl"));

		i_NpcWeight[npc.index] = 1;
		KillFeed_SetKillIcon(npc.index, "prinny_machete");

		npc.m_iBleedType = BLEEDTYPE_NORMAL;

		func_NPCOnTakeDamage[npc.index] = BarrackBody_OnTakeDamage;
		func_NPCDeath[npc.index] = BarrackChaosAslan_NPCDeath;
		func_NPCThink[npc.index] = BarrackChaosAslan_ClotThink;

		npc.m_flSpeed = 225.0;

		SetVariantInt(31);
		AcceptEntityInput(npc.index, "SetBodyGroup");

		npc.m_iWearable1 = npc.EquipItem("head", "models/workshop_partner/weapons/c_models/c_prinny_knife/c_prinny_knife.mdl");
		npc.m_iWearable2 = npc.EquipItem("head", "models/workshop/player/items/all_class/fall17_aztec_warrior/fall17_aztec_warrior_scout.mdl");
		npc.m_iWearable3 = npc.EquipItem("head", "models/workshop_partner/player/items/scout/tw2_cheetah_robe/tw2_cheetah_robe.mdl");
		npc.m_iWearable4 = npc.EquipItem("head", "models/workshop/player/items/scout/sum21_meal_dealer/sum21_meal_dealer.mdl");

		SetEntProp(npc.index, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable1, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable2, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable3, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable4, Prop_Send, "m_nSkin", 1);

		return npc;
	}
}

public void BarrackChaosAslan_ClotThink(int iNPC)
{
	BarrackChaosAslan npc = view_as<BarrackChaosAslan>(iNPC);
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

		float vecHit[3];
		int target = BarracksChaos_Melee(npc, GameTime, flDistanceToTarget < NORMAL_ENEMY_MELEE_RANGE_FLOAT_SQUARED, 1.0, "ACT_MP_ATTACK_STAND_MELEE_ALLCLASS", "weapons/knife_swing.wav", vecHit);
		if(target)
		{
			float damage = BarracksChaos_Damage(npc.index, 240.0, 0) * BarracksChaos_Berserk(npc.index);
			BarracksChaos_Sound(npc.index, "weapons/blade_slice_2.wav");
			BarracksChaos_Hit(npc.index, target, damage, DMG_CLUB, BARRACKS_CHAOS_CRYO_MELEE, vecHit);
		}

		BarrackBody_ThinkMove(npc.index, 225.0, "ACT_MP_STAND_MELEE_ALLCLASS", "ACT_MP_RUN_MELEE_ALLCLASS");
	}
}

void BarrackChaosAslan_NPCDeath(int entity)
{
	BarrackChaosAslan npc = view_as<BarrackChaosAslan>(entity);
	BarrackBody_NPCDeath(npc.index);
}
