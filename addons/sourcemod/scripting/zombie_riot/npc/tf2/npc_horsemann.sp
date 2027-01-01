#pragma semicolon 1
#pragma newdecls required

#define HORSEMANN_MODEL			"models/bots/headless_hatman.mdl"
#define HORSEMANN_AXE_MODEL		"models/weapons/c_models/c_bigaxe/c_bigaxe.mdl"
#define HORSEMANN_SPAWN_SOUND	"ui/halloween_boss_summoned_fx.wav"
#define HORSEMANN_RUMBLE_SOUND	"ui/halloween_boss_summon_rumble.wav"
#define HORSEMANN_IT_SOUND		"ui/halloween_boss_chosen_it.wav"
#define HORSEMANN_WARN_SOUND	"vo/halloween_boss/knight_alert01.mp3"
#define HORSEMANN_DEATH_SOUND	"vo/halloween_boss/knight_dying.mp3"
#define HORSEMANN_HIT_SOUND		"weapons/halloween_boss/knight_axe_hit.wav"
#define HORSEMANN_TELE_SOUND	"misc/halloween/spell_teleport.wav"
#define HORSEMANN_BUFF			"Headless Survivor"
#define HORSEMANN_PUMPKIN_MODEL	"models/props_halloween/pumpkin_explode.mdl"
#define HORSEMANN_BEEP_SOUND	"buttons/button17.wav"
#define HORSEMANN_BOOM_SOUND	"items/pumpkin_explode1.wav"

#define HORSEMANN_SPEED				350.0
#define HORSEMANN_IT_SPEED			400.0
#define HORSEMANN_RAID_TIME			200.0
#define HORSEMANN_RISE_TIME			4.0
#define HORSEMANN_RISE_DEPTH		160.0
#define HORSEMANN_AXE_DAMAGE		57.2
#define HORSEMANN_AXE_BLEED			0.1		//Of the hit, every 0.5s
#define HORSEMANN_AXE_BLEED_TICKS	8
#define HORSEMANN_AXE_COOLDOWN		1.2
#define HORSEMANN_IT_BONUS			1.0		//Extra true damage on IT, fraction of the axe hit
#define HORSEMANN_IT_TIME			12.0
#define HORSEMANN_IT_COOLDOWN		20.0
#define HORSEMANN_BUFF_TIME			15.0
#define HORSEMANN_TELE_COOLDOWN		18.0
#define HORSEMANN_BOO_COOLDOWN		22.0
#define HORSEMANN_BOO_WINDUP		1.1
#define HORSEMANN_BOO_RADIUS		450.0
#define HORSEMANN_BOO_STUN			4.0
#define HORSEMANN_BOO_RESIST		0.5		//Damage taken while winding up
#define HORSEMANN_ABILITY_GAP		4.0		//Between a teleport and a boo, or the end of IT and a teleport
#define HORSEMANN_PUMPKIN_COUNT		4
#define HORSEMANN_PUMPKIN_COOLDOWN	5.0
#define HORSEMANN_PUMPKIN_PATIENCE	2.0		//Time without a player in melee range before dropping
#define HORSEMANN_PUMPKIN_FUSE		2.0
#define HORSEMANN_FIRE_TIME			2.0		//Burning area left by a pumpkin
#define HORSEMANN_FIRE_DAMAGE		1.0		//Same as Vincent's oil, per tick and per burn tick
#define HORSEMANN_PUMPKIN_DAMAGE	120.0
#define HORSEMANN_PUMPKIN_RADIUS	250.0
#define HORSEMANN_PUMPKIN_SPREAD	400.0

static const char g_HorsemannAttackSounds[][] =
{
	"vo/halloween_boss/knight_attack01.mp3",
	"vo/halloween_boss/knight_attack02.mp3",
	"vo/halloween_boss/knight_attack03.mp3"
};

static const char g_HorsemannBooSounds[][] =
{
	"vo/halloween_boo1.mp3",
	"vo/halloween_boo2.mp3",
	"vo/halloween_boo3.mp3"
};

static float g_HorsemannBounds[3] = {42.0, 42.0, 82.0};

static int i_HorsemannIt[MAXENTITIES];
static int i_HorsemannGlow[MAXENTITIES];
static float f_HorsemannItEnd[MAXENTITIES];
static float f_HorsemannBooAt[MAXENTITIES];
static float f_HorsemannLastClose[MAXENTITIES];
static float f_HorsemannScaling[MAXENTITIES];
static float f_HorsemannRiseEnd[MAXENTITIES];
static float f_HorsemannLastThink[MAXENTITIES];
static float f_HorsemannGround[MAXENTITIES][3];
static bool b_HorsemannUltra[MAXENTITIES];

void Horsemann_OnMapStart_NPC()
{
	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Headless Horseless Horsemann");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_horsemann");
	strcopy(data.Icon, sizeof(data.Icon), "horsemann");
	data.IconCustom = true;
	data.Flags = MVM_CLASS_FLAG_MINIBOSS|MVM_CLASS_FLAG_ALWAYSCRIT;
	data.Category = Type_Raid;
	data.Func = ClotSummon;
	data.Precache = ClotPrecache;
	NPC_Add(data);
}

static void ClotPrecache()
{
	PrecacheSound("#ui/holiday/gamestartup_halloween.mp3");
	PrecacheModel(HORSEMANN_MODEL);
	PrecacheModel(HORSEMANN_AXE_MODEL);
	PrecacheSound(HORSEMANN_SPAWN_SOUND);
	PrecacheSound(HORSEMANN_RUMBLE_SOUND);
	PrecacheParticleSystem("eyeboss_tp_vortex");
	PrecacheSound(HORSEMANN_IT_SOUND);
	PrecacheSound(HORSEMANN_WARN_SOUND);
	PrecacheSound(HORSEMANN_DEATH_SOUND);
	PrecacheSound(HORSEMANN_HIT_SOUND);
	PrecacheSound(HORSEMANN_TELE_SOUND);
	PrecacheModel(HORSEMANN_PUMPKIN_MODEL);
	PrecacheSound(HORSEMANN_BEEP_SOUND);
	PrecacheSound(HORSEMANN_BOOM_SOUND);
	PrecacheParticleSystem("pumpkin_explode");
	PrecacheParticleSystem("ghost_appearation");
	for(int i; i < sizeof(g_HorsemannAttackSounds); i++)
	{
		PrecacheSound(g_HorsemannAttackSounds[i]);
	}
	for(int i; i < sizeof(g_HorsemannBooSounds); i++)
	{
		PrecacheSound(g_HorsemannBooSounds[i]);
	}

	StatusEffect data;
	strcopy(data.BuffName, sizeof(data.BuffName), HORSEMANN_BUFF);
	strcopy(data.HudDisplay, sizeof(data.HudDisplay), "HS");
	strcopy(data.AboveEnemyDisplay, sizeof(data.AboveEnemyDisplay), "");
	//-1.0 means unused
	data.DamageTakenMulti 			= -1.0;
	//Set per player count in Horsemann_GiveBuff
	data.DamageDealMulti			= 0.10;
	data.MovementspeedModif			= 1.05;
	data.MovementspeedModifPlayer	= 1.05;
	data.AttackspeedBuff			= (1.0 / 1.05);
	data.Positive 					= true;
	data.ShouldScaleWithPlayerCount = false;
	data.Slot						= 0;
	data.SlotPriority				= 0;
	StatusEffect_AddGlobal(data);
}

//Weakest solo, strongest from 12 players, the same cap as raid scaling
static void Horsemann_GiveBuff(int client)
{
	float ratio = (ZRStocks_PlayerScalingDynamic() - 1.0) / 11.0;
	if(ratio < 0.0)
		ratio = 0.0;
	else if(ratio > 1.0)
		ratio = 1.0;

	StatusEffect_SetBuffStats(HORSEMANN_BUFF, 0.10 + 0.15 * ratio, 1.05 + 0.10 * ratio);
	ApplyStatusEffect(client, client, HORSEMANN_BUFF, HORSEMANN_BUFF_TIME);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3], int team, const char[] data)
{
	return Horsemann(vecPos, vecAng, team, data);
}

//Data "pos0,0,0" picks where he comes out, else where he was spawned
static bool Horsemann_ReadPos(const char[] data, float pos[3])
{
	char buffers[3][64];
	int count = ExplodeString(data, ";", buffers, sizeof(buffers), sizeof(buffers[]));
	for(int i; i < count; i++)
	{
		if(StrContains(buffers[i], "pos"))
			continue;

		ReplaceString(buffers[i], sizeof(buffers[]), "pos", "");
		char coords[3][16];
		if(ExplodeString(buffers[i], ",", coords, sizeof(coords), sizeof(coords[])) != 3)
			continue;

		for(int a; a < 3; a++)
			pos[a] = StringToFloat(coords[a]);

		return true;
	}

	return false;
}

//The Messenger's formula but steeper, about 5x from wave 20 to 45. Data "sc20" sets the wave, else the current round is used
static float Horsemann_Scaling(const char[] data)
{
	float wave;
	char buffers[3][64];
	ExplodeString(data, ";", buffers, sizeof(buffers), sizeof(buffers[]));
	if(buffers[0][0] == 's' && buffers[0][1] == 'c')
	{
		ReplaceString(buffers[0], 64, "sc", "");
		wave = StringToFloat(buffers[0]);
	}
	else
	{
		wave = float(Waves_GetRoundScale()+1);
	}

	float scaling = wave;
	scaling *= (scaling < 35.0) ? 0.25 : 0.5;

	float people = ZRStocks_PlayerScalingDynamic();
	if(people > 12.0)
		people = 12.0;

	people *= 0.12;
	if(people < 1.0)
		people = 1.0;

	scaling *= people;

	if(wave > 35.0)
		scaling *= 1.1;
	else if(wave > 25.0)
		scaling *= 0.85;

	return scaling * 0.7;
}

static void Horsemann_ClaimRaidSlot(int entity)
{
	RaidBossActive = EntIndexToEntRef(entity);
	RaidModeScaling = f_HorsemannScaling[entity];
}

static bool Horsemann_ValidPlayer(int client)
{
	return IsClientInGame(client) && IsPlayerAlive(client) && GetClientTeam(client) == view_as<int>(TFTeam_Red) && TeutonType[client] == TEUTON_NONE && dieingstate[client] == 0;
}

methodmap Horsemann < CClotBody
{
	property float m_flNextIt
	{
		public get()							{ return fl_AbilityOrAttack[this.index][0]; }
		public set(float TempValueForProperty) 	{ fl_AbilityOrAttack[this.index][0] = TempValueForProperty; }
	}
	property float m_flNextTeleport
	{
		public get()							{ return fl_AbilityOrAttack[this.index][1]; }
		public set(float TempValueForProperty) 	{ fl_AbilityOrAttack[this.index][1] = TempValueForProperty; }
	}
	property float m_flNextBoo
	{
		public get()							{ return fl_AbilityOrAttack[this.index][2]; }
		public set(float TempValueForProperty) 	{ fl_AbilityOrAttack[this.index][2] = TempValueForProperty; }
	}
	property float m_flNextPumpkins
	{
		public get()							{ return fl_AbilityOrAttack[this.index][3]; }
		public set(float TempValueForProperty) 	{ fl_AbilityOrAttack[this.index][3] = TempValueForProperty; }
	}

	public Horsemann(float vecPos[3], float vecAng[3], int ally, const char[] data)
	{
		Horsemann npc = view_as<Horsemann>(CClotBody(vecPos, vecAng, HORSEMANN_MODEL, "1.0", "25000", ally, .isGiant = true, .CustomThreeDimensions = g_HorsemannBounds));

		i_NpcWeight[npc.index] = 4;
		FormatEx(c_HeadPlaceAttachmentGibName[npc.index], sizeof(c_HeadPlaceAttachmentGibName[]), "head");

		npc.m_iBleedType = BLEEDTYPE_NORMAL;
		npc.m_iStepNoiseType = STEPSOUND_GIANT;
		npc.m_iNpcStepVariation = STEPSOUND_NORMAL;
		npc.m_bDissapearOnDeath = true;
		npc.m_bThisNpcIsABoss = true;
		b_thisNpcIsARaid[npc.index] = true;
		b_NpcIgnoresTowerDefense[npc.index] = true;
		npc.m_flMeleeArmor = 0.9;
		npc.m_flRangedArmor = 0.75;

		func_NPCDeath[npc.index] = view_as<Function>(Horsemann_NPCDeath);
		func_NPCOnTakeDamage[npc.index] = view_as<Function>(Horsemann_OnTakeDamage);
		func_NPCThink[npc.index] = view_as<Function>(Horsemann_ClotThink);
		func_NPCFuncWin[npc.index] = view_as<Function>(Horsemann_Win);

		f_HorsemannScaling[npc.index] = Horsemann_Scaling(data);
		i_HorsemannIt[npc.index] = 0;
		i_HorsemannGlow[npc.index] = INVALID_ENT_REFERENCE;
		f_HorsemannBooAt[npc.index] = 0.0;
		//Summoned by Ultrarasmus
		b_HorsemannUltra[npc.index] = StrContains(data, "ultra") != -1;

		if(!IsValidEntity(EntRefToEntIndex(RaidBossActive)))
		{
			Horsemann_ClaimRaidSlot(npc.index);
			RaidModeTime = GetGameTime() + HORSEMANN_RAID_TIME;
			RaidAllowsBuildings = false;
			RaidAllowLastman = true;
			RemoveAllDamageAddition();
		}

		int activity = npc.LookupActivity("ACT_MP_STAND_ITEM1");
		if(activity > 0)
			npc.StartActivity(activity);

		npc.m_iWearable1 = npc.EquipItem("head", HORSEMANN_AXE_MODEL);
		KillFeed_SetKillIcon(npc.index, "headtaker");

		npc.m_iTeamGlow = TF2_CreateGlow(npc.index);
		npc.m_bTeamGlowDefault = false;
		SetVariantColor(view_as<int>({155, 0, 155, 200}));
		AcceptEntityInput(npc.m_iTeamGlow, "SetGlowColor");

		//Immune to bleed
		ApplyStatusEffect(npc.index, npc.index, "Thick Blood", 999999.0);

		npc.m_flSpeed = 0.0;
		npc.m_flGetClosestTargetTime = 0.0;
		npc.m_flAttackHappens = 0.0;
		npc.m_flNextMeleeAttack = 0.0;
		npc.StopPathing();

		//Comes out of the ground, can't be hurt until he's out
		GetAbsOrigin(npc.index, f_HorsemannGround[npc.index]);
		float placed[3];
		if(Horsemann_ReadPos(data, placed))
			Monoculus_FindGround(placed, f_HorsemannGround[npc.index]);

		f_HorsemannRiseEnd[npc.index] = GetGameTime() + HORSEMANN_RISE_TIME;
		f_HorsemannLastThink[npc.index] = GetGameTime();
		b_NpcIsInvulnerable[npc.index] = true;
		b_NoGravity[npc.index] = true;
		b_DoNotUnStuck[npc.index] = true;
		ParticleEffectAt(f_HorsemannGround[npc.index], "eyeboss_tp_vortex", HORSEMANN_RISE_TIME);
		CreateEarthquake(f_HorsemannGround[npc.index], HORSEMANN_RISE_TIME, 1000.0, 15.0, 5.0);

		float below[3];
		below = f_HorsemannGround[npc.index];
		below[2] -= HORSEMANN_RISE_DEPTH;
		SDKCall_SetLocalOrigin(npc.index, below);

		EmitSoundToAll(HORSEMANN_SPAWN_SOUND);
		EmitSoundToAll(HORSEMANN_RUMBLE_SOUND);

		//Data "music" brings the boss theme, without it the current music carries on
		if(StrContains(data, "music") != -1)
		{
			MusicEnum music;
			strcopy(music.Path, sizeof(music.Path), "#ui/holiday/gamestartup_halloween.mp3");
			music.Time = 81;
			music.Volume = 2.0;
			music.Custom = false;
			strcopy(music.Name, sizeof(music.Name), "Haunted Fortress 2");
			strcopy(music.Artist, sizeof(music.Artist), "Mike Morasky");
			Music_SetRaidMusic(music);
		}

		//The wave music makes way for the jingle, and comes back after
		for(int client = 1; client <= MaxClients; client++)
		{
			if(IsClientInGame(client))
			{
				Music_Stop_All(client);
				SetMusicTimer(client, GetTime() + 10);
			}
		}

		return npc;
	}
}

static void Horsemann_Win(int entity)
{
	func_NPCThink[entity] = INVALID_FUNCTION;
}

static void Horsemann_Rise(Horsemann npc, float delta)
{
	int entity = npc.index;
	float left = f_HorsemannRiseEnd[entity] - GetGameTime();

	float pos[3];
	pos = f_HorsemannGround[entity];
	pos[2] -= HORSEMANN_RISE_DEPTH * fmax(left, 0.0) / HORSEMANN_RISE_TIME;
	npc.SetVelocity({0.0, 0.0, 0.0});
	SDKCall_SetLocalOrigin(entity, pos);
	npc.Update();

	//The timer waits for him
	if(EntRefToEntIndex(RaidBossActive) == entity)
		RaidModeTime += delta;

	if(left > 0.0)
		return;

	f_HorsemannRiseEnd[entity] = 0.0;
	b_NpcIsInvulnerable[entity] = false;
	b_NoGravity[entity] = false;
	b_DoNotUnStuck[entity] = false;

	int activity = npc.LookupActivity("ACT_MP_RUN_ITEM1");
	if(activity > 0)
		npc.StartActivity(activity);

	float gameTime = GetGameTime(entity);
	npc.m_flNextIt = gameTime + 10.0;
	npc.m_flNextTeleport = gameTime + 6.0;
	npc.m_flNextBoo = gameTime + 16.0;
	npc.m_flNextPumpkins = 0.0;
	f_HorsemannLastClose[entity] = gameTime;
	npc.m_flSpeed = HORSEMANN_SPEED;
	npc.StartPathing();
}

static void Horsemann_ClotThink(int iNPC)
{
	Horsemann npc = view_as<Horsemann>(iNPC);

	//A freed raid slot is taken over, the timer is shared
	if(!IsValidEntity(EntRefToEntIndex(RaidBossActive)))
	{
		Horsemann_ClaimRaidSlot(npc.index);
		if(RaidModeTime > GetGameTime() + 3600.0)
			RaidModeTime = GetGameTime() + HORSEMANN_RAID_TIME;
	}

	if(RaidModeTime < GetGameTime())
	{
		DeleteAndRemoveAllNpcs = 8.0;
		mp_bonusroundtime.IntValue = (10 * 2);
		ForcePlayerLoss(false);
		RaidBossActive = INVALID_ENT_REFERENCE;
		func_NPCThink[npc.index] = INVALID_FUNCTION;
		return;
	}

	float delta = GetGameTime() - f_HorsemannLastThink[npc.index];
	f_HorsemannLastThink[npc.index] = GetGameTime();
	if(f_HorsemannRiseEnd[npc.index])
	{
		Horsemann_Rise(npc, delta);
		return;
	}

	float gameTime = GetGameTime(npc.index);
	if(npc.m_flNextDelayTime > gameTime)
		return;

	npc.m_flNextDelayTime = gameTime + DEFAULT_UPDATE_DELAY_FLOAT;
	npc.Update();

	if(npc.m_blPlayHurtAnimation)
	{
		npc.AddGesture("ACT_MP_GESTURE_FLINCH_CHEST", false);
		npc.m_blPlayHurtAnimation = false;
	}

	if(!HasSpecificBuff(npc.index, "Thick Blood"))
		ApplyStatusEffect(npc.index, npc.index, "Thick Blood", 999999.0);

	Horsemann_ItThink(npc);

	if(Horsemann_PlayerInMelee(npc.index))
	{
		f_HorsemannLastClose[npc.index] = gameTime;
	}
	else if(npc.m_flNextPumpkins < gameTime && gameTime - f_HorsemannLastClose[npc.index] > HORSEMANN_PUMPKIN_PATIENCE)
	{
		npc.m_flNextPumpkins = gameTime + HORSEMANN_PUMPKIN_COOLDOWN;
		Horsemann_DropPumpkins(npc);
	}

	if(f_HorsemannBooAt[npc.index])
	{
		Horsemann_BooThink(npc);
		return;
	}

	if(npc.m_flNextBoo < gameTime && !npc.m_flAttackHappens)
	{
		npc.m_flNextBoo = gameTime + HORSEMANN_BOO_COOLDOWN;
		f_HorsemannBooAt[npc.index] = gameTime + HORSEMANN_BOO_WINDUP;
		npc.m_flNextTeleport = fmax(npc.m_flNextTeleport, gameTime + HORSEMANN_BOO_WINDUP + HORSEMANN_ABILITY_GAP);
		npc.StopPathing();
		npc.AddGesture("ACT_MP_GESTURE_VC_HANDMOUTH_ITEM1", .SetGestureSpeed = 0.4);
		EmitSoundToAll(HORSEMANN_WARN_SOUND, npc.index, SNDCHAN_VOICE, RAIDBOSS_ZOMBIE_SOUNDLEVEL, _, BOSS_ZOMBIE_VOLUME);
		return;
	}

	int it = GetClientOfUserId(i_HorsemannIt[npc.index]);
	if(it && IsValidEnemy(npc.index, it))
	{
		npc.m_iTarget = it;
	}
	else if(npc.m_flGetClosestTargetTime < gameTime)
	{
		npc.m_iTarget = GetClosestTarget(npc.index);
		npc.m_flGetClosestTargetTime = gameTime + GetRandomRetargetTime();
	}

	if(!IsValidEnemy(npc.index, npc.m_iTarget))
	{
		npc.m_flGetClosestTargetTime = 0.0;
		return;
	}

	if(!i_HorsemannIt[npc.index] && npc.m_flNextTeleport < gameTime && !npc.m_flAttackHappens)
	{
		if(Horsemann_Teleport(npc, npc.m_iTarget))
		{
			npc.m_flNextTeleport = gameTime + HORSEMANN_TELE_COOLDOWN;
			npc.m_flNextBoo = fmax(npc.m_flNextBoo, gameTime + HORSEMANN_ABILITY_GAP);
		}
		else
		{
			//No free spot, don't search again every frame
			npc.m_flNextTeleport = gameTime + 2.0;
		}
	}

	float vecTarget[3];
	WorldSpaceCenter(npc.m_iTarget, vecTarget);
	float vecSelf[3];
	WorldSpaceCenter(npc.index, vecSelf);
	float distance = GetVectorDistance(vecTarget, vecSelf, true);

	if(distance < npc.GetLeadRadius())
	{
		float vecPredicted[3];
		PredictSubjectPosition(npc, npc.m_iTarget,_,_, vecPredicted);
		npc.SetGoalVector(vecPredicted);
	}
	else
	{
		npc.SetGoalEntity(npc.m_iTarget);
	}

	Horsemann_Attacks(npc, vecTarget, distance);
}

static bool Horsemann_PlayerInMelee(int entity)
{
	float origin[3];
	WorldSpaceCenter(entity, origin);

	for(int client = 1; client <= MaxClients; client++)
	{
		if(!Horsemann_ValidPlayer(client))
			continue;

		float pos[3];
		WorldSpaceCenter(client, pos);
		if(GetVectorDistance(origin, pos, true) < GIANT_ENEMY_MELEE_RANGE_FLOAT_SQUARED)
			return true;
	}

	return false;
}

static void Horsemann_ItThink(Horsemann npc)
{
	float gameTime = GetGameTime(npc.index);

	if(i_HorsemannIt[npc.index])
	{
		int client = GetClientOfUserId(i_HorsemannIt[npc.index]);
		if(!client || !Horsemann_ValidPlayer(client))
		{
			Horsemann_EndIt(npc);
		}
		else if(f_HorsemannItEnd[npc.index] < gameTime)
		{
			Horsemann_GiveBuff(client);
			PrintCenterText(client, "You escaped the Horsemann!");
			Horsemann_EndIt(npc);
		}
		return;
	}

	if(npc.m_flNextIt > gameTime)
		return;

	int players[MAXPLAYERS], count;
	for(int client = 1; client <= MaxClients; client++)
	{
		if(Horsemann_ValidPlayer(client))
			players[count++] = client;
	}

	if(!count)
		return;

	int client = Horsemann_PickIt(npc, players, count);
	i_HorsemannIt[npc.index] = GetClientUserId(client);
	f_HorsemannItEnd[npc.index] = gameTime + HORSEMANN_IT_TIME;

	npc.m_flSpeed = HORSEMANN_IT_SPEED;

	int glow = TF2_CreateGlow(client);
	i_HorsemannGlow[npc.index] = EntIndexToEntRef(glow);
	SetVariantColor(view_as<int>({155, 0, 155, 255}));
	AcceptEntityInput(glow, "SetGlowColor");

	EmitSoundToClient(client, HORSEMANN_IT_SOUND);
	PrintCenterText(client, "You are IT! Survive for %.0f seconds!", HORSEMANN_IT_TIME);
	PrintToChatAll("%N is IT!", client);
}

//Random, but the closer a player is the more likely, by the square of the distance
static int Horsemann_PickIt(Horsemann npc, int[] players, int count)
{
	float origin[3];
	GetAbsOrigin(npc.index, origin);

	float[] weights = new float[count];
	float total;
	for(int i; i < count; i++)
	{
		float pos[3];
		GetClientAbsOrigin(players[i], pos);
		//Anyone this close counts the same
		weights[i] = 1.0 / fmax(GetVectorDistance(origin, pos, true), 200.0 * 200.0);
		total += weights[i];
	}

	float roll = GetRandomFloat(0.0, total);
	for(int i; i < count; i++)
	{
		roll -= weights[i];
		if(roll <= 0.0)
			return players[i];
	}

	return players[count - 1];
}

static void Horsemann_RemoveGlow(int entity)
{
	int glow = EntRefToEntIndex(i_HorsemannGlow[entity]);
	if(IsValidEntity(glow))
		RemoveEntity(glow);

	i_HorsemannGlow[entity] = INVALID_ENT_REFERENCE;
}

static void Horsemann_EndIt(Horsemann npc)
{
	Horsemann_RemoveGlow(npc.index);
	npc.m_flSpeed = HORSEMANN_SPEED;
	i_HorsemannIt[npc.index] = 0;
	npc.m_flNextIt = GetGameTime(npc.index) + HORSEMANN_IT_COOLDOWN;
	npc.m_flGetClosestTargetTime = 0.0;
	npc.m_flNextTeleport = fmax(npc.m_flNextTeleport, GetGameTime(npc.index) + HORSEMANN_ABILITY_GAP);
}

static bool Horsemann_Teleport(Horsemann npc, int target)
{
	float mins[3], maxs[3];
	maxs = g_HorsemannBounds;
	mins[0] = -g_HorsemannBounds[0];
	mins[1] = -g_HorsemannBounds[1];

	float origin[3], previous[3];
	GetAbsOrigin(target, origin);
	GetAbsOrigin(npc.index, previous);

	float yaw = GetRandomFloat(0.0, 360.0);
	for(int i; i < 8; i++)
	{
		float pos[3];
		pos = origin;
		pos[0] += Cosine(DegToRad(yaw + i * 45.0)) * 120.0;
		pos[1] += Sine(DegToRad(yaw + i * 45.0)) * 120.0;

		//Npc_Teleport_Safe searches hundreds of spots and needs sight from here, so check just this one
		if(!IsSafePosition(npc.index, pos, mins, maxs, true, true))
			continue;

		//Never to the other side of a wall from the target
		float from[3], to[3];
		from = origin;
		from[2] += 40.0;
		to = pos;
		to[2] += 40.0;
		Handle trace = TR_TraceRayFilterEx(from, to, MASK_NPCSOLID, RayType_EndPoint, TraceRayHitWorldOnly, npc.index);
		bool blocked = TR_DidHit(trace);
		delete trace;
		if(blocked)
			continue;

		SDKCall_SetLocalOrigin(npc.index, pos);

		ParticleEffectAt(previous, "ghost_appearation", 1.0);
		ParticleEffectAt(pos, "ghost_appearation", 1.0);
		EmitSoundToAll(HORSEMANN_TELE_SOUND, npc.index, SNDCHAN_STATIC, RAIDBOSS_ZOMBIE_SOUNDLEVEL, _, BOSS_ZOMBIE_VOLUME);

		float vecTarget[3];
		WorldSpaceCenter(target, vecTarget);
		npc.FaceTowards(vecTarget, 15000.0);

		//No instant hit on arrival
		npc.m_flNextMeleeAttack = GetGameTime(npc.index) + 1.0;
		return true;
	}

	return false;
}

static void Horsemann_BooThink(Horsemann npc)
{
	float pos[3];
	GetAbsOrigin(npc.index, pos);

	if(f_HorsemannBooAt[npc.index] > GetGameTime(npc.index))
	{
		spawnRing_Vectors(pos, HORSEMANN_BOO_RADIUS * 2.0, 0.0, 0.0, 15.0, "materials/sprites/laserbeam.vmt", 200, 0, 255, 200, 1, 0.15, 5.0, 0.0, 1);
		return;
	}

	f_HorsemannBooAt[npc.index] = 0.0;
	npc.StartPathing();
	EmitSoundToAll(g_HorsemannBooSounds[GetRandomInt(0, sizeof(g_HorsemannBooSounds) - 1)], npc.index, SNDCHAN_STATIC, RAIDBOSS_ZOMBIE_SOUNDLEVEL, _, BOSS_ZOMBIE_VOLUME);

	for(int client = 1; client <= MaxClients; client++)
	{
		if(!Horsemann_ValidPlayer(client))
			continue;

		float vecClient[3];
		GetClientAbsOrigin(client, vecClient);
		if(GetVectorDistance(pos, vecClient, true) < (HORSEMANN_BOO_RADIUS * HORSEMANN_BOO_RADIUS))
			TF2_StunPlayer(client, HORSEMANN_BOO_STUN, _, TF_STUNFLAGS_GHOSTSCARE);
	}
}

static void Horsemann_DropPumpkins(Horsemann npc)
{
	float origin[3];
	WorldSpaceCenter(npc.index, origin);

	float yaw = GetRandomFloat(0.0, 360.0);
	for(int i; i < HORSEMANN_PUMPKIN_COUNT; i++)
	{
		float angle = DegToRad(yaw + (360.0 / HORSEMANN_PUMPKIN_COUNT) * i);
		float distance = GetRandomFloat(100.0, HORSEMANN_PUMPKIN_SPREAD);
		float pos[3];
		pos = origin;
		pos[0] += Cosine(angle) * distance;
		pos[1] += Sine(angle) * distance;

		//Stop at walls, then drop to the floor
		Handle trace = TR_TraceRayFilterEx(origin, pos, MASK_PLAYERSOLID, RayType_EndPoint, TraceRayHitWorldOnly, npc.index);
		if(TR_DidHit(trace))
		{
			TR_GetEndPosition(pos, trace);
			pos[0] -= Cosine(angle) * 30.0;
			pos[1] -= Sine(angle) * 30.0;
		}
		delete trace;

		float down[3];
		down = pos;
		down[2] -= 1000.0;
		trace = TR_TraceRayFilterEx(pos, down, MASK_PLAYERSOLID, RayType_EndPoint, TraceRayHitWorldOnly, npc.index);
		bool found = TR_DidHit(trace);
		if(found)
			TR_GetEndPosition(pos, trace);

		delete trace;
		if(!found)
			continue;

		int pumpkin = CreateEntityByName("prop_dynamic_override");
		if(!IsValidEntity(pumpkin))
			continue;

		DispatchKeyValue(pumpkin, "model", HORSEMANN_PUMPKIN_MODEL);
		DispatchKeyValue(pumpkin, "solid", "0");
		DispatchSpawn(pumpkin);
		TeleportEntity(pumpkin, pos, NULL_VECTOR, NULL_VECTOR);

		DataPack pack;
		CreateDataTimer(0.1, Horsemann_Timer_Pumpkin, pack, TIMER_REPEAT|TIMER_FLAG_NO_MAPCHANGE);
		pack.WriteCell(EntIndexToEntRef(npc.index));
		pack.WriteCell(EntIndexToEntRef(pumpkin));
		pack.WriteFloat(GetGameTime() + HORSEMANN_PUMPKIN_FUSE);
		pack.WriteFloat(0.0);
	}
}

static Action Horsemann_Timer_Pumpkin(Handle timer, DataPack pack)
{
	pack.Reset();
	int entity = EntRefToEntIndex(pack.ReadCell());
	int pumpkin = EntRefToEntIndex(pack.ReadCell());
	float explodeAt = pack.ReadFloat();
	DataPackPos posBeep = pack.Position;
	float nextBeep = pack.ReadFloat();

	if(!IsValidEntity(pumpkin))
		return Plugin_Stop;

	//Fizzles out with its owner
	if(!IsValidEntity(entity) || b_NpcHasDied[entity])
	{
		RemoveEntity(pumpkin);
		return Plugin_Stop;
	}

	float pos[3];
	GetEntPropVector(pumpkin, Prop_Data, "m_vecAbsOrigin", pos);
	float timeLeft = explodeAt - GetGameTime();
	if(timeLeft > 0.0)
	{
		if(nextBeep <= GetGameTime())
		{
			pack.Position = posBeep;
			pack.WriteFloat(GetGameTime() + (timeLeft > 2.0 ? 0.5 : (timeLeft > 1.0 ? 0.35 : 0.2)));
			EmitSoundToAll(HORSEMANN_BEEP_SOUND, pumpkin);
		}

		if(timeLeft <= 1.5)
			spawnRing_Vectors(pos, HORSEMANN_PUMPKIN_RADIUS * 2.0, 0.0, 0.0, 5.0, "materials/sprites/laserbeam.vmt", 255, 120, 0, 200, 1, 0.15, 5.0, 0.0, 1);

		return Plugin_Continue;
	}

	Horsemann_PumpkinExplode(entity, pos);

	//The pumpkin stays, unseen, to hold the flames
	SetEntityRenderMode(pumpkin, RENDER_NONE);
	IgniteTargetEffect(pumpkin);

	DataPack fire;
	CreateDataTimer(0.3, Horsemann_Timer_Fire, fire, TIMER_REPEAT|TIMER_FLAG_NO_MAPCHANGE);
	fire.WriteCell(EntIndexToEntRef(entity));
	fire.WriteCell(EntIndexToEntRef(pumpkin));
	fire.WriteFloat(GetGameTime() + HORSEMANN_FIRE_TIME);
	return Plugin_Stop;
}

static Action Horsemann_Timer_Fire(Handle timer, DataPack pack)
{
	pack.Reset();
	int entity = EntRefToEntIndex(pack.ReadCell());
	int flames = EntRefToEntIndex(pack.ReadCell());
	float endAt = pack.ReadFloat();

	if(!IsValidEntity(flames))
		return Plugin_Stop;

	if(!IsValidEntity(entity) || b_NpcHasDied[entity] || endAt < GetGameTime())
	{
		ExtinguishTarget(flames);
		RemoveEntity(flames);
		return Plugin_Stop;
	}

	float pos[3];
	GetEntPropVector(flames, Prop_Data, "m_vecAbsOrigin", pos);
	spawnRing_Vectors(pos, HORSEMANN_PUMPKIN_RADIUS * 2.0, 0.0, 0.0, 5.0, "materials/sprites/laserbeam.vmt", 204, 85, 0, 255, 1, 0.35, 5.0, 0.1, 1);

	float damage = HORSEMANN_FIRE_DAMAGE * f_HorsemannScaling[entity];

	for(int client = 1; client <= MaxClients; client++)
	{
		if(Horsemann_ValidPlayer(client))
			Horsemann_Burn(entity, client, pos, damage);
	}

	for(int i; i < i_MaxcountNpcTotal; i++)
	{
		int target = EntRefToEntIndexFast(i_ObjectsNpcsTotal[i]);
		if(IsValidEntity(target) && !b_NpcHasDied[target])
			Horsemann_Burn(entity, target, pos, damage);
	}

	return Plugin_Continue;
}

//Hits both teams like the blast, only enemies keep burning
static void Horsemann_Burn(int entity, int target, float pos[3], float damage)
{
	float vecHit[3];
	GetAbsOrigin(target, vecHit);
	if(FloatAbs(pos[2] - vecHit[2]) > 90.0 || GetVectorDistance(pos, vecHit, true) > (HORSEMANN_PUMPKIN_RADIUS * HORSEMANN_PUMPKIN_RADIUS))
		return;

	if(IsValidEnemy(entity, target))
	{
		SDKHooks_TakeDamage(target, entity, entity, damage, DMG_PLASMA, -1);
		NPC_Ignite(target, entity, 5.0, -1, damage);
	}
	else
	{
		SDKHooks_TakeDamage(target, 0, 0, damage * 3.0, DMG_PLASMA, -1);
	}
}

//Hits both teams, the Horsemann included
static void Horsemann_PumpkinExplode(int entity, float pos[3])
{
	ParticleEffectAt(pos, "pumpkin_explode", 1.0);
	EmitSoundToAll(HORSEMANN_BOOM_SOUND, SOUND_FROM_WORLD, .origin = pos);

	float damage = HORSEMANN_PUMPKIN_DAMAGE * f_HorsemannScaling[entity];

	float center[3];
	center = pos;
	center[2] += 30.0;

	for(int client = 1; client <= MaxClients; client++)
	{
		if(!Horsemann_ValidPlayer(client))
			continue;

		float vecHit[3];
		WorldSpaceCenter(client, vecHit);
		if(GetVectorDistance(center, vecHit, true) < (HORSEMANN_PUMPKIN_RADIUS * HORSEMANN_PUMPKIN_RADIUS))
			SDKHooks_TakeDamage(client, entity, entity, damage, DMG_BLAST, -1, _, vecHit);
	}

	for(int i; i < i_MaxcountNpcTotal; i++)
	{
		int target = EntRefToEntIndexFast(i_ObjectsNpcsTotal[i]);
		if(!IsValidEntity(target) || b_NpcHasDied[target])
			continue;

		float vecHit[3];
		WorldSpaceCenter(target, vecHit);
		//No attacker, so his own side takes it too
		if(GetVectorDistance(center, vecHit, true) < (HORSEMANN_PUMPKIN_RADIUS * HORSEMANN_PUMPKIN_RADIUS))
			SDKHooks_TakeDamage(target, 0, 0, damage * 3.0, DMG_BLAST, -1, _, vecHit);
	}
}

static void Horsemann_Attacks(Horsemann npc, float vecTarget[3], float distance)
{
	float gameTime = GetGameTime(npc.index);

	if(npc.m_flAttackHappens)
	{
		if(npc.m_flAttackHappens < gameTime)
		{
			npc.m_flAttackHappens = 0.0;
			Horsemann_AxeHit(npc, vecTarget);
		}
		return;
	}

	if(npc.m_flNextMeleeAttack < gameTime && distance < (GIANT_ENEMY_MELEE_RANGE_FLOAT_SQUARED))
	{
		EmitSoundToAll(g_HorsemannAttackSounds[GetRandomInt(0, sizeof(g_HorsemannAttackSounds) - 1)], npc.index, SNDCHAN_VOICE, RAIDBOSS_ZOMBIE_SOUNDLEVEL, _, BOSS_ZOMBIE_VOLUME);
		npc.AddGesture("ACT_MP_ATTACK_STAND_ITEM2");
		npc.m_flAttackHappens = gameTime + 0.35;
		npc.m_flNextMeleeAttack = gameTime + HORSEMANN_AXE_COOLDOWN;
	}
}

static void Horsemann_AxeHit(Horsemann npc, float vecTarget[3])
{
	npc.FaceTowards(vecTarget, 20000.0);

	Handle swingTrace;
	npc.DoSwingTrace(swingTrace, npc.m_iTarget,_,_,_, 1,_, 64);
	delete swingTrace;

	int it = GetClientOfUserId(i_HorsemannIt[npc.index]);
	bool hit;
	for(int i = 1; i <= 64; i++)
	{
		int target = i_EntitiesHitAoeSwing_NpcSwing[i];
		if(target <= 0 || !IsValidEntity(target))
			continue;

		float vecHit[3];
		WorldSpaceCenter(target, vecHit);
		float damage = HORSEMANN_AXE_DAMAGE * f_HorsemannScaling[npc.index];
		SDKHooks_TakeDamage(target, npc.index, npc.index, damage, DMG_CLUB, -1, _, vecHit);
		Custom_Knockback(npc.index, target, 500.0, true);
		if(!b_HorsemannUltra[npc.index])
			StartBleedingTimer(target, npc.index, damage * HORSEMANN_AXE_BLEED, HORSEMANN_AXE_BLEED_TICKS, -1, DMG_SLASH);

		hit = true;

		if(it && target == it)
		{
			SDKHooks_TakeDamage(target, npc.index, npc.index, damage * HORSEMANN_IT_BONUS, DMG_TRUEDAMAGE, -1, _, vecHit);
		}
	}

	if(hit)
		EmitSoundToAll(HORSEMANN_HIT_SOUND, npc.index, SNDCHAN_STATIC, RAIDBOSS_ZOMBIE_SOUNDLEVEL, _, BOSS_ZOMBIE_VOLUME);
}

static Action Horsemann_OnTakeDamage(int victim, int &attacker, int &inflictor, float &damage, int &damagetype, int &weapon, float damageForce[3], float damagePosition[3], int damagecustom)
{
	bool booing = f_HorsemannBooAt[victim] != 0.0;
	if(booing)
		damage *= HORSEMANN_BOO_RESIST;

	if(attacker <= 0)
		return booing ? Plugin_Changed : Plugin_Continue;

	Horsemann npc = view_as<Horsemann>(victim);
	if(npc.m_flHeadshotCooldown < GetGameTime(npc.index))
	{
		npc.m_flHeadshotCooldown = GetGameTime(npc.index) + DEFAULT_HURTDELAY;
		npc.m_blPlayHurtAnimation = true;
	}
	return Plugin_Changed;
}

static void Horsemann_NPCDeath(int entity)
{
	Horsemann npc = view_as<Horsemann>(entity);

	float pos[3];
	GetAbsOrigin(entity, pos);
	ParticleEffectAt(pos, "ghost_appearation", 2.0);
	EmitSoundToAll(HORSEMANN_DEATH_SOUND);

	i_HorsemannIt[entity] = 0;
	Horsemann_RemoveGlow(entity);

	if(IsValidEntity(npc.m_iWearable1))
		RemoveEntity(npc.m_iWearable1);

	if(EntRefToEntIndex(RaidBossActive) == entity)
		RaidBossActive = INVALID_ENT_REFERENCE;
}
