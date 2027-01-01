#pragma semicolon 1
#pragma newdecls required

//Zombies under Monoculus' watch, each with a haunted eyeball for a hat

#define EYE_ROCKET_DAMAGE		200.0
#define EYE_ROCKET_SPEED		750.0
#define EYE_ROCKET_COOLDOWN		2.5

#define EYE_FIREBALL_DAMAGE		130.0
#define EYE_FIREBALL_SPEED		550.0
#define EYE_FIREBALL_RADIUS		180.0
#define EYE_FIREBALL_COOLDOWN	2.5
#define EYE_FIREBALL_BURN_TIME	4.0
#define EYE_FIREBALL_BURN		10.0		//Per burn tick (0.5s)

#define EYE_ORB_DAMAGE			180.0
#define EYE_ORB_SPEED			300.0
#define EYE_ORB_RADIUS			120.0
#define EYE_ORB_COOLDOWN		2.5
#define EYE_ORB_CHAOS			10		//Chaos damage on top of the blast
#define EYE_ORB_PARTICLE		"drg_cow_rockettrail_fire_charged_blue"

#define EYE_LASER_DAMAGE		350.0
#define EYE_LASER_COOLDOWN		2.0		//A shot every 3.5s with the warning
#define EYE_LASER_WARNING		1.5
#define EYE_LASER_LOCK			0.4			//Aim stops following this long before the shot
#define EYE_LASER_RANGE			9999.0
#define EYE_LASER_DROP			20.0	//Aims this far below their middle, out of their eyes
#define EYE_MELEE_DAMAGE		30.0	//The ranged ones, when they have nothing to shoot
#define EYE_MELEE_RANGE		85.0
#define EYE_HEIGHT				68.0	//Where shots leave from, above their feet
#define EYE_HEIGHT_PYRO			62.0	//Hunched, and has no eyes attachment to use

#define EYE_HEAVY_DAMAGE		90.0
#define EYE_GIANT_DAMAGE		500.0

#define EYE_PROJECTILE_MODEL	"models/props_halloween/eyeball_projectile.mdl"
#define EYE_LASER_SOUND			"ambient/energy/zap9.wav"
#define EYE_LASER_VOLUME		0.7
#define EYE_LASER_PITCH			130
#define EYE_ROCKET_SOUND		"weapons/rocket_shoot.wav"
#define EYE_FIREBALL_SOUND		"misc/halloween/spell_fireball_cast.wav"
#define EYE_ORB_SOUND			"misc/halloween/spell_meteor_cast.wav"
#define EYE_HAT(%1)				"models/player/items/all_class/haunted_eyeball_hat_" ... %1 ... ".mdl"
#define EYE_SKIN(%1)			"models/player/items/" ... %1 ... "/" ... %1 ... "_zombie.mdl"

static const char g_EyeClasses[][] = { "sniper", "soldier", "pyro", "medic", "heavy" };

static bool b_EyeClosing[MAXENTITIES];
static float f_EyeAimStart[MAXENTITIES];	//When the laser warning began, 0 when idle
static float f_EyeAim[MAXENTITIES][3];
static int i_EyeBeam;
static float f_EyeSniperAnnounce;	//Own timer, the diversion one is declared too late to share

void EyeZombies_OnMapStart_NPC()
{
	Wizard_Precache();
	f_EyeSniperAnnounce = 0.0;
	char buffer[PLATFORM_MAX_PATH];
	for(int i; i < sizeof(g_EyeClasses); i++)
	{
		FormatEx(buffer, sizeof(buffer), "models/player/%s.mdl", g_EyeClasses[i]);
		PrecacheModel(buffer);
		FormatEx(buffer, sizeof(buffer), "models/player/items/%s/%s_zombie.mdl", g_EyeClasses[i], g_EyeClasses[i]);
		PrecacheModel(buffer);
		FormatEx(buffer, sizeof(buffer), "models/player/items/all_class/haunted_eyeball_hat_%s.mdl", g_EyeClasses[i]);
		PrecacheModel(buffer);
	}
	PrecacheModel(EYE_PROJECTILE_MODEL);
	PrecacheModel("models/weapons/c_models/c_sniperrifle/c_sniperrifle.mdl");
	PrecacheModel("models/weapons/c_models/c_shovel/c_shovel.mdl");
	PrecacheModel("models/weapons/c_models/c_fireaxe_pyro/c_fireaxe_pyro.mdl");
	PrecacheModel("models/weapons/c_models/c_bonesaw/c_bonesaw.mdl");
	PrecacheSound("weapons/sniper_railgun_world_reload.wav");
	i_EyeBeam = PrecacheModel("materials/sprites/laserbeam.vmt");
	PrecacheSound(EYE_ROCKET_SOUND);
	PrecacheSound(EYE_FIREBALL_SOUND);
	PrecacheSound(EYE_ORB_SOUND);
	PrecacheSound(EYE_LASER_SOUND);

	EyeZombies_Add("20/20-Eyed Sniper", "npc_eye_sniper", "eye_sniper", 0, EyeSniperSummon);
	EyeZombies_Add("Eyesore Soldier", "npc_eye_soldier", "eye_soldier", 0, EyeSoldierSummon);
	EyeZombies_Add("Fiery-Eyed Pyro", "npc_eye_pyro", "eye_pyro", 0, EyePyroSummon);
	EyeZombies_Add("Eyeful Sorcerer", "npc_eye_medic", "eye_sorcerer", 0, EyeMedicSummon);
	EyeZombies_Add("Visionary", "npc_eye_heavy", "visionary", 0, EyeHeavySummon);
	EyeZombies_Add("Giant Visionary", "npc_eye_heavy_giant", "visionary", MVM_CLASS_FLAG_MINIBOSS, EyeGiantSummon);
}

static void EyeZombies_Add(const char[] name, const char[] plugin, const char[] icon, int flags, Function func)
{
	NPCData data;
	strcopy(data.Name, sizeof(data.Name), name);
	strcopy(data.Plugin, sizeof(data.Plugin), plugin);
	strcopy(data.Icon, sizeof(data.Icon), icon);
	data.IconCustom = true;
	data.Flags = flags;
	data.Category = Type_Common;
	data.Func = func;
	NPC_Add(data);
}

static any EyeSniperSummon(int client, float vecPos[3], float vecAng[3], int team)
{
	CClotBody npc = CClotBody(vecPos, vecAng, "models/player/sniper.mdl", "1.0", "2500", team);
	EyeZombie_Setup(npc, "sniper", EYE_SKIN("sniper"), EYE_HAT("sniper"), "models/weapons/c_models/c_sniperrifle/c_sniperrifle.mdl", "ACT_MP_RUN_PRIMARY", 230.0);
	func_NPCThink[npc.index] = view_as<Function>(EyeSniper_ClotThink);
	npc.m_flNextRangedAttack = GetGameTime(npc.index) + 3.0;
	f_EyeAimStart[npc.index] = 0.0;

	//Arrives announced and far away, like the Winter Sniper
	if(team != TFTeam_Red)
	{
		if(f_EyeSniperAnnounce < GetGameTime())
		{
			EmitSoundToAll("weapons/sniper_railgun_world_reload.wav", _, _, _, _, 1.0);
			EmitSoundToAll("weapons/sniper_railgun_world_reload.wav", _, _, _, _, 1.0);
			for(int player = 1; player <= MaxClients; player++)
			{
				if(IsClientInGame(player) && !IsFakeClient(player))
				{
					SetGlobalTransTarget(player);
					ShowGameText(player, "voice_player", 1, "%t", "Snipers Appear");
				}
			}
		}
		f_EyeSniperAnnounce = GetGameTime() + 20.0;
		TeleportDiversioToRandLocation(npc.index, _, 1750.0, 1250.0);
	}
	return npc;
}

static any EyeSoldierSummon(int client, float vecPos[3], float vecAng[3], int team)
{
	CClotBody npc = CClotBody(vecPos, vecAng, "models/player/soldier.mdl", "1.0", "3500", team);
	EyeZombie_Setup(npc, "soldier", EYE_SKIN("soldier"), EYE_HAT("soldier"), "models/weapons/c_models/c_shovel/c_shovel.mdl", "ACT_MP_RUN_MELEE", 240.0);
	func_NPCThink[npc.index] = view_as<Function>(EyeSoldier_ClotThink);
	return npc;
}

static any EyePyroSummon(int client, float vecPos[3], float vecAng[3], int team)
{
	CClotBody npc = CClotBody(vecPos, vecAng, "models/player/pyro.mdl", "1.0", "3500", team);
	EyeZombie_Setup(npc, "pyro", EYE_SKIN("pyro"), EYE_HAT("pyro"), "models/weapons/c_models/c_fireaxe_pyro/c_fireaxe_pyro.mdl", "ACT_MP_RUN_MELEE", 260.0);
	func_NPCThink[npc.index] = view_as<Function>(EyePyro_ClotThink);
	return npc;
}

static any EyeMedicSummon(int client, float vecPos[3], float vecAng[3], int team)
{
	CClotBody npc = CClotBody(vecPos, vecAng, "models/player/medic.mdl", "1.0", "3000", team);
	EyeZombie_Setup(npc, "medic", EYE_SKIN("medic"), EYE_HAT("medic"), "models/weapons/c_models/c_bonesaw/c_bonesaw.mdl", "ACT_MP_RUN_MELEE", 250.0);
	func_NPCThink[npc.index] = view_as<Function>(EyeMedic_ClotThink);
	//Blue, as they deal chaos
	SetEntityRenderColor(npc.index, 100, 220, 255, 255);
	SetEntityRenderColor(npc.m_iWearable1, 100, 220, 255, 255);
	return npc;
}

static any EyeHeavySummon(int client, float vecPos[3], float vecAng[3], int team)
{
	CClotBody npc = CClotBody(vecPos, vecAng, "models/player/heavy.mdl", "1.0", "9000", team);
	EyeZombie_Setup(npc, "heavy", EYE_SKIN("heavy"), EYE_HAT("heavy"), "", "ACT_MP_RUN_MELEE", 230.0);
	npc.m_flRangedArmor = 0.8;
	func_NPCThink[npc.index] = view_as<Function>(EyeHeavy_ClotThink);
	EyeZombie_Fists(npc, 0.9);
	return npc;
}

static any EyeGiantSummon(int client, float vecPos[3], float vecAng[3], int team)
{
	CClotBody npc = CClotBody(vecPos, vecAng, "models/player/heavy.mdl", "1.6", "40000", team, false, true);
	EyeZombie_Setup(npc, "heavy", EYE_SKIN("heavy"), EYE_HAT("heavy"), "", "ACT_MP_RUN_MELEE", 210.0);
	npc.m_flRangedArmor = 0.7;
	func_NPCThink[npc.index] = view_as<Function>(EyeGiant_ClotThink);
	i_NpcWeight[npc.index] = 3;
	EyeZombie_Fists(npc, 1.7);
	return npc;
}

static void EyeZombie_Setup(CClotBody npc, const char[] voice, const char[] skinModel, const char[] hat, const char[] weapon, const char[] run, float speed)
{
	Wizard_Setup(npc, voice, skinModel, speed);

	int activity = npc.LookupActivity(run);
	if(activity > 0)
		npc.StartActivity(activity);

	npc.m_iWearable2 = npc.EquipItem("head", hat);
	if(weapon[0])
		npc.m_iWearable3 = npc.EquipItem("head", weapon);

	b_EyeClosing[npc.index] = false;
	npc.m_flNextRangedAttack = GetGameTime(npc.index) + 2.0;
}

//An eyeball over each fist
static void EyeZombie_Fists(CClotBody npc, float size)
{
	static const char Hands[][] = { "effect_hand_l", "effect_hand_r" };
	for(int i; i < sizeof(Hands); i++)
	{
		int eye = npc.EquipItemSeperate(EYE_PROJECTILE_MODEL, _, _, size, _, true);
		b_ThisEntityIgnored[eye] = true;
		SetParent(npc.index, eye, Hands[i]);

		//Found by eye in game, tail running back up the forearm
		float angles[3] = {0.0, 90.0, 0.0};
		angles[0] = i ? -10.0 : 10.0;
		float origin[3];
		if(i)
		{
			origin[1] = -2.0;
			origin[2] = -2.0;
		}
		else
		{
			origin[1] = -3.0;
			origin[2] = size > 1.0 ? 3.0 : 2.0;	//Giant sits differently
		}
		//Local to the attachment, as it is parented
		TeleportEntity(eye, origin, angles, NULL_VECTOR);
		if(i)
			npc.m_iWearable4 = eye;
		else
			npc.m_iWearable3 = eye;
	}
}

//Keeps between the two ranges, true when the target is in sight and close enough to shoot
static bool EyeZombie_Kite(CClotBody npc, int target, float minRange, float maxRange)
{
	int entity = npc.index;
	float vecTarget[3], vecSelf[3];
	WorldSpaceCenter(target, vecTarget);
	WorldSpaceCenter(entity, vecSelf);
	float distance = GetVectorDistance(vecTarget, vecSelf);
	bool visible = Can_I_See_Enemy(entity, target) == target;

	if(!visible || distance > maxRange)
		b_EyeClosing[entity] = true;
	else if(distance < maxRange - 200.0)
		b_EyeClosing[entity] = false;

	float backoff[3];
	if(!b_EyeClosing[entity] && distance < minRange)
		BackoffFromOwnPositionAndAwayFromEnemy(npc, target, _, backoff);

	npc.m_bAllowBackWalking = false;
	if(b_EyeClosing[entity])
	{
		Wizard_Chase(npc, target);
	}
	else if(distance < minRange && Wizard_GroundAt(npc, backoff))
	{
		npc.SetGoalVector(backoff, true);
		npc.StartPathing();
		//Backwards, keeping the eye on them
		npc.m_bAllowBackWalking = true;
		npc.FaceTowards(vecTarget, 2000.0);
	}
	else
	{
		npc.StopPathing();
		npc.FaceTowards(vecTarget, 2000.0);
	}
	return visible && distance <= maxRange;
}

//Where the eyeball sits
static void EyeZombie_Eye(CClotBody npc, float height, float pos[3])
{
	GetEntPropVector(npc.index, Prop_Data, "m_vecAbsOrigin", pos);
	pos[2] += height;
}

//Between shots, the ranged ones swipe at whoever is right on them
static void EyeZombie_Swipe(CClotBody npc, int target)
{
	if(Wizard_Melee(npc, target, EYE_MELEE_DAMAGE, 0.6, _, _, EYE_MELEE_RANGE))
		EmitSoundToAll("weapons/boxing_gloves_hit2.wav", npc.index, _, NORMAL_ZOMBIE_SOUNDLEVEL);
}

//False when there's nobody to fight
static bool EyeZombie_Think(CClotBody npc)
{
	if(!Wizard_Think(npc))
		return false;

	if(IsValidEnemy(npc.index, npc.m_iTarget))
		return true;

	npc.StopPathing();
	npc.m_flGetClosestTargetTime = 0.0;
	return false;
}

static void EyeSoldier_ClotThink(int iNPC)
{
	CClotBody npc = view_as<CClotBody>(iNPC);
	if(!EyeZombie_Think(npc))
		return;

	int target = npc.m_iTarget;
	if(!EyeZombie_Kite(npc, target, 350.0, 900.0) || npc.m_flNextRangedAttack > GetGameTime(iNPC))
	{
		EyeZombie_Swipe(npc, target);
		return;
	}

	npc.m_flNextMeleeAttack = GetGameTime(iNPC) + 0.5;
	npc.m_flNextRangedAttack = GetGameTime(iNPC) + EYE_ROCKET_COOLDOWN;
	npc.AddGesture("ACT_MP_ATTACK_STAND_MELEE");
	EmitSoundToAll(EYE_ROCKET_SOUND, iNPC, _, NORMAL_ZOMBIE_SOUNDLEVEL);

	float vecTarget[3];
	WorldSpaceCenter(target, vecTarget);
	npc.FireRocket(vecTarget, EYE_ROCKET_DAMAGE, EYE_ROCKET_SPEED, _, _, _, EYE_HEIGHT - 54.0);
}

static void EyePyro_ClotThink(int iNPC)
{
	CClotBody npc = view_as<CClotBody>(iNPC);
	if(!EyeZombie_Think(npc))
		return;

	int target = npc.m_iTarget;
	if(!EyeZombie_Kite(npc, target, 250.0, 700.0) || npc.m_flNextRangedAttack > GetGameTime(iNPC))
	{
		EyeZombie_Swipe(npc, target);
		return;
	}

	npc.m_flNextMeleeAttack = GetGameTime(iNPC) + 0.5;
	npc.m_flNextRangedAttack = GetGameTime(iNPC) + EYE_FIREBALL_COOLDOWN;
	npc.AddGesture("ACT_MP_ATTACK_STAND_MELEE");
	EmitSoundToAll(EYE_FIREBALL_SOUND, iNPC, _, NORMAL_ZOMBIE_SOUNDLEVEL);

	float vecTarget[3];
	WorldSpaceCenter(target, vecTarget);
	float eye[3];
	EyeZombie_Eye(npc, EYE_HEIGHT_PYRO, eye);
	int ball = npc.FireParticleRocket(vecTarget, EYE_FIREBALL_DAMAGE, EYE_FIREBALL_SPEED, EYE_FIREBALL_RADIUS, "spell_fireball_small_red", true, true, true, eye);
	if(ball != -1)
		WandProjectile_ApplyFunctionToEntity(ball, EyePyro_FireballTouch);
}

//Sets those caught alight, then explodes as usual
static void EyePyro_FireballTouch(int entity, int target)
{
	int owner = GetEntPropEnt(entity, Prop_Send, "m_hOwnerEntity");
	if(IsValidEntity(owner) && target >= 0 && target < MAXENTITIES)
	{
		float pos[3], victimPos[3];
		GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", pos);
		for(int client = 1; client <= MaxClients; client++)
		{
			if(!IsValidEnemy(owner, client) || IgniteTimer[client])
				continue;

			WorldSpaceCenter(client, victimPos);
			if(GetVectorDistance(pos, victimPos) <= EYE_FIREBALL_RADIUS)
				NPC_Ignite(client, owner, EYE_FIREBALL_BURN_TIME, -1, EYE_FIREBALL_BURN);
		}
	}
	Rocket_Particle_StartTouch(entity, target);
}

static void EyeMedic_ClotThink(int iNPC)
{
	CClotBody npc = view_as<CClotBody>(iNPC);
	if(!EyeZombie_Think(npc))
		return;

	int target = npc.m_iTarget;
	if(!EyeZombie_Kite(npc, target, 300.0, 800.0) || npc.m_flNextRangedAttack > GetGameTime(iNPC))
	{
		EyeZombie_Swipe(npc, target);
		return;
	}

	npc.m_flNextMeleeAttack = GetGameTime(iNPC) + 0.5;
	npc.m_flNextRangedAttack = GetGameTime(iNPC) + EYE_ORB_COOLDOWN;
	npc.AddGesture("ACT_MP_ATTACK_STAND_MELEE");
	EmitSoundToAll(EYE_ORB_SOUND, iNPC, _, NORMAL_ZOMBIE_SOUNDLEVEL);

	float vecTarget[3];
	WorldSpaceCenter(target, vecTarget);
	float eye[3];
	EyeZombie_Eye(npc, EYE_HEIGHT, eye);
	int orb = npc.FireParticleRocket(vecTarget, EYE_ORB_DAMAGE, EYE_ORB_SPEED, EYE_ORB_RADIUS, EYE_ORB_PARTICLE, true, true, true, eye);
	if(orb != -1)
	{
		float angles[3];
		GetEntPropVector(orb, Prop_Data, "m_angRotation", angles);
		Initiate_HomingProjectile(orb, iNPC, 70.0, 5.0, false, true, angles, target);
		WandProjectile_ApplyFunctionToEntity(orb, EyeMedic_OrbTouch);
	}
}

static void EyeMedic_OrbTouch(int entity, int target)
{
	if(target > 0 && target < MAXENTITIES)
	{
		int owner = GetEntPropEnt(entity, Prop_Send, "m_hOwnerEntity");
		if(IsValidEntity(owner))
		{
			float pos[3];
			GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", pos);
			Explode_Logic_Custom(fl_rocket_particle_dmg[entity], owner, owner, -1, pos, EYE_ORB_RADIUS, _, _, b_rocket_particle_from_blue_npc[entity], .FunctionToCallOnHit = EyeMedic_OrbHit, .inflictor = owner);
		}
	}

	int particle = EntRefToEntIndex(i_WandParticle[entity]);
	if(IsValidEntity(particle))
		RemoveEntity(particle);

	RemoveEntity(entity);
}

static void EyeMedic_OrbHit(int attacker, int victim, float damage, int weapon)
{
	if(victim <= MaxClients)
		Elemental_AddChaosDamage(victim, attacker, EYE_ORB_CHAOS, _, true);
}

static void EyeSniper_Aim(int entity, int target)
{
	WorldSpaceCenter(target, f_EyeAim[entity]);
	f_EyeAim[entity][2] -= EYE_LASER_DROP;
}

static void EyeSniper_ClotThink(int iNPC)
{
	CClotBody npc = view_as<CClotBody>(iNPC);
	if(!EyeZombie_Think(npc))
	{
		//A skipped tick keeps the warning going, having no target ends it
		if(!IsValidEnemy(iNPC, npc.m_iTarget))
			f_EyeAimStart[iNPC] = 0.0;

		return;
	}

	int target = npc.m_iTarget;
	float gameTime = GetGameTime(iNPC);
	float eyes[3], angles[3];
	npc.GetAttachment("eyes", eyes, angles);

	if(!f_EyeAimStart[iNPC])
	{
		if(!EyeZombie_Kite(npc, target, 500.0, EYE_LASER_RANGE) || npc.m_flNextRangedAttack > gameTime)
		{
			EyeZombie_Swipe(npc, target);
			return;
		}

		f_EyeAimStart[iNPC] = gameTime;
		EyeSniper_Aim(iNPC, target);
	}

	npc.StopPathing();
	float elapsed = gameTime - f_EyeAimStart[iNPC];
	if(elapsed < EYE_LASER_WARNING - EYE_LASER_LOCK)
		EyeSniper_Aim(iNPC, target);

	npc.FaceTowards(f_EyeAim[iNPC], 15000.0);

	float direction[3], aim[3];
	MakeVectorFromPoints(eyes, f_EyeAim[iNPC], direction);
	GetVectorAngles(direction, aim);

	Ruina_Laser_Logic laser;
	laser.client = iNPC;
	laser.DoForwardTrace_Custom(aim, eyes, EYE_LASER_RANGE);

	int color[4] = {255, 30, 30, 180};
	if(elapsed < EYE_LASER_WARNING)
	{
		TE_SetupBeamPoints(eyes, laser.End_Point, i_EyeBeam, 0, 0, 0, 0.12, 3.0, 3.0, 0, 0.0, color, 3);
		TE_SendToAll();
		return;
	}

	color[3] = 255;
	TE_SetupBeamPoints(eyes, laser.End_Point, i_EyeBeam, 0, 0, 0, 0.3, 20.0, 20.0, 0, 1.0, color, 3);
	TE_SendToAll();
	//At both ends, they shoot from far away. The far end is where it was aimed, so a dodged shot is quieter
	EmitSoundToAll(EYE_LASER_SOUND, iNPC, _, NORMAL_ZOMBIE_SOUNDLEVEL, _, EYE_LASER_VOLUME, EYE_LASER_PITCH);
	EmitSoundToAll(EYE_LASER_SOUND, SOUND_FROM_WORLD, _, NORMAL_ZOMBIE_SOUNDLEVEL, _, EYE_LASER_VOLUME, EYE_LASER_PITCH, .origin = f_EyeAim[iNPC]);
	npc.AddGesture("ACT_MP_ATTACK_STAND_PRIMARY");

	laser.Radius = 12.0;
	laser.Damage = EYE_LASER_DAMAGE;
	laser.Bonus_Damage = EYE_LASER_DAMAGE * 3.0;
	laser.damagetype = DMG_PLASMA;
	laser.Deal_Damage();

	f_EyeAimStart[iNPC] = 0.0;
	npc.m_flNextRangedAttack = gameTime + EYE_LASER_COOLDOWN;
	npc.m_flNextMeleeAttack = gameTime + 0.5;
}

static void EyeHeavy_ClotThink(int iNPC)
{
	CClotBody npc = view_as<CClotBody>(iNPC);
	if(!EyeZombie_Think(npc))
		return;

	int target = npc.m_iTarget;
	Wizard_Chase(npc, target);
	if(Wizard_Melee(npc, target, EYE_HEAVY_DAMAGE, 0.8))
		EmitSoundToAll("weapons/boxing_gloves_hit1.wav", iNPC, _, NORMAL_ZOMBIE_SOUNDLEVEL);
}

static void EyeGiant_ClotThink(int iNPC)
{
	CClotBody npc = view_as<CClotBody>(iNPC);
	if(!EyeZombie_Think(npc))
		return;

	int target = npc.m_iTarget;
	Wizard_Chase(npc, target);
	if(Wizard_Melee(npc, target, EYE_GIANT_DAMAGE, 1.1))
		EmitSoundToAll("weapons/boxing_gloves_hit4.wav", iNPC, _, RAIDBOSS_ZOMBIE_SOUNDLEVEL);
}
