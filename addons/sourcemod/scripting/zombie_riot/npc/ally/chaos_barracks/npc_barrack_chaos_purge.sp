#pragma semicolon 1
#pragma newdecls required

#define PURGE_SHOTGUN		0
#define PURGE_TRANSITION	1
#define PURGE_MINIGUN		2
#define PURGE_CHARGE		3

#define PURGE_MINIGUN_HEALTH	0.6
#define PURGE_BURST_WINDOW		1.0		// Falling to the minigun phase faster than this shields it
#define PURGE_CHARGE_MAX_TIME	6.0		// Blows up on the spot if it never reaches anything

#define PURGE_TRAMPLE_DAMAGE	1000.0
#define PURGE_TRAMPLE_RADIUS	100.0
#define PURGE_TRAMPLE_MAX_HIT	10
#define PURGE_TRAMPLE_KNOCKBACK	200.0
#define PURGE_TRAMPLE_KNOCKBACK_RAID	20.0

static float ProjectileDamage[MAXENTITIES];
static int Phase[MAXENTITIES];
static float PhaseEnd[MAXENTITIES];
static float NextBarrage[MAXENTITIES];
static int RocketsLeft[MAXENTITIES];
static bool Spinning[MAXENTITIES];
static float LastFull[MAXENTITIES];
static float ChargeEnd[MAXENTITIES];
static float NextTrample[MAXENTITIES];
static int CmdBeforeLock[MAXENTITIES];
static bool CmdLocked[MAXENTITIES];

// Only valid during a BarrackChaosPurge_Trample call
static int TrampleUnit;

void Barracks_Chaos_Purge_Precache()
{
	PrecacheModel("models/workshop/weapons/c_models/c_trenchgun/c_trenchgun.mdl");
	PrecacheSound("weapons/tf2_backshot_shotty.wav");
	PrecacheSound("vo/heavy_battlecry01.mp3");
	PrecacheModel("models/player/heavy.mdl");

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Barracks Infused Purge");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_barrack_chaos_purge");
	strcopy(data.Icon, sizeof(data.Icon), "");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Ally;
	data.Func = ClotSummon;
	NPC_Add(data);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3])
{
	return BarrackChaosPurge(client, vecPos, vecAng);
}

methodmap BarrackChaosPurge < BarrackBody
{
	public BarrackChaosPurge(int client, float vecPos[3], float vecAng[3])
	{
		BarrackChaosPurge npc = view_as<BarrackChaosPurge>(BarrackBody(client, vecPos, vecAng, "5200", "models/player/heavy.mdl", STEPTYPE_ROBOT, "0.67", _, "models/pickups/pickup_powerup_strength_arm.mdl"));

		i_NpcWeight[npc.index] = 3;
		KillFeed_SetKillIcon(npc.index, "minigun");

		npc.m_iBleedType = BLEEDTYPE_NORMAL;

		func_NPCOnTakeDamage[npc.index] = BarrackChaosPurge_OnTakeDamage;
		func_NPCDeath[npc.index] = BarrackChaosPurge_NPCDeath;
		func_NPCThink[npc.index] = BarrackChaosPurge_ClotThink;

		npc.m_flSpeed = 300.0;

		// Base resistance, the transition one multiplies with it
		npc.m_flMeleeArmor = 0.75;
		npc.m_flRangedArmor = 0.75;

		npc.m_iWearable2 = npc.EquipItem("head", "models/workshop/player/items/all_class/spr17_wingman/spr17_wingman_heavy.mdl");
		npc.m_iWearable3 = npc.EquipItem("head", "models/workshop/player/items/heavy/sbox2014_war_pants/sbox2014_war_pants.mdl");
		npc.m_iWearable4 = npc.EquipItem("head", "models/player/items/heavy/heavy_wolf_helm.mdl");
		npc.m_iWearable5 = npc.EquipItem("head", "models/player/items/heavy/heavy_wolf_chest.mdl");
		npc.m_iWearable8 = npc.EquipItem("head", "models/workshop_partner/player/items/heavy/dex_sarifarm/dex_sarifarm.mdl");

		SetEntProp(npc.index, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable2, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable3, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable4, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable5, Prop_Send, "m_nSkin", 1);
		SetEntProp(npc.m_iWearable8, Prop_Send, "m_nSkin", 1);

		Phase[npc.index] = PURGE_SHOTGUN;
		PhaseEnd[npc.index] = 0.0;
		NextBarrage[npc.index] = 0.0;
		RocketsLeft[npc.index] = 0;
		Spinning[npc.index] = false;
		LastFull[npc.index] = GetGameTime();
		b_NpcUnableToDie[npc.index] = true;
		CmdLocked[npc.index] = false;
		npc.m_iWearable1 = npc.EquipItem("head", "models/workshop/weapons/c_models/c_russian_riot/c_russian_riot.mdl");

		return npc;
	}
}

public void BarrackChaosPurge_ClotThink(int iNPC)
{
	BarrackChaosPurge npc = view_as<BarrackChaosPurge>(iNPC);
	float GameTime = GetGameTime(iNPC);
	// Outside of ThinkStart so nothing can hold the explosion back
	if(Phase[npc.index] == PURGE_CHARGE && (ChargeEnd[npc.index] < GameTime || (PhaseEnd[npc.index] && PhaseEnd[npc.index] < GameTime)))
	{
		BarracksChaos_SelfExplode(npc.index, BarracksChaos_Damage(npc.index, 60000.0, 1), 200.0, _, _, "asplode_hoodoo");
		BarracksChaos_Sound(npc.index, "mvm/mvm_tank_explode.wav");
		SmiteNpcToDeath(npc.index);
		return;
	}

	if(BarrackBody_ThinkStart(npc.index, GameTime))
	{
		// Shares the owner's last stand buff, but is stuck on aggressive for it
		int owner = GetClientOfUserId(npc.OwnerUserId);
		if(owner > 0 && HasSpecificBuff(owner, "Chaos Overflow"))
		{
			ApplyStatusEffect(npc.index, npc.index, "Chaos Overflow", 1.0);

			if(!CmdLocked[npc.index])
			{
				CmdLocked[npc.index] = true;
				CmdBeforeLock[npc.index] = npc.CmdOverride;
			}
			npc.CmdOverride = Command_Aggressive;
		}
		else if(CmdLocked[npc.index])
		{
			CmdLocked[npc.index] = false;

			// The charge stays aggressive on its own
			if(Phase[npc.index] != PURGE_CHARGE)
				npc.CmdOverride = CmdBeforeLock[npc.index];
		}

		int client = BarrackBody_ThinkTarget(npc.index, true, GameTime);

		float flDistanceToTarget = FAR_FUTURE;
		float vecTarget[3], vecMe[3]; WorldSpaceCenter(npc.index, vecMe);
		if(npc.m_iTarget > 0)
		{
			WorldSpaceCenter(npc.m_iTarget, vecTarget);
			flDistanceToTarget = GetVectorDistance(vecTarget, vecMe, true);
		}

		float health = BarracksChaos_HealthRatio(npc.index);
		if(health >= 0.99)
			LastFull[npc.index] = GetGameTime();

		if(Phase[npc.index] == PURGE_SHOTGUN && health < PURGE_MINIGUN_HEALTH)
		{
			BarrackChaosPurge_SetPhase(npc, PURGE_TRANSITION);
			PhaseEnd[npc.index] = GameTime + 3.0;
		}
		else if(Phase[npc.index] == PURGE_TRANSITION && PhaseEnd[npc.index] < GameTime)
		{
			BarrackChaosPurge_SetPhase(npc, PURGE_MINIGUN);
			NextBarrage[npc.index] = GameTime + 3.0;
		}

		bool firing;
		bool canSee = npc.m_iTarget > 0 && IsValidEnemy(npc.index, Can_I_See_Enemy(npc.index, npc.m_iTarget));

		switch(Phase[npc.index])
		{
			case PURGE_SHOTGUN:
			{
				if(canSee && flDistanceToTarget < (250.0 * 250.0) && npc.m_flNextRangedAttack < GameTime)
				{
					npc.m_flNextRangedAttack = GameTime + (0.8 * npc.BonusFireRate);
					npc.AddGesture("ACT_MP_ATTACK_STAND_SECONDARY");
					BarracksChaos_Sound(npc.index, "weapons/family_business_shoot.wav");
					npc.FaceTowards(vecTarget, 30000.0);

					for(int i; i < 10; i++)
						BarrackChaosPurge_Bullet(npc, client, vecMe, vecTarget, 1600.0, 0.1);
				}

				BarrackBody_ThinkMove(npc.index, 300.0, "ACT_MP_STAND_SECONDARY", "ACT_MP_RUN_SECONDARY", 150.0 * 150.0);
			}
			case PURGE_TRANSITION:
			{
				if(canSee && flDistanceToTarget < (500.0 * 500.0))
				{
					firing = true;
					BarrackChaosPurge_Minigun(npc, client, vecMe, vecTarget, 1500.0, GameTime);
				}

				BarrackBody_ThinkMove(npc.index, 0.0, "ACT_MP_DEPLOYED_IDLE", "ACT_MP_DEPLOYED_IDLE", _, false);
			}
			case PURGE_MINIGUN:
			{
				if(RocketsLeft[npc.index])
				{
					if(npc.m_flNextRangedAttack < GameTime)
					{
						if(canSee)
						{
							BarracksChaos_Sound(npc.index, "weapons/rocket_shoot.wav");
							PredictSubjectPositionForProjectiles(npc, npc.m_iTarget, 1100.0, _, vecTarget);
							int projectile = npc.FireParticleRocket(vecTarget, 0.0, 1100.0, 0.0, "rockettrail");
							if(projectile != -1)
							{
								ApplyCustomModelToWandProjectile(projectile, "models/weapons/w_models/w_rocket.mdl", 1.0, "");
								ProjectileDamage[projectile] = BarracksChaos_Damage(npc.index, 8000.0, 1);
								WandProjectile_ApplyFunctionToEntity(projectile, BarrackChaosPurge_Touch);
							}
						}

						if(--RocketsLeft[npc.index] == 0)
							BarrackChaosPurge_SetWeapon(npc, "models/workshop/weapons/c_models/c_trenchgun/c_trenchgun.mdl");
					}
				}
				else if(canSee && NextBarrage[npc.index] < GameTime && flDistanceToTarget < (600.0 * 600.0))
				{
					NextBarrage[npc.index] = GameTime + (15.0 * npc.BonusFireRate);
					RocketsLeft[npc.index] = 8;
					BarrackChaosPurge_SetWeapon(npc, "models/workshop/weapons/c_models/c_quadball/c_quadball.mdl");
				}
				else if(canSee && flDistanceToTarget < (400.0 * 400.0))
				{
					BarrackChaosPurge_SMG(npc, client, vecMe, vecTarget, 2000.0, GameTime);
				}

				BarrackBody_ThinkMove(npc.index, 300.0, "ACT_MP_STAND_SECONDARY", "ACT_MP_RUN_SECONDARY", 250.0 * 250.0);
			}
			case PURGE_CHARGE:
			{
				// Ignores follow and hold orders from here on
				npc.CmdOverride = Command_Aggressive;

				if(NextTrample[npc.index] < GameTime)
				{
					NextTrample[npc.index] = GameTime + 0.1;
					BarrackChaosPurge_Trample(npc, client);
				}

				if(!PhaseEnd[npc.index] && flDistanceToTarget < (120.0 * 120.0))
				{
					PhaseEnd[npc.index] = GameTime + 1.0;
					EmitSoundToAll("vo/heavy_battlecry01.mp3", npc.index, SNDCHAN_VOICE, 80, _, 0.8);
				}

				BarrackBody_ThinkMove(npc.index, 400.0, "ACT_MP_STAND_MELEE", "ACT_MP_RUN_MELEE");
			}
		}

		if(!firing)
			BarrackChaosPurge_StopMinigun(npc);
	}
}

// Invincible, walked through and left alone by enemies
static void BarrackChaosPurge_SetShield(int entity, bool enable)
{
	b_NpcIsInvulnerable[entity] = enable;
	b_ThisEntityIgnored[entity] = enable;
}

// A burst that reaches the minigun phase too fast stops at its threshold and shields it
// The killing hit instead heals it to full and starts the charge
public Action BarrackChaosPurge_OnTakeDamage(int victim, int &attacker, int &inflictor, float &damage, int &damagetype, int &weapon, float damageForce[3], float damagePosition[3], int damagecustom)
{
	Action action = BarrackBody_OnTakeDamage(victim, attacker, inflictor, damage, damagetype, weapon, damageForce, damagePosition, damagecustom);
	if(attacker < 1 || CheckInHud() || Phase[victim] == PURGE_CHARGE)
		return action;

	int health = GetEntProp(victim, Prop_Data, "m_iHealth");
	float maxHealth = float(ReturnEntityMaxHealth(victim));
	int minigun = RoundToCeil(maxHealth * PURGE_MINIGUN_HEALTH) - 1;

	if(Phase[victim] == PURGE_SHOTGUN && health > minigun && GetGameTime() - LastFull[victim] < PURGE_BURST_WINDOW && health - damage <= minigun)
	{
		damage = float(health - minigun);
		BarrackChaosPurge_SetShield(victim, true);
		return Plugin_Changed;
	}

	if(damage >= health)
	{
		damage = 0.0;
		SetEntProp(victim, Prop_Data, "m_iHealth", RoundToNearest(maxHealth));
		b_NpcUnableToDie[victim] = false;
		BarracksChaos_KamikazeResist(victim);
		ChargeEnd[victim] = GetGameTime(victim) + PURGE_CHARGE_MAX_TIME;
		NextTrample[victim] = 0.0;
		BarrackChaosPurge_SetPhase(view_as<BarrackChaosPurge>(victim), PURGE_CHARGE);
		return Plugin_Changed;
	}

	return action;
}

static void BarrackChaosPurge_Trample(BarrackChaosPurge npc, int client)
{
	TrampleUnit = npc.index;

	float pos[3]; WorldSpaceCenter(npc.index, pos);
	Explode_Logic_Custom(BarracksChaos_Damage(npc.index, PURGE_TRAMPLE_DAMAGE, 0), client > 0 ? client : npc.index, npc.index, -1, pos, PURGE_TRAMPLE_RADIUS, _, _, false, PURGE_TRAMPLE_MAX_HIT, .FunctionToCallOnHit = BarrackChaosPurge_TrampleHit);
}

static void BarrackChaosPurge_TrampleHit(int attacker, int victim, float damage, int weapon)
{
	BarracksChaos_Element(TrampleUnit, victim, damage, BARRACKS_CHAOS_MELEE);

	if(!view_as<CClotBody>(victim).IsOnGround())
		return;

	float knockback = PURGE_TRAMPLE_KNOCKBACK;
	if(b_thisNpcIsARaid[victim])
		knockback = PURGE_TRAMPLE_KNOCKBACK_RAID;
	else if(b_thisNpcIsABoss[victim])
		knockback *= 0.5;

	Custom_Knockback(TrampleUnit, victim, knockback, true);
}

static void BarrackChaosPurge_SetWeapon(BarrackChaosPurge npc, const char[] model)
{
	if(IsValidEntity(npc.m_iWearable1))
		RemoveEntity(npc.m_iWearable1);

	if(model[0])
		npc.m_iWearable1 = npc.EquipItem("head", model);

	// Short delay before the new weapon can be used
	npc.m_flNextRangedAttack = GetGameTime(npc.index) + 0.2;
}

static void BarrackChaosPurge_SetPhase(BarrackChaosPurge npc, int phase)
{
	// 50% resistance while switching to the minigun
	if(phase == PURGE_TRANSITION)
	{
		npc.m_flMeleeArmor *= 0.5;
		npc.m_flRangedArmor *= 0.5;
		npc.StopPathing();
		npc.m_flSpeed = 0.0;
		BarracksChaos_Sound(npc.index, "mvm/giant_heavy/giant_heavy_gunwindup.wav");
	}
	else if(Phase[npc.index] == PURGE_TRANSITION)
	{
		npc.m_flMeleeArmor *= 2.0;
		npc.m_flRangedArmor *= 2.0;
	}

	if(phase == PURGE_MINIGUN)
		BarrackChaosPurge_SetShield(npc.index, false);

	Phase[npc.index] = phase;
	PhaseEnd[npc.index] = 0.0;
	RocketsLeft[npc.index] = 0;
	npc.m_iChanged_WalkCycle = -1;

	if(phase == PURGE_TRANSITION)
		BarrackChaosPurge_SetWeapon(npc, "models/workshop/weapons/c_models/c_iron_curtain/c_iron_curtain.mdl");
	else if(phase == PURGE_MINIGUN)
		BarrackChaosPurge_SetWeapon(npc, "models/workshop/weapons/c_models/c_trenchgun/c_trenchgun.mdl");
	else
		BarrackChaosPurge_SetWeapon(npc, "");
}

static void BarrackChaosPurge_Bullet(BarrackChaosPurge npc, int client, float vecMe[3], const float vecTarget[3], float raw, float spread)
{
	float dir[3], angles[3], right[3], up[3];
	MakeVectorFromPoints(vecMe, vecTarget, dir);
	GetVectorAngles(dir, angles);
	GetAngleVectors(angles, dir, right, up);

	float x = GetRandomFloat(-spread, spread);
	float y = GetRandomFloat(-spread, spread);
	for(int i; i < 3; i++)
	{
		dir[i] += x * right[i] + y * up[i];
	}
	NormalizeVector(dir, dir);

	float damage = BarracksChaos_Damage(npc.index, raw, 1);
	int target = FireBullet(npc.index, npc.m_iWearable1, vecMe, dir, damage, 3000.0, DMG_BULLET, "bullet_tracer01_red", client, 1.0);
	if(target > 0 && IsValidEnemy(npc.index, target))
		BarracksChaos_Element(npc.index, target, damage, BARRACKS_CHAOS_RANGED);
}

static void BarrackChaosPurge_Minigun(BarrackChaosPurge npc, int client, float vecMe[3], float vecTarget[3], float raw, float GameTime)
{
	npc.FaceTowards(vecTarget, 30000.0);
	if(npc.m_flNextRangedAttack > GameTime)
		return;

	npc.m_flNextRangedAttack = GameTime + (0.09 * npc.BonusFireRate);
	npc.AddGesture("ACT_MP_ATTACK_STAND_PRIMARY");

	if(!Spinning[npc.index])
	{
		Spinning[npc.index] = true;
		BarracksChaos_Sound(npc.index, "mvm/giant_heavy/giant_heavy_gunfire.wav", SNDCHAN_STATIC);
	}

	BarrackChaosPurge_Bullet(npc, client, vecMe, vecTarget, raw, 0.03);
}

static void BarrackChaosPurge_SMG(BarrackChaosPurge npc, int client, float vecMe[3], float vecTarget[3], float raw, float GameTime)
{
	npc.FaceTowards(vecTarget, 30000.0);
	if(npc.m_flNextRangedAttack > GameTime)
		return;

	npc.m_flNextRangedAttack = GameTime + (0.09 * npc.BonusFireRate);
	npc.AddGesture("ACT_MP_ATTACK_STAND_SECONDARY");
	BarracksChaos_Sound(npc.index, "weapons/tf2_backshot_shotty.wav", SNDCHAN_VOICE);
	BarrackChaosPurge_Bullet(npc, client, vecMe, vecTarget, raw, 0.05);
}

static void BarrackChaosPurge_StopMinigun(BarrackChaosPurge npc)
{
	if(!Spinning[npc.index])
		return;

	Spinning[npc.index] = false;
	StopSound(npc.index, SNDCHAN_STATIC, "mvm/giant_heavy/giant_heavy_gunfire.wav");
}

public void BarrackChaosPurge_Touch(int entity, int target)
{
	int owner = GetEntPropEnt(entity, Prop_Send, "m_hOwnerEntity");
	if(IsValidEntity(owner))
	{
		float pos[3]; GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", pos);
		TE_Particle("ExplosionCore_MidAir", pos, NULL_VECTOR, NULL_VECTOR, _, _, _, _, _, _, _, _, _, _, 0.0);
		EmitAmbientSound("weapons/explode1.wav", pos);
		BarracksChaos_Explode(owner, pos, ProjectileDamage[entity], 150.0, BARRACKS_CHAOS_RANGED);
	}

	int particle = EntRefToEntIndex(i_WandParticle[entity]);
	if(particle > 0)
		RemoveEntity(particle);

	RemoveEntity(entity);
}

void BarrackChaosPurge_NPCDeath(int entity)
{
	BarrackChaosPurge npc = view_as<BarrackChaosPurge>(entity);
	BarrackChaosPurge_StopMinigun(npc);
	BarrackChaosPurge_SetShield(npc.index, false);
	if(IsValidEntity(npc.m_iWearable8))
		RemoveEntity(npc.m_iWearable8);

	BarrackBody_NPCDeath(npc.index);
}
