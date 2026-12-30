extends Node

var coins: int = 2500
var available_orders: Array = []
var active_orders: Array = []
var finished_pcs: Array = []
var warehouse_parts: Array = []
var store_listings: Array = []
var store_reviews: Array = []
var used_promos: Array = []
var last_photo_taken: bool = false

# Прокачка мастерской
var has_auto_robot: bool = false
var has_turbo_bios: bool = false
var has_bootcamp_license: bool = false

var coins_label: Label
var order_hud_label: Label

const SAVE_PATH = "user://rigbuilder_save.cfg"

const CLIENT_NAMES = [
	"Кобилджнон", "Алексей", "Дмитрий", "Максим", "Елена", "Артём",
	"Кирилл", "Виктория", "Денис", "Степан", "Алина", "Руслан", "Никита", "София"
]

const GAMES_DB = [
	{"name": "ROBLOCS: Brookhaven RTX", "req_score": 1800, "reward": 2600},
	{"name": "CyberPunk 2078: Path Tracing", "req_score": 5200, "reward": 6800},
	{"name": "Counter-Block 2 (360 Гц)", "req_score": 2400, "reward": 3200},
	{"name": "Minecraft: 512x Shaders", "req_score": 3100, "reward": 4100},
	{"name": "GTA VI: Vice Stories", "req_score": 4600, "reward": 5900},
	{"name": "StarCitizen Quantum 8K", "req_score": 14000, "reward": 18500},
	{"name": "Witcher 4: Polaris", "req_score": 4200, "reward": 5300}
]

const CUSTOM_STORIES = [
	{"client": "Кобилджнон", "game": "ROBLOCS: Brookhaven RTX", "score": 4500, "color": "Золотой", "gpu_req": "RTX 5080", "reward": 7500, "wish": "Хочу играть в ROBLOCS на золотом ПК с видеокартой RTX 5080!"},
	{"client": "Виктория", "game": "CyberPunk 2078: Path Tracing", "score": 4800, "color": "Розовый", "gpu_req": "RTX 4090", "reward": 8200, "wish": "Собери кастомный аниме-ПК с RTX 4090, чтобы CyberPunk 2078 летал!"},
	{"client": "Денис", "game": "Counter-Block 2 (360 Гц)", "score": 3600, "color": "Желтый", "gpu_req": "", "reward": 5800, "wish": "Нужен стильный киберпанк-корпус (Желтый) с мощным процессором!"},
	{"client": "Кирилл", "game": "StarCitizen Quantum 8K", "score": 16000, "color": "Золотой", "gpu_req": "RTX 6090 Ti", "reward": 22000, "wish": "Собери квантовый монстр-ПК на RTX 6090 Ti в золотом корпусе!"}
]

func _ready():
	add_to_group("game_manager")
	var radio_script = load("res://audio_radio.gd")
	if radio_script: add_child(radio_script.new())
	build_coins_hud()
	load_game()
	while available_orders.size() < 4:
		available_orders.append(create_random_order())
	if store_reviews.is_empty():
		store_reviews.append({"author": "Иван_Pro", "rating": "⭐⭐⭐⭐⭐", "text": "Отличная мастерская! Жду новых сборок на сайте!"})
	update_hud()

func _process(delta: float):
	var changed = false
	for o in active_orders:
		if o.get("time_left", 0.0) > 0.0:
			o["time_left"] = max(0.0, o["time_left"] - delta)
			changed = true
	if changed: update_hud()

func _notification(what):
	if what == NOTIFICATION_WM_CLOSE_REQUEST: save_game()
func build_coins_hud():
	var canvas = CanvasLayer.new()
	canvas.layer = 5
	add_child(canvas)
	var vbox = VBoxContainer.new(); vbox.position = Vector2(20, 20); vbox.add_theme_constant_override("separation", 8); canvas.add_child(vbox)
	var panel = PanelContainer.new(); var style = StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.09, 0.16, 0.85); style.border_color = Color("#facc15"); style.set_border_width_all(2); style.set_corner_radius_all(8); style.set_content_margin_all(10)
	panel.add_theme_stylebox_override("panel", style); vbox.add_child(panel)
	coins_label = Label.new(); coins_label.add_theme_font_size_override("font_size", 17); coins_label.add_theme_color_override("font_color", Color("#facc15")); panel.add_child(coins_label)

	var ord_panel = PanelContainer.new(); var ord_style = StyleBoxFlat.new()
	ord_style.bg_color = Color(0.06, 0.09, 0.16, 0.80); ord_style.border_color = Color("#38bdf8"); ord_style.set_border_width_all(2); ord_style.set_corner_radius_all(8); ord_style.set_content_margin_all(10)
	ord_panel.add_theme_stylebox_override("panel", ord_style); vbox.add_child(ord_panel)
	order_hud_label = Label.new(); order_hud_label.add_theme_font_size_override("font_size", 13); ord_panel.add_child(order_hud_label)

func update_hud():
	if coins_label:
		coins_label.text = "Баланс: " + str(coins) + " ₽ | Заказы: " + str(active_orders.size()) + "/4 | Сайт: " + str(store_listings.size())
	if order_hud_label:
		if active_orders.is_empty():
			order_hud_label.text = "💬 Нет взятых заказов (Откройте 1-й монитор)\n📸 [F] Сфоткать сборку на верстаке для сайта"
		else:
			var txt = "📋 Активные заказы (" + str(active_orders.size()) + "/4):\n"
			for o in active_orders:
				var t_str = ""
				if o.get("is_bootcamp", false):
					var sec = int(o.get("time_left", 0.0))
					t_str = " [⏱️ " + str(sec) + "с -> x2 НАГРАДА!]" if sec > 0 else " [Время вышло]"
				txt += "• " + o["client"] + ": " + o["wish"] + " (" + str(o["reward"]) + " ₽)" + t_str + "\n"
			order_hud_label.text = txt.strip_edges()

func create_random_order() -> Dictionary:
	# Киберспортивный контракт буткемпа на время
	if randf() < (0.35 if has_bootcamp_license else 0.18):
		return {
			"id": Time.get_ticks_usec() + randi(), "order_type": "BOOTCAMP", "is_bootcamp": true,
			"time_left": 300.0, "client": "Team Spirit / NAVI Bootcamp", "game": "Counter-Block 2 Major",
			"min_score": 4200, "color_req": "Любой", "gpu_req": "", "reward": 5500,
			"wish": "🏆 КОНТРАКТ БУТКЕМПА: Собери турнирный ПК (от 4200 б.) за 5 мин для x2 награды!"
		}
	if randf() < 0.30:
		var st = CUSTOM_STORIES.pick_random()
		return {
			"id": Time.get_ticks_usec() + randi(), "order_type": "CUSTOM", "is_bootcamp": false, "time_left": 0.0,
			"client": st["client"], "game": st["game"], "min_score": st["score"], "color_req": st["color"],
			"gpu_req": st["gpu_req"], "reward": st["reward"], "wish": st["wish"]
		}
	if randf() < 0.22:
		return {
			"id": Time.get_ticks_usec() + randi(), "order_type": "KEYBOARD", "is_bootcamp": false, "time_left": 0.0,
			"client": CLIENT_NAMES.pick_random(), "game": "Киберспорт / Тайпинг", "min_score": 400,
			"color_req": "Любой", "gpu_req": "", "reward": 1850,
			"wish": "Собери кастомную клавиатуру (магнитку или механику) на верстаке!"
		}
	var g = GAMES_DB.pick_random()
	var col = ["Черный", "Белый", "Красный", "Синий", "Золотой", "Розовый", "Любой"].pick_random()
	return {
		"id": Time.get_ticks_usec() + randi(), "order_type": "NEW", "is_bootcamp": false, "time_left": 0.0,
		"client": CLIENT_NAMES.pick_random(), "game": g["name"], "min_score": g["req_score"],
		"color_req": col, "gpu_req": "", "reward": g["reward"],
		"wish": "Игра: " + g["name"] + " (от " + str(g["req_score"]) + " б., цвет: " + col + ")"
	}
func take_order(avail_idx: int) -> String:
	if active_orders.size() >= 4: return "❌ Максимум 4 активных заказа одновременно!"
	if avail_idx < 0 or avail_idx >= available_orders.size(): return ""
	var ord = available_orders[avail_idx]
	available_orders.remove_at(avail_idx); active_orders.append(ord)
	available_orders.append(create_random_order()); update_hud(); save_game()
	return "✅ Заказ от " + ord["client"] + " добавлен в список активных!"

func add_coins(amount: int):
	coins += amount
	if amount > 0:
		var radio = get_tree().get_first_node_in_group("audio_radio")
		if radio: radio.play_coin_sound()
	update_hud(); save_game()

func buy_part(item_dict: Dictionary):
	warehouse_parts.append(item_dict.duplicate())
	var spawner = get_tree().get_first_node_in_group("storage_spawner")
	if spawner and spawner.has_method("spawn_purchased_part"): spawner.spawn_purchased_part(item_dict)
	save_game()

func open_mystery_pallet(tier: int) -> String:
	var costs = {1: 750, 2: 2500, 3: 6500}
	var price = costs.get(tier, 750)
	if coins < price: return "❌ Недостаточно монет для покупки этой паллеты!"
	add_coins(-price)
	var all_items = PartsCatalog.get_all_parts()
	var pool = []
	for it in all_items:
		if it["sock"] == "PAINT" or it["sock"] == "COOLANT": continue
		if tier == 1 and it["price"] <= 400: pool.append(it)
		elif tier == 2 and it["price"] >= 200 and it["price"] <= 1800: pool.append(it)
		elif tier == 3 and (it["price"] >= 1100 or it["cat"] == "ES"): pool.append(it)
	if pool.is_empty(): pool = all_items
	var dropped = []
	for _i in range(3):
		var pick = pool.pick_random()
		buy_part(pick)
		dropped.append(pick["name"])
	return "📦 Паллета вскрыта! На полки добавлено:\n• " + "\n• ".join(dropped)

func buy_workshop_upgrade(upg_id: String, cost: int) -> String:
	if coins < cost: return "❌ Недостаточно монет!"
	if upg_id == "ROBOT" and not has_auto_robot:
		has_auto_robot = true; add_coins(-cost); return "🤖 Робот-доставщик куплен! Готовые ПК отправляются на 2-й этаж автоматически!"
	if upg_id == "BIOS" and not has_turbo_bios:
		has_turbo_bios = true; add_coins(-cost); return "⚡ Турбо-паяльник куплен! Разгон в BIOS теперь даёт +900 баллов!"
	if upg_id == "BOOTCAMP" and not has_bootcamp_license:
		has_bootcamp_license = true; add_coins(-cost); return "🏆 Лицензия буткемпа куплена! Срочные контракты x2 появляются вдвое чаще!"
	return "✅ Это улучшение уже куплено!"

func redeem_promo(raw_code: String) -> String:
	var code = raw_code.strip_edges().to_upper()
	if code == "": return "⚠️ Введите промокод!"
	if code in used_promos: return "❌ Этот промокод уже активирован!"
	if code == "СВЯЗЬИШАКДЫРЯВЫЙ":
		used_promos.append(code); add_coins(10000)
		buy_part({"cat": "CASE", "name": "Sakura Waifu Anime VIP", "brand": "ROGxAnime", "type": PartData.PartType.CASE, "price": 500, "col_n": "Розовый", "score": 0, "watts": 25, "col_hex": "#f472b6", "sock": "", "ram": "", "aio": false, "style": "ANIME"})
		return "🎉 Промокод активирован! +10 000 ₽ и корпус Sakura Waifu Anime VIP!"
	if code == "TIKTOK2027":
		used_promos.append(code); add_coins(2027)
		return "🎉 Промокод TIKTOK2027 активирован! Получено +2 027 монет!"
	return "❌ Неверный промокод!"

func consume_part_from_warehouse(part_name: String):
	for i in range(warehouse_parts.size()):
		if warehouse_parts[i]["name"] == part_name:
			warehouse_parts.remove_at(i); save_game(); return

func sell_warehouse_part(index: int) -> int:
	if index < 0 or index >= warehouse_parts.size(): return 0
	var item = warehouse_parts[index]
	var sell_price = int(item["price"] * 0.7)
	var target_name = item["name"]
	warehouse_parts.remove_at(index)
	for node in get_tree().get_nodes_in_group("pickup_items"):
		if node is PickupPart and node.data and node.data.part_name == target_name:
			node.queue_free(); break
	add_coins(sell_price); return sell_price

func publish_to_website(pc_index: int, user_price: int) -> String:
	if pc_index < 0 or pc_index >= finished_pcs.size(): return "❌ Выберите сборку!"
	var pc = finished_pcs[pc_index]
	if not pc.get("has_photo", false): return "❌ Сначала сфоткайте эту сборку! Нажмите [F] у верстака!"
	finished_pcs.remove_at(pc_index); pc["sell_price"] = user_price; store_listings.append(pc)
	var decor = get_tree().current_scene.find_child("Decor", true, false)
	if decor and decor.has_method("refresh_2nd_floor_pcs"): decor.refresh_2nd_floor_pcs(finished_pcs)
	update_hud(); save_game(); simulate_website_sale(pc)
	return "🌐 Объявление опубликовано на вашем сайте за " + str(user_price) + " ₽!"

func simulate_website_sale(pc: Dictionary):
	await get_tree().create_timer(4.5).timeout
	var fair_price = max(pc["score"] * 1.6, 800.0)
	if pc["sell_price"] <= fair_price * 1.4 and pc in store_listings:
		store_listings.erase(pc); add_coins(pc["sell_price"])
		var buyer = CLIENT_NAMES.pick_random()
		var comment = [
			"Купил «" + pc["title"] + "» с сайта — всё летает, фотки соответствуют!",
			"Топовая сборка! Пришло быстро, FPS в играх космический!",
			"Забрал по объявлению за " + str(pc["sell_price"]) + " ₽, продавец красавчик!"
		].pick_random()
		store_reviews.insert(0, {"author": buyer, "rating": "⭐⭐⭐⭐⭐", "text": comment})
		update_hud(); save_game()

func return_pc_to_workbench(pc_index: int) -> String:
	if pc_index < 0 or pc_index >= finished_pcs.size(): return "❌ ПК не найден!"
	var wb = get_tree().current_scene.get_node_or_null("Workbench")
	if not wb or wb.build_mode != "NONE": return "❌ Сначала освободите верстак!"
	var pc = finished_pcs[pc_index]
	if pc.get("is_kb", false): return "❌ На верстак можно вернуть только ПК!"
	finished_pcs.remove_at(pc_index); wb.load_pc_onto_workbench(pc)
	var decor = get_tree().current_scene.find_child("Decor", true, false)
	if decor and decor.has_method("refresh_2nd_floor_pcs"): decor.refresh_2nd_floor_pcs(finished_pcs)
	update_hud(); save_game()
	return "🛠️ ПК возвращён со 2-го этажа на верстак!"

func register_finished_pc(pc_info: Dictionary):
	pc_info["has_photo"] = last_photo_taken; last_photo_taken = false
	finished_pcs.append(pc_info); update_hud(); save_game()
	var decor = get_tree().current_scene.find_child("Decor", true, false)
	if decor and decor.has_method("refresh_2nd_floor_pcs"): decor.refresh_2nd_floor_pcs(finished_pcs)

func save_game():
	var cfg = ConfigFile.new()
	cfg.set_value("player", "coins", coins); cfg.set_value("player", "available_orders", available_orders)
	cfg.set_value("player", "active_orders", active_orders); cfg.set_value("player", "finished_pcs", finished_pcs)
	cfg.set_value("player", "warehouse_parts", warehouse_parts); cfg.set_value("player", "store_listings", store_listings)
	cfg.set_value("player", "store_reviews", store_reviews); cfg.set_value("player", "used_promos", used_promos)
	cfg.set_value("player", "has_auto_robot", has_auto_robot); cfg.set_value("player", "has_turbo_bios", has_turbo_bios)
	cfg.set_value("player", "has_bootcamp_license", has_bootcamp_license)
	cfg.save(SAVE_PATH)

func load_game():
	var cfg = ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		coins = cfg.get_value("player", "coins", 2500); available_orders = cfg.get_value("player", "available_orders", [])
		active_orders = cfg.get_value("player", "active_orders", []); finished_pcs = cfg.get_value("player", "finished_pcs", [])
		warehouse_parts = cfg.get_value("player", "warehouse_parts", []); store_listings = cfg.get_value("player", "store_listings", [])
		store_reviews = cfg.get_value("player", "store_reviews", []); used_promos = cfg.get_value("player", "used_promos", [])
		has_auto_robot = cfg.get_value("player", "has_auto_robot", false); has_turbo_bios = cfg.get_value("player", "has_turbo_bios", false)
		has_bootcamp_license = cfg.get_value("player", "has_bootcamp_license", false)
	update_hud(); await get_tree().process_frame
	var decor = get_tree().current_scene.find_child("Decor", true, false)
	if decor and decor.has_method("refresh_2nd_floor_pcs"): decor.refresh_2nd_floor_pcs(finished_pcs)
	var spawner = get_tree().get_first_node_in_group("storage_spawner")
	if spawner and spawner.has_method("spawn_purchased_part"):
		for item in warehouse_parts: spawner.spawn_purchased_part(item)
		
