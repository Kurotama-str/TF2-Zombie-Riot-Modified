#pragma semicolon 1
#pragma newdecls required

void BarracksVoid_Infect(int unit, int target, float damage, float chance)
{
	if(b_NpcHasDied[target])
		return;

	if(HasSpecificBuff(target, "Marked"))
		chance += 0.2;

	if(GetRandomFloat(0.0, 1.0) >= chance)
		return;

	BarrackBody npc = view_as<BarrackBody>(unit);
	int client = GetClientOfUserId(npc.OwnerUserId);
	Elemental_AddVoidDamage(target, client ? client : unit, RoundToCeil(damage), true, false, true);
}

float BarracksVoid_RaidShieldChance(int target)
{
	if(!IsValidEntity(target) || !b_thisNpcIsARaid[target])
		return 0.0;

	return HasSpecificBuff(target, "Marked") ? 0.2 : 0.1;
}

bool BarracksVoid_Killed(int target)
{
	return !IsValidEntity(target) || b_NpcHasDied[target] || GetEntProp(target, Prop_Data, "m_iHealth") <= 0;
}

void BarracksVoid_Shield(int entity, int layers)
{
	if(VausMagicaShieldLeft(entity) < layers)
		VausMagicaGiveShield(entity, 1, false, layers);

	if(entity <= MaxClients && VausMagicaShieldLeft(entity) > 0)
		BarracksVoid_PlayerBubble(entity);
}

// VausMagicaGiveShield draws no bubble on players
static int PlayerBubble[MAXPLAYERS];

static void BarracksVoid_PlayerBubble(int client)
{
	if(PlayerBubble[client] && IsValidEntity(PlayerBubble[client]))
		return;

	int bubble = view_as<CClotBody>(client).EquipItem("", "models/effects/resist_shield/resist_shield.mdl", .skin = 1);
	SetEntityRenderMode(bubble, RENDER_TRANSCOLOR);
	SetEntityRenderColor(bubble, 255, 0, 255, 100);
	SDKHook(bubble, SDKHook_SetTransmit, BarracksVoid_BubbleTransmit);

	PlayerBubble[client] = EntIndexToEntRef(bubble);
	CreateTimer(0.2, BarracksVoid_BubbleThink, GetClientUserId(client), TIMER_REPEAT|TIMER_FLAG_NO_MAPCHANGE);
}

static Action BarracksVoid_BubbleThink(Handle timer, int userid)
{
	int client = GetClientOfUserId(userid);
	if(client && IsPlayerAlive(client) && VausMagicaShieldLeft(client) > 0)
		return Plugin_Continue;

	if(client && PlayerBubble[client] && IsValidEntity(PlayerBubble[client]))
		RemoveEntity(PlayerBubble[client]);

	return Plugin_Stop;
}

// Hidden from its own wearer in first person, it would cover their view
static Action BarracksVoid_BubbleTransmit(int entity, int client)
{
	if(!thirdperson[client] && GetEntPropEnt(entity, Prop_Data, "m_hMoveParent") == client)
		return Plugin_Handled;

	return Plugin_Continue;
}
