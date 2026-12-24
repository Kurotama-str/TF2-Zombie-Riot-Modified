#pragma semicolon 1
#pragma newdecls required

void Barracks_Chaos_FrostHunter_Precache()
{
	PrecacheModel("models/player/scout.mdl");

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Barracks Frost Hunter");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_barrack_chaos_frosthunter");
	strcopy(data.Icon, sizeof(data.Icon), "");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Ally;
	data.Func = ClotSummon;
	NPC_Add(data);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3])
{
	return BarrackChaosFrostHunter(client, vecPos, vecAng);
}

methodmap BarrackChaosFrostHunter < BarrackBody
{
	public BarrackChaosFrostHunter(int client, float vecPos[3], float vecAng[3])
	{
		BarrackChaosFrostHunter npc = view_as<BarrackChaosFrostHunter>(BarrackBody(client, vecPos, vecAng, "275", "models/player/scout.mdl", STEPTYPE_NORMAL, "0.575", _, "models/pickups/pickup_powerup_precision.mdl"));

		i_NpcWeight[npc.index] = 1;
		KillFeed_SetKillIcon(npc.index, "scattergun");

		npc.m_iBleedType = BLEEDTYPE_NORMAL;

		func_NPCOnTakeDamage[npc.index] = BarrackBody_OnTakeDamage;
		func_NPCDeath[npc.index] = BarrackChaosFrostHunter_NPCDeath;
		func_NPCThink[npc.index] = BarrackChaosFrostHunter_ClotThink;

		npc.m_flSpeed = 275.0;

		SetVariantInt(3);
		AcceptEntityInput(npc.index, "SetBodyGroup");

		npc.m_iWearable1 = npc.EquipItem("head", "models/workshop/weapons/c_models/c_pep_scattergun/c_pep_scattergun.mdl");
		npc.m_iWearable2 = npc.EquipItem("head", "models/workshop/player/items/scout/dec23_isotopic_insulator/dec23_isotopic_insulator.mdl");
		npc.m_iWearable3 = npc.EquipItem("head", "models/workshop/player/items/scout/scout_gloves_leather_open/scout_gloves_leather_open.mdl");
		npc.m_iWearable4 = npc.EquipItem("head", "models/workshop/player/items/scout/fall17_transparent_trousers/fall17_transparent_trousers.mdl");

		SetEntProp(npc.index, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable1, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable2, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable3, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable4, Prop_Send, "m_nSkin", 1);

		return npc;
	}
}

public void BarrackChaosFrostHunter_ClotThink(int iNPC)
{
	BarrackChaosFrostHunter npc = view_as<BarrackChaosFrostHunter>(iNPC);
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

		// Sticks to the gun and backs off once badly hurt
		bool hurt = GetEntProp(npc.index, Prop_Data, "m_iHealth") < 100;

		if((!hurt && flDistanceToTarget < NORMAL_ENEMY_MELEE_RANGE_FLOAT_SQUARED) || npc.m_flAttackHappenswillhappen)
		{
			if(npc.m_iState != 1)
			{
				npc.m_iState = 1;
				npc.m_iChanged_WalkCycle = -1;
				if(IsValidEntity(npc.m_iWearable1))
					RemoveEntity(npc.m_iWearable1);

				npc.m_iWearable1 = npc.EquipItem("head", "models/workshop_partner/weapons/c_models/c_prinny_knife/c_prinny_knife.mdl");
				SetEntProp(npc.m_iWearable1, Prop_Send, "m_nSkin", 1);
			}

			float vecHit[3];
			int target = BarracksChaos_Melee(npc, GameTime, flDistanceToTarget < NORMAL_ENEMY_MELEE_RANGE_FLOAT_SQUARED, 1.0, "ACT_MP_ATTACK_STAND_MELEE_ALLCLASS", "weapons/knife_swing.wav", vecHit);
			if(target)
			{
				float damage = BarracksChaos_Damage(npc.index, 1000.0, 0);
				BarracksChaos_Sound(npc.index, "weapons/blade_slice_2.wav");
				BarracksChaos_ColdHit(npc.index, target, damage, DMG_CLUB, BARRACKS_CHAOS_CRYO_CHANCE_MELEE, vecHit);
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

				npc.m_iWearable1 = npc.EquipItem("head", "models/workshop/weapons/c_models/c_pep_scattergun/c_pep_scattergun.mdl");
				SetEntProp(npc.m_iWearable1, Prop_Send, "m_nSkin", 1);
			}

			if(flDistanceToTarget < (250.0 * 250.0) && npc.m_flNextRangedAttack < GameTime && IsValidEnemy(npc.index, Can_I_See_Enemy(npc.index, npc.m_iTarget)))
			{
				npc.m_flNextRangedAttack = GameTime + (1.0 * npc.BonusFireRate);
				npc.AddGesture("ACT_MP_ATTACK_STAND_PRIMARY");
				BarracksChaos_Sound(npc.index, "weapons/scatter_gun_shoot.wav");
				npc.FaceTowards(vecTarget, 30000.0);
				BarracksChaos_Tracer(npc.m_iWearable1, vecTarget);
				BarracksChaos_ColdHit(npc.index, npc.m_iTarget, BarracksChaos_Damage(npc.index, 750.0, 1), DMG_BULLET, BARRACKS_CHAOS_CRYO_CHANCE_RANGED, vecTarget);
			}
		}

		if(npc.m_iState == 1)
			BarrackBody_ThinkMove(npc.index, 275.0, "ACT_MP_STAND_MELEE_ALLCLASS", "ACT_MP_RUN_MELEE_ALLCLASS");
		else
			BarrackBody_ThinkMove(npc.index, 275.0, "ACT_MP_STAND_PRIMARY", "ACT_MP_RUN_PRIMARY", hurt ? (200.0 * 200.0) : 0.0);
	}
}

void BarrackChaosFrostHunter_NPCDeath(int entity)
{
	BarrackChaosFrostHunter npc = view_as<BarrackChaosFrostHunter>(entity);
	BarrackBody_NPCDeath(npc.index);
}
