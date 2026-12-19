#pragma semicolon 1
#pragma newdecls required

static int KR_SupplyPersonal = 3;
static int KR_SupplyGlobal = 9;
static float KR_RipperSize = 1.0;
static StringMap KR_RipperNpcSize;

void KROverrides_Load()
{
	KR_SupplyPersonal = 3;
	KR_SupplyGlobal = 9;
	KR_RipperSize = 1.0;

	delete KR_RipperNpcSize;
	KR_RipperNpcSize = new StringMap();

	char buffer[PLATFORM_MAX_PATH];
	BuildPath(Path_SM, buffer, sizeof(buffer), CONFIG_CFG, "kr_overrides");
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

	if(KR_SupplyPersonal != 3 || KR_SupplyGlobal != 9 || KR_RipperSize != 1.0 || KR_RipperNpcSize.Size > 0)
		LogMessage("[KR] overrides loaded: supply_personal=%d supply_global=%d ripper_size=%.2f ripper_npcs=%d", KR_SupplyPersonal, KR_SupplyGlobal, KR_RipperSize, KR_RipperNpcSize.Size);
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
