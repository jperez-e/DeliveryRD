class_name Progression
## Experiencia, habilidades, historia y logros.

static func need(level: int) -> int: return roundi(100.0 * pow(level, 1.35) / 5.0) * 5

static func add_xp(n: int) -> void:
	State.xp += n
	while State.xp >= need(State.level):
		State.xp -= need(State.level)
		State.level += 1; State.skill_points += 1
		Bus.level_up.emit(State.level)
	Bus.xp_changed.emit()

static func add_rep(n: float) -> void:
	State.reputation = clampf(State.reputation + n, 0.0, 100.0)
	Bus.stats_changed.emit()

static func learn(id: String) -> bool:
	var d: SkillDef = Content.get_def("skills", id)
	var r := int(State.skills.get(id, 0))
	if State.skill_points <= 0 or r >= d.max_rank: return false
	State.skill_points -= 1; State.skills[id] = r + 1
	Bus.stats_changed.emit(); Bus.vehicle_changed.emit()
	return true

static func mission() -> MissionDef:
	var a := Content.missions()
	return a[State.mission] if State.mission < a.size() else null

static func progress() -> float:
	var m := mission()
	if m == null: return 0.0
	return State.metric(m.metric) - (State.mission_base if m.since_start else 0.0)

static func start_mission() -> void:
	var m := mission()
	if m == null: return
	State.mission_base = State.metric(m.metric)
	State.inbox.push_front({"from": m.from, "text": m.message, "day": State.day()})
	if State.inbox.size() > 40: State.inbox.resize(40)
	Bus.mission_started.emit(m); Bus.message.emit(m.from, m.message)

static func check() -> void:
	if State.mode != "historia": return
	for a: AchievementDef in Content.list("achievements"):
		if not a.id in State.achievements and State.metric(a.metric) >= a.target:
			State.achievements.append(a.id); Economy.earn(a.reward); Bus.achievement.emit(a)
	var m := mission()
	if m == null or progress() < m.target: return
	State.mission += 1
	Economy.earn(m.reward_money)
	if m.reward_item != "" and not m.reward_item in State.owned_items: State.owned_items.append(m.reward_item)
	Bus.mission_done.emit(m)
	add_xp(m.reward_xp)
	start_mission()
	check()
