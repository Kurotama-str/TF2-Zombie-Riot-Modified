#pragma semicolon 1
#pragma newdecls required

static const char g_DeathSounds[][] =
{
	"vo/npc/male01/no01.wav",
	"vo/npc/male01/no02.wav"
};

static const char g_RangedAttackSounds[][] =
{
	"weapons/capper_shoot.wav"
};

void Barracks_Dweller_Caster_Precache()
{
	PrecacheSoundArray(g_DeathSounds);
	PrecacheSoundArray(g_RangedAttackSounds);

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Barracks Sea Caster");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_barrack_dweller_caster");
	strcopy(data.Icon, sizeof(data.Icon), "");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Ally;
	data.Func = ClotSummon;
	NPC_Add(data);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3])
{
	return BarrackDwellerCaster(client, vecPos, vecAng);
}

methodmap BarrackDwellerCaster < BarrackBody
{
	public void PlayDeathSound()
	{
		EmitSoundToAll(g_DeathSounds[GetRandomInt(0, sizeof(g_DeathSounds) - 1)], this.index, SNDCHAN_VOICE, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
	}
	public void PlayRangedSound()
	{
		EmitSoundToAll(g_RangedAttackSounds[GetRandomInt(0, sizeof(g_RangedAttackSounds) - 1)], this.index, SNDCHAN_VOICE, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME, 80);
	}
	
	public BarrackDwellerCaster(int client, float vecPos[3], float vecAng[3])
	{
		BarrackDwellerCaster npc = view_as<BarrackDwellerCaster>(BarrackBody(client, vecPos, vecAng, "200", COMBINE_CUSTOM_MODEL, STEPTYPE_DWELLER, "0.575", 27.5, "models/pickups/pickup_powerup_precision.mdl"));
		
		SetVariantInt(4);
		AcceptEntityInput(npc.index, "SetBodyGroup");
		
		i_NpcWeight[npc.index] = 1;
		KillFeed_SetKillIcon(npc.index, "merasmus_zap");
		
		npc.m_iBleedType = BLEEDTYPE_DWELLER;
		
		func_NPCOnTakeDamage[npc.index] = BarrackBody_OnTakeDamage;
		func_NPCDeath[npc.index] = BarrackDwellerCaster_NPCDeath;
		func_NPCThink[npc.index] = BarrackDwellerCaster_ClotThink;
		
		npc.m_flSpeed = 260.0;
		
		npc.m_iWearable1 = npc.EquipItem("weapon_bone", "models/workshop_partner/weapons/c_models/c_tw_eagle/c_tw_eagle.mdl");
		SetVariantString("0.35");
		AcceptEntityInput(npc.m_iWearable1, "SetModelScale");
		
		npc.m_iWearable2 = npc.EquipItem("partyhat", "models/player/items/all_class/trn_wiz_hat_spy.mdl");
		SetVariantString("0.625");
		AcceptEntityInput(npc.m_iWearable2, "SetModelScale");
		
		SetEntityRenderColor(npc.index, 155, 155, 255, 255);
		SetEntityRenderColor(npc.m_iWearable2, 155, 155, 255, 255);
		
		return npc;
	}
}

public void BarrackDwellerCaster_ClotThink(int iNPC)
{
	BarrackDwellerCaster npc = view_as<BarrackDwellerCaster>(iNPC);
	float GameTime = GetGameTime(iNPC);
	if(BarrackBody_ThinkStart(npc.index, GameTime))
	{
		if(SeaFounder_TouchingAbyss(npc.index) && BarracksFloor_UnitAllowed(npc.index, Dweller_Claws))
			ApplyStatusEffect(npc.index, npc.index, "Sea Strength", 1.0);
		
		BarrackBody_ThinkTarget(npc.index, true, GameTime);
		int PrimaryThreatIndex = npc.m_iTarget;
		if(PrimaryThreatIndex > 0)
		{
			float vecTarget[3]; WorldSpaceCenter(PrimaryThreatIndex, vecTarget);
			float VecSelfNpc[3]; WorldSpaceCenter(npc.index, VecSelfNpc);
			float flDistanceToTarget = GetVectorDistance(vecTarget, VecSelfNpc, true);

			if(flDistanceToTarget < 180000.0)
			{
				int Enemy_I_See = Can_I_See_Enemy(npc.index, PrimaryThreatIndex);
				//Target close enough to hit
				if(IsValidEnemy(npc.index, Enemy_I_See))
				{
					//Can we attack right now?
					if(npc.m_flNextMeleeAttack < GameTime)
					{
						float speed = 750.0;
						PredictSubjectPositionForProjectiles(npc, PrimaryThreatIndex, speed,_,vecTarget);
						npc.m_flSpeed = 0.0;
						npc.FaceTowards(vecTarget, 30000.0);
						//Play attack anim
						npc.AddGesture("ACT_SEABORN_ATTACK_TOOL_2");
						
						npc.PlayRangedSound();
						
						npc.FireParticleRocket(vecTarget, Barracks_UnitExtraDamageCalc(npc.index, GetClientOfUserId(npc.OwnerUserId), 1400.0, 1), speed + 100.0, 100.0, "raygun_projectile_blue", _, false, _, _, _, GetClientOfUserId(npc.OwnerUserId));
						npc.m_flNextMeleeAttack = GameTime + ((3.0 / 1.2) * npc.BonusFireRate);
						npc.m_flReloadDelay = GameTime + ((0.6 / 1.2) * npc.BonusFireRate);
					}
				}
			}
		}

		BarrackBody_ThinkMove(npc.index, 260.0, "ACT_IDLE", "ACT_RUN", 165000.0);
	}
}

void BarrackDwellerCaster_NPCDeath(int entity)
{
	BarrackDwellerCaster npc = view_as<BarrackDwellerCaster>(entity);
	if(!npc.m_bGib)
		npc.PlayDeathSound();
	
	BarrackBody_NPCDeath(npc.index);
}
