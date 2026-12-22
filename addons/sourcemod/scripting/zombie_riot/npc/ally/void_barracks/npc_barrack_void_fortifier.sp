#pragma semicolon 1
#pragma newdecls required

static const char g_DeathSounds[][] =
{
	"npc/zombie_poison/pz_die1.wav",
	"npc/zombie_poison/pz_die2.wav"
};

static const char g_MeleeAttackSounds[][] =
{
	"weapons/boxing_gloves_swing1.wav",
	"weapons/boxing_gloves_swing2.wav",
	"weapons/boxing_gloves_swing4.wav"
};

static const char g_MeleeHitSounds[][] =
{
	"mvm/melee_impacts/cbar_hitbod_robo01.wav",
	"mvm/melee_impacts/cbar_hitbod_robo02.wav",
	"mvm/melee_impacts/cbar_hitbod_robo03.wav"
};

void Barracks_Void_Fortifier_Precache()
{
	PrecacheSoundArray(g_DeathSounds);
	PrecacheSoundArray(g_MeleeAttackSounds);
	PrecacheSoundArray(g_MeleeHitSounds);
	PrecacheModel("models/player/heavy.mdl");

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Barracks Voided Expidonsan Fortifier");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_barrack_void_fortifier");
	strcopy(data.Icon, sizeof(data.Icon), "");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Ally;
	data.Func = ClotSummon;
	NPC_Add(data);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3])
{
	return BarrackVoidFortifier(client, vecPos, vecAng);
}

methodmap BarrackVoidFortifier < BarrackBody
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
	
	public BarrackVoidFortifier(int client, float vecPos[3], float vecAng[3])
	{
		BarrackVoidFortifier npc = view_as<BarrackVoidFortifier>(BarrackBody(client, vecPos, vecAng, "800", "models/player/heavy.mdl", STEPTYPE_NORMAL, "0.575", _, "models/pickups/pickup_powerup_strength_arm.mdl"));

		i_NpcWeight[npc.index] = 1;
		KillFeed_SetKillIcon(npc.index, "fists");

		npc.m_iBleedType = BLEEDTYPE_VOID;

		func_NPCOnTakeDamage[npc.index] = BarrackBody_OnTakeDamage;
		func_NPCDeath[npc.index] = BarrackVoidFortifier_NPCDeath;
		func_NPCThink[npc.index] = BarrackVoidFortifier_ClotThink;

		npc.m_flSpeed = 200.0;

		npc.m_iWearable1 = npc.EquipItem("head", "models/workshop/player/items/all_class/bak_teufort_knight/bak_teufort_knight_heavy.mdl");
		npc.m_iWearable2 = npc.EquipItem("head", "models/workshop/player/items/heavy/sf14_heavy_robo_chest/sf14_heavy_robo_chest.mdl");
		npc.m_iWearable3 = npc.EquipItem("head", "models/player/items/heavy/heavy_zombie.mdl");
		npc.m_iWearable4 = npc.EquipItem("head", "models/weapons/c_models/c_boxing_gloves/c_boxing_gloves.mdl");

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

public void BarrackVoidFortifier_ClotThink(int iNPC)
{
	BarrackVoidFortifier npc = view_as<BarrackVoidFortifier>(iNPC);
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
								float damage = Barracks_UnitExtraDamageCalc(npc.index, GetClientOfUserId(npc.OwnerUserId), 2000.0, 0);
								BarracksVoid_Infect(npc.index, target, damage, 0.25);
								SDKHooks_TakeDamage(target, npc.index, client, damage, DMG_CLUB, -1, _, vecHit);
								npc.PlayMeleeHitSound();

								if(BarracksVoid_Killed(target))
								{
									if(GetRandomFloat(0.0, 1.0) < 0.5)
										BarrackVoidFortifier_Armor(npc.index);

									if(GetRandomFloat(0.0, 1.0) < 0.5)
									{
										int owner = GetClientOfUserId(npc.OwnerUserId);
										Explode_Logic_Custom(Barracks_UnitExtraDamageCalc(npc.index, owner, 6000.0, 1), owner, npc.index, -1, vecHit, 150.0, _, 0.8, false, _, _, _, BarrackVoidFortifier_ExplodePost);
									}
								}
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

		BarrackBody_ThinkMove(npc.index, 200.0, "ACT_MP_STAND_MELEE", "ACT_MP_RUN_MELEE");
	}
}

static void BarrackVoidFortifier_ExplodePost(int attacker, int victim, float damage, int weapon)
{
	BarracksVoid_Infect(attacker, victim, damage, 0.25);
}

static void BarrackVoidFortifier_Armor(int entity)
{
	BarrackVoidFortifier npc = view_as<BarrackVoidFortifier>(entity);
	int owner = GetClientOfUserId(npc.OwnerUserId);
	float amount = float(ReturnEntityMaxHealth(entity)) * 0.25;
	float VecSelfNpc[3]; WorldSpaceCenter(entity, VecSelfNpc);

	for(int client = 1; client <= MaxClients; client++)
	{
		if(IsClientInGame(client) && IsPlayerAlive(client) && GetTeam(client) == TFTeam_Red && dieingstate[client] == 0 && TeutonType[client] == TEUTON_NONE)
		{
			float vecAlly[3]; WorldSpaceCenter(client, vecAlly);
			if(GetVectorDistance(vecAlly, VecSelfNpc, true) < (120.0 * 120.0))
				GiveArmorViaPercentage(client, 0.25, 1.0, false, false, owner);
		}
	}

	int ally, a;
	while((ally = FindEntityByNPC(a)) != -1)
	{
		if(!b_NpcHasDied[ally] && !i_NpcIsABuilding[ally] && GetTeam(ally) == TFTeam_Red)
		{
			float vecAlly[3]; WorldSpaceCenter(ally, vecAlly);
			if(GetVectorDistance(vecAlly, VecSelfNpc, true) < (120.0 * 120.0))
				GrantEntityArmor(ally, false, amount / float(ReturnEntityMaxHealth(ally)), 0.66, 0, amount);
		}
	}
}

void BarrackVoidFortifier_NPCDeath(int entity)
{
	BarrackVoidFortifier npc = view_as<BarrackVoidFortifier>(entity);
	BarrackBody_NPCDeath(npc.index);
}
