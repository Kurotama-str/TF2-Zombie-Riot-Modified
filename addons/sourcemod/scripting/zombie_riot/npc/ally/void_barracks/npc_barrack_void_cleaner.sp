#pragma semicolon 1
#pragma newdecls required

static const char g_DeathSounds[][] =
{
	"vo/pyro_paincrticialdeath01.mp3",
	"vo/pyro_paincrticialdeath02.mp3"
};

static const char g_RangedAttackSounds[][] =
{
	"weapons/stunstick/spark1.wav",
	"weapons/stunstick/spark2.wav",
	"weapons/stunstick/spark3.wav"
};

static int HitCount[MAXENTITIES];
static int HitList[MAXENTITIES][4];
static float ProjectileDamage[MAXENTITIES];

void Barracks_Void_Cleaner_Precache()
{
	PrecacheSoundArray(g_DeathSounds);
	PrecacheSoundArray(g_RangedAttackSounds);
	PrecacheModel("models/player/pyro.mdl");

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Barracks Voided Expidonsan Cleaner");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_barrack_void_cleaner");
	strcopy(data.Icon, sizeof(data.Icon), "");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Ally;
	data.Func = ClotSummon;
	NPC_Add(data);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3])
{
	return BarrackVoidCleaner(client, vecPos, vecAng);
}

methodmap BarrackVoidCleaner < BarrackBody
{
	public void PlayDeathSound()
	{
		EmitSoundToAll(g_DeathSounds[GetRandomInt(0, sizeof(g_DeathSounds) - 1)], this.index, SNDCHAN_VOICE, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
	}
	public void PlayRangedSound()
	{
		EmitSoundToAll(g_RangedAttackSounds[GetRandomInt(0, sizeof(g_RangedAttackSounds) - 1)], this.index, SNDCHAN_AUTO, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
	}
	
	public BarrackVoidCleaner(int client, float vecPos[3], float vecAng[3])
	{
		BarrackVoidCleaner npc = view_as<BarrackVoidCleaner>(BarrackBody(client, vecPos, vecAng, "1000", "models/player/pyro.mdl", STEPTYPE_NORMAL, "0.575", _, "models/pickups/pickup_powerup_precision.mdl"));

		i_NpcWeight[npc.index] = 1;
		KillFeed_SetKillIcon(npc.index, "flamethrower");

		npc.m_iBleedType = BLEEDTYPE_VOID;

		func_NPCOnTakeDamage[npc.index] = BarrackBody_OnTakeDamage;
		func_NPCDeath[npc.index] = BarrackVoidCleaner_NPCDeath;
		func_NPCThink[npc.index] = BarrackVoidCleaner_ClotThink;

		npc.m_flSpeed = 270.0;

		npc.m_iWearable1 = npc.EquipItem("head", "models/workshop_partner/weapons/c_models/c_ai_flamethrower/c_ai_flamethrower.mdl");
		npc.m_iWearable2 = npc.EquipItem("head", "models/player/items/medic/qc_glove.mdl");
		npc.m_iWearable3 = npc.EquipItem("head", "models/workshop_partner/player/items/pyro/as_pyro_cleansuit/as_pyro_cleansuit.mdl");
		npc.m_iWearable4 = npc.EquipItem("head", "models/workshop/player/items/pyro/hazeguard/hazeguard.mdl");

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

public void BarrackVoidCleaner_ClotThink(int iNPC)
{
	BarrackVoidCleaner npc = view_as<BarrackVoidCleaner>(iNPC);
	float GameTime = GetGameTime(iNPC);
	if(BarrackBody_ThinkStart(npc.index, GameTime))
	{
		BarrackBody_ThinkTarget(npc.index, true, GameTime);

		if(npc.m_iTarget > 0)
		{
			float vecTarget[3]; WorldSpaceCenter(npc.m_iTarget, vecTarget);
			float VecSelfNpc[3]; WorldSpaceCenter(npc.index, VecSelfNpc);
			float flDistanceToTarget = GetVectorDistance(vecTarget, VecSelfNpc, true);

			if(flDistanceToTarget < 44100.0 && npc.m_flNextRangedAttack < GameTime)
			{
				if(IsValidEnemy(npc.index, Can_I_See_Enemy(npc.index, npc.m_iTarget)))
				{
					npc.m_flNextRangedAttack = GameTime + (0.25 * npc.BonusFireRate);
					npc.AddGesture("ACT_MP_ATTACK_STAND_PRIMARY", false);
					npc.PlayRangedSound();
					npc.FaceTowards(vecTarget, 30000.0);

					int projectile = npc.FireParticleRocket(vecTarget, 0.0, 1000.0, 150.0, "unusual_icetornado_blue_parent", true);
					if(projectile != -1)
					{
						HitCount[projectile] = 0;
						ProjectileDamage[projectile] = Barracks_UnitExtraDamageCalc(npc.index, GetClientOfUserId(npc.OwnerUserId), 600.0, 1);
						WandProjectile_ApplyFunctionToEntity(projectile, BarrackVoidCleaner_Touch);

						int particle = EntRefToEntIndex(i_WandParticle[projectile]);
						CreateTimer(0.21, Timer_RemoveEntity, EntIndexToEntRef(projectile), TIMER_FLAG_NO_MAPCHANGE);
						if(particle > 0)
							CreateTimer(0.21, Timer_RemoveEntity, EntIndexToEntRef(particle), TIMER_FLAG_NO_MAPCHANGE);
					}
				}
			}
		}

		BarrackBody_ThinkMove(npc.index, 220.0, "ACT_MP_STAND_PRIMARY", "ACT_MP_RUN_PRIMARY", 40000.0);
	}
}

public void BarrackVoidCleaner_Touch(int entity, int target)
{
	int owner = GetEntPropEnt(entity, Prop_Send, "m_hOwnerEntity");
	if(target > 0 && target < MAXENTITIES && IsValidEntity(owner))
	{
		if(!IsValidEnemy(owner, target, true, true))
			return;

		int ref = EntIndexToEntRef(target);
		for(int i; i < HitCount[entity]; i++)
		{
			if(HitList[entity][i] == ref)
				return;
		}

		static const float Falloff[] = { 1.0, 0.75, 0.55, 0.4 };
		float damage = ProjectileDamage[entity] * Falloff[HitCount[entity]];
		HitList[entity][HitCount[entity]] = ref;
		HitCount[entity]++;

		BarrackBody npc = view_as<BarrackBody>(owner);
		BarracksVoid_Infect(owner, target, damage, 0.6);
		SDKHooks_TakeDamage(target, owner, GetClientOfUserId(npc.OwnerUserId), damage, DMG_BULLET|DMG_PREVENT_PHYSICS_FORCE, -1);

		if(BarracksVoid_Killed(target))
		{
			BarrackVoidCleaner_Cleanse(owner);

			BarrackVoidCleaner_Armor(owner);
		}

		if(HitCount[entity] < sizeof(Falloff))
			return;
	}

	int particle = EntRefToEntIndex(i_WandParticle[entity]);
	if(particle > 0)
		RemoveEntity(particle);

	RemoveEntity(entity);
}

static void BarrackVoidCleaner_Armor(int entity)
{
	BarrackVoidCleaner npc = view_as<BarrackVoidCleaner>(entity);
	int owner = GetClientOfUserId(npc.OwnerUserId);
	float amount = float(ReturnEntityMaxHealth(entity)) * 0.1;
	float VecSelfNpc[3]; WorldSpaceCenter(entity, VecSelfNpc);

	for(int client = 1; client <= MaxClients; client++)
	{
		if(IsClientInGame(client) && IsPlayerAlive(client) && GetTeam(client) == TFTeam_Red && dieingstate[client] == 0 && TeutonType[client] == TEUTON_NONE)
		{
			float vecAlly[3]; WorldSpaceCenter(client, vecAlly);
			if(GetVectorDistance(vecAlly, VecSelfNpc, true) < (150.0 * 150.0))
				GiveArmorViaPercentage(client, 0.1, 1.0, false, false, owner);
		}
	}

	int ally, a;
	while((ally = FindEntityByNPC(a)) != -1)
	{
		if(!b_NpcHasDied[ally] && !i_NpcIsABuilding[ally] && GetTeam(ally) == TFTeam_Red)
		{
			float vecAlly[3]; WorldSpaceCenter(ally, vecAlly);
			if(GetVectorDistance(vecAlly, VecSelfNpc, true) < (150.0 * 150.0))
				GrantEntityArmor(ally, false, amount * 3.0 / float(ReturnEntityMaxHealth(ally)), 0.66, 0, amount);
		}
	}
}

static void BarrackVoidCleaner_Cleanse(int entity)
{
	float VecSelfNpc[3]; WorldSpaceCenter(entity, VecSelfNpc);
	for(int client = 1; client <= MaxClients; client++)
	{
		if(IsClientInGame(client) && IsPlayerAlive(client) && GetTeam(client) == TFTeam_Red)
		{
			float vecAlly[3]; WorldSpaceCenter(client, vecAlly);
			if(GetVectorDistance(vecAlly, VecSelfNpc, true) < (200.0 * 200.0))
				NPCStats_RemoveAllDebuffs(client, 5.0);
		}
	}

	int ally, a;
	while((ally = FindEntityByNPC(a)) != -1)
	{
		if(!b_NpcHasDied[ally] && GetTeam(ally) == TFTeam_Red)
		{
			float vecAlly[3]; WorldSpaceCenter(ally, vecAlly);
			if(GetVectorDistance(vecAlly, VecSelfNpc, true) < (200.0 * 200.0))
				NPCStats_RemoveAllDebuffs(ally, 5.0);
		}
	}
}

void BarrackVoidCleaner_NPCDeath(int entity)
{
	BarrackVoidCleaner npc = view_as<BarrackVoidCleaner>(entity);
	BarrackBody_NPCDeath(npc.index);
}
