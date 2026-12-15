#pragma semicolon 1

#include <sourcemod>
#include <sdktools>
#include <sdkhooks>

#pragma newdecls required

// public/const.h
#define FSOLID_NOT_SOLID 0x0004

public Plugin myinfo =
{
	name = "FixHolidayGifts",
	author = ".Rushaway",
	description = "Stops CS:S holiday gifts from blocking trains, doors and other moving brushes",
	version = "1.0.0",
	url = "https://github.com/srcdslab/sm-plugin-FixHolidayGifts"
};

ConVar g_cvEnable;

public void OnPluginStart()
{
	g_cvEnable = CreateConVar("sm_fixholidaygifts_enable", "1", "Make holiday gifts non-solid so they never block moving brushes (1 = Yes, 0 = No)", _, true, 0.0, true, 1.0);
	AutoExecConfig(true);
}

public void OnEntityCreated(int entity, const char[] classname)
{
	if (strcmp(classname, "holiday_gift", false) == 0)
		SDKHook(entity, SDKHook_SpawnPost, OnGiftSpawnPost);
}

// CHolidayGift is a CItem: solid (SOLID_VPHYSICS) with MOVETYPE_FLYGRAVITY, so every
// MOVETYPE_PUSH entity (func_tracktrain, func_door, func_movelinear...) has to push it.
// When the push fails the mover is blocked, and a train flagged "unblockable by players"
// is still blocked by a gift. With FSOLID_NOT_SOLID the pusher skips it, while
// FSOLID_TRIGGER (added back by CItem::ComeToRest) keeps the pickup working.
void OnGiftSpawnPost(int entity)
{
	if (!g_cvEnable.BoolValue || !IsValidEntity(entity))
		return;

	int iFlags = GetEntProp(entity, Prop_Send, "m_usSolidFlags");
	SetEntProp(entity, Prop_Send, "m_usSolidFlags", iFlags | FSOLID_NOT_SOLID);
}
