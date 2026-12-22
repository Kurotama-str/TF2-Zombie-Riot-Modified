#pragma semicolon 1
#pragma newdecls required

static const char g_DeathSounds[][] =
{
	"npc/zombie/zombie_die1.wav",
	"npc/zombie/zombie_die2.wav",
	"npc/zombie/zombie_die3.wav"
};

static const char g_RangedAttackSounds[][] =
{
	"weapons/stunstick/spark1.wav",
	"weapons/stunstick/spark2.wav",
	"weapons/stunstick/spark3.wav"
};

static float ProjectileDamage[MAXENTITIES];
static int TrailRef[MAXENTITIES];

void Barracks_Void_Spreader_Precache()
{
	PrecacheSoundArray(g_DeathSounds);
	PrecacheSoundArray(g_RangedAttackSounds);
	PrecacheModel("models/player/demo.mdl");
	PrecacheModel(ENERGY_BALL_MODEL);

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Barracks Void Spreader");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_barrack_void_spreader");
	strcopy(data.Icon, sizeof(data.Icon), "");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Ally;
	data.Func = ClotSummon;
	NPC_Add(data);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3])
{
	return BarrackVoidSpreader(client, vecPos, vecAng);
}

methodmap BarrackVoidSpreader < BarrackBody
{
	public void PlayDeathSound()
	{
		EmitSoundToAll(g_DeathSounds[GetRandomInt(0, sizeof(g_DeathSounds) - 1)], this.index, SNDCHAN_VOICE, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
	}
	public void PlayRangedSound()
	{
		EmitSoundToAll(g_RangedAttackSounds[GetRandomInt(0, sizeof(g_RangedAttackSounds) - 1)], this.index, SNDCHAN_AUTO, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
	}
	
	public BarrackVoidSpreader(int client, float vecPos[3], float vecAng[3])
	{
		BarrackVoidSpreader npc = view_as<BarrackVoidSpreader>(BarrackBody(client, vecPos, vecAng, "90", "models/player/demo.mdl", STEPTYPE_NORMAL, "0.575", _, "models/pickups/pickup_powerup_precision.mdl"));

		i_NpcWeight[npc.index] = 1;
		KillFeed_SetKillIcon(npc.index, "loose_cannon");

		npc.m_iBleedType = BLEEDTYPE_VOID;

		func_NPCOnTakeDamage[npc.index] = BarrackBody_OnTakeDamage;
		func_NPCDeath[npc.index] = BarrackVoidSpreader_NPCDeath;
		func_NPCThink[npc.index] = BarrackVoidSpreader_ClotThink;

		npc.m_flSpeed = 185.0;

		npc.m_iWearable1 = npc.EquipItem("head", "models/player/items/heavy/hwn_heavy_misc2.mdl");
		npc.m_iWearable2 = npc.EquipItem("head", "models/player/items/medic/qc_glove.mdl");
		npc.m_iWearable3 = npc.EquipItem("head", "models/player/items/demo/demo_zombie.mdl");
		npc.m_iWearable4 = npc.EquipItem("head", "models/weapons/c_models/c_grenadelauncher/c_grenadelauncher.mdl");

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

public void BarrackVoidSpreader_ClotThink(int iNPC)
{
	BarrackVoidSpreader npc = view_as<BarrackVoidSpreader>(iNPC);
	float GameTime = GetGameTime(iNPC);
	if(BarrackBody_ThinkStart(npc.index, GameTime))
	{
		BarrackBody_ThinkTarget(npc.index, true, GameTime);

		if(npc.m_iTarget > 0)
		{
			float vecTarget[3]; WorldSpaceCenter(npc.m_iTarget, vecTarget);
			float VecSelfNpc[3]; WorldSpaceCenter(npc.index, VecSelfNpc);
			float flDistanceToTarget = GetVectorDistance(vecTarget, VecSelfNpc, true);

			if(flDistanceToTarget < 160000.0 && npc.m_flNextRangedAttack < GameTime)
			{
				if(IsValidEnemy(npc.index, Can_I_See_Enemy(npc.index, npc.m_iTarget)))
				{
					npc.m_flNextRangedAttack = GameTime + (2.0 * npc.BonusFireRate);
					npc.m_flReloadDelay = GameTime + (0.5 * npc.BonusFireRate);
					npc.AddGesture("ACT_MP_ATTACK_STAND_SECONDARY", false);
					npc.PlayRangedSound();
					npc.FaceTowards(vecTarget, 30000.0);

					PredictSubjectPositionForProjectiles(npc, npc.m_iTarget, 700.0, _, vecTarget);
					int projectile = npc.FireArrow(vecTarget, 0.0, 700.0, ENERGY_BALL_MODEL);
					if(projectile != -1)
					{
						ProjectileDamage[projectile] = Barracks_UnitExtraDamageCalc(npc.index, GetClientOfUserId(npc.OwnerUserId), 400.0, 1);
						SetEntityRenderColor(projectile, 200, 0, 200, 255);

						float vecPos[3]; WorldSpaceCenter(projectile, vecPos);
						int trail = ParticleEffectAt(vecPos, "unusual_magicsmoke_purple_glow", 5.0);
						SetParent(projectile, trail);
						TrailRef[projectile] = EntIndexToEntRef(trail);
						WandProjectile_ApplyFunctionToEntity(projectile, BarrackVoidSpreader_Touch);
					}
				}
			}
		}

		BarrackBody_ThinkMove(npc.index, 185.0, "ACT_MP_STAND_SECONDARY", "ACT_MP_RUN_SECONDARY", 145000.0);
	}
}

public void BarrackVoidSpreader_Touch(int entity, int target)
{
	int owner = GetEntPropEnt(entity, Prop_Send, "m_hOwnerEntity");
	if(target > 0 && target < MAXENTITIES && IsValidEntity(owner) && IsValidEnemy(owner, target, true, true))
	{
		BarrackBody npc = view_as<BarrackBody>(owner);
		int client = GetClientOfUserId(npc.OwnerUserId);

		if(GetRandomFloat(0.0, 1.0) < 0.5)
			ApplyStatusEffect(client ? client : owner, target, "Maimed", 1.5);

		BarracksVoid_Infect(owner, target, ProjectileDamage[entity], 0.4);
		SDKHooks_TakeDamage(target, owner, client, ProjectileDamage[entity], DMG_BULLET, -1);
	}
	if(IsValidEntity(TrailRef[entity]))
		RemoveEntity(EntRefToEntIndex(TrailRef[entity]));

	RemoveEntity(entity);
}

void BarrackVoidSpreader_NPCDeath(int entity)
{
	BarrackVoidSpreader npc = view_as<BarrackVoidSpreader>(entity);
	BarrackBody_NPCDeath(npc.index);
}
