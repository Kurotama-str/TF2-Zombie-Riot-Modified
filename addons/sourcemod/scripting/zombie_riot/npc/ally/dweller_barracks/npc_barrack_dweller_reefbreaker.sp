#pragma semicolon 1
#pragma newdecls required

static const char g_DeathSounds[][] =
{
	"vo/npc/male01/no01.wav",
	"vo/npc/male01/no02.wav"
};

static const char g_MeleeHitSounds[][] =
{
	"weapons/halloween_boss/knight_axe_hit.wav"
};

static const char g_MeleeAttackSounds[][] =
{
	"weapons/demo_sword_swing1.wav",
	"weapons/demo_sword_swing2.wav",
	"weapons/demo_sword_swing3.wav"
};

void Barracks_Dweller_Reefbreaker_Precache()
{
	PrecacheSoundArray(g_DeathSounds);
	PrecacheSoundArray(g_MeleeHitSounds);
	PrecacheSoundArray(g_MeleeAttackSounds);

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Barracks Dweller Guardian");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_barrack_dweller_reefbreaker");
	strcopy(data.Icon, sizeof(data.Icon), "");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Ally;
	data.Func = ClotSummon;
	NPC_Add(data);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3])
{
	return BarrackDwellerReefbreaker(client, vecPos, vecAng);
}

methodmap BarrackDwellerReefbreaker < BarrackBody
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
	
	public BarrackDwellerReefbreaker(int client, float vecPos[3], float vecAng[3])
	{
		BarrackDwellerReefbreaker npc = view_as<BarrackDwellerReefbreaker>(BarrackBody(client, vecPos, vecAng, "625", COMBINE_CUSTOM_MODEL, STEPTYPE_DWELLER, "0.575", 27.6, "models/pickups/pickup_powerup_strength_arm.mdl"));
		
		SetVariantInt(4);
		AcceptEntityInput(npc.index, "SetBodyGroup");
		
		i_NpcWeight[npc.index] = 1;
		KillFeed_SetKillIcon(npc.index, "nessieclub");
		
		npc.m_iBleedType = BLEEDTYPE_DWELLER;
		
		func_NPCOnTakeDamage[npc.index] = BarrackBody_OnTakeDamage;
		func_NPCDeath[npc.index] = BarrackDwellerReefbreaker_NPCDeath;
		func_NPCThink[npc.index] = BarrackDwellerReefbreaker_ClotThink;
		npc.m_flSpeed = 200.0;
		
		npc.m_iWearable1 = npc.EquipItem("weapon_bone", "models/weapons/c_models/c_golfclub/c_golfclub.mdl");
		SetVariantString("0.529");
		AcceptEntityInput(npc.m_iWearable1, "SetModelScale");
		
		npc.m_iWearable2 = npc.EquipItem("partyhat", "models/workshop/player/items/demo/sf14_deadking_head/sf14_deadking_head.mdl");
		SetVariantString("0.575");
		AcceptEntityInput(npc.m_iWearable2, "SetModelScale");
		
		npc.m_iWearable3 = npc.EquipItem("partyhat", "models/workshop/player/items/demo/sf14_deadking_pauldrons/sf14_deadking_pauldrons.mdl");
		SetVariantString("0.575");
		AcceptEntityInput(npc.m_iWearable3, "SetModelScale");
		
		SetEntityRenderColor(npc.index, 155, 155, 255, 255);
		
		return npc;
	}
}

public void BarrackDwellerReefbreaker_ClotThink(int iNPC)
{
	BarrackDwellerReefbreaker npc = view_as<BarrackDwellerReefbreaker>(iNPC);
	float GameTime = GetGameTime(iNPC);
	if(BarrackBody_ThinkStart(npc.index, GameTime))
	{
		if(SeaFounder_TouchingAbyss(npc.index) && BarracksFloor_UnitAllowed(npc.index, Dweller_Claws))
			ApplyStatusEffect(npc.index, npc.index, "Sea Strength", 1.0);
		
		int client = BarrackBody_ThinkTarget(npc.index, true, GameTime);

		if(npc.m_iTarget > 0)
		{
			float vecTarget[3]; WorldSpaceCenter(npc.m_iTarget, vecTarget );
			float VecSelfNpc[3]; WorldSpaceCenter(npc.index, VecSelfNpc);
			float flDistanceToTarget = GetVectorDistance(vecTarget, VecSelfNpc, true);

			//Target close enough to hit
			if(flDistanceToTarget < NORMAL_ENEMY_MELEE_RANGE_FLOAT_SQUARED || npc.m_flAttackHappenswillhappen)
			{
				if(npc.m_flNextMeleeAttack < GameTime || npc.m_flAttackHappenswillhappen)
				{
					if(!npc.m_flAttackHappenswillhappen)
					{
						npc.m_flNextRangedSpecialAttack = GameTime + 2.0;
						npc.AddGesture("ACT_SEABORN_ATTACK_BESERK_1");
						npc.PlayMeleeSound();
						npc.m_flAttackHappens = GameTime + 0.3;
						npc.m_flAttackHappens_bullshit = GameTime + 0.44;
						npc.m_flNextMeleeAttack = GameTime + ((1.0 / 0.9) * npc.BonusFireRate);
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
								float damage = Barracks_UnitExtraDamageCalc(npc.index, GetClientOfUserId(npc.OwnerUserId), 2350.0, 0);
								SDKHooks_TakeDamage(target, npc.index, client, damage, DMG_CLUB, -1, _, vecHit);
								npc.PlayMeleeHitSound();
								
								if(!IsValidEntity(target) || b_NpcHasDied[target] || GetEntProp(target, Prop_Data, "m_iHealth") <= 0)
									GrantEntityArmor(npc.index, false, 1.0, 0.66, 0, damage * 0.1);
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

		BarrackBody_ThinkMove(npc.index, 200.0, "ACT_IDLE", "ACT_SEABORN_WALK_BESERK");
	}
}

void BarrackDwellerReefbreaker_NPCDeath(int entity)
{
	BarrackDwellerReefbreaker npc = view_as<BarrackDwellerReefbreaker>(entity);
	if(!npc.m_bGib)
		npc.PlayDeathSound();
	
	BarrackBody_NPCDeath(npc.index);
}
