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

void Barracks_Dweller_AbyssSpewer_Precache()
{
	PrecacheSoundArray(g_DeathSounds);
	PrecacheSoundArray(g_RangedAttackSounds);

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Barracks Sea Spewer");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_barrack_dweller_abyssspewer");
	strcopy(data.Icon, sizeof(data.Icon), "");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Ally;
	data.Func = ClotSummon;
	NPC_Add(data);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3])
{
	return BarrackDwellerAbyssSpewer(client, vecPos, vecAng);
}

methodmap BarrackDwellerAbyssSpewer < BarrackBody
{
	public void PlayDeathSound()
	{
		EmitSoundToAll(g_DeathSounds[GetRandomInt(0, sizeof(g_DeathSounds) - 1)], this.index, SNDCHAN_VOICE, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
	}
	public void PlayRangedSound()
	{
		EmitSoundToAll(g_RangedAttackSounds[GetRandomInt(0, sizeof(g_RangedAttackSounds) - 1)], this.index, SNDCHAN_AUTO, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
	}
	
	public BarrackDwellerAbyssSpewer(int client, float vecPos[3], float vecAng[3])
	{
		BarrackDwellerAbyssSpewer npc = view_as<BarrackDwellerAbyssSpewer>(BarrackBody(client, vecPos, vecAng, "315", COMBINE_CUSTOM_MODEL, STEPTYPE_DWELLER, "0.575", 27.5, "models/pickups/pickup_powerup_precision.mdl"));
		
		SetVariantInt(4);
		AcceptEntityInput(npc.index, "SetBodyGroup");
		
		i_NpcWeight[npc.index] = 1;
		KillFeed_SetKillIcon(npc.index, "huntsman_flyingburn");
		
		npc.m_iBleedType = BLEEDTYPE_DWELLER;
		
		func_NPCOnTakeDamage[npc.index] = BarrackBody_OnTakeDamage;
		func_NPCDeath[npc.index] = BarrackDwellerAbyssSpewer_NPCDeath;
		func_NPCThink[npc.index] = BarrackDwellerAbyssSpewer_ClotThink;
		
		npc.m_flSpeed = 140.0;
		
		SetEntityRenderColor(npc.index, 155, 155, 255, 255);
		
		npc.m_iWearable1 = npc.EquipItem("weapon_bone", "models/weapons/c_models/c_skullbat/c_skullbat.mdl");
		SetVariantString("0.575");
		AcceptEntityInput(npc.m_iWearable1, "SetModelScale");
		
		npc.m_iWearable2 = npc.EquipItem("partyhat", "models/workshop/player/items/soldier/hwn2020_calamitous_cauldron/hwn2020_calamitous_cauldron.mdl");
		SetVariantString("0.625");
		AcceptEntityInput(npc.m_iWearable2, "SetModelScale");
		SetEntityRenderColor(npc.m_iWearable2, 155, 200, 100, 255);
		
		return npc;
	}
}

public void BarrackDwellerAbyssSpewer_ClotThink(int iNPC)
{
	BarrackDwellerAbyssSpewer npc = view_as<BarrackDwellerAbyssSpewer>(iNPC);
	float GameTime = GetGameTime(iNPC);
	if(BarrackDwellerAbyssSpewer_ThinkStart(npc, GameTime))
	{
		if(SeaFounder_TouchingAbyss(npc.index) && BarracksFloor_UnitAllowed(npc.index, Dweller_Claws))
			ApplyStatusEffect(npc.index, npc.index, "Sea Strength", 1.0);
		
		BarrackBody_ThinkTarget(npc.index, true, GameTime);

		if(npc.m_iTarget > 0 && npc.m_flNextMeleeAttack < GameTime)
		{
			float vecTarget[3]; WorldSpaceCenter(npc.m_iTarget, vecTarget);
			float VecSelfNpc[3]; WorldSpaceCenter(npc.index, VecSelfNpc);

			if(GetVectorDistance(vecTarget, VecSelfNpc, true) < 160000.0 && IsValidEnemy(npc.index, Can_I_See_Enemy(npc.index, npc.m_iTarget)))
			{
				int enemy[3];
				enemy[0] = npc.m_iTarget;
				int count = BarrackDwellerAbyssSpewer_GetExtraTargets(npc, VecSelfNpc, enemy, sizeof(enemy));

				npc.m_flSpeed = 0.0;
				npc.FaceTowards(vecTarget, 30000.0);
				npc.PlayRangedSound();

				int owner = GetClientOfUserId(npc.OwnerUserId);
				float damage = Barracks_UnitExtraDamageCalc(npc.index, owner, 1100.0, 1);

				for(int i; i < count; i++)
				{
					PredictSubjectPositionForProjectiles(npc, enemy[i], 1200.0, _, vecTarget);

					int entity = npc.FireArrow(vecTarget, damage, 1200.0, "models/weapons/w_bugbait.mdl", _, _, owner);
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

				npc.m_flNextMeleeAttack = GameTime + (5.0 * npc.BonusFireRate);
				npc.m_flReloadDelay = GameTime + (0.7 * npc.BonusFireRate);
			}
		}

		BarrackBody_ThinkMove(npc.index, 140.0, "ACT_SEABORN_WALK_TOOL_3", "ACT_SEABORN_WALK_TOOL_3", 145000.0);
	}
}

static bool BarrackDwellerAbyssSpewer_ThinkStart(BarrackDwellerAbyssSpewer npc, float GameTime)
{
	return BarrackBody_ThinkStart(npc.index, GameTime);
}

static int BarrackDwellerAbyssSpewer_GetExtraTargets(BarrackDwellerAbyssSpewer npc, const float vecMe[3], int[] enemy, int max)
{
	int found = 1;
	float vecTarget[3];

	for(int a; a < i_MaxcountNpcTotal; a++)
	{
		int entity = EntRefToEntIndexFast(i_ObjectsNpcsTotal[a]);
		if(entity == npc.index || entity == enemy[0] || !IsValidEntity(entity))
			continue;
		
		if(!IsValidEnemy(npc.index, entity) || !Can_I_See_Enemy_Only(npc.index, entity))
			continue;
		
		WorldSpaceCenter(entity, vecTarget);
		if(GetVectorDistance(vecTarget, vecMe, true) > 160000.0)
			continue;
		
		if(found < max)
			enemy[found++] = entity;
		else
			enemy[1 + (GetURandomInt() % (max - 1))] = entity;
	}

	return found;
}

void BarrackDwellerAbyssSpewer_NPCDeath(int entity)
{
	BarrackDwellerAbyssSpewer npc = view_as<BarrackDwellerAbyssSpewer>(entity);
	if(!npc.m_bGib)
		npc.PlayDeathSound();
	
	BarrackBody_NPCDeath(npc.index);
}

// Arrows apply 2.5x instead of 2.0x nervous damage to Marked targets
public void BarrackDweller_ArrowStartTouch(int arrow, int target)
{
	if(target > 0 && target < MAXENTITIES && HasSpecificBuff(target, "Marked"))
		i_NervousImpairmentArrowAmount[arrow] = RoundToCeil(float(i_NervousImpairmentArrowAmount[arrow]) * 1.25);

	ArrowStartTouch(arrow, target);
}
