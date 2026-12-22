#pragma semicolon 1
#pragma newdecls required

static const char g_DeathSounds[][] =
{
	"npc/zombie_poison/pz_die1.wav",
	"npc/zombie_poison/pz_die2.wav"
};

static const char g_MeleeAttackSounds[][] =
{
	"weapons/pickaxe_swing1.wav",
	"weapons/pickaxe_swing2.wav",
	"weapons/pickaxe_swing3.wav"
};

static const char g_MeleeHitSounds[][] =
{
	"weapons/cleaver_hit_02.wav",
	"weapons/cleaver_hit_03.wav",
	"weapons/cleaver_hit_05.wav"
};

void Barracks_Void_HostingBlob_Precache()
{
	PrecacheSoundArray(g_DeathSounds);
	PrecacheSoundArray(g_MeleeAttackSounds);
	PrecacheSoundArray(g_MeleeHitSounds);
	PrecacheModel("models/player/pyro.mdl");

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Barracks Hosting Blob");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_barrack_void_hostingblob");
	strcopy(data.Icon, sizeof(data.Icon), "");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Ally;
	data.Func = ClotSummon;
	NPC_Add(data);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3])
{
	return BarrackVoidHostingBlob(client, vecPos, vecAng);
}

methodmap BarrackVoidHostingBlob < BarrackBody
{
	public void PlayDeathSound()
	{
		EmitSoundToAll(g_DeathSounds[GetRandomInt(0, sizeof(g_DeathSounds) - 1)], this.index, SNDCHAN_VOICE, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
	}
	public void PlayMeleeSound()
	{
		EmitSoundToAll(g_MeleeAttackSounds[GetRandomInt(0, sizeof(g_MeleeAttackSounds) - 1)], this.index, SNDCHAN_AUTO, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
	}
	public void PlayMeleeHitSound()
	{
		EmitSoundToAll(g_MeleeHitSounds[GetRandomInt(0, sizeof(g_MeleeHitSounds) - 1)], this.index, SNDCHAN_AUTO, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
	}
	
	public BarrackVoidHostingBlob(int client, float vecPos[3], float vecAng[3])
	{
		BarrackVoidHostingBlob npc = view_as<BarrackVoidHostingBlob>(BarrackBody(client, vecPos, vecAng, "300", "models/player/pyro.mdl", STEPTYPE_NORMAL, "0.575", _, "models/pickups/pickup_powerup_strength_arm.mdl"));

		i_NpcWeight[npc.index] = 1;
		KillFeed_SetKillIcon(npc.index, "fireaxe");

		npc.m_iBleedType = BLEEDTYPE_VOID;

		func_NPCOnTakeDamage[npc.index] = BarrackBody_OnTakeDamage;
		func_NPCDeath[npc.index] = BarrackVoidHostingBlob_NPCDeath;
		func_NPCThink[npc.index] = BarrackVoidHostingBlob_ClotThink;

		npc.m_flSpeed = 160.0;

		npc.m_iWearable1 = npc.EquipItem("head", "models/player/items/pyro/pyro_brainhead_s1.mdl");
		npc.m_iWearable2 = npc.EquipItem("head", "models/workshop/player/items/medic/hw2013_ramses_regalia/hw2013_ramses_regalia.mdl");
		npc.m_iWearable3 = npc.EquipItem("head", "models/player/items/pyro/pyro_zombie.mdl");

		SetEntProp(npc.index, Prop_Send, "m_nSkin", 1);
		SetEntityRenderColor(npc.index, 200, 0, 200, 255);
		SetEntProp(npc.m_iWearable1, Prop_Send, "m_nSkin", 1);
		SetEntityRenderColor(npc.m_iWearable1, 200, 0, 200, 255);
		SetEntProp(npc.m_iWearable2, Prop_Send, "m_nSkin", 1);
		SetEntityRenderColor(npc.m_iWearable2, 200, 0, 200, 255);
		SetEntProp(npc.m_iWearable3, Prop_Send, "m_nSkin", 1);
		SetEntityRenderColor(npc.m_iWearable3, 200, 0, 200, 255);

		return npc;
	}
}

public void BarrackVoidHostingBlob_ClotThink(int iNPC)
{
	BarrackVoidHostingBlob npc = view_as<BarrackVoidHostingBlob>(iNPC);
	float GameTime = GetGameTime(iNPC);
	if(BarrackBody_ThinkStart(npc.index, GameTime))
	{
		int client = BarrackBody_ThinkTarget(npc.index, true, GameTime);

		if(npc.m_iTarget > 0)
		{
			float vecTarget[3]; WorldSpaceCenter(npc.m_iTarget, vecTarget);
			float VecSelfNpc[3]; WorldSpaceCenter(npc.index, VecSelfNpc);
			float flDistanceToTarget = GetVectorDistance(vecTarget, VecSelfNpc, true);

			if(flDistanceToTarget < NORMAL_ENEMY_MELEE_RANGE_FLOAT_SQUARED || npc.m_flAttackHappenswillhappen)
			{
				if(npc.m_flNextMeleeAttack < GameTime || npc.m_flAttackHappenswillhappen)
				{
					if(!npc.m_flAttackHappenswillhappen)
					{
						npc.m_flNextRangedSpecialAttack = GameTime + 2.0;
						npc.AddGesture("ACT_MP_ATTACK_STAND_MELEE");
						npc.PlayMeleeSound();
						npc.m_flAttackHappens = GameTime + 0.25;
						npc.m_flAttackHappens_bullshit = GameTime + 0.39;
						npc.m_flNextMeleeAttack = GameTime + (1.0 * npc.BonusFireRate);
						npc.m_flAttackHappenswillhappen = true;
					}

					if(npc.m_flAttackHappens < GameTime && npc.m_flAttackHappens_bullshit >= GameTime && npc.m_flAttackHappenswillhappen)
					{
						Handle swingTrace;
						npc.FaceTowards(vecTarget, 20000.0);
						if(npc.DoSwingTrace(swingTrace, npc.m_iTarget))
						{
							int target = TR_GetEntityIndex(swingTrace);

							float vecHit[3];
							TR_GetEndPosition(vecHit, swingTrace);

							if(target > 0)
							{
								float damage = Barracks_UnitExtraDamageCalc(npc.index, GetClientOfUserId(npc.OwnerUserId), 400.0, 0);
								BarracksVoid_Infect(npc.index, target, damage, 0.1);
								SDKHooks_TakeDamage(target, npc.index, client, damage, DMG_CLUB, -1, _, vecHit);
								npc.PlayMeleeHitSound();
							}
						}
						delete swingTrace;
						npc.m_flAttackHappenswillhappen = false;
					}
					else if(npc.m_flAttackHappens_bullshit < GameTime && npc.m_flAttackHappenswillhappen)
					{
						npc.m_flAttackHappenswillhappen = false;
					}
				}
			}
		}

		BarrackBody_ThinkMove(npc.index, 160.0, "ACT_MP_STAND_MELEE", "ACT_MP_RUN_MELEE");
	}
}

void BarrackVoidHostingBlob_NPCDeath(int entity)
{
	BarrackVoidHostingBlob npc = view_as<BarrackVoidHostingBlob>(entity);
	BarrackBody_NPCDeath(npc.index);
}
