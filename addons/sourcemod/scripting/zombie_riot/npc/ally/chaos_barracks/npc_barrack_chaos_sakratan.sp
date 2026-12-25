#pragma semicolon 1
#pragma newdecls required

static float ExplodeAt[MAXENTITIES];

void Barracks_Chaos_Sakratan_Precache()
{
	PrecacheSound("vo/demoman_specialcompleted12.mp3");
	PrecacheModel("models/player/demo.mdl");

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Barracks Sakratan");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_barrack_chaos_sakratan");
	strcopy(data.Icon, sizeof(data.Icon), "");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Ally;
	data.Func = ClotSummon;
	NPC_Add(data);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3])
{
	return BarrackChaosSakratan(client, vecPos, vecAng);
}

methodmap BarrackChaosSakratan < BarrackBody
{
	public BarrackChaosSakratan(int client, float vecPos[3], float vecAng[3])
	{
		BarrackChaosSakratan npc = view_as<BarrackChaosSakratan>(BarrackBody(client, vecPos, vecAng, "300", "models/player/demo.mdl", STEPTYPE_NORMAL, "0.575", _, "models/pickups/pickup_powerup_knockout.mdl"));

		i_NpcWeight[npc.index] = 1;
		KillFeed_SetKillIcon(npc.index, "ullapool_caber");

		npc.m_iBleedType = BLEEDTYPE_NORMAL;

		func_NPCOnTakeDamage[npc.index] = BarrackBody_OnTakeDamage;
		func_NPCDeath[npc.index] = BarrackChaosSakratan_NPCDeath;
		func_NPCThink[npc.index] = BarrackChaosSakratan_ClotThink;

		npc.m_flSpeed = 175.0;

		npc.m_iWearable1 = npc.EquipItem("head", "models/workshop/weapons/c_models/c_caber/c_caber.mdl");
		npc.m_iWearable2 = npc.EquipItem("head", "models/player/items/demo/demo_sultan_hat.mdl");
		npc.m_iWearable3 = npc.EquipItem("head", "models/workshop/player/items/all_class/sum20_spectre_cles_style2/sum20_spectre_cles_style2_demo.mdl");
		npc.m_iWearable4 = npc.EquipItem("head", "models/workshop/player/items/demo/sum19_dynamite_abs/sum19_dynamite_abs.mdl");
		npc.m_iWearable5 = npc.EquipItem("head", "models/workshop/player/items/all_class/short2014_all_mercs_mask/short2014_all_mercs_mask_demo.mdl");

		SetEntProp(npc.index, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable1, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable2, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable3, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable4, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable5, Prop_Send, "m_nSkin", 1);

		ExplodeAt[npc.index] = 0.0;

		return npc;
	}
}

public void BarrackChaosSakratan_ClotThink(int iNPC)
{
	BarrackChaosSakratan npc = view_as<BarrackChaosSakratan>(iNPC);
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
				BarracksChaos_SelfExplode(npc.index, BarracksChaos_Damage(npc.index, 1500.0, 0), 100.0);
				SmiteNpcToDeath(npc.index);
				return;
			}
		}
		else if(flDistanceToTarget < NORMAL_ENEMY_MELEE_RANGE_FLOAT_SQUARED)
		{
			npc.AddGesture("ACT_MP_ATTACK_STAND_MELEE");
			// "Kablooie!", high pitched
			EmitSoundToAll("vo/demoman_specialcompleted12.mp3", npc.index, SNDCHAN_VOICE, 75, _, 0.7, 140);
			ExplodeAt[npc.index] = GameTime + 0.5;
			BarracksChaos_KamikazeResist(npc.index);
		}

		BarrackBody_ThinkMove(npc.index, 175.0, "ACT_MP_STAND_MELEE", "ACT_MP_RUN_MELEE");
	}
}

void BarrackChaosSakratan_NPCDeath(int entity)
{
	BarrackChaosSakratan npc = view_as<BarrackChaosSakratan>(entity);
	BarrackBody_NPCDeath(npc.index);
}
