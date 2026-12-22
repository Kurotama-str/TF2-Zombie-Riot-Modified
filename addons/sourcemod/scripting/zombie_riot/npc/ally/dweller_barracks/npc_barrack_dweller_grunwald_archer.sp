#pragma semicolon 1
#pragma newdecls required

static const char g_DeathSounds[][] =
{
	"vo/npc/male01/no01.wav",
	"vo/npc/male01/no02.wav"
};

static const char g_RangedAttackSounds[][] =
{
	"weapons/bow_shoot.wav"
};

void Barracks_Dweller_GrunwaldArcher_Precache()
{
	PrecacheSoundArray(g_DeathSounds);
	PrecacheSoundArray(g_RangedAttackSounds);

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Barracks Sea Crossbowman");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_barrack_dweller_grunwald_archer");
	strcopy(data.Icon, sizeof(data.Icon), "");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Ally;
	data.Func = ClotSummon;
	NPC_Add(data);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3])
{
	return BarrackDwellerGrunwaldArcher(client, vecPos, vecAng);
}

methodmap BarrackDwellerGrunwaldArcher < BarrackBody
{
	public void PlayDeathSound()
	{
		EmitSoundToAll(g_DeathSounds[GetRandomInt(0, sizeof(g_DeathSounds) - 1)], this.index, SNDCHAN_VOICE, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
	}
	public void PlayRangedSound()
	{
		EmitSoundToAll(g_RangedAttackSounds[GetRandomInt(0, sizeof(g_RangedAttackSounds) - 1)], this.index, _, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
	}
	
	public BarrackDwellerGrunwaldArcher(int client, float vecPos[3], float vecAng[3])
	{
		BarrackDwellerGrunwaldArcher npc = view_as<BarrackDwellerGrunwaldArcher>(BarrackBody(client, vecPos, vecAng, "150", COMBINE_CUSTOM_MODEL, STEPTYPE_DWELLER, "0.575", 27.5, "models/pickups/pickup_powerup_precision.mdl"));
		
		SetVariantInt(4);
		AcceptEntityInput(npc.index, "SetBodyGroup");
		
		i_NpcWeight[npc.index] = 1;
		KillFeed_SetKillIcon(npc.index, "huntsman");
		
		npc.m_iBleedType = BLEEDTYPE_DWELLER;
		
		func_NPCOnTakeDamage[npc.index] = BarrackBody_OnTakeDamage;
		func_NPCDeath[npc.index] = BarrackDwellerGrunwaldArcher_NPCDeath;
		func_NPCThink[npc.index] = BarrackDwellerGrunwaldArcher_ClotThink;
		func_NPCAnimEvent[npc.index] = BarrackDwellerGrunwaldArcher_HandleAnimEvent;
		
		npc.m_flSpeed = 250.0;
		
		npc.m_iWearable1 = npc.EquipItem("weapon_bone", "models/workshop/weapons/c_models/c_crusaders_crossbow/c_crusaders_crossbow.mdl");
		SetVariantString("0.4");
		AcceptEntityInput(npc.m_iWearable1, "SetModelScale");
		
		npc.m_iWearable2 = npc.EquipItem("partyhat", "models/workshop/player/items/demo/sum19_backbreakers_skullcracker/sum19_backbreakers_skullcracker.mdl");
		SetVariantString("0.675");
		AcceptEntityInput(npc.m_iWearable2, "SetModelScale");
		
		SetEntityRenderColor(npc.index, 155, 155, 255, 255);
		SetEntityRenderColor(npc.m_iWearable1, 155, 155, 255, 255);
		SetEntityRenderColor(npc.m_iWearable2, 155, 155, 255, 255);
		
		return npc;
	}
}

public void BarrackDwellerGrunwaldArcher_ClotThink(int iNPC)
{
	BarrackDwellerGrunwaldArcher npc = view_as<BarrackDwellerGrunwaldArcher>(iNPC);
	float GameTime = GetGameTime(iNPC);
	if(BarrackBody_ThinkStart(npc.index, GameTime))
	{
		if(SeaFounder_TouchingAbyss(npc.index) && BarracksFloor_UnitAllowed(npc.index, Dweller_Claws))
			ApplyStatusEffect(npc.index, npc.index, "Sea Strength", 1.0);
		
		BarrackBody_ThinkTarget(npc.index, true, GameTime);

		if(npc.m_iTarget > 0)
		{
			float vecTarget[3]; WorldSpaceCenter(npc.m_iTarget, vecTarget );
			float VecSelfNpc[3]; WorldSpaceCenter(npc.index, VecSelfNpc);
			float flDistanceToTarget = GetVectorDistance(vecTarget, VecSelfNpc, true);

			if(flDistanceToTarget < 170000.0)
			{
				int Enemy_I_See = Can_I_See_Enemy(npc.index, npc.m_iTarget);
				//Target close enough to hit
				if(IsValidEnemy(npc.index, Enemy_I_See))
				{
					//Can we attack right now?
					if(npc.m_flNextMeleeAttack < GameTime)
					{
						npc.m_flSpeed = 0.0;
						npc.FaceTowards(vecTarget, 30000.0);
						//Play attack anim
						npc.AddGesture("ACT_SEABORN_ATTACK_RANGED_1");
						
						npc.m_flNextMeleeAttack = GameTime + ((3.0 / 1.05) * npc.BonusFireRate);
						npc.m_flReloadDelay = GameTime + ((0.7 / 1.05) * npc.BonusFireRate);
					}
				}
			}
		}

		BarrackBody_ThinkMove(npc.index, 250.0, "ACT_CUSTOM_IDLE_CROSSBOW", "ACT_SEABORN_WALK_RANGED", 155000.0);
	}
}

void BarrackDwellerGrunwaldArcher_HandleAnimEvent(int entity, int event)
{
	if(event == 1001)
	{
		BarrackDwellerGrunwaldArcher npc = view_as<BarrackDwellerGrunwaldArcher>(entity);
		
		if(IsValidEnemy(npc.index, npc.m_iTarget))
		{
			float vecTarget[3]; PredictSubjectPositionForProjectiles(npc, npc.m_iTarget, 1200.0,_, vecTarget);
			npc.FaceTowards(vecTarget, 30000.0);
			
			npc.PlayRangedSound();
			npc.FireArrow(vecTarget, Barracks_UnitExtraDamageCalc(npc.index, GetClientOfUserId(npc.OwnerUserId), 720.0, 1), 1200.0, _, _, _, GetClientOfUserId(npc.OwnerUserId));
		}
	}
}

void BarrackDwellerGrunwaldArcher_NPCDeath(int entity)
{
	BarrackDwellerGrunwaldArcher npc = view_as<BarrackDwellerGrunwaldArcher>(entity);
	if(!npc.m_bGib)
		npc.PlayDeathSound();
	
	BarrackBody_NPCDeath(npc.index);
}
