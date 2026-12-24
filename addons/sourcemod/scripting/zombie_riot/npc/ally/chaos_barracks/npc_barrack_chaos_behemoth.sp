#pragma semicolon 1
#pragma newdecls required

void Barracks_Chaos_Behemoth_Precache()
{
	PrecacheModel("models/player/heavy.mdl");

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Barracks Behemoth");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_barrack_chaos_behemoth");
	strcopy(data.Icon, sizeof(data.Icon), "");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Ally;
	data.Func = ClotSummon;
	NPC_Add(data);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3])
{
	return BarrackChaosBehemoth(client, vecPos, vecAng);
}

methodmap BarrackChaosBehemoth < BarrackBody
{
	public BarrackChaosBehemoth(int client, float vecPos[3], float vecAng[3])
	{
		BarrackChaosBehemoth npc = view_as<BarrackChaosBehemoth>(BarrackBody(client, vecPos, vecAng, "1000", "models/player/heavy.mdl", STEPTYPE_NORMAL, "0.575", _, "models/pickups/pickup_powerup_strength_arm.mdl"));

		i_NpcWeight[npc.index] = 2;
		KillFeed_SetKillIcon(npc.index, "fists");

		npc.m_iBleedType = BLEEDTYPE_NORMAL;

		func_NPCOnTakeDamage[npc.index] = BarrackBody_OnTakeDamage;
		func_NPCDeath[npc.index] = BarrackChaosBehemoth_NPCDeath;
		func_NPCThink[npc.index] = BarrackChaosBehemoth_ClotThink;

		npc.m_flSpeed = 250.0;

		SetVariantInt(3);
		AcceptEntityInput(npc.index, "SetBodyGroup");

		npc.m_iWearable1 = npc.EquipItem("head", "models/workshop/player/items/all_class/hw2013_the_dark_helm/hw2013_the_dark_helm_heavy.mdl");
		npc.m_iWearable2 = npc.EquipItem("head", "models/workshop/player/items/heavy/sf14_halloween_bone_cut_belt/sf14_halloween_bone_cut_belt.mdl");
		npc.m_iWearable3 = npc.EquipItem("head", "models/workshop/player/items/heavy/sf14_heavy_robo_chest/sf14_heavy_robo_chest.mdl");
		npc.m_iWearable4 = npc.EquipItem("head", "models/workshop/player/items/heavy/sbox2014_heavy_camopants/sbox2014_heavy_camopants.mdl");

		SetEntProp(npc.index, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable1, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable2, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable3, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable4, Prop_Send, "m_nSkin", 1);

		return npc;
	}
}

public void BarrackChaosBehemoth_ClotThink(int iNPC)
{
	BarrackChaosBehemoth npc = view_as<BarrackChaosBehemoth>(iNPC);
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
		int target = BarracksChaos_Melee(npc, GameTime, flDistanceToTarget < NORMAL_ENEMY_MELEE_RANGE_FLOAT_SQUARED, 1.0, "ACT_MP_ATTACK_STAND_MELEE", "weapons/demo_sword_swing1.wav", vecHit);
		if(target)
		{
			float damage = BarracksChaos_Damage(npc.index, 4600.0, 0) * BarracksChaos_Berserk(npc.index);
			BarracksChaos_Sound(npc.index, "weapons/blade_slice_2.wav");
			BarracksChaos_Hit(npc.index, target, damage, DMG_CLUB, BARRACKS_CHAOS_CRYO_MELEE, vecHit);
		}

		BarrackBody_ThinkMove(npc.index, 250.0, "ACT_MP_STAND_MELEE", "ACT_MP_RUN_MELEE");
	}
}

void BarrackChaosBehemoth_NPCDeath(int entity)
{
	BarrackChaosBehemoth npc = view_as<BarrackChaosBehemoth>(entity);
	BarrackBody_NPCDeath(npc.index);
}
