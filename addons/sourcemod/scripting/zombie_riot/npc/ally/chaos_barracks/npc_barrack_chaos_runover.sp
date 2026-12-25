#pragma semicolon 1
#pragma newdecls required

static float ExplodeAt[MAXENTITIES];

void Barracks_Chaos_Runover_Precache()
{
	PrecacheSound("vo/demoman_specialcompleted11.mp3");
	PrecacheModel("models/player/demo.mdl");

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Barracks Runover");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_barrack_chaos_runover");
	strcopy(data.Icon, sizeof(data.Icon), "");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Ally;
	data.Func = ClotSummon;
	NPC_Add(data);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3])
{
	return BarrackChaosRunover(client, vecPos, vecAng);
}

methodmap BarrackChaosRunover < BarrackBody
{
	public BarrackChaosRunover(int client, float vecPos[3], float vecAng[3])
	{
		BarrackChaosRunover npc = view_as<BarrackChaosRunover>(BarrackBody(client, vecPos, vecAng, "550", "models/player/demo.mdl", STEPTYPE_NORMAL, "0.575", _, "models/pickups/pickup_powerup_knockout.mdl"));

		i_NpcWeight[npc.index] = 1;
		KillFeed_SetKillIcon(npc.index, "claymore");

		npc.m_iBleedType = BLEEDTYPE_NORMAL;

		func_NPCOnTakeDamage[npc.index] = BarrackBody_OnTakeDamage;
		func_NPCDeath[npc.index] = BarrackChaosRunover_NPCDeath;
		func_NPCThink[npc.index] = BarrackChaosRunover_ClotThink;

		npc.m_flSpeed = 280.0;

		npc.m_iWearable1 = npc.EquipItem("head", "models/weapons/c_models/c_claymore/c_claymore.mdl");
		npc.m_iWearable2 = npc.EquipItem("head", "models/workshop/player/items/all_class/hwn2023_clowns_coverup/hwn2023_clowns_coverup_demo.mdl");
		npc.m_iWearable3 = npc.EquipItem("head", "models/workshop/player/items/demo/hwn2022_nightbane_brim/hwn2022_nightbane_brim.mdl");
		npc.m_iWearable4 = npc.EquipItem("head", "models/workshop/player/items/all_class/sbox2014_toowoomba_tunic/sbox2014_toowoomba_tunic_demo.mdl");

		SetEntProp(npc.index, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable1, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable2, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable3, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable4, Prop_Send, "m_nSkin", 1);

		ExplodeAt[npc.index] = 0.0;

		return npc;
	}
}

public void BarrackChaosRunover_ClotThink(int iNPC)
{
	BarrackChaosRunover npc = view_as<BarrackChaosRunover>(iNPC);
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

		if(ExplodeAt[npc.index])
		{
			if(ExplodeAt[npc.index] < GameTime)
			{
				BarracksChaos_SelfExplode(npc.index, BarracksChaos_Damage(npc.index, 5000.0, 1), 150.0);
				SmiteNpcToDeath(npc.index);
				return;
			}
		}
		else if(flDistanceToTarget < NORMAL_ENEMY_MELEE_RANGE_FLOAT_SQUARED && BarracksChaos_HealthRatio(npc.index) < 0.25)
		{
			npc.AddGesture("ACT_MP_ATTACK_STAND_ITEM1");
			EmitSoundToAll("vo/demoman_specialcompleted11.mp3", npc.index, SNDCHAN_VOICE, 75, _, 0.7);
			ExplodeAt[npc.index] = GameTime + 1.0;
			BarracksChaos_KamikazeResist(npc.index);
		}
		else
		{
			float vecHit[3];
			int target = BarracksChaos_Melee(npc, GameTime, flDistanceToTarget < NORMAL_ENEMY_MELEE_RANGE_FLOAT_SQUARED, 1.0 / BarracksChaos_Berserk(npc.index), "ACT_MP_ATTACK_STAND_ITEM1", "weapons/demo_sword_swing1.wav", vecHit);
			if(target)
			{
				float damage = BarracksChaos_Damage(npc.index, 1500.0, 0);
				BarracksChaos_Sound(npc.index, "weapons/blade_slice_2.wav");
				BarracksChaos_Hit(npc.index, target, damage, DMG_CLUB, BARRACKS_CHAOS_MELEE, vecHit);
			}
		}

		BarrackBody_ThinkMove(npc.index, 280.0, "ACT_MP_STAND_ITEM1", "ACT_MP_RUN_ITEM1");
	}
}

void BarrackChaosRunover_NPCDeath(int entity)
{
	BarrackChaosRunover npc = view_as<BarrackChaosRunover>(entity);
	BarrackBody_NPCDeath(npc.index);
}
