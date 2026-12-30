#pragma semicolon 1
#pragma newdecls required

//Blasts and lobbed bombs shared by the pumpkin zombies

#define PUMPKIN_MODEL		"models/props_halloween/pumpkin_explode.mdl"
#define PUMPKIN_BOOM_SOUND	"items/pumpkin_explode1.wav"
#define PUMPKIN_BEEP_SOUND	"buttons/button17.wav"
#define PUMPKIN_PARTICLE	"pumpkin_explode"
#define PUMPKIN_SHELL_SOUND	"weapons/explode1.wav"
#define PUMPKIN_SHELL_FX	"ExplosionCore_MidAir"
#define PUMPKIN_FIRE_TIME	2.0
#define PUMPKIN_FIRE_TICK	0.3
#define PUMPKIN_FIRE_DAMAGE	42.0		//Per tick, before extra_damage
#define PUMPKIN_BURN_TIME	4.0		//Afterburn once out of the flames
#define PUMPKIN_BURN_DAMAGE	10.0		//Per burn tick (0.5s), before extra_damage
#define PUMPKIN_ARC			200.0

static bool b_PumpkinLanded[MAXENTITIES];
static bool b_PumpkinShell[MAXENTITIES];	//Also goes off like a grenade

void Pumpkin_Precache()
{
	PrecacheModel(PUMPKIN_MODEL);
	PrecacheModel("materials/sprites/laserbeam.vmt");
	PrecacheSound(PUMPKIN_BOOM_SOUND);
	PrecacheSound(PUMPKIN_BEEP_SOUND);
	PrecacheSound(PUMPKIN_SHELL_SOUND);
	PrecacheParticleSystem(PUMPKIN_SHELL_FX);
	PrecacheParticleSystem(PUMPKIN_PARTICLE);
}

void Pumpkin_Ring(const float pos[3], float radius, float life)
{
	float center[3];
	center = pos;
	//Blue blasts reach 20 less than their radius
	spawnRing_Vectors(center, (radius - 20.0) * 2.0, 0.0, 0.0, 5.0, "materials/sprites/laserbeam.vmt", 255, 120, 0, 200, 1, life, 5.0, 0.0, 1);
}

//A pumpkin prop stands in as the attacker, so it works after the thrower has died
static int Pumpkin_Create(int owner, const float pos[3])
{
	int pumpkin = CreateEntityByName("prop_dynamic_override");
	if(!IsValidEntity(pumpkin))
		return -1;

	DispatchKeyValue(pumpkin, "model", PUMPKIN_MODEL);
	DispatchKeyValue(pumpkin, "solid", "0");
	DispatchSpawn(pumpkin);
	SetTeam(pumpkin, GetTeam(owner));
	fl_Extra_Damage[pumpkin] = fl_Extra_Damage[owner];
	b_ThisEntityIgnored[pumpkin] = true;
	b_PumpkinShell[pumpkin] = false;
	i_ExplosiveProjectileHexArray[pumpkin] = 0;
	TeleportEntity(pumpkin, pos, NULL_VECTOR, NULL_VECTOR);
	return pumpkin;
}

static void Pumpkin_Detonate(int pumpkin, float radius, float damage, bool flames = false)
{
	float pos[3];
	GetEntPropVector(pumpkin, Prop_Data, "m_vecAbsOrigin", pos);
	pos[2] += 30.0;

	ParticleEffectAt(pos, PUMPKIN_PARTICLE, 1.0);
	EmitSoundToAll(PUMPKIN_BOOM_SOUND, SOUND_FROM_WORLD, .origin = pos);
	if(b_PumpkinShell[pumpkin])
	{
		ParticleEffectAt(pos, PUMPKIN_SHELL_FX, 1.0);
		EmitSoundToAll(PUMPKIN_SHELL_SOUND, SOUND_FROM_WORLD, .origin = pos);
	}
	Explode_Logic_Custom(damage, pumpkin, pumpkin, -1, pos, radius, 1.0, _, true, 20);

	SetEntityRenderMode(pumpkin, RENDER_NONE);
	if(flames)
	{
		//The pumpkin stays, unseen, to hold the flames, as with the Horsemann's
		IgniteTargetEffect(pumpkin);

		DataPack pack;
		CreateDataTimer(PUMPKIN_FIRE_TICK, Pumpkin_Timer_Fire, pack, TIMER_REPEAT|TIMER_FLAG_NO_MAPCHANGE);
		pack.WriteCell(EntIndexToEntRef(pumpkin));
		pack.WriteFloat(GetGameTime() + PUMPKIN_FIRE_TIME);
		pack.WriteFloat(radius);
	}
	else
	{
		CreateTimer(0.1, Timer_RemoveEntity, EntIndexToEntRef(pumpkin), TIMER_FLAG_NO_MAPCHANGE);
	}
}

static Action Pumpkin_Timer_Fire(Handle timer, DataPack pack)
{
	pack.Reset();
	int pumpkin = EntRefToEntIndex(pack.ReadCell());
	float endAt = pack.ReadFloat();
	float radius = pack.ReadFloat();

	if(!IsValidEntity(pumpkin))
		return Plugin_Stop;

	if(endAt < GetGameTime())
	{
		//Stays a while longer as the source of the afterburn
		ExtinguishTarget(pumpkin);
		CreateTimer(PUMPKIN_BURN_TIME + 1.0, Timer_RemoveEntity, EntIndexToEntRef(pumpkin), TIMER_FLAG_NO_MAPCHANGE);
		return Plugin_Stop;
	}

	float pos[3];
	GetEntPropVector(pumpkin, Prop_Data, "m_vecAbsOrigin", pos);
	Pumpkin_Ring(pos, radius, PUMPKIN_FIRE_TICK + 0.05);
	pos[2] += 30.0;

	i_ExplosiveProjectileHexArray[pumpkin] = EP_DEALS_PLASMA_DAMAGE;
	Explode_Logic_Custom(PUMPKIN_FIRE_DAMAGE, pumpkin, pumpkin, -1, pos, radius, 1.0, _, true, 20, _, _, Pumpkin_BurnHit);
	return Plugin_Continue;
}

static void Pumpkin_BurnHit(int pumpkin, int victim, float damage, int weapon)
{
	//Lighting someone already burning deals an extra burn tick, so only the time is topped up
	if(!IgniteTimer[victim])
	{
		NPC_Ignite(victim, pumpkin, PUMPKIN_BURN_TIME, -1, PUMPKIN_BURN_DAMAGE);
		return;
	}

	int ticks = RoundToCeil(PUMPKIN_BURN_TIME * 2.0);
	if(IgniteFor[victim] < ticks)
		IgniteFor[victim] = ticks;
}

//Explodes right away
void Pumpkin_Blast(int owner, const float pos[3], float radius, float damage, bool flames = false)
{
	int pumpkin = Pumpkin_Create(owner, pos);
	if(pumpkin != -1)
		Pumpkin_Detonate(pumpkin, radius, damage, flames);
}

//Flies from start to end over "flight" seconds (0 to drop it at end), explodes "fuse" seconds after
void Pumpkin_Bomb(int owner, const float start[3], const float end[3], float flight, float fuse, float radius, float damage, bool shell = false)
{
	//Made where it is first seen, rather than moved there afterwards
	float origin[3];
	if(flight > 0.0)
		origin = start;
	else
		origin = end;

	int pumpkin = Pumpkin_Create(owner, origin);
	if(pumpkin == -1)
		return;

	Pumpkin_Ring(end, radius, flight + fuse);

	b_PumpkinLanded[pumpkin] = false;
	b_PumpkinShell[pumpkin] = shell;

	//Moved every frame, timers are too coarse for a smooth flight
	DataPack pack = new DataPack();
	pack.WriteCell(EntIndexToEntRef(pumpkin));
	pack.WriteFloatArray(start, 3);
	pack.WriteFloatArray(end, 3);
	pack.WriteFloat(GetGameTime());
	pack.WriteFloat(flight);
	pack.WriteFloat(fuse);
	pack.WriteFloat(radius);
	pack.WriteFloat(damage);
	RequestFrame(Pumpkin_Frame_Bomb, pack);
}

static void Pumpkin_Frame_Bomb(DataPack pack)
{
	pack.Reset();
	int pumpkin = EntRefToEntIndex(pack.ReadCell());
	if(!IsValidEntity(pumpkin))
	{
		delete pack;
		return;
	}

	float start[3], end[3];
	pack.ReadFloatArray(start, 3);
	pack.ReadFloatArray(end, 3);
	float thrownAt = pack.ReadFloat();
	float flight = pack.ReadFloat();
	float fuse = pack.ReadFloat();
	float radius = pack.ReadFloat();
	float damage = pack.ReadFloat();

	float passed = GetGameTime() - thrownAt;
	if(passed < flight)
	{
		float fraction = passed / flight;
		float pos[3];
		for(int i; i < 3; i++)
		{
			pos[i] = start[i] + (end[i] - start[i]) * fraction;
		}
		pos[2] += Sine(fraction * 3.14159) * PUMPKIN_ARC;
		TeleportEntity(pumpkin, pos, NULL_VECTOR, NULL_VECTOR);
		RequestFrame(Pumpkin_Frame_Bomb, pack);
		return;
	}

	if(passed < flight + fuse)
	{
		//One beep as it lands
		if(!b_PumpkinLanded[pumpkin])
		{
			b_PumpkinLanded[pumpkin] = true;
			TeleportEntity(pumpkin, end, NULL_VECTOR, NULL_VECTOR);
			EmitSoundToAll(PUMPKIN_BEEP_SOUND, pumpkin);
		}
		RequestFrame(Pumpkin_Frame_Bomb, pack);
		return;
	}

	delete pack;
	Pumpkin_Detonate(pumpkin, radius, damage);
}
