extends Control

const MAX_HAND_SIZE := 5
const START_HEALTH := 40
const START_HAPPINESS := 10
const START_MONEY := 5000
const MAX_YEAR := 10

var year := 1
var health := START_HEALTH
var happiness := START_HAPPINESS
var money := START_MONEY
var target_kpi := 18
var career_level := 1
var game_over := false

var deck: Array[Dictionary] = []
var discard: Array[Dictionary] = []
var hand: Array[Dictionary] = []
var played: Array[Dictionary] = []
var pending_events: Array[Dictionary] = []
var pending_card_rewards: Array[Dictionary] = []
var active_statuses: Array[Dictionary] = []
var performance_history: Array[float] = []
var waiting_for_event := false
var choice_mode := ""

var status_label: Label
var target_label: Label
var life_status_label: Label
var preview_label: RichTextLabel
var played_label: Label
var result_label: RichTextLabel
var deck_count_label: Label
var deck_list_button: Button
var deck_list_label: RichTextLabel
var event_title_label: Label
var event_buttons: Array[Button] = []
var hand_box: HBoxContainer
var played_box: HBoxContainer
var settle_button: Button
var restart_button: Button
var show_deck_list := false


func _ready() -> void:
	_build_ui()
	start_new_run()


func _build_ui() -> void:
	var root := VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 12)
	root.offset_left = 24
	root.offset_top = 18
	root.offset_right = -24
	root.offset_bottom = -18
	add_child(root)

	var title := Label.new()
	title.text = "职场 Roguelike MVP"
	title.add_theme_font_size_override("font_size", 30)
	root.add_child(title)

	status_label = Label.new()
	status_label.add_theme_font_size_override("font_size", 20)
	root.add_child(status_label)

	target_label = Label.new()
	target_label.add_theme_font_size_override("font_size", 20)
	root.add_child(target_label)

	life_status_label = Label.new()
	life_status_label.add_theme_font_size_override("font_size", 18)
	life_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(life_status_label)

	preview_label = RichTextLabel.new()
	preview_label.bbcode_enabled = true
	preview_label.fit_content = true
	preview_label.custom_minimum_size = Vector2(0, 88)
	root.add_child(preview_label)

	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 16)
	root.add_child(body)

	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio = 1.6
	left.add_theme_constant_override("separation", 8)
	body.add_child(left)

	var hand_title := Label.new()
	hand_title.text = "手牌：点击卡牌打出"
	hand_title.add_theme_font_size_override("font_size", 18)
	left.add_child(hand_title)

	var hand_scroll := ScrollContainer.new()
	hand_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hand_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	hand_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left.add_child(hand_scroll)

	hand_box = HBoxContainer.new()
	hand_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hand_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hand_box.add_theme_constant_override("separation", 8)
	hand_scroll.add_child(hand_box)

	played_label = Label.new()
	played_label.add_theme_font_size_override("font_size", 18)
	left.add_child(played_label)

	var played_scroll := ScrollContainer.new()
	played_scroll.custom_minimum_size = Vector2(0, 150)
	played_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	played_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left.add_child(played_scroll)

	played_box = HBoxContainer.new()
	played_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	played_box.add_theme_constant_override("separation", 8)
	played_scroll.add_child(played_box)

	var right_scroll := ScrollContainer.new()
	right_scroll.custom_minimum_size = Vector2(420, 0)
	right_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_scroll.size_flags_stretch_ratio = 1.0
	right_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	body.add_child(right_scroll)

	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 10)
	right_scroll.add_child(right)

	settle_button = Button.new()
	settle_button.text = "结算本年"
	settle_button.custom_minimum_size = Vector2(0, 48)
	settle_button.pressed.connect(settle_year)
	right.add_child(settle_button)

	restart_button = Button.new()
	restart_button.text = "重新开始"
	restart_button.custom_minimum_size = Vector2(0, 48)
	restart_button.pressed.connect(start_new_run)
	right.add_child(restart_button)

	deck_count_label = Label.new()
	deck_count_label.add_theme_font_size_override("font_size", 16)
	deck_count_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right.add_child(deck_count_label)

	deck_list_button = Button.new()
	deck_list_button.text = "查看牌组"
	deck_list_button.custom_minimum_size = Vector2(0, 40)
	deck_list_button.pressed.connect(toggle_deck_list)
	right.add_child(deck_list_button)

	deck_list_label = RichTextLabel.new()
	deck_list_label.bbcode_enabled = true
	deck_list_label.fit_content = true
	deck_list_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	deck_list_label.visible = false
	right.add_child(deck_list_label)

	result_label = RichTextLabel.new()
	result_label.bbcode_enabled = true
	result_label.fit_content = false
	result_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	result_label.custom_minimum_size = Vector2(0, 130)
	result_label.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	result_label.text = ""
	right.add_child(result_label)

	event_title_label = Label.new()
	event_title_label.text = "年末事件"
	event_title_label.add_theme_font_size_override("font_size", 18)
	right.add_child(event_title_label)

	for i in range(3):
		var event_button: Button = Button.new()
		event_button.custom_minimum_size = Vector2(0, 72)
		event_button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		event_button.visible = false
		event_button.pressed.connect(select_choice.bind(i))
		event_buttons.append(event_button)
		right.add_child(event_button)


func start_new_run() -> void:
	year = 1
	health = START_HEALTH
	happiness = START_HAPPINESS
	money = START_MONEY
	target_kpi = 18
	career_level = 1
	game_over = false
	waiting_for_event = false
	choice_mode = ""
	pending_events.clear()
	pending_card_rewards.clear()
	active_statuses.clear()
	performance_history.clear()
	discard.clear()
	hand.clear()
	played.clear()
	deck = _make_starting_deck()
	deck.shuffle()
	_draw_to_hand_size()
	result_label.text = "[b]目标：[/b]活过10年。\n每两年一次晋升答辩，满足条件才能升职。"
	_refresh_ui()


func _make_starting_deck() -> Array[Dictionary]:
	return [
		_card("写需求", "工作", 5, -2, 0, 100),
		_card("写需求", "工作", 5, -2, 0, 100),
		_card("改Bug", "工作", 6, -3, 0, 100),
		_card("通宵上线", "工作", 11, -7, -2, 200),
		_card("救火项目", "工作", 9, -5, -1, 500),
		_card("开周会", "沟通", 3, -1, -1, 0),
		_card("写PPT", "沟通", 4, -2, 0, 0),
		_card("向上汇报", "沟通", 15, -1, -1, 0),
		_card("需求评审", "沟通", 4, -2, -1, 0),
		_card("同步进度", "沟通", 3, -1, 0, 0),
		_card("帮同事填坑", "人情", 2, -2, 1, 0),
		_card("背锅复盘", "人情", 3, -3, -1, 0),
		_card("请同事奶茶", "人情", 1, 0, 2, -80),
		_card("接私活", "人生", 0, -4, -1, 3000),
		_card("学习新技能", "人生", 2, -2, 2, -500),
		_card("带薪摸鱼", "摸鱼", 0, 1, 3, 0),
		_card("午休补觉", "摸鱼", 0, 3, 1, 0),
		_card("请病假", "摸鱼", 0, 5, -1, -300),
		_card("准点下班", "摸鱼", 0, 2, 2, 0),
		_card("刷招聘软件", "摸鱼", 0, 0, 2, 0),
	]


func _card(card_name: String, card_type: String, kpi: int, health_delta: int, happy_delta: int, money_delta: int) -> Dictionary:
	return {
		"name": card_name,
		"type": card_type,
		"kpi": kpi,
		"health": health_delta,
		"happiness": happy_delta,
		"money": money_delta,
	}


func _draw_to_hand_size() -> void:
	while hand.size() < MAX_HAND_SIZE:
		if deck.is_empty():
			if discard.is_empty():
				return
			deck = discard.duplicate()
			discard.clear()
			deck.shuffle()
		hand.append(deck.pop_back())


func play_card(hand_index: int) -> void:
	if game_over or waiting_for_event:
		return
	if hand_index < 0 or hand_index >= hand.size():
		return
	var card: Dictionary = hand.pop_at(hand_index)
	played.append(card)
	_refresh_ui()


func return_card(played_index: int) -> void:
	if game_over or waiting_for_event:
		return
	if played_index < 0 or played_index >= played.size():
		return
	var card: Dictionary = played.pop_at(played_index)
	hand.append(card)
	_refresh_ui()


func settle_year() -> void:
	if game_over or waiting_for_event:
		return
	if played.is_empty():
		result_label.text = "[color=yellow]你还没有出牌。至少打一张牌再结算。[/color]"
		return

	var totals: Dictionary = _calculate_played_totals()
	var final_kpi: int = totals["final_kpi"]
	var health_change: int = totals["health"]
	var happiness_change: int = totals["happiness"]
	var money_change: int = totals["money"]
	var multiplier: float = totals["multiplier"]
	var completion_percent: float = float(final_kpi) / float(target_kpi) * 100.0
	var completed: bool = final_kpi >= target_kpi
	var salary_income: int = _get_current_salary() if completed else roundi(_get_current_salary() * 0.5)

	money += salary_income + money_change
	if completed:
		result_label.text = "[b]达标！[/b]\nKPI：%d / %d（%.0f%%）\n工资：+%d\n组合倍率：x%.1f" % [final_kpi, target_kpi, completion_percent, salary_income + money_change, multiplier]
	else:
		happiness_change -= 2
		result_label.text = "[b]未达标。[/b]\nKPI：%d / %d（%.0f%%）\n工资：+%d\n惩罚：幸福 -2\n组合倍率：x%.1f" % [final_kpi, target_kpi, completion_percent, salary_income + money_change, multiplier]

	health += health_change
	happiness += happiness_change
	for card in played:
		discard.append(card)
	played.clear()
	performance_history.append(completion_percent)
	_tick_temporary_statuses()
	result_label.text += _try_promotion_review()

	if _check_game_end():
		_refresh_ui()
		return

	_start_year_end_event()
	_refresh_ui()


func _get_combo_multiplier(type_counts: Dictionary) -> float:
	var highest_count := 0
	for count in type_counts.values():
		highest_count = max(highest_count, int(count))
	if highest_count >= 5:
		return 3.0
	if highest_count == 4:
		return 2.0
	if highest_count == 3:
		return 1.5
	return 1.0


func _calculate_played_totals() -> Dictionary:
	var base_kpi := 0
	var health_change := 0
	var happiness_change := 0
	var money_change := 0
	var type_counts := {}

	for card in played:
		base_kpi += _get_card_kpi(card)
		health_change += card["health"]
		happiness_change += card["happiness"]
		money_change += card["money"]
		var card_type: String = card["type"]
		type_counts[card_type] = type_counts.get(card_type, 0) + 1

	var multiplier: float = _get_combo_multiplier(type_counts)
	var final_kpi: int = roundi(base_kpi * multiplier)
	return {
		"base_kpi": base_kpi,
		"final_kpi": final_kpi,
		"health": health_change,
		"happiness": happiness_change,
		"money": money_change,
		"multiplier": multiplier,
	}


func _get_card_kpi(card: Dictionary) -> int:
	var kpi_value: int = card["kpi"]
	if _has_status("training_boost") and card["type"] == "工作":
		kpi_value += 1
	return kpi_value


func _make_career_levels() -> Array[Dictionary]:
	return [
		{"title": "实习生", "salary": 4000},
		{"title": "初级员工", "salary": 8000},
		{"title": "高级员工", "salary": 12000},
		{"title": "主管", "salary": 18000},
		{"title": "经理", "salary": 25000},
		{"title": "合伙人", "salary": 40000},
	]


func _get_current_career() -> Dictionary:
	var levels: Array[Dictionary] = _make_career_levels()
	var index: int = clamp(career_level, 0, levels.size() - 1)
	return levels[index]


func _get_current_salary() -> int:
	var career: Dictionary = _get_current_career()
	return career["salary"]


func _get_current_title() -> String:
	var career: Dictionary = _get_current_career()
	return career["title"]


func _get_last_two_performance_sum() -> float:
	var total: float = 0.0
	var start_index: int = max(0, performance_history.size() - 2)
	for i in range(start_index, performance_history.size()):
		total += performance_history[i]
	return total


func _get_promotion_window_text() -> String:
	if year % 2 == 0:
		return "今年"
	return "第%d年" % min(year + 1, MAX_YEAR)


func _try_promotion_review() -> String:
	if year % 2 != 0:
		return ""
	if career_level >= _make_career_levels().size() - 1:
		return "\n\n[b]晋升答辩：[/b]你已经到达当前版本最高职位。"

	var performance_sum: float = _get_last_two_performance_sum()
	var has_enough_performance: bool = performance_sum >= 200.0
	var has_enough_health: bool = health >= 10
	var has_enough_happiness: bool = happiness >= 0
	var has_enough_money: bool = money >= 0
	var passed: bool = has_enough_performance and has_enough_health and has_enough_happiness and has_enough_money

	if passed:
		career_level += 1
		target_kpi += 4
		return "\n\n[b]晋升答辩成功！[/b]\n新职位：%s\n年薪：%d\n晋升后年度KPI目标 +4" % [
			_get_current_title(),
			_get_current_salary(),
		]

	return "\n\n[b]晋升答辩失败。[/b]\n近两年绩效：%.0f%% / 200%%\n要求：健康 >= 10，幸福 >= 0，钱 >= 0\n下一次答辩窗口：第%d年" % [
		performance_sum,
		min(year + 2, MAX_YEAR),
	]


func _start_year_end_event() -> void:
	waiting_for_event = true
	choice_mode = "event"
	pending_events = _draw_year_end_events()
	result_label.text += "\n\n[b]年末事件：[/b]选择一个人生安排，然后进入下一年。"


func _draw_year_end_events() -> Array[Dictionary]:
	var event_pool: Array[Dictionary] = _make_event_pool()
	event_pool.shuffle()
	var choices: Array[Dictionary] = []
	for i in range(event_pool.size()):
		var event_data: Dictionary = event_pool[i]
		if _is_event_available(event_data):
			choices.append(event_data)
		if choices.size() >= 3:
			break
	return choices


func _make_event_pool() -> Array[Dictionary]:
	return [
		_event("休年假", "钱 -2000，健康 +8，幸福 +8", -2000, 8, 8, 0, "", 0),
		_event("参加培训", "钱 -1000，健康 -1，幸福 +2，获得培训加成1年", -1000, -1, 2, 0, "training_boost", 1),
		_event("考职业证书", "钱 -1500，健康 -3，幸福 -1，下一年KPI目标 -2", -1500, -3, -1, -2),
		_event("结婚", "钱 -8000，健康 +2，幸福 +10，获得状态：已婚", -8000, 2, 10, 0, "married", -1),
		_event("生孩子", "钱 -10000，健康 -5，幸福 +12，获得状态：有孩子", -10000, -5, 12, 0, "child", -1),
		_event("离婚", "钱 -12000，健康 -3，幸福 -10，移除状态：已婚，下一年KPI目标 -4", -12000, -3, -10, -4, "divorce", 0),
		_event("搬到离公司近的地方", "钱 -3000，健康 +3，幸福 +3", -3000, 3, 3, 0, "", 0),
		_event("父母生病", "钱 -6000，健康 -3，幸福 -6", -6000, -3, -6, 0, "", 0),
		_event("朋友介绍副业", "钱 +4000，健康 -3，幸福 -1", 4000, -3, -1, 0, "", 0),
		_event("被领导画饼", "幸福 -3，下一年KPI目标 +5，钱 +3000", 3000, 0, -3, 5, "", 0),
		_event("公司团建", "钱 -500，健康 -1，幸福 +2", -500, -1, 2, 0, "", 0),
		_event("体检预警", "钱 -800，健康 +5，幸福 -1", -800, 5, -1, 0, "", 0),
	]


func _event(event_name: String, description: String, money_delta: int, health_delta: int, happiness_delta: int, kpi_delta: int, status_id: String = "", status_duration: int = 0) -> Dictionary:
	return {
		"name": event_name,
		"description": description,
		"money": money_delta,
		"health": health_delta,
		"happiness": happiness_delta,
		"kpi": kpi_delta,
		"status": status_id,
		"duration": status_duration,
	}


func _draw_card_rewards() -> Array[Dictionary]:
	var reward_pool: Array[Dictionary] = _make_card_reward_pool()
	reward_pool.shuffle()
	var choices: Array[Dictionary] = []
	var choice_count: int = min(3, reward_pool.size())
	for i in range(choice_count):
		choices.append(reward_pool[i])
	return choices


func _make_card_reward_pool() -> Array[Dictionary]:
	return [
		_card("高效开发", "工作", 8, -3, 0, 300),
		_card("需求终结者", "工作", 10, -4, -1, 500),
		_card("向上管理", "沟通", 6, -1, 0, 0),
		_card("会议控场", "沟通", 7, -2, 1, 0),
		_card("摸鱼秘籍", "摸鱼", 2, 2, 3, 0),
		_card("健身习惯", "人生", 0, 6, 1, -500),
		_card("副业稳定单", "人生", 0, -2, -1, 5000),
		_card("老同学内推", "人情", 4, -1, 2, 800),
	]


func _get_card_description(card: Dictionary) -> String:
	return "[%s] KPI %s，健康 %s，幸福 %s，钱 %s" % [
		card["type"],
		str(_get_card_kpi(card)),
		_fmt_delta(card["health"]),
		_fmt_delta(card["happiness"]),
		_fmt_delta(card["money"]),
	]


func _is_event_available(event_data: Dictionary) -> bool:
	var status_id: String = event_data["status"]
	if status_id == "married":
		return not _has_status("married")
	if status_id == "child":
		return _has_status("married") and not _has_status("child")
	if status_id == "divorce":
		return _has_status("married")
	return true


func _apply_event_status(event_data: Dictionary) -> void:
	var status_id: String = event_data["status"]
	var duration: int = event_data["duration"]
	if status_id == "":
		return
	if status_id == "divorce":
		_remove_status("married")
		return
	_add_or_refresh_status(status_id, duration)


func _add_or_refresh_status(status_id: String, duration: int) -> void:
	for i in range(active_statuses.size()):
		var status_data: Dictionary = active_statuses[i]
		if status_data["id"] == status_id:
			status_data["duration"] = duration
			return
	active_statuses.append({
		"id": status_id,
		"name": _get_status_name(status_id),
		"duration": duration,
	})


func _remove_status(status_id: String) -> void:
	for i in range(active_statuses.size() - 1, -1, -1):
		var status_data: Dictionary = active_statuses[i]
		if status_data["id"] == status_id:
			active_statuses.remove_at(i)


func _has_status(status_id: String) -> bool:
	for i in range(active_statuses.size()):
		var status_data: Dictionary = active_statuses[i]
		if status_data["id"] == status_id:
			return true
	return false


func _get_status_name(status_id: String) -> String:
	if status_id == "married":
		return "已婚"
	if status_id == "child":
		return "有孩子"
	if status_id == "training_boost":
		return "培训加成"
	return status_id


func _get_status_description(status_id: String) -> String:
	if status_id == "married":
		return "每年幸福 +1"
	if status_id == "child":
		return "每年钱 -1000，健康 -1，幸福 +2"
	if status_id == "training_boost":
		return "工作牌 KPI +1"
	return "无描述"


func _apply_year_start_status_effects() -> String:
	var money_change: int = 0
	var health_change: int = 0
	var happiness_change: int = 0

	if _has_status("married"):
		happiness_change += 1
	if _has_status("child"):
		money_change -= 1000
		health_change -= 1
		happiness_change += 2

	money += money_change
	health += health_change
	happiness += happiness_change

	if money_change == 0 and health_change == 0 and happiness_change == 0:
		return ""

	return "\n年度状态影响：钱 %s，健康 %s，幸福 %s" % [
		_fmt_delta(money_change),
		_fmt_delta(health_change),
		_fmt_delta(happiness_change),
	]


func _tick_temporary_statuses() -> void:
	for i in range(active_statuses.size() - 1, -1, -1):
		var status_data: Dictionary = active_statuses[i]
		var duration: int = status_data["duration"]
		if duration > 0:
			duration -= 1
			if duration <= 0:
				active_statuses.remove_at(i)
			else:
				status_data["duration"] = duration


func select_choice(choice_index: int) -> void:
	if choice_mode == "event":
		select_event(choice_index)
	elif choice_mode == "card_reward":
		select_card_reward(choice_index)


func select_event(event_index: int) -> void:
	if game_over or choice_mode != "event":
		return
	if event_index < 0 or event_index >= pending_events.size():
		return

	var event_data: Dictionary = pending_events[event_index]
	money += event_data["money"]
	health += event_data["health"]
	happiness += event_data["happiness"]
	_apply_event_status(event_data)

	year += 1
	target_kpi = max(1, target_kpi + 4 + int(event_data["kpi"]))
	var status_result: String = _apply_year_start_status_effects()
	choice_mode = "card_reward"
	pending_events.clear()
	pending_card_rewards = _draw_card_rewards()

	result_label.text = "[b]你选择了：%s[/b]\n%s%s\n\n[b]年末奖励：[/b]选择一张新卡加入牌组。" % [
		event_data["name"],
		event_data["description"],
		status_result,
	]

	if _check_game_end():
		_refresh_ui()
		return

	_refresh_ui()


func select_card_reward(card_index: int) -> void:
	if game_over or choice_mode != "card_reward":
		return
	if card_index < 0 or card_index >= pending_card_rewards.size():
		return

	var reward_card: Dictionary = pending_card_rewards[card_index]
	discard.append(reward_card.duplicate())
	choice_mode = ""
	waiting_for_event = false
	pending_card_rewards.clear()

	result_label.text = "[b]获得新卡：%s[/b]\n%s\n新卡已加入弃牌堆，之后洗牌时会进入牌库。" % [
		reward_card["name"],
		_get_card_description(reward_card),
	]

	_draw_to_hand_size()
	_refresh_ui()


func _check_game_end() -> bool:
	if health <= 0:
		game_over = true
		result_label.text += "\n\n[color=red][b]游戏结束：健康归零。[/b][/color]"
		return true
	if money <= -20000:
		game_over = true
		result_label.text += "\n\n[color=red][b]游戏结束：负债爆炸。[/b][/color]"
		return true
	if year >= MAX_YEAR:
		game_over = true
		var score := money + happiness * 500 + health * 300
		result_label.text += "\n\n[color=green][b]通关！[/b][/color]\n最终评分：%d" % score
		return true
	return false


func toggle_deck_list() -> void:
	show_deck_list = not show_deck_list
	deck_list_label.visible = show_deck_list
	if show_deck_list:
		deck_list_button.text = "隐藏牌组"
		_update_deck_list_display()
	else:
		deck_list_button.text = "查看牌组"


func _update_deck_list_display() -> void:
	var total_cards: int = deck.size() + hand.size() + played.size() + discard.size()
	var text: String = "[b]牌量统计：[/b] 牌库 %d｜手牌 %d｜出牌区 %d｜弃牌 %d｜总计 %d\n\n" % [
		deck.size(), hand.size(), played.size(), discard.size(), total_cards
	]
	
	text += "[b]当前牌组（%d张）：[/b]\n" % total_cards
	
	# 合并所有牌并按类型分组
	var all_cards: Array[Dictionary] = []
	all_cards.append_array(deck)
	all_cards.append_array(hand)
	all_cards.append_array(played)
	all_cards.append_array(discard)
	
	var cards_by_type: Dictionary = {}
	for card in all_cards:
		var card_type: String = card["type"]
		if not cards_by_type.has(card_type):
			cards_by_type[card_type] = []
		cards_by_type[card_type].append(card)
	
	# 按类型显示
	for card_type in cards_by_type.keys():
		text += "\n[%s]\n" % card_type
		var type_cards: Array = cards_by_type[card_type]
		var card_names: Array[String] = []
		for card in type_cards:
			card_names.append(card["name"])
		text += "  " + "、".join(card_names) + "\n"
	
	deck_list_label.text = text


func _refresh_ui() -> void:
	status_label.text = "第%d年 / %d年    钱：%d    健康：%d    幸福：%d    职位：%s    年薪：%d" % [
		year,
		MAX_YEAR,
		money,
		health,
		happiness,
		_get_current_title(),
		_get_current_salary(),
	]
	target_label.text = "年度KPI目标：%d    晋升答辩：%s    近两年绩效：%.0f%% / 200%%" % [
		target_kpi,
		_get_promotion_window_text(),
		_get_last_two_performance_sum(),
	]
	life_status_label.text = _get_status_text()
	preview_label.text = _get_preview_text()
	played_label.text = "出牌区：%d张，结算后进入弃牌堆；未出的手牌会留到下一年" % played.size()
	settle_button.disabled = game_over or waiting_for_event
	_refresh_event_buttons()
	_render_cards(hand_box, hand, true)
	_render_cards(played_box, played, false)
	if show_deck_list:
		_update_deck_list_display()


func _get_preview_text() -> String:
	if choice_mode == "event":
		return "[b]结算预览：[/b]请先选择一个年末事件。"
	if choice_mode == "card_reward":
		return "[b]结算预览：[/b]请选择一张年末奖励卡。"
	if played.is_empty():
		return "[b]结算预览：[/b]还没有出牌。"

	var totals: Dictionary = _calculate_played_totals()
	var final_kpi: int = totals["final_kpi"]
	var health_change: int = totals["health"]
	var happiness_change: int = totals["happiness"]
	var money_change: int = totals["money"]
	var multiplier: float = totals["multiplier"]
	var completed: bool = final_kpi >= target_kpi
	var salary_income: int = _get_current_salary() if completed else roundi(_get_current_salary() * 0.5)
	var happiness_preview: int = happiness_change if completed else happiness_change - 2
	var result_text: String = "达标" if completed else "未达标"

	return "[b]结算预览：%s[/b]\nKPI：%d / %d    组合倍率：x%.1f\n健康：%s    幸福：%s    钱：%s" % [
		result_text,
		final_kpi,
		target_kpi,
		multiplier,
		_fmt_delta(health_change),
		_fmt_delta(happiness_preview),
		_fmt_delta(salary_income + money_change),
	]


func _get_status_text() -> String:
	if active_statuses.is_empty():
		return "状态：无"

	var parts: Array[String] = []
	for i in range(active_statuses.size()):
		var status_data: Dictionary = active_statuses[i]
		var status_name: String = status_data["name"]
		var status_description: String = _get_status_description(status_data["id"])
		var duration: int = status_data["duration"]
		if duration > 0:
			parts.append("%s（%d年：%s）" % [status_name, duration, status_description])
		else:
			parts.append("%s（%s）" % [status_name, status_description])
	return "状态：%s" % "、".join(parts)


func _refresh_event_buttons() -> void:
	var choosing: bool = choice_mode != ""
	event_title_label.visible = choosing
	if choice_mode == "event":
		event_title_label.text = "年末事件"
	elif choice_mode == "card_reward":
		event_title_label.text = "年末奖励"
	for i in range(event_buttons.size()):
		var event_button: Button = event_buttons[i]
		var has_choice: bool = false
		if choice_mode == "event":
			has_choice = i < pending_events.size()
		elif choice_mode == "card_reward":
			has_choice = i < pending_card_rewards.size()

		event_button.visible = has_choice
		if choice_mode == "event" and has_choice:
			var event_data: Dictionary = pending_events[i]
			event_button.text = "%s\n%s" % [event_data["name"], event_data["description"]]
		elif choice_mode == "card_reward" and has_choice:
			var reward_card: Dictionary = pending_card_rewards[i]
			event_button.text = "%s\n%s" % [reward_card["name"], _get_card_description(reward_card)]
		else:
			event_button.text = ""


func _render_cards(container: HBoxContainer, cards: Array[Dictionary], from_hand: bool) -> void:
	for child in container.get_children():
		child.queue_free()

	for i in range(cards.size()):
		var card: Dictionary = cards[i]
		var button: Button = Button.new()
		button.custom_minimum_size = Vector2(145, 130)
		button.size_flags_vertical = Control.SIZE_EXPAND_FILL
		button.text = "%s\n[%s]\nKPI %s\n健康 %s\n幸福 %s\n钱 %s" % [
			card["name"],
			card["type"],
			str(_get_card_kpi(card)),
			_fmt_delta(card["health"]),
			_fmt_delta(card["happiness"]),
			_fmt_delta(card["money"]),
		]
		button.tooltip_text = "点击%s" % ("打出" if from_hand else "收回")
		if from_hand:
			button.pressed.connect(play_card.bind(i))
		else:
			button.pressed.connect(return_card.bind(i))
		container.add_child(button)


func _fmt_delta(value: int) -> String:
	if value > 0:
		return "+%d" % value
	return str(value)
