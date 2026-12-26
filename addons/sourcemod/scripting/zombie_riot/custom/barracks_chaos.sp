#pragma semicolon 1
#pragma newdecls required

// Player side of the Barely Contained Chaos barracks faction: chaos immunity and what it costs

#define BARRACKS_CHAOS_CONTROL_CHANCE		0.15	// Per chaos hit taken
#define BARRACKS_CHAOS_CONTROL_DURATION		3.0
#define BARRACKS_CHAOS_CONTROL_COOLDOWN		20.0
#define BARRACKS_CHAOS_CONTROL_RESIST		0.2		// Damage taken while out of control
#define BARRACKS_CHAOS_CONTROL_RESIST_RAID	0.6

#define BARRACKS_CHAOS_DRAIN_DELAY			4.0		// Lets the last stand health settle first
#define BARRACKS_CHAOS_DRAIN_RATIO			0.01	// Of that health, lost each second

static float ControlEnd[MAXPLAYERS];
static float ControlReady[MAXPLAYERS];
static float ControlRetarget[MAXPLAYERS];
static int ControlTarget[MAXPLAYERS];
static float DrainNext[MAXPLAYERS];
static int DrainAmount[MAXPLAYERS];
static int SpeedTrail[MAXPLAYERS] = {INVALID_ENT_REFERENCE, ...};

void BarracksChaos_MapStart()
{
	Zero(ControlEnd);
	Zero(ControlReady);
	Zero(ControlRetarget);
	Zero(ControlTarget);
	Zero(DrainNext);
	Zero(DrainAmount);
	PrecacheSound("player/souls_receive1.wav");
}

// Commander, chaos units and the commander's buildings take no chaos (and so no cryo or warped) damage
bool BarracksChaos_Immune(int entity)
{
	if(entity <= 0)
		return false;

	if(entity <= MaxClients)
		return BarracksFloor_Active(entity, Chaos_Contained);

	if(GetTeam(entity) != TFTeam_Red)
		return false;

	if(i_IsABuilding[entity])
	{
		int owner = GetEntPropEnt(entity, Prop_Send, "m_hOwnerEntity");
		return owner > 0 && owner <= MaxClients && BarracksFloor_Active(owner, Chaos_Contained);
	}

	if(!b_ThisWasAnNpc[entity])
		return false;

	char plugin[64];
	NPC_GetPluginById(i_NpcInternalId[entity], plugin, sizeof(plugin));
	return StrContains(plugin, "npc_barrack_chaos_") == 0 && !StrEqual(plugin, "npc_barrack_chaos_containment_unit");
}

// The Italian Business if held, otherwise any melee
static int BarracksChaos_FindMelee(int client)
{
	int weapon, i, fallback = -1;
	char classname[64];
	while(TF2_GetItem(client, weapon, i))
	{
		if(EntityFuncTakeDamage[weapon][0] == Barracks_OnTakeDamage_Italian)
			return weapon;

		GetEntityClassname(weapon, classname, sizeof(classname));
		if(fallback == -1 && TF2_GetClassnameSlot(classname, weapon) == TFWeaponSlot_Melee)
			fallback = weapon;
	}
	return fallback;
}

void BarracksChaos_TryLoseControl(int client)
{
	float gameTime = GetGameTime();
	if(ControlReady[client] > gameTime || LastMann || dieingstate[client] > 0 || TeutonType[client] != TEUTON_NONE)
		return;

	if(!IsPlayerAlive(client) || GetEntPropEnt(client, Prop_Send, "m_hVehicle") != -1)
		return;

	if(GetRandomFloat(0.0, 1.0) >= BARRACKS_CHAOS_CONTROL_CHANCE)
		return;

	if(BarracksChaos_FindMelee(client) == -1 || GetClosestTarget(client) <= 0)
		return;

	ControlEnd[client] = gameTime + BARRACKS_CHAOS_CONTROL_DURATION;
	ControlReady[client] = gameTime + BARRACKS_CHAOS_CONTROL_COOLDOWN;
	ControlTarget[client] = 0;
	ControlRetarget[client] = 0.0;

	SetVariantInt(1);
	AcceptEntityInput(client, "SetForcedTauntCam");
	EmitSoundToClient(client, "player/souls_receive1.wav");
	if(b_EnableClutterSetting[client])
		ShowGameText(client, "leaderboard_streak", _, "Chaos takes over!");

	CPrintToChat(client, "{cyan}Chaos takes over!");
}

static void BarracksChaos_EndControl(int client)
{
	ControlEnd[client] = 0.0;
	SetVariantInt(thirdperson[client] ? 1 : 0);
	AcceptEntityInput(client, "SetForcedTauntCam");
}

// True while the player's input is being replaced
bool BarracksChaos_PlayerRunCmd(int client, int &buttons, int &impulse, float vel[3], float angles[3], int &weapon)
{
	if(!ControlEnd[client])
		return false;

	float gameTime = GetGameTime();
	if(ControlEnd[client] < gameTime || !IsPlayerAlive(client) || dieingstate[client] > 0 || TeutonType[client] != TEUTON_NONE)
	{
		BarracksChaos_EndControl(client);
		return false;
	}

	int target = ControlTarget[client];
	if(ControlRetarget[client] < gameTime || !IsValidEnemy(client, target))
	{
		ControlRetarget[client] = gameTime + 0.25;
		target = GetClosestTarget(client);
		ControlTarget[client] = target;
	}

	int melee = BarracksChaos_FindMelee(client);
	if(melee != -1 && GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon") != melee)
		SetPlayerActiveWeapon(client, melee);

	buttons = 0;
	impulse = 0;
	weapon = 0;
	vel[0] = 0.0;
	vel[1] = 0.0;

	if(target > 0)
	{
		float eyes[3], center[3], direction[3];
		GetClientEyePosition(client, eyes);
		WorldSpaceCenter(target, center);
		MakeVectorFromPoints(eyes, center, direction);
		GetVectorAngles(direction, angles);
		if(angles[0] > 180.0)
			angles[0] -= 360.0;

		TeleportEntity(client, NULL_VECTOR, angles, NULL_VECTOR);

		float distance = GetVectorDistance(eyes, center, true);
		if(distance > (60.0 * 60.0))
		{
			vel[0] = 450.0;
			buttons |= IN_FORWARD;
		}
		if(distance < (120.0 * 120.0))
			buttons |= IN_ATTACK;
	}
	return true;
}

float BarracksChaos_DamageTakenMulti(int client, int attacker)
{
	if(ControlEnd[client] < GetGameTime())
		return 1.0;

	bool raid = attacker > 0 && attacker <= MAXENTITIES && b_thisNpcIsARaid[attacker];
	return raid ? BARRACKS_CHAOS_CONTROL_RESIST_RAID : BARRACKS_CHAOS_CONTROL_RESIST;
}

// No healing during the last stand, except what the one-time death prevention gives as it triggers
bool BarracksChaos_HealBlocked(int client)
{
	if(!LastMann || !BarracksFloor_Active(client, Chaos_Contained))
		return false;

	// That timer is set 60s ahead right before it heals
	return f_OneShotProtectionTimer[client] < GetGameTime() + 59.0;
}

// Called by the barracks timer while the commander is alive
void BarracksChaos_LastMannThink(int client)
{
	if(!LastMann || !BarracksFloor_Active(client, Chaos_Contained))
	{
		DrainNext[client] = 0.0;
		DrainAmount[client] = 0;
		BarracksChaos_RemoveTrail(client);
		return;
	}

	ApplyStatusEffect(client, client, "Chaos Overflow", 1.0);
	if(TeutonType[client] == TEUTON_NONE && !IsValidEntity(EntRefToEntIndex(SpeedTrail[client])))
	{
		float pos[3];
		GetClientAbsOrigin(client, pos);
		SpeedTrail[client] = EntIndexToEntRef(ParticleEffectAt_Parent(pos, "speed_boost_trail", client, "", {0.0,0.0,0.0}));
	}
	BarracksChaos_Drain(client);
}

void BarracksChaos_RemoveTrail(int client)
{
	int entity = EntRefToEntIndex(SpeedTrail[client]);
	if(IsValidEntity(entity))
		RemoveEntity(entity);

	SpeedTrail[client] = INVALID_ENT_REFERENCE;
}

// Sized once from the health held shortly after the last stand starts, never takes the last point
static void BarracksChaos_Drain(int client)
{
	float gameTime = GetGameTime();
	if(!DrainNext[client])
	{
		DrainNext[client] = gameTime + BARRACKS_CHAOS_DRAIN_DELAY;
		return;
	}

	if(DrainNext[client] > gameTime || dieingstate[client] > 0)
		return;

	DrainNext[client] = gameTime + 1.0;

	int health = GetClientHealth(client);
	if(!DrainAmount[client])
		DrainAmount[client] = RoundToCeil(float(health) * BARRACKS_CHAOS_DRAIN_RATIO);

	if(health > 1)
		SetEntityHealth(client, health > DrainAmount[client] ? health - DrainAmount[client] : 1);
}
