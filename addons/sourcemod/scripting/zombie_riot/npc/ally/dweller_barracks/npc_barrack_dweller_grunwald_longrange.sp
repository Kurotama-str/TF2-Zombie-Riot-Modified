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

void Barracks_Dweller_GrunwaldLongrange_Precache()
{
	PrecacheSoundArray(g_DeathSounds);
	PrecacheSoundArray(g_RangedAttackSounds);

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Barracks Sea Archer");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_barrack_dweller_grunwald_longrange");
	strcopy(data.Icon, sizeof(data.Icon), "");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Ally;
	data.Func = ClotSummon;
	NPC_Add(data);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3])
{
	return BarrackDwellerGrunwaldLongrange(client, vecPos, vecAng);
}

methodmap BarrackDwellerGrunwaldLongrange < BarrackBody
{
	public void PlayDeathSound()
	{
		EmitSoundToAll(g_DeathSounds[GetRandomInt(0, sizeof(g_DeathSounds) - 1)], this.index, SNDCHAN_VOICE, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
	}
	public void PlayRangedSound()
	{
		EmitSoundToAll(g_RangedAttackSounds[GetRandomInt(0, sizeof(g_RangedAttackSounds) - 1)], this.index, _, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
	}
	
	public BarrackDwellerGrunwaldLongrange(int client, float vecPos[3], float vecAng[3])
	{
		BarrackDwellerGrunwaldLongrange npc = view_as<BarrackDwellerGrunwaldLongrange>(BarrackBody(client, vecPos, vecAng, "100", COMBINE_CUSTOM_MODEL, STEPTYPE_DWELLER, "0.575", 27.5, "models/pickups/pickup_powerup_precision.mdl"));
		
		SetVariantInt(4);
		AcceptEntityInput(npc.index, "SetBodyGroup");
		
		i_NpcWeight[npc.index] = 1;
		KillFeed_SetKillIcon(npc.index, "huntsman");
		
		npc.m_iBleedType = BLEEDTYPE_DWELLER;
		
		func_NPCOnTakeDamage[npc.index] = BarrackBody_OnTakeDamage;
		func_NPCDeath[npc.index] = BarrackDwellerGrunwaldLongrange_NPCDeath;
		func_NPCThink[npc.index] = BarrackDwellerGrunwaldLongrange_ClotThink;
		func_NPCAnimEvent[npc.index] = BarrackDwellerGrunwaldLongrange_HandleAnimEvent;
		
		npc.m_flSpeed = 220.0;
		
		npc.m_iWearable1 = npc.EquipItem("weapon_bone", "models/weapons/c_models/c_bow/c_bow.mdl");
		SetVariantString("0.65");
		AcceptEntityInput(npc.m_iWearable1, "SetModelScale");
		
		npc.m_iWearable2 = npc.EquipItem("weapon_bone", "models/workshop/player/items/scout/spr17_the_lightning_lid/spr17_the_lightning_lid.mdl");
		SetVariantString("0.65");
		AcceptEntityInput(npc.m_iWearable2, "SetModelScale");
		
		SetEntityRenderColor(npc.index, 155, 155, 255, 255);
		SetEntityRenderColor(npc.m_iWearable1, 155, 155, 255, 255);
		SetEntityRenderColor(npc.m_iWearable2, 155, 155, 255, 255);
		
		return npc;
	}
}

public void BarrackDwellerGrunwaldLongrange_ClotThink(int iNPC)
{
	BarrackDwellerGrunwaldLongrange npc = view_as<BarrackDwellerGrunwaldLongrange>(iNPC);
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

			if(flDistanceToTarget < 160000.0)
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
						npc.AddGesture("ACT_LONGBOW_ATTACK");
						
						npc.m_flNextMeleeAttack = GameTime + ((2.0 / 1.05) * npc.BonusFireRate);
						npc.m_flReloadDelay = GameTime + ((1.0 / 1.05) * npc.BonusFireRate);
					}
				}
			}
		}

		BarrackBody_ThinkMove(npc.index, 220.0, "ACT_CUSTOM_IDLE_BOW", "ACT_LONGBOW_WALK", 145000.0);
	}
}

void BarrackDwellerGrunwaldLongrange_HandleAnimEvent(int entity, int event)
{
	if(event == 1001)
	{
		BarrackDwellerGrunwaldLongrange npc = view_as<BarrackDwellerGrunwaldLongrange>(entity);
		
		if(IsValidEnemy(npc.index, npc.m_iTarget))
		{
			float vecTarget[3]; WorldSpaceCenter(npc.m_iTarget, vecTarget );
			npc.FaceTowards(vecTarget, 30000.0);
			
			npc.PlayRangedSound();
			npc.FireArrow(vecTarget, Barracks_UnitExtraDamageCalc(npc.index, GetClientOfUserId(npc.OwnerUserId), 450.0, 1), 1200.0, _, _, _, GetClientOfUserId(npc.OwnerUserId));
		}
	}
}

void BarrackDwellerGrunwaldLongrange_NPCDeath(int entity)
{
	BarrackDwellerGrunwaldLongrange npc = view_as<BarrackDwellerGrunwaldLongrange>(entity);
	if(!npc.m_bGib)
		npc.PlayDeathSound();
	
	BarrackBody_NPCDeath(npc.index);
}
