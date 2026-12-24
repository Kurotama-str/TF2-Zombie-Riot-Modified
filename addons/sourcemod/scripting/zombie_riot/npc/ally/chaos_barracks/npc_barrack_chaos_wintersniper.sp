#pragma semicolon 1
#pragma newdecls required

void Barracks_Chaos_WinterSniper_Precache()
{
	PrecacheModel("models/player/medic.mdl");

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Barracks Winter Sniper");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_barrack_chaos_wintersniper");
	strcopy(data.Icon, sizeof(data.Icon), "");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Ally;
	data.Func = ClotSummon;
	NPC_Add(data);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3])
{
	return BarrackChaosWinterSniper(client, vecPos, vecAng);
}

methodmap BarrackChaosWinterSniper < BarrackBody
{
	public BarrackChaosWinterSniper(int client, float vecPos[3], float vecAng[3])
	{
		BarrackChaosWinterSniper npc = view_as<BarrackChaosWinterSniper>(BarrackBody(client, vecPos, vecAng, "300", "models/player/medic.mdl", STEPTYPE_NORMAL, "0.575", _, "models/pickups/pickup_powerup_precision.mdl"));

		i_NpcWeight[npc.index] = 1;
		KillFeed_SetKillIcon(npc.index, "sniperrifle");

		npc.m_iBleedType = BLEEDTYPE_NORMAL;

		func_NPCOnTakeDamage[npc.index] = BarrackBody_OnTakeDamage;
		func_NPCDeath[npc.index] = BarrackChaosWinterSniper_NPCDeath;
		func_NPCThink[npc.index] = BarrackChaosWinterSniper_ClotThink;

		npc.m_flSpeed = 175.0;

		SetVariantInt(1);
		AcceptEntityInput(npc.index, "SetBodyGroup");

		npc.m_iWearable1 = npc.EquipItem("head", "models/weapons/c_models/c_tfc_sniperrifle/c_tfc_sniperrifle.mdl");
		npc.m_iWearable2 = npc.EquipItem("head", "models/workshop/player/items/medic/dec23_puffed_practitioner/dec23_puffed_practitioner.mdl");
		npc.m_iWearable3 = npc.EquipItem("head", "models/workshop/player/items/medic/dec17_coldfront_commander/dec17_coldfront_commander.mdl");
		npc.m_iWearable4 = npc.EquipItem("head", "models/workshop/player/items/medic/sbox2014_medic_wintergarb_gaiter/sbox2014_medic_wintergarb_gaiter.mdl");

		SetEntProp(npc.index, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable1, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable2, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable3, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable4, Prop_Send, "m_nSkin", 1);

		return npc;
	}
}

public void BarrackChaosWinterSniper_ClotThink(int iNPC)
{
	BarrackChaosWinterSniper npc = view_as<BarrackChaosWinterSniper>(iNPC);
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

		if(flDistanceToTarget < (700.0 * 700.0) && npc.m_flNextRangedAttack < GameTime && IsValidEnemy(npc.index, Can_I_See_Enemy(npc.index, npc.m_iTarget)))
		{
			npc.m_flNextRangedAttack = GameTime + (5.0 * npc.BonusFireRate);
			npc.m_flReloadDelay = GameTime + 0.5;
			npc.AddGesture("ACT_MP_ATTACK_STAND_PRIMARY");
			BarracksChaos_Sound(npc.index, "weapons/sniper_rifle_classic_shoot.wav");
			npc.FaceTowards(vecTarget, 30000.0);
			BarracksChaos_Tracer(npc.m_iWearable1, vecTarget);
			BarracksChaos_ColdHit(npc.index, npc.m_iTarget, BarracksChaos_Damage(npc.index, 4800.0, 1), DMG_BULLET, BARRACKS_CHAOS_CRYO_CHANCE_RANGED, vecTarget);
		}

		BarrackBody_ThinkMove(npc.index, 175.0, "ACT_MP_STAND_PRIMARY", "ACT_MP_RUN_PRIMARY", 550.0 * 550.0);
	}
}

void BarrackChaosWinterSniper_NPCDeath(int entity)
{
	BarrackChaosWinterSniper npc = view_as<BarrackChaosWinterSniper>(entity);
	BarrackBody_NPCDeath(npc.index);
}
