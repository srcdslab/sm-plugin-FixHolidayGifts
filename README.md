# FixHolidayGifts

Stops the Counter-Strike: Source holiday gifts (`holiday_gift`) from blocking trains, doors and other
moving brushes, without turning the gifts off.

## The problem

From December 1st to early January, CS:S drops a `holiday_gift` on 20 % of player deaths (unless
`mp_holiday_nogifts 1`). The gift is a `CItem`: solid, `MOVETYPE_FLYGRAVITY`, collision group `WEAPON`.
Every `MOVETYPE_PUSH` entity (`func_tracktrain`, `func_door`, `func_movelinear`...) must push it. When a
gift lies on the ground in the path of a mover, the push fails and the mover is blocked until the gift
expires (30 seconds). The "unblockable by players" flag of `func_tracktrain` does not help, as a gift is
not a player.

Example on `ze_trainescape_final`: when a train leaves, its `trigger_hurt` kills the players standing on
the tracks, one of them drops a gift on the rails, and the train stops for 30 seconds.

## The fix

When a gift spawns, the plugin adds `FSOLID_NOT_SOLID` to its solid flags. A non-solid entity is skipped by
the pusher code, so it never blocks a mover. The gift keeps `FSOLID_TRIGGER`, so players still pick it up
(`christmas_gift_grab` still fires).

## ConVars

| ConVar | Default | Description |
| --- | --- | --- |
| `sm_fixholidaygifts_enable` | `1` | Make holiday gifts non-solid so they never block moving brushes |

The config is written to `cfg/sourcemod/FixHolidayGifts.cfg`.

## Requirements

- Counter-Strike: Source
- SourceMod 1.12 or newer
