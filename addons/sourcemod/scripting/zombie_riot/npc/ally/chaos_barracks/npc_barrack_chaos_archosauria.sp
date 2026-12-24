#pragma semicolon 1
#pragma newdecls required

void Barracks_Chaos_Archosauria_Precache()
{
	PrecacheModel("models/player/sniper.mdl");

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Barracks Archosauria");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_barrack_chaos_archosauria");
	strcopy(data.Icon, sizeof(data.Icon), "");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Ally;
	data.Func = ClotSummon;
	NPC_Add(data);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3])
{
	return BarrackChaosArchosauria(client, vecPos, vecAng);
}

methodmap BarrackChaosArchosauria < BarrackBody
{
	public BarrackChaosArchosauria(int client, float vecPos[3], float vecAng[3])
	{
		BarrackChaosArchosauria npc = view_as<BarrackChaosArchosauria>(BarrackBody(client, vecPos, vecAng, "140", "models/player/sniper.mdl", STEPTYPE_NORMAL, "0.575", _, "models/pickups/pickup_powerup_precision.mdl"));

		i_NpcWeight[npc.index] = 1;
		KillFeed_SetKillIcon(npc.index, "sniperrifle");

		npc.m_iBleedType = BLEEDTYPE_NORMAL;

		func_NPCOnTakeDamage[npc.index] = BarrackBody_OnTakeDamage;
		func_NPCDeath[npc.index] = BarrackChaosArchosauria_NPCDeath;
		func_NPCThink[npc.index] = BarrackChaosArchosauria_ClotThink;

		npc.m_flSpeed = 200.0;

		SetVariantInt(2);
		AcceptEntityInput(npc.index, "SetBodyGroup");

		npc.m_iWearable1 = npc.EquipItem("head", "models/workshop/weapons/c_models/c_sydney_sleeper/c_sydney_sleeper.mdl");
		npc.m_iWearable2 = npc.EquipItem("head", "models/workshop/player/items/all_class/angsty_hood/angsty_hood_sniper.mdl");
		npc.m_iWearable3 = npc.EquipItem("head", "models/workshop/player/items/sniper/sum21_crocodile_dandy/sum21_crocodile_dandy.mdl");
		npc.m_iWearable4 = npc.EquipItem("head", "models/workshop/player/items/sniper/sum22_rocko/sum22_rocko.mdl");
		npc.m_iWearable5 = npc.EquipItem("head", "models/workshop/player/items/sniper/sf14_skinless_slashers/sf14_skinless_slashers.mdl");

		SetEntProp(npc.index, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable1, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable2, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable3, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable4, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable5, Prop_Send, "m_nSkin", 1);

		return npc;
	}
}

public void BarrackChaosArchosauria_ClotThink(int iNPC)
{
	BarrackChaosArchosauria npc = view_as<BarrackChaosArchosauria>(iNPC);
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

		if(flDistanceToTarget < (600.0 * 600.0) && npc.m_flNextRangedAttack < GameTime && IsValidEnemy(npc.index, Can_I_See_Enemy(npc.index, npc.m_iTarget)))
		{
			npc.m_flNextRangedAttack = GameTime + (4.0 * npc.BonusFireRate);
			npc.m_flReloadDelay = GameTime + 0.5;
			npc.AddGesture("ACT_MP_ATTACK_STAND_PRIMARY");
			BarracksChaos_Sound(npc.index, "weapons/sniper_shoot.wav");
			npc.FaceTowards(vecTarget, 30000.0);
			BarracksChaos_Tracer(npc.m_iWearable1, vecTarget);
			BarracksChaos_Hit(npc.index, npc.m_iTarget, BarracksChaos_Damage(npc.index, 900.0, 1), DMG_BULLET, BARRACKS_CHAOS_CRYO_RANGED, vecTarget);
		}

		BarrackBody_ThinkMove(npc.index, 200.0, "ACT_MP_STAND_PRIMARY", "ACT_MP_RUN_PRIMARY", 500.0 * 500.0);
	}
}

void BarrackChaosArchosauria_NPCDeath(int entity)
{
	BarrackChaosArchosauria npc = view_as<BarrackChaosArchosauria>(entity);
	BarrackBody_NPCDeath(npc.index);
}
