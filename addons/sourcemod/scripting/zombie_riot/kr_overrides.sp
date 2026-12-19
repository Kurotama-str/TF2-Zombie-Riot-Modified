#pragma semicolon 1
#pragma newdecls required

static int KR_SupplyPersonal = 3;
static int KR_SupplyGlobal = 9;
static float KR_RipperSize = 1.0;
static StringMap KR_RipperNpcSize;
static float KR_UnitSize = 1.0;
static StringMap KR_UnitNpcSize;
static float KR_BigScale = 3.0;
static float KR_BigHealth = 2.5;
static float KR_BigDamage = 1.5;
static int KR_BigMinPap = 6;

void KROverrides_Load()
{
	static bool registered;
	if(!registered)
	{
		registered = true;
		RegAdminCmd("zr_reloadoverrides", KROverrides_ReloadCmd, ADMFLAG_ROOT, "Reload zr_overrides.cfg");
		RegAdminCmd("zr_setoverride", KROverrides_SetCmd, ADMFLAG_ROOT, "zr_setoverride <supply_personal|supply_global|ripper_size> <value> | ripper_npc|unit_npc <npc> <value>");
	}

	KR_SupplyPersonal = 3;
	KR_SupplyGlobal = 9;
	KR_RipperSize = 1.0;
	KR_UnitSize = 1.0;
	KR_BigScale = 3.0;
	KR_BigHealth = 2.5;
	KR_BigDamage = 1.5;
	KR_BigMinPap = 6;

	delete KR_RipperNpcSize;
	KR_RipperNpcSize = new StringMap();
	delete KR_UnitNpcSize;
	KR_UnitNpcSize = new StringMap();

	char buffer[PLATFORM_MAX_PATH];
	BuildPath(Path_SM, buffer, sizeof(buffer), CONFIG_CFG, "zr_overrides");
	if(!FileExists(buffer))
		return;

	KeyValues kv = new KeyValues("Overrides");
	if(!kv.ImportFromFile(buffer))
	{
		delete kv;
		return;
	}

	if(kv.JumpToKey("barracks"))
	{
		KR_SupplyPersonal = kv.GetNum("supply_personal", KR_SupplyPersonal);
		KR_SupplyGlobal = kv.GetNum("supply_global", KR_SupplyGlobal);
		KR_UnitSize = kv.GetFloat("unit_size", KR_UnitSize);

		if(kv.JumpToKey("unit_npcs") && kv.GotoFirstSubKey(false))
		{
			char unit[64];
			do
			{
				kv.GetSectionName(unit, sizeof(unit));
				KR_UnitNpcSize.SetValue(unit, kv.GetFloat(NULL_STRING, 1.0));
			}
			while(kv.GotoNextKey(false));
		}
		kv.Rewind();
		kv.JumpToKey("barracks");
		kv.GoBack();
	}

	if(kv.JumpToKey("dimension_ripper"))
	{
		KR_RipperSize = kv.GetFloat("size", KR_RipperSize);

		if(kv.JumpToKey("npcs") && kv.GotoFirstSubKey(false))
		{
			char npc[64];
			do
			{
				kv.GetSectionName(npc, sizeof(npc));
				KR_RipperNpcSize.SetValue(npc, kv.GetFloat(NULL_STRING, 1.0));
			}
			while(kv.GotoNextKey(false));
		}
	}

	kv.Rewind();
	if(kv.JumpToKey("dweller_big"))
	{
		KR_BigScale = kv.GetFloat("scale", KR_BigScale);
		KR_BigHealth = kv.GetFloat("health", KR_BigHealth);
		KR_BigDamage = kv.GetFloat("damage", KR_BigDamage);
		KR_BigMinPap = kv.GetNum("min_pap", KR_BigMinPap);
	}

	delete kv;
}

int KROverrides_SupplyPersonal()
{
	return KR_SupplyPersonal;
}

int KROverrides_SupplyGlobal()
{
	return KR_SupplyGlobal;
}

void KROverrides_Ripper(const char[] npc, float &size)
{
	size *= KR_RipperSize;

	float multi;
	if(KR_RipperNpcSize && KR_RipperNpcSize.GetValue(npc, multi))
		size *= multi;
}

void KROverrides_BarracksUnit(int entity)
{
	float multi = KR_UnitSize;

	char npc[64];
	NPC_GetPluginById(i_NpcInternalId[entity], npc, sizeof(npc));

	float npcMulti;
	if(KR_UnitNpcSize && KR_UnitNpcSize.GetValue(npc, npcMulti))
		multi *= npcMulti;

	if(multi != 1.0)
		SetEntPropFloat(entity, Prop_Send, "m_flModelScale", GetEntPropFloat(entity, Prop_Send, "m_flModelScale") * multi);
}

bool KROverrides_DwellerBig(int client, int weapon)
{
	bool crouch = (GetClientButtons(client) & IN_DUCK) != 0;
	int pap = Store_HasIndexItem(client, StoreWeapon[weapon]) - 1;
	return crouch && pap >= KR_BigMinPap;
}

void KROverrides_DwellerBigApply(int entity, int client)
{
	int maxhealth = RoundToNearest(float(SDKCall_GetMaxHealth(client)) * KR_BigHealth);
	SetEntProp(entity, Prop_Data, "m_iHealth", maxhealth);
	SetEntProp(entity, Prop_Data, "m_iMaxHealth", maxhealth);
	SetEntPropFloat(entity, Prop_Send, "m_flModelScale", GetEntPropFloat(entity, Prop_Send, "m_flModelScale") * KR_BigScale);
	fl_Extra_Damage[entity] *= KR_BigDamage;
}

static Action KROverrides_ReloadCmd(int client, int args)
{
	KROverrides_Load();
	ReplyToCommand(client, "[KR] overrides reloaded");
	return Plugin_Handled;
}

static Action KROverrides_SetCmd(int client, int args)
{
	char key[64], value[64];
	GetCmdArg(1, key, sizeof(key));

	if((StrEqual(key, "ripper_npc") || StrEqual(key, "unit_npc")) && args == 3)
	{
		StringMap map = StrEqual(key, "ripper_npc") ? KR_RipperNpcSize : KR_UnitNpcSize;
		GetCmdArg(2, key, sizeof(key));
		GetCmdArg(3, value, sizeof(value));
		map.SetValue(key, StringToFloat(value));
	}
	else if(args == 2)
	{
		GetCmdArg(2, value, sizeof(value));
		if(StrEqual(key, "supply_personal"))
			KR_SupplyPersonal = StringToInt(value);
		else if(StrEqual(key, "supply_global"))
			KR_SupplyGlobal = StringToInt(value);
		else if(StrEqual(key, "ripper_size"))
			KR_RipperSize = StringToFloat(value);
		else if(StrEqual(key, "unit_size"))
			KR_UnitSize = StringToFloat(value);
		else if(StrEqual(key, "dweller_big_scale"))
			KR_BigScale = StringToFloat(value);
		else if(StrEqual(key, "dweller_big_health"))
			KR_BigHealth = StringToFloat(value);
		else if(StrEqual(key, "dweller_big_damage"))
			KR_BigDamage = StringToFloat(value);
		else if(StrEqual(key, "dweller_big_min_pap"))
			KR_BigMinPap = StringToInt(value);
		else
		{
			ReplyToCommand(client, "[KR] unknown override '%s'", key);
			return Plugin_Handled;
		}
	}
	else
	{
		ReplyToCommand(client, "[KR] usage: zr_setoverride <supply_personal|supply_global|ripper_size|unit_size|dweller_big_scale|dweller_big_health|dweller_big_damage|dweller_big_min_pap> <value> | ripper_npc|unit_npc <npc> <value>");
		return Plugin_Handled;
	}

	ReplyToCommand(client, "[KR] override set");
	return Plugin_Handled;
}
