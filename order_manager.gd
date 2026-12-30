extends Node

const GAMES_DB = [
	{"name": "Solitaire: Raytraced", "req_score": 250, "base_budget": 400},
	{"name": "Counter-Block: Global", "req_score": 800, "base_budget": 750},
	{"name": "BlockCraft (Без шейдеров)", "req_score": 650, "base_budget": 600},
	{"name": "The Witcher: Wild Build", "req_score": 1800, "base_budget": 1400},
	{"name": "Cyberpunk 2078", "req_score": 3200, "base_budget": 2500},
	{"name": "BlockCraft с Ультра-Шейдерами", "req_score": 3800, "base_budget": 3000}
]

const COLORS = ["Черный", "Белый", "Красный"]
const SPECIFIC_PARTS = ["Процессор Ryzan", "Видеокарта GeForse", "Любой"]

func generate_new_order() -> Dictionary:
	# Выбираем 2 случайные игры для клиента
	var shuffled_games = GAMES_DB.duplicate()
	shuffled_games.shuffle()
	var selected_games = [shuffled_games[0], shuffled_games[1]]
	
	# Считаем минимально нужную мощность и бюджет
	var max_req_score = max(selected_games[0]["req_score"], selected_games[1]["req_score"])
	var max_budget = max(selected_games[0]["base_budget"], selected_games[1]["base_budget"]) + randi_range(100, 300)
	
	# Случайные дополнительные пожелания
	var wanted_color = COLORS.pick_random() if randf() > 0.4 else "Любой"
	var wanted_part = SPECIFIC_PARTS.pick_random() if randf() > 0.6 else "Любой"
	
	return {
		"budget": max_budget,
		"games": [selected_games[0]["name"], selected_games[1]["name"]],
		"min_score": max_req_score,
		"color_req": wanted_color,
		"part_req": wanted_part
	}
