#pragma semicolon 1
#pragma newdecls required

static float ExplodeAt[MAXENTITIES];
static int BlastsLeft[MAXENTITIES];

void Barracks_Chaos_Swordsman_Precache()
{
	PrecacheSound("npc/combine_soldier/vo/gosharpgosharp.wav");
	PrecacheModel(COMBINE_CUSTOM_MODEL);

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Barracks Chaos Swordsman");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_barrack_chaos_swordsman");
	strcopy(data.Icon, sizeof(data.Icon), "");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Ally;
	data.Func = ClotSummon;
	NPC_Add(data);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3])
{
	return BarrackChaosSwordsman(client, vecPos, vecAng);
}

methodmap BarrackChaosSwordsman < BarrackBody
{
	public BarrackChaosSwordsman(int client, float vecPos[3], float vecAng[3])
	{
		BarrackChaosSwordsman npc = view_as<BarrackChaosSwordsman>(BarrackBody(client, vecPos, vecAng, "2500", COMBINE_CUSTOM_MODEL, STEPTYPE_COMBINE, "0.575", _, "models/pickups/pickup_powerup_strength_arm.mdl"));

		i_NpcWeight[npc.index] = 2;
		KillFeed_SetKillIcon(npc.index, "claidheamohmor");

		npc.m_iBleedType = BLEEDTYPE_NORMAL;

		func_NPCOnTakeDamage[npc.index] = BarrackBody_OnTakeDamage;
		func_NPCDeath[npc.index] = BarrackChaosSwordsman_NPCDeath;
		func_NPCThink[npc.index] = BarrackChaosSwordsman_ClotThink;

		npc.m_flSpeed = 250.0;

		npc.m_iWearable1 = npc.EquipItem("weapon_bone", "models/weapons/c_models/c_claymore/c_claymore.mdl");
		SetVariantString("0.8");
		AcceptEntityInput(npc.m_iWearable1, "SetModelScale");
		npc.m_iWearable2 = npc.EquipItem("partyhat", "models/workshop/player/items/engineer/spr17_flash_of_inspiration/spr17_flash_of_inspiration.mdl");
		npc.m_iWearable3 = npc.EquipItem("partyhat", "models/workshop_partner/player/items/pyro/hero_academy_pyro/hero_academy_pyro.mdl");
		SetVariantString("1.25");
		AcceptEntityInput(npc.m_iWearable3, "SetModelScale");

		SetEntityRenderColor(npc.index, 150, 150, 150, 255);
		SetEntityRenderColor(npc.m_iWearable1, 150, 150, 150, 255);
		SetEntityRenderColor(npc.m_iWearable2, 150, 150, 150, 255);
		SetEntityRenderColor(npc.m_iWearable3, 150, 150, 150, 255);

		float flPos[3], flAng[3];
		npc.GetAttachment("eyes", flPos, flAng);
		npc.m_iWearable4 = ParticleEffectAt_Parent(flPos, "unusual_smoking", npc.index, "eyes", {0.0,0.0,0.0});
		npc.m_iWearable5 = ParticleEffectAt_Parent(flPos, "unusual_psychic_eye_white_glow", npc.index, "eyes", {0.0,0.0,-15.0});

		BlastsLeft[npc.index] = 0;

		return npc;
	}
}

public void BarrackChaosSwordsman_ClotThink(int iNPC)
{
	BarrackChaosSwordsman npc = view_as<BarrackChaosSwordsman>(iNPC);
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

		if(BlastsLeft[npc.index])
		{
			if(ExplodeAt[npc.index] < GameTime)
			{
				npc.AddGesture("ACT_PUSH_PLAYER");
				BarracksChaos_SelfExplode(npc.index, BarracksChaos_Damage(npc.index, 5000.0, 1), 150.0);
				ExplodeAt[npc.index] = GameTime + 0.4;

				if(--BlastsLeft[npc.index] == 0)
				{
					SmiteNpcToDeath(npc.index);
					return;
				}
			}
		}
		else if(flDistanceToTarget < NORMAL_ENEMY_MELEE_RANGE_FLOAT_SQUARED && BarracksChaos_HealthRatio(npc.index) < 0.25)
		{
			EmitSoundToAll("npc/combine_soldier/vo/gosharpgosharp.wav", npc.index, SNDCHAN_VOICE, 75, _, 0.7);
			BlastsLeft[npc.index] = 4;
			ExplodeAt[npc.index] = GameTime + 0.6;
			BarracksChaos_KamikazeResist(npc.index);
		}
		else
		{
			float vecHit[3];
			int target = BarracksChaos_Melee(npc, GameTime, flDistanceToTarget < NORMAL_ENEMY_MELEE_RANGE_FLOAT_SQUARED, 1.0, "ACT_MELEE_ATTACK_SWING_GESTURE", "weapons/demo_sword_swing1.wav", vecHit);
			if(target)
			{
				float damage = BarracksChaos_Damage(npc.index, 7000.0, 0);
				BarracksChaos_Sound(npc.index, "weapons/blade_slice_2.wav");
				BarracksChaos_Hit(npc.index, target, damage, DMG_CLUB, BARRACKS_CHAOS_MELEE, vecHit);
			}
		}

		BarrackBody_ThinkMove(npc.index, 250.0, "ACT_IDLE", "ACT_RUN");
	}
}

void BarrackChaosSwordsman_NPCDeath(int entity)
{
	BarrackChaosSwordsman npc = view_as<BarrackChaosSwordsman>(entity);
	BarrackBody_NPCDeath(npc.index);
}
