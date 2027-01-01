#pragma semicolon 1
#pragma newdecls required

#define MERASMUS_MODEL			"models/bots/merasmus/merasmus.mdl"
#define MERASMUS_BOMB_MODEL		"models/props_lakeside_event/bomb_temp.mdl"
#define MERASMUS_BOMBHAT_MODEL	"models/props_lakeside_event/bomb_temp_hat.mdl"
#define MERASMUS_BEEP_SOUND		"buttons/button17.wav"

#define MERASMUS_SPEED				330.0
#define MERASMUS_RAID_TIME			200.0
#define MERASMUS_DUO_TIME			300.0	//With the Bombinomicon
#define MERASMUS_DUO_DELAY			5.0		//Before he calls for it
#define MERASMUS_DUO_KILL_TIME		30.0	//Given back when either dies
#define MERASMUS_DUO_LINE_TIME		4.0		//Length of that line
#define MERASMUS_DUO_CALL_SOUND		"vo/halloween_merasmus/sf12_bombinomicon13.mp3"
#define MERASMUS_FOUND_TIME			100.0
//Cash held during each fastmode boss: wave money included, that boss's reward not
#define MERASMUS_W10_CASH			4600.0
#define MERASMUS_W20_CASH			17000.0
#define MERASMUS_W30_CASH			39650.0
#define MERASMUS_W40_CASH			85900.0
#define MERASMUS_FREEPLAY_CASH		3250.0	//Freeplay wave payout: 2700 plus full time bonus
#define MERASMUS_STAFF_DAMAGE		36.0
#define MERASMUS_ZAP_DAMAGE			14.4
#define MERASMUS_ZAP_RANGE			600.0
#define MERASMUS_BURN_DAMAGE		0.5
#define MERASMUS_BURN_TIME			5.0
#define MERASMUS_BOMB_DAMAGE		25.0
#define MERASMUS_BOMB_RADIUS		200.0	//Head bombs
#define MERASMUS_VOLLEY_RADIUS		280.0
#define MERASMUS_BOMB_FUSE			3.0
#define MERASMUS_VOLLEY_COUNT		6
#define MERASMUS_VOLLEY_COOLDOWN	5.0
#define MERASMUS_BOMB_FLIGHT		1.2		//Roughly, to where it first lands
#define MERASMUS_BURST_DAMAGE		0.05	//Of max health, within 1 second
#define MERASMUS_BURST_SAMPLES		12
#define MERASMUS_HIDDEN_HEAL		0.01	//Of max health, per second
#define MERASMUS_HEADBOMB_DAMAGE	35.0
#define MERASMUS_HEADBOMB_TIME		12.0
#define MERASMUS_HEADBOMB_STUNRANGE	150.0
#define MERASMUS_STUN_TIME			2.0
#define MERASMUS_HIDE_THRESHOLD		0.55
#define MERASMUS_PROP_COUNT			8
#define MERASMUS_TRAP_COUNT			2

static const char g_MerasmusSounds[][] =
{
	"Halloween.MerasmusAppears",
	"Halloween.MerasmusStaffAttack",
	"Halloween.HeadlessBossAxeHitFlesh",
	"Halloween.MerasmusGrenadeThrow",
	"Halloween.MerasmusLaunchSpell",
	"Halloween.Merasmus_Spell",
	"Halloween.MerasmusHitByBomb",
	"Halloween.Merasmus_Stun",
	"Halloween.MerasmusInitiateHiding",
	"Halloween.MerasmusDiscovered",
	"Halloween.Merasmus_Hiding_Explode",
	"Halloween.MerasmusTauntFakeProp",
	"Halloween.MerasmusBanish",
	"Halloween.Merasmus_Death"
};

static const char g_PropModels[][] =
{
	"models/props_halloween/pumpkin_02.mdl",
	"models/props_farm/welding_machine01.mdl",
	"models/props_manor/grandfather_clock_01.mdl",
	"models/props_manor/chair_01.mdl",
	"models/props_halloween/tombstone_02.mdl",
	"models/props_2fort/oildrum.mdl",
	"models/props_gameplay/resupply_locker.mdl",
	"models/props_lakeside/wood_crate_01.mdl"
};

static int MerasmusNpcId;
static float f_MerasmusScaling[MAXENTITIES];
static bool b_MerasmusHidden[MAXENTITIES];
static bool b_MerasmusHasHidden[MAXENTITIES];
static float f_MerasmusNextHeal[MAXENTITIES];
static float f_MerasmusVolleyCooldown[MAXENTITIES];
static float f_MerasmusSampleTime[MAXENTITIES][MERASMUS_BURST_SAMPLES];
static int i_MerasmusSampleHealth[MAXENTITIES][MERASMUS_BURST_SAMPLES];
static int i_MerasmusSample[MAXENTITIES];
static float f_MerasmusStunnedUntil[MAXENTITIES];
static int i_MerasmusCollisionGroup[MAXENTITIES];
static int i_PropBoss[MAXENTITIES];
static int i_PropOutcome[MAXENTITIES];
static int i_HatRef[MAXPLAYERS + 1] = {INVALID_ENT_REFERENCE, ...};
static int i_HatBoss[MAXPLAYERS + 1];
static int i_HatParent[MAXPLAYERS + 1];
static int i_HatParentModel[MAXPLAYERS + 1];
static float f_HatNextBeep[MAXPLAYERS + 1];
static int i_HatSecondShown[MAXPLAYERS + 1];
static float f_HatExplodeTime[MAXPLAYERS + 1];
static bool b_MerasmusDuo[MAXENTITIES];
static int i_MerasmusBook[MAXENTITIES];
static int i_MerasmusCall[MAXENTITIES];
static float f_MerasmusCallAt[MAXENTITIES];
static float f_MerasmusRaidTime[MAXENTITIES];
static float f_MerasmusWave[MAXENTITIES];
static float f_MerasmusLastThink[MAXENTITIES];
static char c_MerasmusBookData[MAXENTITIES][64];

static const char g_MerasmusBarrageLines[][] =
{
	"vo/halloween_merasmus/sf12_bombinomicon01.mp3",
	"vo/halloween_merasmus/sf12_bombinomicon03.mp3",
	"vo/halloween_merasmus/sf12_bombinomicon05.mp3",
	"vo/halloween_merasmus/sf12_bombinomicon09.mp3",
	"vo/halloween_merasmus/sf12_bombinomicon10.mp3",
	"vo/halloween_merasmus/sf12_bombinomicon11.mp3",
	"vo/halloween_merasmus/sf12_bombinomicon14.mp3",
	"vo/halloween_merasmus/sf12_bombinomicon15.mp3"
};

//The book, heard by whoever gets a bomb on their head
static const int g_MerasmusHeadBombLines[] =
{
	1, 2, 3, 8, 9, 10, 13, 14, 17, 19, 23, 24, 25, 26, 28, 29, 30, 31, 32, 33,
	34, 35, 36, 37, 38, 39, 40, 41, 42, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54
};

enum
{
	MerasmusProp_Nothing,
	MerasmusProp_Trap,
	MerasmusProp_Found
}

void Merasmus_OnMapStart_NPC()
{
	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Merasmus");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_merasmus");
	strcopy(data.Icon, sizeof(data.Icon), "merasmus");
	data.IconCustom = true;
	data.Flags = MVM_CLASS_FLAG_MINIBOSS|MVM_CLASS_FLAG_ALWAYSCRIT;
	data.Category = Type_Raid;
	data.Func = ClotSummon;
	data.Precache = ClotPrecache;
	MerasmusNpcId = NPC_Add(data);

	NPCData prop;
	strcopy(prop.Name, sizeof(prop.Name), "Merasmus Prop");
	strcopy(prop.Plugin, sizeof(prop.Plugin), "npc_merasmus_prop");
	strcopy(prop.Icon, sizeof(prop.Icon), "merasmus_prop");
	prop.IconCustom = true;
	prop.Flags = 0;
	prop.Category = Type_Hidden;
	prop.Func = PropSummon;
	prop.Precache = ClotPrecache;
	NPC_Add(prop);
}

static void ClotPrecache()
{
	PrecacheSound("#music/carousel_of_curses.wav");
	PrecacheModel(MERASMUS_MODEL);
	PrecacheModel(MERASMUS_BOMB_MODEL);
	PrecacheModel(MERASMUS_BOMBHAT_MODEL);
	PrecacheSound(MERASMUS_BEEP_SOUND);
	PrecacheSound(MERASMUS_DUO_CALL_SOUND);
	for(int i; i < sizeof(g_MerasmusBarrageLines); i++)
	{
		PrecacheSound(g_MerasmusBarrageLines[i]);
	}
	char buffer[PLATFORM_MAX_PATH];
	for(int i; i < sizeof(g_MerasmusHeadBombLines); i++)
	{
		Merasmus_HeadBombLine(i, buffer, sizeof(buffer));
		PrecacheSound(buffer);
	}
	for(int i; i < sizeof(g_PropModels); i++)
	{
		PrecacheModel(g_PropModels[i]);
	}
	for(int i; i < sizeof(g_MerasmusSounds); i++)
	{
		PrecacheScriptSound(g_MerasmusSounds[i]);
	}
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3], int team, const char[] data)
{
	return Merasmus(vecPos, vecAng, team, data);
}

static any PropSummon(int client, float vecPos[3], float vecAng[3], int team, const char[] data)
{
	return MerasmusProp(vecPos, vecAng, team);
}

bool Merasmus_Active()
{
	for(int i; i < i_MaxcountNpcTotal; i++)
	{
		int entity = EntRefToEntIndexFast(i_ObjectsNpcsTotal[i]);
		if(IsValidEntity(entity) && !b_NpcHasDied[entity] && i_NpcInternalId[entity] == MerasmusNpcId && GetTeam(entity) != view_as<int>(TFTeam_Red))
			return true;
	}
	return false;
}

//Fastmode wave matching the total cash earned
static float Merasmus_CashToWave()
{
	float cash = float(CurrentCash);
	float wave;
	if(cash < MERASMUS_W20_CASH)
		wave = 10.0 + (cash - MERASMUS_W10_CASH) / (MERASMUS_W20_CASH - MERASMUS_W10_CASH) * 10.0;
	else if(cash < MERASMUS_W30_CASH)
		wave = 20.0 + (cash - MERASMUS_W20_CASH) / (MERASMUS_W30_CASH - MERASMUS_W20_CASH) * 10.0;
	else
		wave = 30.0 + (cash - MERASMUS_W30_CASH) / (MERASMUS_W40_CASH - MERASMUS_W30_CASH) * 10.0;

	if(wave < 10.0)
		wave = 10.0;
	else if(wave > 40.0)
		wave = 40.0;

	return wave;
}

//Before wave 10 cash, goes from 75% to 100% of wave 10 strength
static float Merasmus_EarlyMulti()
{
	float multi = 0.75 + 0.25 * (float(CurrentCash) - 700.0) / (MERASMUS_W10_CASH - 700.0);
	if(multi < 0.75)
		multi = 0.75;
	else if(multi > 1.0)
		multi = 1.0;

	return multi;
}

//Past wave 40 cash, health and damage grow like freeplay raids: linearly with the round
static float Merasmus_LateMulti()
{
	float cash = float(CurrentCash);
	if(cash <= MERASMUS_W40_CASH)
		return 1.0;

	return 1.0 + (cash - MERASMUS_W40_CASH) / MERASMUS_FREEPLAY_CASH / 40.0;
}

//fast_fusion.cfg health (45k, 230k, 1m, 5m at waves 10 to 40) with 60% more
static int Merasmus_Health(float wave, bool waveset)
{
	float health;
	if(wave < 20.0)
		health = 45000.0 * Pow(230000.0 / 45000.0, (wave - 10.0) / 10.0);
	else if(wave < 30.0)
		health = 230000.0 * Pow(1000000.0 / 230000.0, (wave - 20.0) / 10.0);
	else
		health = 1000000.0 * Pow(5.0, (wave - 30.0) / 10.0);

	if(!waveset)
		health *= Merasmus_EarlyMulti() * Merasmus_LateMulti();

	return RoundToNearest(health * 1.6 * MultiGlobalHealthBoss);
}

static float Merasmus_Scaling(float wave)
{
	float scaling = wave;
	scaling *= (scaling < 35.0) ? 0.25 : 0.5;

	float people = ZRStocks_PlayerScalingDynamic();
	if(people > 12.0)
		people = 12.0;

	people *= 0.12;
	if(people < 1.0)
		people = 1.0;

	return scaling * 1.28 * people * Merasmus_EarlyMulti() * Merasmus_LateMulti();
}

static void Merasmus_HeadBombLine(int index, char[] buffer, int length)
{
	FormatEx(buffer, length, "vo/halloween_merasmus/sf12_bcon_headbomb%02d.mp3", g_MerasmusHeadBombLines[index]);
}

//His damage at a given wave, without the cash part
float Merasmus_WaveScaling(float wave)
{
	float scaling = wave;
	scaling *= (scaling < 35.0) ? 0.25 : 0.5;

	float people = ZRStocks_PlayerScalingDynamic();
	if(people > 12.0)
		people = 12.0;

	people *= 0.12;
	if(people < 1.0)
		people = 1.0;

	return scaling * 1.28 * people;
}

void Merasmus_BarrageLine()
{
	EmitSoundToAll(g_MerasmusBarrageLines[GetRandomInt(0, sizeof(g_MerasmusBarrageLines) - 1)]);
}

void Merasmus_DropHeadBomb(int client)
{
	Merasmus_RemoveHat(client);
}

static bool Merasmus_DataWave(const char[] data, float &wave)
{
	int pos = StrContains(data, "sc");
	if(pos == -1)
		return false;

	wave = StringToFloat(data[pos + 2]);
	return wave > 0.0;
}

//Data "pos0,0,0" picks where he appears, else where he was spawned
static void Merasmus_ReadPos(const char[] data, float pos[3])
{
	char buffers[4][64];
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
	}
}

//Data: "sc40" for waveset scaling, "bombi" brings the book, "bombi0,0,0" also places it
static void Merasmus_ReadData(int entity, const char[] data)
{
	float wave = 0.0;
	b_MerasmusDuo[entity] = false;
	c_MerasmusBookData[entity][0] = 0;

	char position[48];
	char buffers[4][64];
	int count = ExplodeString(data, ";", buffers, sizeof(buffers), sizeof(buffers[]));
	for(int i; i < count; i++)
	{
		if(!StrContains(buffers[i], "sc"))
		{
			ReplaceString(buffers[i], sizeof(buffers[]), "sc", "");
			wave = StringToFloat(buffers[i]);
		}
		else if(!StrContains(buffers[i], "bombi"))
		{
			b_MerasmusDuo[entity] = true;
			ReplaceString(buffers[i], sizeof(buffers[]), "bombi", "");
			strcopy(position, sizeof(position), buffers[i]);
		}
	}

	f_MerasmusWave[entity] = wave;
	if(b_MerasmusDuo[entity])
	{
		int round = wave > 0.0 ? RoundToNearest(wave) : Waves_GetRoundScale()+1;
		if(position[0])
			FormatEx(c_MerasmusBookData[entity], sizeof(c_MerasmusBookData[]), "sc%d;pos%s", round, position);
		else
			FormatEx(c_MerasmusBookData[entity], sizeof(c_MerasmusBookData[]), "sc%d", round);
	}
}

static int Merasmus_Book(int entity)
{
	int book = EntRefToEntIndex(i_MerasmusBook[entity]);
	return (IsValidEntity(book) && !b_NpcHasDied[book]) ? book : -1;
}

static void Merasmus_SpawnBook(int entity)
{
	float pos[3], ang[3];
	GetAbsOrigin(entity, pos);
	int book = NPC_CreateByName("npc_bombinomicon", -1, pos, ang, GetTeam(entity), c_MerasmusBookData[entity]);
	if(book == -1)
		return;

	//A quarter of his health
	int health = ReturnEntityMaxHealth(entity) / 4;
	SetEntProp(book, Prop_Data, "m_iHealth", health);
	SetEntProp(book, Prop_Data, "m_iMaxHealth", health);
	b_thisNpcIsABoss[book] = true;
	NpcAddedToZombiesLeftCurrently(book, true);
	Bombinomicon_SetMerasmus(book, entity);
	i_MerasmusBook[entity] = EntIndexToEntRef(book);
}

//Waits a bit, says the line, then the book shows up
static void Merasmus_CallBookThink(int entity)
{
	if(!i_MerasmusCall[entity] || f_MerasmusCallAt[entity] > GetGameTime())
		return;

	if(i_MerasmusCall[entity] == 1)
	{
		i_MerasmusCall[entity] = 2;
		f_MerasmusCallAt[entity] = GetGameTime() + MERASMUS_DUO_LINE_TIME;
		EmitSoundToAll(MERASMUS_DUO_CALL_SOUND);
	}
	else
	{
		i_MerasmusCall[entity] = 0;
		Merasmus_SpawnBook(entity);
	}
}

static void Merasmus_ClaimRaidSlot(int entity)
{
	RaidBossActive = EntIndexToEntRef(entity);
	RaidModeScaling = f_MerasmusScaling[entity];
}

static void Merasmus_Sound(int entity, const char[] sound)
{
	EmitGameSoundToAll(sound, entity);
}

methodmap Merasmus < CClotBody
{
	public Merasmus(float vecPos[3], float vecAng[3], int ally, const char[] data)
	{
		float wave = Merasmus_CashToWave();
		//Waveset bosses don't care about cash
		float fixedWave;
		bool waveset = Merasmus_DataWave(data, fixedWave);
		if(waveset)
			wave = fixedWave;

		char health[16];
		IntToString(Merasmus_Health(wave, waveset), health, sizeof(health));

		Merasmus_ReadPos(data, vecPos);
		Merasmus npc = view_as<Merasmus>(CClotBody(vecPos, vecAng, MERASMUS_MODEL, "1.0", health, ally, false, true));

		i_NpcWeight[npc.index] = 4;
		FormatEx(c_HeadPlaceAttachmentGibName[npc.index], sizeof(c_HeadPlaceAttachmentGibName[]), "head");

		npc.m_iBleedType = BLEEDTYPE_NORMAL;
		npc.m_iStepNoiseType = STEPSOUND_GIANT;
		npc.m_iNpcStepVariation = STEPSOUND_NORMAL;
		npc.m_bDissapearOnDeath = true;
		npc.m_bThisNpcIsABoss = true;
		b_thisNpcIsARaid[npc.index] = true;
		b_NpcIgnoresTowerDefense[npc.index] = true;
		npc.m_flMeleeArmor = 0.95;
		npc.m_flRangedArmor = 0.7;

		func_NPCDeath[npc.index] = view_as<Function>(Merasmus_NPCDeath);
		func_NPCOnTakeDamage[npc.index] = view_as<Function>(Merasmus_OnTakeDamage);
		func_NPCThink[npc.index] = view_as<Function>(Merasmus_ClotThink);
		func_NPCFuncWin[npc.index] = view_as<Function>(Merasmus_Win);

		Merasmus_ReadData(npc.index, data);

		//Data "music" brings the boss theme, without it the current music carries on
		if(StrContains(data, "music") != -1)
		{
			MusicEnum music;
			strcopy(music.Path, sizeof(music.Path), "#music/carousel_of_curses.wav");
			music.Time = 44;
			music.Volume = 2.0;
			music.Custom = false;
			strcopy(music.Name, sizeof(music.Name), "Carousel of Curses");
			strcopy(music.Artist, sizeof(music.Artist), "Mike Morasky");
			Music_SetRaidMusic(music);
		}
		f_MerasmusScaling[npc.index] = waveset ? Merasmus_WaveScaling(wave) : Merasmus_Scaling(wave);
		f_MerasmusRaidTime[npc.index] = b_MerasmusDuo[npc.index] ? MERASMUS_DUO_TIME : MERASMUS_RAID_TIME;
		f_MerasmusLastThink[npc.index] = GetGameTime();
		i_MerasmusBook[npc.index] = INVALID_ENT_REFERENCE;
		i_MerasmusCall[npc.index] = b_MerasmusDuo[npc.index] ? 1 : 0;
		f_MerasmusCallAt[npc.index] = GetGameTime() + MERASMUS_DUO_DELAY;
		fl_Extra_Damage[npc.index] *= ((MultiGlobalScalingBossExtra - 1.0) * 0.5) + 1.0;
		b_MerasmusHidden[npc.index] = false;
		b_MerasmusHasHidden[npc.index] = false;
		f_MerasmusStunnedUntil[npc.index] = 0.0;
		f_MerasmusVolleyCooldown[npc.index] = 0.0;
		Merasmus_ClearSamples(npc.index);

		if(IsValidEntity(EntRefToEntIndex(RaidBossActive)))
		{
			int pos = StrContains(data, "bonus");
			if(pos != -1)
				RaidModeTime += StringToFloat(data[pos + 5]);
		}
		else
		{
			Merasmus_ClaimRaidSlot(npc.index);
			RaidModeTime = GetGameTime() + f_MerasmusRaidTime[npc.index];
			RaidAllowsBuildings = false;
			RaidAllowLastman = true;
			RemoveAllDamageAddition();
		}

		int activity = npc.LookupActivity("ACT_MP_RUN_MELEE");
		if(activity > 0)
			npc.StartActivity(activity);

		npc.m_iTeamGlow = TF2_CreateGlow(npc.index);
		npc.m_bTeamGlowDefault = false;
		SetVariantColor(view_as<int>({100, 255, 100, 200}));
		AcceptEntityInput(npc.m_iTeamGlow, "SetGlowColor");

		npc.m_flSpeed = MERASMUS_SPEED;
		npc.m_flGetClosestTargetTime = 0.0;
		npc.m_flAttackHappens = 0.0;
		npc.m_flNextMeleeAttack = 0.0;
		npc.m_flNextRangedAttack = GetGameTime(npc.index) + 5.0;
		npc.m_flNextRangedSpecialAttack = GetGameTime(npc.index) + 8.0;
		npc.m_flNextChargeSpecialAttack = GetGameTime(npc.index) + (b_MerasmusDuo[npc.index] ? 16.0 : 10.0);
		npc.m_flRangedSpecialDelay = GetGameTime(npc.index) + 20.0;
		npc.StartPathing();

		Merasmus_Sound(npc.index, "Halloween.MerasmusAppears");
		float origin[3];
		GetAbsOrigin(npc.index, origin);
		ParticleEffectAt(origin, "merasmus_spawn", 2.0);

		return npc;
	}
}

static bool Merasmus_CanTarget(int entity, int target)
{
	return !VIPBuilding_Active() || target != VIPBuilding_Get();
}

static void Merasmus_Win(int entity)
{
	func_NPCThink[entity] = INVALID_FUNCTION;
}

static void Merasmus_ClotThink(int iNPC)
{
	Merasmus npc = view_as<Merasmus>(iNPC);

	//A freed raid slot is taken over, the timer is shared
	if(!IsValidEntity(EntRefToEntIndex(RaidBossActive)))
	{
		Merasmus_ClaimRaidSlot(npc.index);
		if(RaidModeTime > GetGameTime() + 3600.0)
			RaidModeTime = GetGameTime() + f_MerasmusRaidTime[npc.index];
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

	if(npc.m_flNextDelayTime > GetGameTime(npc.index))
		return;

	npc.m_flNextDelayTime = GetGameTime(npc.index) + DEFAULT_UPDATE_DELAY_FLOAT;
	npc.Update();

	Merasmus_HeadBombThink(npc);
	Merasmus_CallBookThink(npc.index);

	float delta = GetGameTime() - f_MerasmusLastThink[npc.index];
	f_MerasmusLastThink[npc.index] = GetGameTime();

	if(b_MerasmusHidden[npc.index])
	{
		Merasmus_HiddenThink(npc);
		return;
	}

	if(f_MerasmusStunnedUntil[npc.index] > GetGameTime())
		return;

	if(npc.m_blPlayHurtAnimation)
	{
		npc.AddGesture("ACT_MP_GESTURE_FLINCH_CHEST", false);
		npc.m_blPlayHurtAnimation = false;
	}

	if(!b_MerasmusHasHidden[npc.index] && GetEntProp(npc.index, Prop_Data, "m_iHealth") < RoundToNearest(ReturnEntityMaxHealth(npc.index) * MERASMUS_HIDE_THRESHOLD))
	{
		int book = Merasmus_Book(npc.index);
		if(book == -1 || !Bombinomicon_InBarrage(book))
		{
			b_NpcIsInvulnerable[npc.index] = false;
			Merasmus_Hide(npc);
			return;
		}

		//Hiding waits for the barrage to end, he can't be hurt and neither does time pass
		b_NpcIsInvulnerable[npc.index] = true;
		RaidModeTime += delta;
	}

	if(npc.m_flGetClosestTargetTime < GetGameTime(npc.index))
	{
		npc.m_iTarget = GetClosestTarget(npc.index, .ExtraValidityFunction = Merasmus_CanTarget);
		npc.m_flGetClosestTargetTime = GetGameTime(npc.index) + GetRandomRetargetTime();
	}

	if(npc.m_flRangedSpecialDelay < GetGameTime(npc.index))
	{
		npc.m_flRangedSpecialDelay = GetGameTime(npc.index) + 20.0;
		Merasmus_Teleport(npc.index, 1200.0, 300.0);
	}

	if(npc.m_flNextChargeSpecialAttack < GetGameTime(npc.index))
	{
		npc.m_flNextChargeSpecialAttack = GetGameTime(npc.index) + 16.0;
		Merasmus_GiveHeadBombs(npc);
	}

	Merasmus_VolleyThink(npc);

	if(IsValidEnemy(npc.index, npc.m_iTarget))
	{
		float vecTarget[3];
		WorldSpaceCenter(npc.m_iTarget, vecTarget);
		float vecSelf[3];
		WorldSpaceCenter(npc.index, vecSelf);

		if(GetVectorDistance(vecTarget, vecSelf, true) < npc.GetLeadRadius())
		{
			float vecPredicted[3];
			PredictSubjectPosition(npc, npc.m_iTarget,_,_, vecPredicted);
			npc.SetGoalVector(vecPredicted);
		}
		else
		{
			npc.SetGoalEntity(npc.m_iTarget);
		}

		Merasmus_Attacks(npc, vecTarget, GetVectorDistance(vecTarget, vecSelf, true));
	}
	else
	{
		npc.m_flGetClosestTargetTime = 0.0;
	}
}

static void Merasmus_ClearSamples(int entity)
{
	for(int i; i < MERASMUS_BURST_SAMPLES; i++)
	{
		f_MerasmusSampleTime[entity][i] = 0.0;
	}
}

static void Merasmus_VolleyThink(Merasmus npc)
{
	float gameTime = GetGameTime(npc.index);
	int health = GetEntProp(npc.index, Prop_Data, "m_iHealth");
	int threshold = RoundToNearest(ReturnEntityMaxHealth(npc.index) * MERASMUS_BURST_DAMAGE);

	bool burst;
	for(int i; i < MERASMUS_BURST_SAMPLES; i++)
	{
		float time = f_MerasmusSampleTime[npc.index][i];
		if(time && time > gameTime - 1.0 && i_MerasmusSampleHealth[npc.index][i] - health >= threshold)
		{
			burst = true;
			break;
		}
	}

	int slot = i_MerasmusSample[npc.index];
	f_MerasmusSampleTime[npc.index][slot] = gameTime;
	i_MerasmusSampleHealth[npc.index][slot] = health;
	i_MerasmusSample[npc.index] = (slot + 1) % MERASMUS_BURST_SAMPLES;

	if(f_MerasmusVolleyCooldown[npc.index] > gameTime || (!burst && npc.m_flNextRangedAttack > gameTime))
		return;

	npc.m_flNextRangedAttack = gameTime + GetRandomFloat(10.0, 15.0);
	f_MerasmusVolleyCooldown[npc.index] = gameTime + MERASMUS_VOLLEY_COOLDOWN;
	Merasmus_ClearSamples(npc.index);
	Merasmus_BombVolley(npc);
}

//Whether there's still floor past where a bomb lands, for it to bounce on to
static bool Merasmus_BombCanRoll(const float origin[3], const float landing[3])
{
	float direction[3], pos[3], ground[3];
	SubtractVectors(landing, origin, direction);
	direction[2] = 0.0;
	NormalizeVector(direction, direction);

	for(float reach = 100.0; reach <= 300.0; reach += 100.0)
	{
		pos = landing;
		pos[0] += direction[0] * reach;
		pos[1] += direction[1] * reach;
		if(!Monoculus_FindGround(pos, ground) || ground[2] < landing[2] - 150.0)
			return false;
	}
	return true;
}

static void Merasmus_BombVolley(Merasmus npc)
{
	npc.AddGesture("ACT_MP_ATTACK_STAND_ITEM1");
	Merasmus_Sound(npc.index, "Halloween.MerasmusGrenadeThrow");

	float origin[3];
	GetAbsOrigin(npc.index, origin);
	origin[2] += 120.0;

	float yaw = GetRandomFloat(0.0, 360.0);
	for(int i; i < MERASMUS_VOLLEY_COUNT; i++)
	{
		//Aimed to first land on ground someone can stand on, then bounces freely
		float spot[3], point[3], ground[3];
		bool found;
		for(int attempt; attempt < 8 && !found; attempt++)
		{
			float angle = DegToRad(yaw + (360.0 / MERASMUS_VOLLEY_COUNT) * i + GetRandomFloat(-25.0, 25.0));
			float reach = GetRandomFloat(180.0, 540.0);
			spot = origin;
			spot[0] += Cosine(angle) * reach;
			spot[1] += Sine(angle) * reach;

			CNavArea area = TheNavMesh.GetNearestNavArea(spot, true, 1000.0, false, false);
			if(area == NULL_AREA)
				continue;

			area.GetClosestPointOnArea(spot, point);
			found = Monoculus_FindGround(point, ground) && ground[2] >= point[2] - 100.0 && Merasmus_BombCanRoll(origin, ground);
		}

		if(!found)
			continue;

		//Damage this high makes the pipe skip its own explosion
		int bomb = npc.FireGrenade(origin, 300.0, 9999999.0, MERASMUS_BOMB_MODEL);
		if(bomb == -1)
			continue;

		float velocity[3];
		velocity[0] = (ground[0] - origin[0]) / MERASMUS_BOMB_FLIGHT;
		velocity[1] = (ground[1] - origin[1]) / MERASMUS_BOMB_FLIGHT;
		velocity[2] = (ground[2] - origin[2] + 400.0 * MERASMUS_BOMB_FLIGHT * MERASMUS_BOMB_FLIGHT) / MERASMUS_BOMB_FLIGHT;
		TeleportEntity(bomb, origin, NULL_VECTOR, velocity);

		DataPack pack;
		CreateDataTimer(0.1, Merasmus_Timer_Bomb, pack, TIMER_REPEAT|TIMER_FLAG_NO_MAPCHANGE);
		pack.WriteCell(EntIndexToEntRef(npc.index));
		pack.WriteCell(EntIndexToEntRef(bomb));
		pack.WriteFloat(GetGameTime() + MERASMUS_BOMB_FUSE);
		pack.WriteFloatArray(origin, 3);
	}
}

static void Merasmus_Attacks(Merasmus npc, float vecTarget[3], float distance)
{
	float gameTime = GetGameTime(npc.index);

	if(npc.m_flAttackHappens)
	{
		if(npc.m_flAttackHappens < gameTime)
		{
			npc.m_flAttackHappens = 0.0;
			Merasmus_StaffHit(npc, vecTarget);
		}
		return;
	}

	if(npc.m_flNextRangedSpecialAttack < gameTime && distance < (MERASMUS_ZAP_RANGE * MERASMUS_ZAP_RANGE))
	{
		npc.m_flNextRangedSpecialAttack = gameTime + GetRandomFloat(8.0, 12.0);
		npc.AddGesture("ACT_RANGE_ATTACK2");
		Merasmus_Sound(npc.index, "Halloween.MerasmusLaunchSpell");
		CreateTimer(1.0, Merasmus_Timer_Zap, EntIndexToEntRef(npc.index), TIMER_FLAG_NO_MAPCHANGE);
	}
	else if(npc.m_flNextMeleeAttack < gameTime && distance < (GIANT_ENEMY_MELEE_RANGE_FLOAT_SQUARED))
	{
		Merasmus_Sound(npc.index, "Halloween.MerasmusStaffAttack");
		npc.AddGesture("ACT_MP_ATTACK_STAND_MELEE");
		npc.m_flAttackHappens = gameTime + 0.25;
		npc.m_flNextMeleeAttack = gameTime + 1.2;
	}
}

static void Merasmus_StaffHit(Merasmus npc, float vecTarget[3])
{
	npc.FaceTowards(vecTarget, 20000.0);

	Handle swingTrace;
	npc.DoSwingTrace(swingTrace, npc.m_iTarget,_,_,_, 1,_, 64);
	delete swingTrace;

	bool hit;
	for(int i = 1; i <= 64; i++)
	{
		int target = i_EntitiesHitAoeSwing_NpcSwing[i];
		if(target <= 0 || !IsValidEntity(target))
			continue;

		float vecHit[3];
		WorldSpaceCenter(target, vecHit);
		SDKHooks_TakeDamage(target, npc.index, npc.index, MERASMUS_STAFF_DAMAGE * f_MerasmusScaling[npc.index], DMG_CLUB, -1, _, vecHit);
		Custom_Knockback(npc.index, target, 500.0, true);
		hit = true;
	}

	if(hit)
		Merasmus_Sound(npc.index, "Halloween.HeadlessBossAxeHitFlesh");
}

static Action Merasmus_Timer_Zap(Handle timer, int ref)
{
	int entity = EntRefToEntIndex(ref);
	if(!IsValidEntity(entity) || b_NpcHasDied[entity] || b_MerasmusHidden[entity] || f_MerasmusStunnedUntil[entity] > GetGameTime())
		return Plugin_Stop;

	float pos[3];
	WorldSpaceCenter(entity, pos);
	Explode_Logic_Custom(MERASMUS_ZAP_DAMAGE * f_MerasmusScaling[entity], entity, entity, -1, pos, MERASMUS_ZAP_RANGE, 1.0, 1.0, true, 6, .FunctionToCallOnHit = Merasmus_ZapHit);
	Merasmus_Sound(entity, "Halloween.Merasmus_Spell");
	return Plugin_Stop;
}

static void Merasmus_ZapHit(int entity, int victim, float damage, int weapon)
{
	float start[3], end[3];
	WorldSpaceCenter(entity, start);
	start[2] += 40.0;
	WorldSpaceCenter(victim, end);
	ShootLaser(entity, "merasmus_zap", start, end);
	NPC_Ignite(victim, entity, MERASMUS_BURN_TIME, -1, MERASMUS_BURN_DAMAGE * f_MerasmusScaling[entity]);

	if(victim > 0 && victim <= MaxClients)
	{
		float velocity[3];
		GetEntPropVector(victim, Prop_Data, "m_vecVelocity", velocity);
		velocity[2] = 600.0;
		TeleportEntity(victim, NULL_VECTOR, NULL_VECTOR, velocity);
	}
}

//The pipe can remove itself on contact, so its last position is tracked
static Action Merasmus_Timer_Bomb(Handle timer, DataPack pack)
{
	pack.Reset();
	int entity = EntRefToEntIndex(pack.ReadCell());
	int bomb = EntRefToEntIndex(pack.ReadCell());
	float explodeAt = pack.ReadFloat();
	DataPackPos posStart = pack.Position;
	float pos[3];
	pack.ReadFloatArray(pos, 3);

	if(IsValidEntity(bomb))
	{
		GetEntPropVector(bomb, Prop_Data, "m_vecAbsOrigin", pos);
		if(explodeAt > GetGameTime())
		{
			pack.Position = posStart;
			pack.WriteFloatArray(pos, 3);

			//Show the blast area for the last 1.5 seconds, the radius is 20 short for non-RED explosions
			if(explodeAt - GetGameTime() <= 1.5)
				spawnRing_Vectors(pos, (MERASMUS_VOLLEY_RADIUS - 20.0) * 2.0, 0.0, 0.0, 5.0, "materials/sprites/laserbeam.vmt", 100, 255, 100, 200, 1, 0.15, 5.0, 0.0, 1);

			return Plugin_Continue;
		}
		RemoveEntity(bomb);
	}

	if(IsValidEntity(entity) && !b_NpcHasDied[entity])
		Merasmus_Explode(entity, pos, MERASMUS_BOMB_DAMAGE * f_MerasmusScaling[entity], MERASMUS_VOLLEY_RADIUS);

	return Plugin_Stop;
}

void Merasmus_Explode(int entity, float pos[3], float damage, float radius = MERASMUS_BOMB_RADIUS)
{
	ParticleEffectAt(pos, "merasmus_dazed_explosion", 1.0);
	EmitGameSoundToAll("Halloween.Merasmus_Hiding_Explode", SOUND_FROM_WORLD, .origin = pos);
	Explode_Logic_Custom(damage, entity, entity, -1, pos, radius,_,_, true, 64, .FunctionToCallOnHit = Merasmus_ChaosHit);
}

static void Merasmus_ChaosHit(int entity, int victim, float damage, int weapon)
{
	Elemental_AddChaosDamage(victim, entity, RoundToNearest(damage), _, true);
}

static bool Merasmus_ValidPlayer(int client)
{
	return IsClientInGame(client) && IsPlayerAlive(client) && GetClientTeam(client) == view_as<int>(TFTeam_Red) && TeutonType[client] == TEUTON_NONE && dieingstate[client] == 0;
}

//ZR shows a bonemerged wearable instead of the real player model, and replaces it on weapon switch
static int Merasmus_HatParent(int client)
{
	int wearable = EntRefToEntIndex(i_Viewmodel_PlayerModel[client]);
	return IsValidEntity(wearable) ? wearable : client;
}

static void Merasmus_AttachHat(int client)
{
	int hat = CreateEntityByName("prop_dynamic_override");
	if(!IsValidEntity(hat))
		return;

	int parent = Merasmus_HatParent(client);
	DispatchKeyValue(hat, "model", MERASMUS_BOMBHAT_MODEL);
	DispatchKeyValue(hat, "solid", "0");
	DispatchSpawn(hat);
	SetVariantString("!activator");
	AcceptEntityInput(hat, "SetParent", parent);
	SetVariantString("head");
	AcceptEntityInput(hat, "SetParentAttachment", parent);

	i_HatRef[client] = EntIndexToEntRef(hat);
	i_HatParent[client] = EntIndexToEntRef(parent);
	i_HatParentModel[client] = GetEntProp(parent, Prop_Send, "m_nModelIndex");
}

static void Merasmus_GiveHeadBombs(Merasmus npc)
{
	int players[MAXPLAYERS], count;
	for(int client = 1; client <= MaxClients; client++)
	{
		if(Merasmus_ValidPlayer(client) && !IsValidEntity(EntRefToEntIndex(i_HatRef[client])))
			players[count++] = client;
	}

	int amount = 1 + count / 7;
	while(amount > 0 && count > 0)
	{
		int choose = GetRandomInt(0, count - 1);
		int client = players[choose];
		players[choose] = players[--count];
		amount--;

		Merasmus_AttachHat(client);
		if(i_HatRef[client] == INVALID_ENT_REFERENCE)
			continue;

		i_HatBoss[client] = EntIndexToEntRef(npc.index);
		f_HatExplodeTime[client] = GetGameTime() + MERASMUS_HEADBOMB_TIME;
		f_HatNextBeep[client] = 0.0;
		i_HatSecondShown[client] = 0;
		PrintCenterText(client, "You have a bomb on your head! Touch Merasmus!");

		if(b_MerasmusDuo[npc.index])
		{
			char line[PLATFORM_MAX_PATH];
			Merasmus_HeadBombLine(GetRandomInt(0, sizeof(g_MerasmusHeadBombLines) - 1), line, sizeof(line));
			EmitSoundToClient(client, line);
		}
	}
}

static void Merasmus_RemoveHat(int client)
{
	int hat = EntRefToEntIndex(i_HatRef[client]);
	if(IsValidEntity(hat))
		RemoveEntity(hat);

	i_HatRef[client] = INVALID_ENT_REFERENCE;
}

static void Merasmus_HeadBombThink(Merasmus npc)
{
	int ref = EntIndexToEntRef(npc.index);
	for(int client = 1; client <= MaxClients; client++)
	{
		if(i_HatRef[client] == INVALID_ENT_REFERENCE || i_HatBoss[client] != ref)
			continue;

		if(!Merasmus_ValidPlayer(client))
		{
			Merasmus_RemoveHat(client);
			continue;
		}

		int parent = Merasmus_HatParent(client);
		if(!IsValidEntity(EntRefToEntIndex(i_HatRef[client])) || EntIndexToEntRef(parent) != i_HatParent[client] || GetEntProp(parent, Prop_Send, "m_nModelIndex") != i_HatParentModel[client])
		{
			Merasmus_RemoveHat(client);
			Merasmus_AttachHat(client);
		}

		//Beeps speed up at 5 and 3 seconds left
		float timeLeft = f_HatExplodeTime[client] - GetGameTime();
		if(timeLeft > 0.0 && f_HatNextBeep[client] <= GetGameTime())
		{
			f_HatNextBeep[client] = GetGameTime() + (timeLeft > 5.0 ? 1.0 : (timeLeft > 3.0 ? 0.5 : 0.25));
			EmitSoundToAll(MERASMUS_BEEP_SOUND, client, _, _, _, _, timeLeft > 3.0 ? 100 : 130);
		}

		int secondsLeft = RoundToCeil(timeLeft);
		if(secondsLeft > 0 && secondsLeft <= 10 && secondsLeft != i_HatSecondShown[client])
		{
			i_HatSecondShown[client] = secondsLeft;
			PrintCenterText(client, "Bomb: %is", secondsLeft);
		}

		float pos[3];
		WorldSpaceCenter(client, pos);
		float self[3];
		WorldSpaceCenter(npc.index, self);

		if(!b_MerasmusHidden[npc.index] && GetVectorDistance(pos, self, true) < (MERASMUS_HEADBOMB_STUNRANGE * MERASMUS_HEADBOMB_STUNRANGE))
		{
			Merasmus_RemoveHat(client);
			ParticleEffectAt(self, "merasmus_dazed_explosion", 1.0);
			Merasmus_Sound(npc.index, "Halloween.MerasmusHitByBomb");
			Merasmus_Stun(npc);
		}
		else if(f_HatExplodeTime[client] < GetGameTime())
		{
			Merasmus_RemoveHat(client);
			Merasmus_Explode(npc.index, pos, MERASMUS_HEADBOMB_DAMAGE * f_MerasmusScaling[npc.index]);
		}
	}
}

static void Merasmus_Stun(Merasmus npc)
{
	f_MerasmusStunnedUntil[npc.index] = GetGameTime() + MERASMUS_STUN_TIME;
	npc.m_flAttackHappens = 0.0;
	Merasmus_Sound(npc.index, "Halloween.Merasmus_Stun");
	npc.AddGesture("ACT_MP_STUN_MIDDLE");
	FreezeNpcInTime(npc.index, MERASMUS_STUN_TIME);
}

static void Merasmus_Teleport(int entity, float maxDistance, float minDistance)
{
	float pos[3];
	GetAbsOrigin(entity, pos);
	ParticleEffectAt(pos, "merasmus_tp", 1.0);

	if(TeleportDiversioToRandLocation(entity, true, maxDistance, minDistance, true) == 1)
	{
		GetAbsOrigin(entity, pos);
		ParticleEffectAt(pos, "merasmus_tp", 1.0);
	}
}

static void Merasmus_SetHidden(Merasmus npc, bool hidden)
{
	b_MerasmusHidden[npc.index] = hidden;
	b_NpcIsInvulnerable[npc.index] = hidden;
	b_ThisEntityIgnoredByOtherNpcsAggro[npc.index] = hidden;
	b_DoNotUnStuck[npc.index] = hidden;
	b_CantCollidie[npc.index] = hidden;
	b_CantCollidieAlly[npc.index] = hidden;
	SetEntityRenderMode(npc.index, hidden ? RENDER_NONE : RENDER_NORMAL);

	if(hidden)
	{
		i_MerasmusCollisionGroup[npc.index] = GetEntProp(npc.index, Prop_Send, "m_CollisionGroup");
		SetEntityCollisionGroup(npc.index, 24);
	}
	else
	{
		SetEntityCollisionGroup(npc.index, i_MerasmusCollisionGroup[npc.index]);
	}

	if(IsValidEntity(npc.m_iTeamGlow))
		AcceptEntityInput(npc.m_iTeamGlow, hidden ? "Disable" : "Enable");
}

static void Merasmus_Hide(Merasmus npc)
{
	b_MerasmusHasHidden[npc.index] = true;
	f_MerasmusNextHeal[npc.index] = GetGameTime() + 1.0;
	npc.m_flAttackHappens = 0.0;
	npc.StopPathing();
	Merasmus_Sound(npc.index, "Halloween.MerasmusInitiateHiding");

	float pos[3], ang[3];
	GetAbsOrigin(npc.index, pos);
	GetEntPropVector(npc.index, Prop_Data, "m_angRotation", ang);
	ParticleEffectAt(pos, "merasmus_tp", 1.0);
	Merasmus_SetHidden(npc, true);

	int found = GetRandomInt(0, MERASMUS_PROP_COUNT - 1);
	int traps = MERASMUS_TRAP_COUNT;
	int book = Merasmus_Book(npc.index);
	if(book != -1)
	{
		//Together, every wrong prop bites
		traps = MERASMUS_PROP_COUNT - 1;
		Bombinomicon_SetHidden(book, true);
	}
	int health = ReturnEntityMaxHealth(npc.index) / 50;

	for(int i; i < MERASMUS_PROP_COUNT; i++)
	{
		int prop = NPC_CreateByName("npc_merasmus_prop", -1, pos, ang, GetTeam(npc.index));
		if(prop == -1)
			continue;

		SetEntProp(prop, Prop_Data, "m_iHealth", health);
		SetEntProp(prop, Prop_Data, "m_iMaxHealth", health);
		i_PropBoss[prop] = EntIndexToEntRef(npc.index);

		if(i == found)
		{
			i_PropOutcome[prop] = MerasmusProp_Found;
		}
		else if(traps > 0)
		{
			i_PropOutcome[prop] = MerasmusProp_Trap;
			traps--;
		}

		TeleportDiversioToRandLocation(prop, true, 1200.0, 200.0, true);
	}
}

static void Merasmus_Reveal(Merasmus npc, float pos[3])
{
	Merasmus_SetHidden(npc, false);
	TeleportEntity(npc.index, pos, NULL_VECTOR, NULL_VECTOR);
	ParticleEffectAt(pos, "merasmus_spawn", 2.0);
	Merasmus_Sound(npc.index, "Halloween.MerasmusDiscovered");
	npc.AddGesture("ACT_SHIELD_UP");
	npc.StartPathing();
	Merasmus_RemoveProps(npc.index);

	int book = Merasmus_Book(npc.index);
	if(book != -1)
		Bombinomicon_SetHidden(book, false);

	//Never past his normal max, never shortens another raid's longer timer
	float maxTime = GetGameTime() + f_MerasmusRaidTime[npc.index];
	if(RaidModeTime < maxTime)
	{
		RaidModeTime += MERASMUS_FOUND_TIME;
		if(RaidModeTime > maxTime)
			RaidModeTime = maxTime;
	}
}

static void Merasmus_HiddenThink(Merasmus npc)
{
	if(f_MerasmusNextHeal[npc.index] < GetGameTime())
	{
		f_MerasmusNextHeal[npc.index] = GetGameTime() + 1.0;
		HealEntityGlobal(npc.index, npc.index, ReturnEntityMaxHealth(npc.index) * MERASMUS_HIDDEN_HEAL, 1.0, 0.0, HEAL_ABSOLUTE);
	}

	int ref = EntIndexToEntRef(npc.index);
	for(int i; i < i_MaxcountNpcTotal; i++)
	{
		int entity = EntRefToEntIndexFast(i_ObjectsNpcsTotal[i]);
		if(IsValidEntity(entity) && !b_NpcHasDied[entity] && i_PropBoss[entity] == ref)
			return;
	}

	//No props left to search, come back
	float pos[3];
	GetAbsOrigin(npc.index, pos);
	Merasmus_Reveal(npc, pos);
}

//For Ultrarasmus, who shares his bombs and props
void Merasmus_PrecacheAssets()
{
	ClotPrecache();
}

bool Merasmus_HasProps(int boss)
{
	int ref = EntIndexToEntRef(boss);
	for(int i; i < i_MaxcountNpcTotal; i++)
	{
		int entity = EntRefToEntIndexFast(i_ObjectsNpcsTotal[i]);
		if(IsValidEntity(entity) && !b_NpcHasDied[entity] && i_PropBoss[entity] == ref)
			return true;
	}
	return false;
}

void Merasmus_CreateProp(int boss, int outcome, int health)
{
	float pos[3], ang[3];
	GetAbsOrigin(boss, pos);
	int prop = NPC_CreateByName("npc_merasmus_prop", -1, pos, ang, GetTeam(boss));
	if(prop == -1)
		return;

	SetEntProp(prop, Prop_Data, "m_iHealth", health);
	SetEntProp(prop, Prop_Data, "m_iMaxHealth", health);
	//Weak to melee, more so under Ultrarasmus as there is a lot else going on
	view_as<CClotBody>(prop).m_flMeleeArmor = Ultrarasmus_Is(boss) ? 4.0 : 2.0;

	//Never left in the pit
	if(TeleportDiversioToRandLocation(prop, true, 2500.0, 200.0, true) != 1)
	{
		SmiteNpcToDeath(prop);
		return;
	}

	i_PropBoss[prop] = EntIndexToEntRef(boss);
	i_PropOutcome[prop] = outcome;
}

void Merasmus_RemoveProps(int boss)
{
	int ref = EntIndexToEntRef(boss);
	for(int i; i < i_MaxcountNpcTotal; i++)
	{
		int entity = EntRefToEntIndexFast(i_ObjectsNpcsTotal[i]);
		if(IsValidEntity(entity) && !b_NpcHasDied[entity] && i_PropBoss[entity] == ref)
		{
			i_PropBoss[entity] = INVALID_ENT_REFERENCE;
			SmiteNpcToDeath(entity);
		}
	}
}

static Action Merasmus_OnTakeDamage(int victim, int &attacker, int &inflictor, float &damage, int &damagetype, int &weapon, float damageForce[3], float damagePosition[3], int damagecustom)
{
	if(attacker <= 0)
		return Plugin_Continue;

	Merasmus npc = view_as<Merasmus>(victim);
	if(b_MerasmusHidden[npc.index])
	{
		damage = 0.0;
		return Plugin_Handled;
	}

	if(f_MerasmusStunnedUntil[npc.index] > GetGameTime())
		damage *= 1.5;

	//Armor values below 1.0 never touch true damage, so this is its own multiplier
	if(damagetype & DMG_TRUEDAMAGE)
		damage *= 1.05;

	int book = Merasmus_Book(victim);
	if(book != -1 && attacker <= MaxClients && !GetRandomInt(0, 19))
		Bombinomicon_MerasmusHurt(book);

	if(npc.m_flHeadshotCooldown < GetGameTime(npc.index))
	{
		npc.m_flHeadshotCooldown = GetGameTime(npc.index) + DEFAULT_HURTDELAY;
		npc.m_blPlayHurtAnimation = true;
	}
	return Plugin_Changed;
}

static void Merasmus_NPCDeath(int entity)
{
	float pos[3];
	GetAbsOrigin(entity, pos);
	ParticleEffectAt(pos, "merasmus_spawn", 2.0);
	Merasmus_Sound(entity, "Halloween.MerasmusBanish");
	EmitGameSoundToAll("Halloween.Merasmus_Death");

	int ref = EntIndexToEntRef(entity);
	for(int client = 1; client <= MaxClients; client++)
	{
		if(i_HatBoss[client] == ref)
			Merasmus_RemoveHat(client);
	}

	Merasmus_RemoveProps(entity);

	//He can't leave before calling for it
	if(i_MerasmusCall[entity])
	{
		i_MerasmusCall[entity] = 0;
		Merasmus_SpawnBook(entity);
	}

	if(b_MerasmusDuo[entity])
		RaidModeTime += MERASMUS_DUO_KILL_TIME;

	int book = Merasmus_Book(entity);
	if(book != -1)
		Bombinomicon_MerasmusDied(book);

	if(EntRefToEntIndex(RaidBossActive) == entity)
		RaidBossActive = INVALID_ENT_REFERENCE;

	//Anyone who died fighting him in setup has no wave end to bring them back
	if(Waves_InSetup())
		ReviveAll_Delayed(_, _, _, _, true);
}

methodmap MerasmusProp < CClotBody
{
	public MerasmusProp(float vecPos[3], float vecAng[3], int ally)
	{
		MerasmusProp npc = view_as<MerasmusProp>(CClotBody(vecPos, vecAng, g_PropModels[GetRandomInt(0, sizeof(g_PropModels) - 1)], "1.0", "1000", ally, false, true,_,_,{30.0, 30.0, 80.0}, .NpcTypeLogic = 1));

		i_NpcWeight[npc.index] = 999;
		i_NpcIsABuilding[npc.index] = true;
		b_ThisNpcIsImmuneToNuke[npc.index] = true;
		npc.m_bDissapearOnDeath = true;
		npc.m_iBleedType = BLEEDTYPE_METAL;
		npc.m_iStepNoiseType = 0;
		npc.m_iNpcStepVariation = 0;
		npc.m_flSpeed = 0.0;

		i_PropBoss[npc.index] = INVALID_ENT_REFERENCE;
		i_PropOutcome[npc.index] = MerasmusProp_Nothing;

		func_NPCDeath[npc.index] = view_as<Function>(MerasmusProp_NPCDeath);
		func_NPCOnTakeDamage[npc.index] = INVALID_FUNCTION;
		func_NPCThink[npc.index] = INVALID_FUNCTION;

		return npc;
	}
}

static void MerasmusProp_NPCDeath(int entity)
{
	float pos[3];
	GetAbsOrigin(entity, pos);
	ParticleEffectAt(pos, "merasmus_tp", 1.0);

	int boss = EntRefToEntIndex(i_PropBoss[entity]);
	i_PropBoss[entity] = INVALID_ENT_REFERENCE;
	if(!IsValidEntity(boss) || b_NpcHasDied[boss])
		return;

	if(Ultrarasmus_Is(boss))
	{
		Ultrarasmus_PropKilled(boss, view_as<int>(i_PropOutcome[entity]), pos);
		return;
	}

	switch(i_PropOutcome[entity])
	{
		case MerasmusProp_Found:
		{
			Merasmus npc = view_as<Merasmus>(boss);
			Merasmus_Reveal(npc, pos);
			Merasmus_Stun(npc);
		}
		case MerasmusProp_Trap:
		{
			pos[2] += 30.0;
			Merasmus_Explode(boss, pos, MERASMUS_HEADBOMB_DAMAGE * f_MerasmusScaling[boss]);
		}
		default:
		{
			EmitGameSoundToAll("Halloween.MerasmusTauntFakeProp", SOUND_FROM_WORLD, .origin = pos);
		}
	}
}

public Action Command_StealMerasmoney(int client, int args)
{
	//A fight on the last wave can cost the team its victory rewards
	bool lastWave = !Rogue_Mode() && !Construction_Mode() && !Dungeon_Mode() && Waves_GetRoundScale() == Waves_GetMaxRound(true) - 1;

	if(!Waves_Started() || lastWave)
	{
		ReplyToCommand(client, "[SM] Merasmus' wallet couldn't be found.");
		PrintToChatAll("Merasmus' wallet couldn't be found.");
		return Plugin_Handled;
	}

	int amount = 500;
	float chance = 5.0;
	float bonus;
	float scaling;
	bool random;
	float minimum;

	char buffer[16];
	if(args > 0)
	{
		GetCmdArg(1, buffer, sizeof(buffer));
		amount = StringToInt(buffer);
	}
	if(args > 1)
	{
		GetCmdArg(2, buffer, sizeof(buffer));
		chance = StringToFloat(buffer);
	}
	if(args > 2)
	{
		GetCmdArg(3, buffer, sizeof(buffer));
		bonus = StringToFloat(buffer);
	}
	if(args > 3)
	{
		GetCmdArg(4, buffer, sizeof(buffer));
		scaling = StringToFloat(buffer);
	}
	if(args > 4)
	{
		GetCmdArg(5, buffer, sizeof(buffer));
		random = (StrEqual(buffer, "true", false) || StrEqual(buffer, "1"));
	}
	if(args > 5)
	{
		GetCmdArg(6, buffer, sizeof(buffer));
		minimum = StringToFloat(buffer);
	}

	if(amount < 0 || scaling < 0.0 || minimum < 0.0 || minimum > 100.0)
	{
		ReplyToCommand(client, "[SM] Usage: sm_steal_merasmoney [max-amount=500] [chance=5] [bonustime=0] [scaling=0] [random=false] [min-percent=0]");
		return Plugin_Handled;
	}

	//Percent compounded every 10 fastmode waves of cash, from wave 10 to 40
	amount = RoundToNearest(float(amount) * Pow(1.0 + scaling / 100.0, (Merasmus_CashToWave() - 10.0) / 10.0));

	if(random)
		amount = GetRandomInt(RoundToNearest(float(amount) * minimum / 100.0), amount);

	CurrentCash += amount;
	PrintToChatAll("You stole %i cash from Merasmus!", amount);

	if(GetRandomFloat(0.0, 100.0) >= chance)
		return Plugin_Handled;

	//Start at a player, then move to a random spot
	int players[MAXPLAYERS], count;
	for(int target = 1; target <= MaxClients; target++)
	{
		if(Merasmus_ValidPlayer(target))
			players[count++] = target;
	}

	if(!count)
		return Plugin_Handled;

	float pos[3], ang[3];
	GetClientAbsOrigin(players[GetRandomInt(0, count - 1)], pos);

	char data[32];
	FormatEx(data, sizeof(data), "bonus%.0f", bonus);

	int entity = NPC_CreateByName("npc_merasmus", -1, pos, ang, view_as<int>(TFTeam_Blue), data);
	if(entity != -1)
	{
		NpcAddedToZombiesLeftCurrently(entity, true);
		Merasmus_Teleport(entity, 2000.0, 500.0);
		PrintToChatAll("Merasmus noticed his wallet is missing!");
	}

	return Plugin_Handled;
}
