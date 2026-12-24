#pragma semicolon 1
#pragma newdecls required

static const char g_DeathSounds[][] =
{
	"npc/zombie/zombie_die1.wav",
	"npc/zombie/zombie_die2.wav",
	"npc/zombie/zombie_die3.wav"
};

static const char g_MeleeAttackSounds[][] =
{
	"weapons/knife_swing.wav"
};

static const char g_MeleeHitSounds[][] =
{
	"weapons/neon_sign_hit_01.wav",
	"weapons/neon_sign_hit_02.wav",
	"weapons/neon_sign_hit_03.wav"
};

static int WeakRef[MAXENTITIES];
static float Revive[MAXENTITIES];
static bool IsDowned[MAXENTITIES];
static int ExplodeHits[MAXENTITIES];

void Barracks_Void_Speechless_Precache()
{
	PrecacheSoundArray(g_DeathSounds);
	PrecacheSoundArray(g_MeleeAttackSounds);
	PrecacheSoundArray(g_MeleeHitSounds);
	PrecacheModel("models/player/medic.mdl");
	PrecacheModel(WEAPON_CUSTOM_WEAPONRY_1);

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Barracks Speechless");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_barrack_void_speechless");
	strcopy(data.Icon, sizeof(data.Icon), "");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Ally;
	data.Func = ClotSummon;
	NPC_Add(data);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3])
{
	return BarrackVoidSpeechless(client, vecPos, vecAng);
}

methodmap BarrackVoidSpeechless < BarrackBody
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
	
	public BarrackVoidSpeechless(int client, float vecPos[3], float vecAng[3])
	{
		BarrackVoidSpeechless npc = view_as<BarrackVoidSpeechless>(BarrackBody(client, vecPos, vecAng, "2000", "models/player/medic.mdl", STEPTYPE_NORMAL, "0.63", _, "models/pickups/pickup_powerup_strength_arm.mdl"));

		i_NpcWeight[npc.index] = 2;
		KillFeed_SetKillIcon(npc.index, "warrior_spirit");

		npc.m_iBleedType = BLEEDTYPE_VOID;

		func_NPCOnTakeDamage[npc.index] = BarrackVoidSpeechless_OnTakeDamage;
		func_NPCDeath[npc.index] = BarrackVoidSpeechless_NPCDeath;
		func_NPCThink[npc.index] = BarrackVoidSpeechless_ClotThink;

		npc.m_flSpeed = 250.0;

		npc.m_iWearable1 = npc.EquipItem("head", WEAPON_CUSTOM_WEAPONRY_1);
		SetVariantInt(8192);
		AcceptEntityInput(npc.m_iWearable1, "SetBodyGroup");
		npc.m_iWearable2 = npc.EquipItem("head", "models/workshop/player/items/medic/sum24_hazardous_vest/sum24_hazardous_vest.mdl");
		npc.m_iWearable3 = npc.EquipItem("head", "models/workshop/player/items/medic/sum23_medical_emergency/sum23_medical_emergency.mdl");
		npc.m_iWearable4 = npc.EquipItem("head", "models/workshop/player/items/all_class/bak_teufort_knight/bak_teufort_knight_medic.mdl");

		SetEntProp(npc.index, Prop_Send, "m_nSkin", 1);
		SetEntityRenderColor(npc.index, 200, 0, 200, 255);
		SetEntProp(npc.m_iWearable2, Prop_Send, "m_nSkin", 1);
		SetEntityRenderColor(npc.m_iWearable2, 200, 0, 200, 255);
		SetEntProp(npc.m_iWearable3, Prop_Send, "m_nSkin", 1);
		SetEntityRenderColor(npc.m_iWearable3, 200, 0, 200, 255);
		SetEntProp(npc.m_iWearable4, Prop_Send, "m_nSkin", 1);
		SetEntityRenderColor(npc.m_iWearable4, 200, 0, 200, 255);

		b_NpcUnableToDie[npc.index] = true;
		IsDowned[npc.index] = false;
		Revive[npc.index] = 0.0;

		return npc;
	}
}

public void BarrackVoidSpeechless_ClotThink(int iNPC)
{
	BarrackVoidSpeechless npc = view_as<BarrackVoidSpeechless>(iNPC);
	float GameTime = GetGameTime(iNPC);

	if(IsDowned[npc.index] && Revive[npc.index] < GameTime)
	{
		BarrackVoidSpeechless_SetDowned(npc.index, false);
		DesertYadeamDoHealEffect(npc.index, 200.0);
	}

	if(BarrackBody_ThinkStart(npc.index, GameTime))
	{
		int client = BarrackBody_ThinkTarget(npc.index, true, GameTime);

		if(!IsDowned[npc.index] && GetEntProp(npc.index, Prop_Data, "m_iHealth") < (ReturnEntityMaxHealth(npc.index) / 2))
			BarrackVoidSpeechless_PickWeakTarget(npc);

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
								float damage = Barracks_UnitExtraDamageCalc(npc.index, GetClientOfUserId(npc.OwnerUserId), 8000.0, 0);
								BarracksVoid_Infect(npc.index, target, damage, 0.4);
								if(GetRandomFloat(0.0, 1.0) < (HasSpecificBuff(target, "Marked") ? 0.5 : 0.25) + BarracksVoid_RaidShieldChance(target))
									BarracksVoid_Shield(npc.index, 3);

								SDKHooks_TakeDamage(target, npc.index, client, damage, DMG_CLUB, -1, _, vecHit);
								npc.PlayMeleeHitSound();

								if(BarracksVoid_Killed(target))
								{
									BarracksVoid_Shield(npc.index, 3);
									int owner = GetClientOfUserId(npc.OwnerUserId);
									ExplodeHits[npc.index] = 0;
									Explode_Logic_Custom(Barracks_UnitExtraDamageCalc(npc.index, owner, 20000.0, 1), owner, npc.index, -1, vecHit, 180.0, 1.0, 0.8, false, _, _, _, BarrackVoidSpeechless_ExplodePost, BarrackVoidSpeechless_ExplodePre);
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

// Walks towards a weak enemy near its commander, but keeps hitting what is already in melee range
static void BarrackVoidSpeechless_PickWeakTarget(BarrackVoidSpeechless npc)
{
	int threshold = RoundToCeil(Barracks_UnitExtraDamageCalc(npc.index, GetClientOfUserId(npc.OwnerUserId), 8000.0, 0) * 2.0);

	int owner = GetClientOfUserId(npc.OwnerUserId);
	float center[3]; WorldSpaceCenter(owner ? owner : npc.index, center);
	float VecSelfNpc[3]; WorldSpaceCenter(npc.index, VecSelfNpc);

	int weak = EntRefToEntIndex(WeakRef[npc.index]);
	bool search = weak <= 0 || !IsValidEnemy(npc.index, weak, true) || GetEntProp(weak, Prop_Data, "m_iHealth") > threshold;
	if(search)
		weak = 0;

	float closest = FAR_FUTURE;
	int lowest = 2000000000;
	int inRange, entity, a;
	while((entity = FindEntityByNPC(a)) != -1)
	{
		if(!IsValidEnemy(npc.index, entity, true))
			continue;

		int health = GetEntProp(entity, Prop_Data, "m_iHealth");
		float vecTarget[3]; WorldSpaceCenter(entity, vecTarget);

		if(health < lowest && GetVectorDistance(vecTarget, VecSelfNpc, true) < NORMAL_ENEMY_MELEE_RANGE_FLOAT_SQUARED)
		{
			lowest = health;
			inRange = entity;
		}

		if(search && health <= threshold)
		{
			float distance = GetVectorDistance(vecTarget, center, true);
			if(distance < closest)
			{
				closest = distance;
				weak = entity;
			}
		}
	}

	WeakRef[npc.index] = weak ? EntIndexToEntRef(weak) : INVALID_ENT_REFERENCE;

	if(inRange || weak)
		npc.m_iTarget = inRange ? inRange : weak;

	if(weak)
	{
		npc.m_iTargetRally = weak;
		npc.m_flGetClosestTargetTime = GetGameTime(npc.index) + 1.0;
	}
}

static float BarrackVoidSpeechless_ExplodePre(int attacker, int victim, float &damage, int weapon)
{
	float multi = 1.0 - (0.25 * ExplodeHits[attacker]++);
	damage *= multi > 0.25 ? multi : 0.25;
	return 0.0;
}

static void BarrackVoidSpeechless_ExplodePost(int attacker, int victim, float damage, int weapon)
{
	BarracksVoid_Infect(attacker, victim, damage, 1.0);
}

public Action BarrackVoidSpeechless_OnTakeDamage(int victim, int &attacker, int &inflictor, float &damage, int &damagetype, int &weapon, float damageForce[3], float damagePosition[3], int damagecustom)
{
	if(attacker <= 0)
		return Plugin_Continue;

	if(damage >= GetEntProp(victim, Prop_Data, "m_iHealth"))
	{
		damage = 0.0;
		SetEntProp(victim, Prop_Data, "m_iHealth", ReturnEntityMaxHealth(victim));
		BarrackVoidSpeechless_SetDowned(victim, true);
	}

	return Plugin_Changed;
}

static void BarrackVoidSpeechless_SetDowned(int entity, bool down)
{
	BarrackVoidSpeechless npc = view_as<BarrackVoidSpeechless>(entity);
	npc.m_flAttackHappens = 0.0;
	npc.m_flAttackHappenswillhappen = false;
	b_ThisEntityIgnored[entity] = down;
	b_NpcIsInvulnerable[entity] = down;
	IsDowned[entity] = down;
	if(down)
	{
		npc.m_flNextMeleeAttack = FAR_FUTURE;
		Revive[entity] = GetGameTime() + 90.0;
		npc.CmdOverride = Command_RetreatPlayer;
	}
	else
	{
		Revive[entity] = 0.0;
		npc.m_flNextMeleeAttack = GetGameTime() + 1.0;
		SetEntProp(entity, Prop_Data, "m_iHealth", ReturnEntityMaxHealth(entity));
		npc.CmdOverride = Command_Default;
	}
}

void BarrackVoidSpeechless_NPCDeath(int entity)
{
	BarrackVoidSpeechless npc = view_as<BarrackVoidSpeechless>(entity);
	IsDowned[entity] = false;
	Revive[entity] = 0.0;
	BarrackBody_NPCDeath(npc.index);
}
