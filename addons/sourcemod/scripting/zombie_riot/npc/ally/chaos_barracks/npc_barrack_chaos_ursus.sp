#pragma semicolon 1
#pragma newdecls required

void Barracks_Chaos_Ursus_Precache()
{
	PrecacheModel("models/player/heavy.mdl");

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Barracks Ursus");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_barrack_chaos_ursus");
	strcopy(data.Icon, sizeof(data.Icon), "");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Ally;
	data.Func = ClotSummon;
	NPC_Add(data);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3])
{
	return BarrackChaosUrsus(client, vecPos, vecAng);
}

methodmap BarrackChaosUrsus < BarrackBody
{
	public BarrackChaosUrsus(int client, float vecPos[3], float vecAng[3])
	{
		BarrackChaosUrsus npc = view_as<BarrackChaosUrsus>(BarrackBody(client, vecPos, vecAng, "550", "models/player/heavy.mdl", STEPTYPE_NORMAL, "0.575", _, "models/pickups/pickup_powerup_strength_arm.mdl"));

		i_NpcWeight[npc.index] = 2;
		KillFeed_SetKillIcon(npc.index, "warrior_spirit");

		npc.m_iBleedType = BLEEDTYPE_NORMAL;

		func_NPCOnTakeDamage[npc.index] = BarrackBody_OnTakeDamage;
		func_NPCDeath[npc.index] = BarrackChaosUrsus_NPCDeath;
		func_NPCThink[npc.index] = BarrackChaosUrsus_ClotThink;

		npc.m_flSpeed = 260.0;

		SetVariantInt(3);
		AcceptEntityInput(npc.index, "SetBodyGroup");

		npc.m_iWearable1 = npc.EquipItem("head", "models/workshop/weapons/c_models/c_bear_claw/c_bear_claw.mdl");
		npc.m_iWearable2 = npc.EquipItem("head", "models/workshop/player/items/heavy/jul13_bear_necessitys/jul13_bear_necessitys.mdl");
		npc.m_iWearable3 = npc.EquipItem("head", "models/workshop/player/items/all_class/dec22_battle_bear_style1/dec22_battle_bear_style1_heavy.mdl");
		npc.m_iWearable4 = npc.EquipItem("head", "models/workshop/player/items/heavy/jul13_border_armor/jul13_border_armor.mdl");
		npc.m_iWearable5 = npc.EquipItem("head", "models/workshop/player/items/heavy/sum23_brother_mann_style3/sum23_brother_mann_style3.mdl");

		SetEntProp(npc.index, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable1, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable2, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable3, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable4, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable5, Prop_Send, "m_nSkin", 1);

		return npc;
	}
}

public void BarrackChaosUrsus_ClotThink(int iNPC)
{
	BarrackChaosUrsus npc = view_as<BarrackChaosUrsus>(iNPC);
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
			float damage = BarracksChaos_Damage(npc.index, 650.0, 0) * BarracksChaos_Berserk(npc.index);
			BarracksChaos_Sound(npc.index, "weapons/blade_slice_2.wav");
			BarracksChaos_Hit(npc.index, target, damage, DMG_CLUB, BARRACKS_CHAOS_CRYO_MELEE, vecHit);
		}

		BarrackBody_ThinkMove(npc.index, 260.0, "ACT_MP_STAND_MELEE", "ACT_MP_RUN_MELEE");
	}
}

void BarrackChaosUrsus_NPCDeath(int entity)
{
	BarrackChaosUrsus npc = view_as<BarrackChaosUrsus>(entity);
	BarrackBody_NPCDeath(npc.index);
}
