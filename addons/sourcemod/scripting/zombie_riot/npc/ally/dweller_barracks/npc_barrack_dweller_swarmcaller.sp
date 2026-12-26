#pragma semicolon 1
#pragma newdecls required

static const char g_DeathSounds[][] =
{
	"vo/npc/male01/no01.wav",
	"vo/npc/male01/no02.wav"
};

void Barracks_Dweller_Swarmcaller_Precache()
{
	PrecacheSoundArray(g_DeathSounds);

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Barracks Sea Chanter");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_barrack_dweller_swarmcaller");
	strcopy(data.Icon, sizeof(data.Icon), "");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Ally;
	data.Func = ClotSummon;
	NPC_Add(data);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3])
{
	return BarrackDwellerSwarmcaller(client, vecPos, vecAng);
}

methodmap BarrackDwellerSwarmcaller < BarrackBody
{
	public void PlayDeathSound()
	{
		EmitSoundToAll(g_DeathSounds[GetRandomInt(0, sizeof(g_DeathSounds) - 1)], this.index, SNDCHAN_VOICE, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
	}
	
	public BarrackDwellerSwarmcaller(int client, float vecPos[3], float vecAng[3])
	{
		BarrackDwellerSwarmcaller npc = view_as<BarrackDwellerSwarmcaller>(BarrackBody(client, vecPos, vecAng, "800", COMBINE_CUSTOM_MODEL, STEPTYPE_DWELLER, "0.575", 27.5, "models/pickups/pickup_powerup_precision.mdl"));
		
		SetVariantInt(4);
		AcceptEntityInput(npc.index, "SetBodyGroup");
		
		i_NpcWeight[npc.index] = 1;
		KillFeed_SetKillIcon(npc.index, "saw_kill");
		
		npc.m_iBleedType = BLEEDTYPE_DWELLER;
		
		func_NPCOnTakeDamage[npc.index] = BarrackBody_OnTakeDamage;
		func_NPCDeath[npc.index] = BarrackDwellerSwarmcaller_NPCDeath;
		func_NPCThink[npc.index] = BarrackDwellerSwarmcaller_ClotThink;
		
		npc.m_flSpeed = 250.0;
		npc.m_flNextMeleeAttack = 0.0;
		
		SetEntityRenderColor(npc.index, 155, 155, 255, 255);
		
		npc.m_iWearable1 = npc.EquipItem("weapon_bone", "models/weapons/c_models/c_rift_fire_mace/c_rift_fire_mace.mdl");
		SetVariantString("0.575");
		AcceptEntityInput(npc.m_iWearable1, "SetModelScale");
		
		npc.m_iWearable2 = npc.EquipItem("partyhat", "models/player/items/pyro/bio_fireman.mdl");
		SetVariantString("0.625");
		AcceptEntityInput(npc.m_iWearable2, "SetModelScale");
		
		return npc;
	}
}

public void BarrackDwellerSwarmcaller_ClotThink(int iNPC)
{
	BarrackDwellerSwarmcaller npc = view_as<BarrackDwellerSwarmcaller>(iNPC);
	float GameTime = GetGameTime(iNPC);
	if(BarrackBody_ThinkStart(npc.index, GameTime))
	{
		if(SeaFounder_TouchingAbyss(npc.index) && BarracksFloor_UnitAllowed(npc.index, Dweller_Claws))
			ApplyStatusEffect(npc.index, npc.index, "Sea Strength", 1.0);
		
		int client = BarrackBody_ThinkTarget(npc.index, true, GameTime);

		if(npc.m_iTarget > 0 && npc.m_flNextMeleeAttack < GameTime)
		{
			float vecMe[3]; WorldSpaceCenter(npc.index, vecMe);
			float vecTarget[3]; WorldSpaceCenter(npc.m_iTarget, vecTarget);

			if(GetVectorDistance(vecTarget, vecMe, true) < 102400.0)
			{
				npc.m_flNextMeleeAttack = GameTime + (0.5 * npc.BonusFireRate);

				spawnRing_Vectors(vecMe, 100.0, 0.0, 0.0, 0.0, "materials/sprites/laserbeam.vmt", 255, 50, 50, 200, 1, 0.4, 6.0, 0.1, 1, 640.0);

				Explode_Logic_Custom(Barracks_UnitExtraDamageCalc(npc.index, client, 2000.0, 1), client, npc.index, -1, vecMe, 320.0, 0.9, _, true, _, false, _, BarrackDwellerSwarmcaller_ExplodePost);
			}
		}

		BarrackBody_ThinkMove(npc.index, 250.0, "ACT_SEABORN_WALK_TOOL_3", "ACT_SEABORN_WALK_TOOL_3", 90000.0);
	}
}

public void BarrackDwellerSwarmcaller_ExplodePost(int attacker, int victim, float damage, int weapon)
{
	Elemental_AddNervousDamage(victim, attacker, RoundToCeil(damage * (HasSpecificBuff(victim, "Marked") ? 2.5 : 2.0)));
}

void BarrackDwellerSwarmcaller_NPCDeath(int entity)
{
	BarrackDwellerSwarmcaller npc = view_as<BarrackDwellerSwarmcaller>(entity);
	if(!npc.m_bGib)
		npc.PlayDeathSound();
	
	BarrackBody_NPCDeath(npc.index);
}
