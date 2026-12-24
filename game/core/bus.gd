extends Node
## Señales globales. Los sistemas se avisan por aquí sin conocerse.
signal money_changed(amount: int, delta: int)
signal xp_changed
signal level_up(level: int)
signal toast(text: String, icon: String, color: Color)
signal message(from: String, text: String)
signal stats_changed
signal vehicle_changed
signal look_changed
signal sector_unlocked(id: String)
signal mission_started(m: MissionDef)
signal mission_done(m: MissionDef)
signal achievement(a: AchievementDef)
signal offers_changed
signal orders_changed
signal order_picked(o: Order)
signal order_delivered(o: Order, result: Dictionary)
signal order_failed(o: Order, why: String)
signal player_hit(force: float)
signal player_crashed
signal event_started(e: EventDef, text: String)
signal event_ended(e: EventDef)
signal settings_changed
signal company_changed
signal saved(ok: bool)

func say(text: String, icon := "aviso", color := Color("fff3dc")) -> void: toast.emit(text, icon, color)
