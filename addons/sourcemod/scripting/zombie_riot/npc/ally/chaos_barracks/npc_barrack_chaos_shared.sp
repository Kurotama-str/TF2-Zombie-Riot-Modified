#pragma semicolon 1
#pragma newdecls required

#define BARRACKS_CHAOS_CRYO_MELEE	0.6
#define BARRACKS_CHAOS_CRYO_RANGED	0.4

// Only valid during a BarracksChaos_Explode call
static int ExplodeUnit;
static int ExplodeHits;
static float ExplodeStep;
static float ExplodeMin;
static float ExplodeCryo;

static const char g_SharedSounds[][] =
{
	"weapons/demo_sword_swing1.wav",
	"weapons/blade_slice_2.wav",
	"weapons/knife_swing.wav",
	"weapons/cleaver_throw.wav",
	"weapons/scatter_gun_shoot.wav",
	"weapons/sniper_shoot.wav",
	"weapons/sniper_rifle_classic_shoot.wav",
	"weapons/rocket_shoot.wav",
	"weapons/explode1.wav",
	"weapons/family_business_shoot.wav",
	"player/souls_receive1.wav",
	"mvm/sentrybuster/mvm_sentrybuster_spin.wav",
	"mvm/giant_heavy/giant_heavy_gunfire.wav",
	"mvm/giant_heavy/giant_heavy_gunwindup.wav",
	"mvm/mvm_tank_explode.wav"
};

void Barracks_Chaos_Shared_Precache()
{
	PrecacheSoundArray(g_SharedSounds);
	PrecacheModel("models/weapons/w_models/w_rocket.mdl");
}

void BarracksChaos_Sound(int entity, const char[] sound, int channel = SNDCHAN_AUTO)
{
	EmitSoundToAll(sound, entity, channel, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
}

float BarracksChaos_HealthRatio(int entity)
{
	return float(GetEntProp(entity, Prop_Data, "m_iHealth")) / float(ReturnEntityMaxHealth(entity));
}

// Up to +50% damage, reached at 25% health
float BarracksChaos_Berserk(int entity)
{
	float missing = (1.0 - BarracksChaos_HealthRatio(entity)) / 0.75;
	if(missing < 0.0)
		missing = 0.0;
	else if(missing > 1.0)
		missing = 1.0;

	return 1.0 + (0.5 * missing);
}

float BarracksChaos_Damage(int unit, float damage, int damagetype)
{
	BarrackBody npc = view_as<BarrackBody>(unit);
	return Barracks_UnitExtraDamageCalc(unit, GetClientOfUserId(npc.OwnerUserId), damage, damagetype);
}

void BarracksChaos_Cryo(int unit, int target, float damage, float multi)
{
	if(!IsValidEntity(target) || b_NpcHasDied[target])
		return;

	BarrackBody npc = view_as<BarrackBody>(unit);
	int client = GetClientOfUserId(npc.OwnerUserId);
	Elemental_AddCyroDamage(target, client ? client : unit, RoundToCeil(damage * multi), 1);
}

// damage is already upgraded, see BarracksChaos_Damage
void BarracksChaos_Hit(int unit, int target, float damage, int damageflags, float cryo, const float vecHit[3])
{
	BarrackBody npc = view_as<BarrackBody>(unit);
	SDKHooks_TakeDamage(target, unit, GetClientOfUserId(npc.OwnerUserId), damage, damageflags, -1, _, vecHit);
	BarracksChaos_Cryo(unit, target, damage, cryo);
}

// Returns the enemy that got hit this think, otherwise 0
int BarracksChaos_Melee(BarrackBody npc, float GameTime, bool inRange, float rate, const char[] gesture, const char[] swingSound, float vecHit[3])
{
	if(!npc.m_flAttackHappenswillhappen)
	{
		if(inRange && npc.m_flNextMeleeAttack < GameTime)
		{
			npc.AddGesture(gesture);
			BarracksChaos_Sound(npc.index, swingSound);
			npc.m_flAttackHappens = GameTime + 0.25;
			npc.m_flAttackHappens_bullshit = GameTime + 0.39;
			npc.m_flNextMeleeAttack = GameTime + (rate * npc.BonusFireRate);
			npc.m_flAttackHappenswillhappen = true;
		}
		return 0;
	}

	if(npc.m_flAttackHappens >= GameTime)
		return 0;

	npc.m_flAttackHappenswillhappen = false;
	if(npc.m_flAttackHappens_bullshit < GameTime || npc.m_iTarget < 1)
		return 0;

	float vecTarget[3]; WorldSpaceCenter(npc.m_iTarget, vecTarget);
	npc.FaceTowards(vecTarget, 20000.0);

	int target;
	Handle swingTrace;
	if(npc.DoSwingTrace(swingTrace, npc.m_iTarget))
	{
		target = TR_GetEntityIndex(swingTrace);
		TR_GetEndPosition(vecHit, swingTrace);
	}
	delete swingTrace;

	return target > 0 ? target : 0;
}

// step < 0 keeps the default explosion falloff, otherwise each further target takes that much less down to min
void BarracksChaos_Explode(int unit, const float pos[3], float damage, float radius, float cryo, float step = -1.0, float lowest = 0.0)
{
	BarrackBody npc = view_as<BarrackBody>(unit);
	int owner = GetClientOfUserId(npc.OwnerUserId);

	ExplodeUnit = unit;
	ExplodeHits = 0;
	ExplodeStep = step;
	ExplodeMin = lowest;
	ExplodeCryo = cryo;

	float center[3];
	center = pos;

	if(step < 0.0)
		Explode_Logic_Custom(damage, owner ? owner : unit, unit, -1, center, radius, _, _, false, _, _, _, BarracksChaos_ExplodePost);
	else
		Explode_Logic_Custom(damage, owner ? owner : unit, unit, -1, center, radius, 1.0, _, false, _, _, _, BarracksChaos_ExplodePost, BarracksChaos_ExplodePre);
}

static float BarracksChaos_ExplodePre(int attacker, int victim, float &damage, int weapon)
{
	float multi = 1.0 - (ExplodeStep * ExplodeHits++);
	damage *= multi > ExplodeMin ? multi : ExplodeMin;
	return 0.0;
}

static void BarracksChaos_ExplodePost(int attacker, int victim, float damage, int weapon)
{
	BarracksChaos_Cryo(ExplodeUnit, victim, damage, ExplodeCryo);
}

// Explosion centered on the unit itself
void BarracksChaos_SelfExplode(int unit, float damage, float radius, float step = -1.0, float lowest = 0.0)
{
	float pos[3]; WorldSpaceCenter(unit, pos);
	TE_Particle("asplode_hoodoo", pos, NULL_VECTOR, NULL_VECTOR, _, _, _, _, _, _, _, _, _, _, 0.0);
	BarracksChaos_Sound(unit, "weapons/explode1.wav");
	BarracksChaos_Explode(unit, pos, damage, radius, BARRACKS_CHAOS_CRYO_RANGED, step, lowest);
}

void BarracksChaos_Tracer(int weapon, const float vecTarget[3])
{
	if(!IsValidEntity(weapon))
		return;

	float origin[3], angles[3], end[3];
	end = vecTarget;
	view_as<CClotBody>(weapon).GetAttachment("muzzle", origin, angles);
	ShootLaser(weapon, "bullet_tracer02_blue", origin, end, false);
}
