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

void Barracks_Void_Pollutor_Precache()
{
	PrecacheSoundArray(g_DeathSounds);
	PrecacheSoundArray(g_MeleeAttackSounds);
	PrecacheSoundArray(g_MeleeHitSounds);
	PrecacheModel("models/player/engineer.mdl");

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Barracks Blood Pollutor");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_barrack_void_pollutor");
	strcopy(data.Icon, sizeof(data.Icon), "");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Ally;
	data.Func = ClotSummon;
	NPC_Add(data);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3])
{
	return BarrackVoidPollutor(client, vecPos, vecAng);
}

methodmap BarrackVoidPollutor < BarrackBody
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
	
	public BarrackVoidPollutor(int client, float vecPos[3], float vecAng[3])
	{
		BarrackVoidPollutor npc = view_as<BarrackVoidPollutor>(BarrackBody(client, vecPos, vecAng, "190", "models/player/engineer.mdl", STEPTYPE_NORMAL, "0.575", _, "models/pickups/pickup_powerup_strength_arm.mdl"));

		i_NpcWeight[npc.index] = 1;
		KillFeed_SetKillIcon(npc.index, "boston_basher");

		npc.m_iBleedType = BLEEDTYPE_VOID;

		func_NPCOnTakeDamage[npc.index] = BarrackBody_OnTakeDamage;
		func_NPCDeath[npc.index] = BarrackVoidPollutor_NPCDeath;
		func_NPCThink[npc.index] = BarrackVoidPollutor_ClotThink;

		npc.m_flSpeed = 150.0;

		npc.m_iWearable1 = npc.EquipItem("head", "models/workshop/player/items/demo/hw2013_the_parasight/hw2013_the_parasight.mdl");
		npc.m_iWearable2 = npc.EquipItem("head", "models/workshop/player/items/spy/hw2013_foul_cowl/hw2013_foul_cowl.mdl");
		npc.m_iWearable3 = npc.EquipItem("head", "models/player/items/engineer/engineer_zombie.mdl");
		npc.m_iWearable4 = npc.EquipItem("head", "models/workshop/weapons/c_models/c_boston_basher/c_boston_basher.mdl");

		SetEntProp(npc.index, Prop_Send, "m_nSkin", 1);
		SetEntityRenderColor(npc.index, 200, 0, 200, 255);
		SetEntProp(npc.m_iWearable1, Prop_Send, "m_nSkin", 1);
		SetEntityRenderColor(npc.m_iWearable1, 200, 0, 200, 255);
		SetEntProp(npc.m_iWearable2, Prop_Send, "m_nSkin", 1);
		SetEntityRenderColor(npc.m_iWearable2, 200, 0, 200, 255);
		SetEntProp(npc.m_iWearable3, Prop_Send, "m_nSkin", 1);
		SetEntityRenderColor(npc.m_iWearable3, 200, 0, 200, 255);
		SetEntProp(npc.m_iWearable4, Prop_Send, "m_nSkin", 1);
		SetEntityRenderColor(npc.m_iWearable4, 200, 0, 200, 255);

		return npc;
	}
}

public void BarrackVoidPollutor_ClotThink(int iNPC)
{
	BarrackVoidPollutor npc = view_as<BarrackVoidPollutor>(iNPC);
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
								float damage = Barracks_UnitExtraDamageCalc(npc.index, GetClientOfUserId(npc.OwnerUserId), 250.0, 0);
								BarracksVoid_Infect(npc.index, target, damage, 0.2);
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

		BarrackBody_ThinkMove(npc.index, 150.0, "ACT_MP_STAND_MELEE", "ACT_MP_RUN_MELEE");
	}
}

void BarrackVoidPollutor_NPCDeath(int entity)
{
	BarrackVoidPollutor npc = view_as<BarrackVoidPollutor>(entity);
	BarrackBody_NPCDeath(npc.index);
}
