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

void Barracks_Dweller_Hybrid_Precache()
{
	PrecacheSoundArray(g_DeathSounds);
	PrecacheSoundArray(g_RangedAttackSounds);

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Barracks Dweller Hybrid");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_barrack_dweller_hybrid");
	strcopy(data.Icon, sizeof(data.Icon), "");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Ally;
	data.Func = ClotSummon;
	NPC_Add(data);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3])
{
	return BarrackDwellerHybrid(client, vecPos, vecAng);
}

methodmap BarrackDwellerHybrid < BarrackBody
{
	public void PlayDeathSound()
	{
		EmitSoundToAll(g_DeathSounds[GetRandomInt(0, sizeof(g_DeathSounds) - 1)], this.index, SNDCHAN_VOICE, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
	}
	public void PlayRangedSound()
	{
		EmitSoundToAll(g_RangedAttackSounds[GetRandomInt(0, sizeof(g_RangedAttackSounds) - 1)], this.index, SNDCHAN_STATIC, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
	}
	
	public BarrackDwellerHybrid(int client, float vecPos[3], float vecAng[3])
	{
		BarrackDwellerHybrid npc = view_as<BarrackDwellerHybrid>(BarrackBody(client, vecPos, vecAng, "400", COMBINE_CUSTOM_MODEL, STEPTYPE_DWELLER, "0.575", 27.929, "models/pickups/pickup_powerup_precision.mdl"));
		
		SetVariantInt(4);
		AcceptEntityInput(npc.index, "SetBodyGroup");
		
		i_NpcWeight[npc.index] = 1;
		KillFeed_SetKillIcon(npc.index, "huntsman_flyingburn");
		
		npc.m_iBleedType = BLEEDTYPE_DWELLER;
		
		func_NPCOnTakeDamage[npc.index] = BarrackBody_OnTakeDamage;
		func_NPCDeath[npc.index] = BarrackDwellerHybrid_NPCDeath;
		func_NPCThink[npc.index] = BarrackDwellerHybrid_ClotThink;
		
		npc.m_flSpeed = 200.0;
		npc.m_flNextRangedAttack = 0.0;
		
		SetEntityRenderColor(npc.index, 100, 100, 255, 255);
		
		npc.m_iWearable1 = npc.EquipItem("weapon_bone", "models/workshop/player/items/demo/hw2013_octo_face/hw2013_octo_face.mdl");
		SetVariantString("0.378");
		AcceptEntityInput(npc.m_iWearable1, "SetModelScale");
		SetEntityRenderColor(npc.m_iWearable1, 100, 100, 255, 255);
		
		float vecMe[3]; WorldSpaceCenter(npc.index, vecMe);
		vecMe[2] += 500.0;
		npc.m_iWearable2 = ParticleEffectAt(vecMe, "env_rain_128", -1.0);
		SetParent(npc.index, npc.m_iWearable2);
		
		return npc;
	}
}

public void BarrackDwellerHybrid_ClotThink(int iNPC)
{
	BarrackDwellerHybrid npc = view_as<BarrackDwellerHybrid>(iNPC);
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
			
			if(flDistanceToTarget < 250000.0)
			{
				int Enemy_I_See = Can_I_See_Enemy(npc.index, PrimaryThreatIndex);
				if(IsValidEnemy(npc.index, Enemy_I_See))
				{
					if(npc.m_flNextRangedAttack < GameTime)
					{
						npc.m_flReloadDelay = GameTime + (2.0 * npc.BonusFireRate);
						npc.m_flNextRangedAttack = GameTime + (4.0 * npc.BonusFireRate);
						
						npc.AddGesture("ACT_SEABORN_FIRST_ATTACK_1", false);
						npc.m_iTarget = Enemy_I_See;
						npc.PlayRangedSound();
						npc.FaceTowards(vecTarget, 800000.0);
						npc.m_flSpeed = 0.0;
						
						BarrackDwellerHybrid_Shoot(npc, PrimaryThreatIndex);
						
						int second = BarrackDwellerHybrid_GetSecondTarget(npc, PrimaryThreatIndex, VecSelfNpc);
						if(second)
							BarrackDwellerHybrid_Shoot(npc, second);
						
						npc.m_flSpeed = 200.0;
					}
					else
					{
						npc.m_flSpeed = 200.0;
					}
				}
			}
		}

		BarrackBody_ThinkMove(npc.index, 200.0, "ACT_SEABORN_WALK_FIRST_1", "ACT_SEABORN_WALK_FIRST_1", 160000.0, _, true);
	}
}

static void BarrackDwellerHybrid_Shoot(BarrackDwellerHybrid npc, int enemy)
{
	float vecTarget[3];
	PredictSubjectPositionForProjectiles(npc, enemy, 2700.0, _, vecTarget);
	
	int owner = GetClientOfUserId(npc.OwnerUserId);
	float damage = Barracks_UnitExtraDamageCalc(npc.index, owner, 6800.0, 1);
	
	int entity = npc.FireArrow(vecTarget, damage, 2700.0, "models/weapons/w_bugbait.mdl", _, _, owner);
	if(entity != -1)
	{
		i_NervousImpairmentArrowAmount[entity] = RoundToCeil(damage * 2.0);
		WandProjectile_ApplyFunctionToEntity(entity, BarrackDweller_ArrowStartTouch);
		
		if(IsValidEntity(f_ArrowTrailParticle[entity]))
			RemoveEntity(f_ArrowTrailParticle[entity]);
		
		SetEntityRenderColor(entity, 100, 100, 255, 255);
		
		WorldSpaceCenter(entity, vecTarget);
		f_ArrowTrailParticle[entity] = ParticleEffectAt(vecTarget, "rockettrail_bubbles", 3.0);
		SetParent(entity, f_ArrowTrailParticle[entity]);
		f_ArrowTrailParticle[entity] = EntIndexToEntRef(f_ArrowTrailParticle[entity]);
	}
}

static int BarrackDwellerHybrid_GetSecondTarget(BarrackDwellerHybrid npc, int first, const float vecMe[3])
{
	int found;
	int count;
	float vecTarget[3];

	for(int a; a < i_MaxcountNpcTotal; a++)
	{
		int entity = EntRefToEntIndexFast(i_ObjectsNpcsTotal[a]);
		if(entity == npc.index || entity == first || !IsValidEntity(entity))
			continue;
		
		if(!IsValidEnemy(npc.index, entity) || !Can_I_See_Enemy_Only(npc.index, entity))
			continue;
		
		WorldSpaceCenter(entity, vecTarget);
		if(GetVectorDistance(vecTarget, vecMe, true) > 250000.0)
			continue;
		
		count++;
		if(GetURandomInt() % count == 0)
			found = entity;
	}

	return found;
}

void BarrackDwellerHybrid_NPCDeath(int entity)
{
	BarrackDwellerHybrid npc = view_as<BarrackDwellerHybrid>(entity);
	if(!npc.m_bGib)
		npc.PlayDeathSound();
	
	BarrackBody_NPCDeath(npc.index);
}
