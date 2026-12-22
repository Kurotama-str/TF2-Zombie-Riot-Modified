#pragma semicolon 1
#pragma newdecls required

static const char g_DeathSounds[][] =
{
	"npc/antlion_guard/antlion_guard_die1.wav",
	"npc/antlion_guard/antlion_guard_die2.wav"
};

static const char g_MeleeAttackSounds[][] =
{
	"npc/antlion_guard/angry1.wav",
	"npc/antlion_guard/angry2.wav",
	"npc/antlion_guard/angry3.wav"
};

static const char g_MeleeHitSounds[][] =
{
	"npc/antlion_guard/shove1.wav"
};

static const char g_RangedAttackSounds[][] =
{
	"weapons/bow_shoot.wav"
};

static float Revive[MAXENTITIES];
static int IsDowned[MAXENTITIES];

void Barracks_Dweller_HeraldSuper_Precache()
{
	PrecacheSoundArray(g_DeathSounds);
	PrecacheSoundArray(g_MeleeAttackSounds);
	PrecacheSoundArray(g_MeleeHitSounds);
	PrecacheSoundArray(g_RangedAttackSounds);
	PrecacheModel("models/antlion_guard.mdl");

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Barracks Abyssal Beast");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_barrack_dweller_herald_super");
	strcopy(data.Icon, sizeof(data.Icon), "");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Ally;
	data.Func = ClotSummon;
	NPC_Add(data);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3])
{
	return BarrackDwellerHeraldSuper(client, vecPos, vecAng);
}

methodmap BarrackDwellerHeraldSuper < BarrackBody
{
	public void PlayDeathSound()
	{
		EmitSoundToAll(g_DeathSounds[GetRandomInt(0, sizeof(g_DeathSounds) - 1)], this.index, SNDCHAN_VOICE, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
	}
	public void PlayMeleeSound()
	{
		EmitSoundToAll(g_MeleeAttackSounds[GetRandomInt(0, sizeof(g_MeleeAttackSounds) - 1)], this.index, SNDCHAN_VOICE, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
	}
	public void PlayMeleeHitSound()
	{
		EmitSoundToAll(g_MeleeHitSounds[GetRandomInt(0, sizeof(g_MeleeHitSounds) - 1)], this.index, SNDCHAN_STATIC, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
	}
	public void PlayRangedSound()
	{
		EmitSoundToAll(g_RangedAttackSounds[GetRandomInt(0, sizeof(g_RangedAttackSounds) - 1)], this.index, SNDCHAN_STATIC, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
	}
	
	public BarrackDwellerHeraldSuper(int client, float vecPos[3], float vecAng[3])
	{
		BarrackDwellerHeraldSuper npc = view_as<BarrackDwellerHeraldSuper>(BarrackBody(client, vecPos, vecAng, "2200", "models/antlion_guard.mdl", STEPTYPE_DWELLER, "0.31625", 10.0, "models/pickups/pickup_powerup_strength_arm.mdl"));
		
		i_NpcWeight[npc.index] = 2;
		KillFeed_SetKillIcon(npc.index, "warrior_spirit");
		
		npc.m_iBleedType = BLEEDTYPE_DWELLER;
		npc.m_iStepNoiseType = STEPSOUND_GIANT;
		npc.SetActivity("ACT_RUN");
		
		if(client > 0)
			i_NpcOverrideAttacker[npc.index] = EntIndexToEntRef(client);
		
		func_NPCOnTakeDamage[npc.index] = BarrackDwellerHeraldSuper_OnTakeDamage;
		func_NPCDeath[npc.index] = BarrackDwellerHeraldSuper_NPCDeath;
		func_NPCThink[npc.index] = BarrackDwellerHeraldSuper_ClotThink;
		
		npc.m_flSpeed = 280.0;
		npc.m_flNextRangedAttack = 0.0;
		b_NpcUnableToDie[npc.index] = true;
		IsDowned[npc.index] = 0;
		Revive[npc.index] = 0.0;
		
		SetEntityRenderColor(npc.index, 200, 200, 255, 255);
		
		return npc;
	}
}

public void BarrackDwellerHeraldSuper_ClotThink(int iNPC)
{
	BarrackDwellerHeraldSuper npc = view_as<BarrackDwellerHeraldSuper>(iNPC);
	float GameTime = GetGameTime(iNPC);
	
	if(IsDowned[npc.index] && Revive[npc.index] && Revive[npc.index] < GameTime)
	{
		BarrackDwellerHeraldSuper_SetDowned(npc.index, false);
		DesertYadeamDoHealEffect(npc.index, 200.0);
	}
	
	if(BarrackBody_ThinkStart(npc.index, GameTime))
	{
		if(SeaFounder_TouchingAbyss(npc.index) && BarracksFloor_UnitAllowed(npc.index, Dweller_Claws))
			ApplyStatusEffect(npc.index, npc.index, "Sea Strength", 1.0);
		
		int client = BarrackBody_ThinkTarget(npc.index, true, GameTime);
		
		bool lowHealth = GetEntProp(npc.index, Prop_Data, "m_iHealth") < (ReturnEntityMaxHealth(npc.index) / 2);

		if(npc.m_iTarget > 0 && !IsDowned[npc.index])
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
						npc.AddGesture("ACT_MELEE_ATTACK1");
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
								float damage = Barracks_UnitExtraDamageCalc(npc.index, GetClientOfUserId(npc.OwnerUserId), 8000.0, 0);
								SDKHooks_TakeDamage(target, npc.index, client, damage, DMG_CLUB, -1, _, vecHit);
								StartBleedingTimer(target, npc.index, damage * 0.1, 6, -1, DMG_CLUB);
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
			else if(npc.m_flNextRangedAttack < GameTime && (lowHealth || flDistanceToTarget > 810000.0) && flDistanceToTarget < 2250000.0)
			{
				if(IsValidEnemy(npc.index, Can_I_See_Enemy(npc.index, npc.m_iTarget)))
				{
					npc.m_flNextRangedAttack = GameTime + (4.0 * npc.BonusFireRate);
					npc.m_flReloadDelay = GameTime + 1.0;
					
					npc.AddGesture("ACT_MELEE_ATTACK1", false);
					npc.PlayRangedSound();
					npc.FaceTowards(vecTarget, 800000.0);
					
					PredictSubjectPositionForProjectiles(npc, npc.m_iTarget, 2700.0, _, vecTarget);
					
					int owner = GetClientOfUserId(npc.OwnerUserId);
					float damage = Barracks_UnitExtraDamageCalc(npc.index, owner, 10000.0, 1);
					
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
			}
		}

		BarrackBody_ThinkMove(npc.index, 280.0, "ACT_IDLE", "ACT_RUN", lowHealth ? 640000.0 : 0.0);
	}
}

public Action BarrackDwellerHeraldSuper_OnTakeDamage(int victim, int &attacker, int &inflictor, float &damage, int &damagetype, int &weapon, float damageForce[3], float damagePosition[3], int damagecustom)
{
	if(attacker <= 0)
		return Plugin_Continue;
	
	int health = GetEntProp(victim, Prop_Data, "m_iHealth");
	if(damage >= health)
	{
		damage = 0.0;
		SetEntProp(victim, Prop_Data, "m_iHealth", ReturnEntityMaxHealth(victim));
		BarrackDwellerHeraldSuper_SetDowned(victim, true);
	}

	return Plugin_Changed;
}

static void BarrackDwellerHeraldSuper_SetDowned(int entity, bool down)
{
	BarrackDwellerHeraldSuper npc = view_as<BarrackDwellerHeraldSuper>(entity);
	if(down)
	{
		npc.m_flNextMeleeAttack = FAR_FUTURE;
		npc.m_flNextRangedAttack = FAR_FUTURE;
		npc.m_flAttackHappens = 0.0;
		npc.m_flAttackHappenswillhappen = false;
		IsDowned[entity] = 1;
		Revive[entity] = GetGameTime() + 90.0;
		b_ThisEntityIgnored[entity] = true;
		b_NpcIsInvulnerable[entity] = true;
		npc.CmdOverride = Command_RetreatPlayer;
	}
	else
	{
		IsDowned[entity] = 0;
		Revive[entity] = 0.0;
		npc.m_flNextMeleeAttack = GetGameTime() + 1.0;
		npc.m_flNextRangedAttack = GetGameTime() + 1.0;
		npc.m_flAttackHappens = 0.0;
		b_ThisEntityIgnored[entity] = false;
		b_NpcIsInvulnerable[entity] = false;
		SetEntProp(entity, Prop_Data, "m_iHealth", ReturnEntityMaxHealth(entity));
		npc.CmdOverride = Command_Default;
	}
}

void BarrackDwellerHeraldSuper_NPCDeath(int entity)
{
	BarrackDwellerHeraldSuper npc = view_as<BarrackDwellerHeraldSuper>(entity);
	if(!npc.m_bGib)
		npc.PlayDeathSound();
	
	IsDowned[entity] = 0;
	Revive[entity] = 0.0;
	BarrackBody_NPCDeath(npc.index);
}
