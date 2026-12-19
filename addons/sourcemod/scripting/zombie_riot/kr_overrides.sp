#pragma semicolon 1
#pragma newdecls required

static int KR_SupplyPersonal = 3;
static int KR_SupplyGlobal = 9;
static float KR_RipperSize = 1.0;
static StringMap KR_RipperNpcSize;

void KROverrides_Load()
{
	static bool registered;
	if(!registered)
	{
		registered = true;
		RegAdminCmd("zr_reloadoverrides", KROverrides_ReloadCmd, ADMFLAG_ROOT, "Reload zr_overrides.cfg");
		RegAdminCmd("zr_setoverride", KROverrides_SetCmd, ADMFLAG_ROOT, "zr_setoverride <supply_personal|supply_global|ripper_size> <value> | ripper_npc <npc> <value>");
	}

	KR_SupplyPersonal = 3;
	KR_SupplyGlobal = 9;
	KR_RipperSize = 1.0;

	delete KR_RipperNpcSize;
	KR_RipperNpcSize = new StringMap();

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

	if(StrEqual(key, "ripper_npc") && args == 3)
	{
		GetCmdArg(2, key, sizeof(key));
		GetCmdArg(3, value, sizeof(value));
		KR_RipperNpcSize.SetValue(key, StringToFloat(value));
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
		else
		{
			ReplyToCommand(client, "[KR] unknown override '%s'", key);
			return Plugin_Handled;
		}
	}
	else
	{
		ReplyToCommand(client, "[KR] usage: zr_setoverride <supply_personal|supply_global|ripper_size> <value> | ripper_npc <npc> <value>");
		return Plugin_Handled;
	}

	ReplyToCommand(client, "[KR] override set");
	return Plugin_Handled;
}
