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
ConVar g_cvNoGifts;

// Cached "plugin enabled and gifts not disabled by the game", so OnEntityCreated
// costs nothing for every other entity while there is nothing to fix.
bool g_bActive;

public void OnPluginStart()
{
	g_cvEnable = CreateConVar("sm_fixholidaygifts_enable", "1", "Make holiday gifts non-solid so they never block moving brushes (1 = Yes, 0 = No)", _, true, 0.0, true, 1.0);
	g_cvEnable.AddChangeHook(OnConVarChanged);

	g_cvNoGifts = FindConVar("mp_holiday_nogifts");
	if (g_cvNoGifts != null)
		g_cvNoGifts.AddChangeHook(OnConVarChanged);

	AutoExecConfig(true);
	UpdateActive();
}

void OnConVarChanged(ConVar convar, const char[] oldValue, const char[] newValue)
{
	UpdateActive();
}

void UpdateActive()
{
	g_bActive = g_cvEnable.BoolValue && (g_cvNoGifts == null || !g_cvNoGifts.BoolValue);
}

public void OnEntityCreated(int entity, const char[] classname)
{
	if (!g_bActive)
		return;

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
	if (!g_bActive || !IsValidEntity(entity))
		return;

	int iFlags = GetEntProp(entity, Prop_Send, "m_usSolidFlags");
	SetEntProp(entity, Prop_Send, "m_usSolidFlags", iFlags | FSOLID_NOT_SOLID);
}
