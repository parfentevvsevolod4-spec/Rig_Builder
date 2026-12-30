extends CanvasLayer

var panel: PanelContainer
var content_box: VBoxContainer
var status_lbl: Label
var current_shop_filter: String = "ALL"
var current_color_filter: String = "ALL"

func _ready():
	visible = false
	layer = 20
	build_monitor_screen()

func open_monitor(start_tab: String = "ORDERS"):
	visible = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	if start_tab == "WEBSITE":
		show_website_tab()
	else:
		show_orders_tab()

func close_monitor():
	visible = false
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func clear_content():
	for c in content_box.get_children():
		c.queue_free()

func build_monitor_screen():
	var bg = ColorRect.new()
	bg.color = Color(0.02, 0.04, 0.08, 0.85)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	panel = PanelContainer.new()
	var style = StyleBoxFlat.new()
	style.bg_color = Color("#0f172a")
	style.border_color = Color("#38bdf8")
	style.set_border_width_all(3)
	style.set_corner_radius_all(12)
	style.set_content_margin_all(20)
	panel.add_theme_stylebox_override("panel", style)
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.size = Vector2(960, 580)
	panel.position = Vector2(-480, -290)
	add_child(panel)

	var main_vbox = VBoxContainer.new()
	main_vbox.add_theme_constant_override("separation", 10)
	panel.add_child(main_vbox)

	var top_bar = HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 5)
	main_vbox.add_child(top_bar)

	var btn_orders = Button.new()
	btn_orders.text = "💬 Заказы"
	btn_orders.pressed.connect(show_orders_tab)
	top_bar.add_child(btn_orders)

	var btn_shop = Button.new()
	btn_shop.text = "🛒 Лавка"
	btn_shop.pressed.connect(func():
		current_shop_filter = "ALL"
		current_color_filter = "ALL"
		show_shop_tab()
	)
	top_bar.add_child(btn_shop)

	var btn_pal = Button.new()
	btn_pal.text = "📦 Паллеты"
	btn_pal.pressed.connect(show_pallets_tab)
	top_bar.add_child(btn_pal)

	var btn_upg = Button.new()
	btn_upg.text = "🏪 Студия"
	btn_upg.pressed.connect(show_upgrades_tab)
	top_bar.add_child(btn_upg)

	var btn_web = Button.new()
	btn_web.text = "🌐 Сайт"
	btn_web.pressed.connect(show_website_tab)
	top_bar.add_child(btn_web)

	var btn_bios = Button.new()
	btn_bios.text = "⚡ BIOS"
	btn_bios.pressed.connect(show_bios_tab)
	top_bar.add_child(btn_bios)

	var btn_sell = Button.new()
	btn_sell.text = "📋 Склад"
	btn_sell.pressed.connect(show_sell_tab)
	top_bar.add_child(btn_sell)

	var btn_promo = Button.new()
	btn_promo.text = "🎁 Коды"
	btn_promo.pressed.connect(show_promo_tab)
	top_bar.add_child(btn_promo)

	var btn_close = Button.new()
	btn_close.text = "❌"
	btn_close.pressed.connect(close_monitor)
	top_bar.add_child(btn_close)

	status_lbl = Label.new()
	status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	status_lbl.add_theme_color_override("font_color", Color("#38bdf8"))
	main_vbox.add_child(status_lbl)

	var scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_vbox.add_child(scroll)

	content_box = VBoxContainer.new()
	content_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_box.add_theme_constant_override("separation", 8)
	scroll.add_child(content_box)

func show_orders_tab():
	clear_content()
	var gm = get_tree().get_first_node_in_group("game_manager")
	status_lbl.text = "📋 Биржа заказов (Можно взять до 4 заказов одновременно):"

	var act_hdr = Label.new()
	act_hdr.text = "✅ Активные заказы (" + str(gm.active_orders.size()) + "/4):"
	act_hdr.add_theme_color_override("font_color", Color("#4ade80"))
	content_box.add_child(act_hdr)

	if gm.active_orders.is_empty():
		var emp = Label.new()
		emp.text = "Пока нет взятых заказов."
		content_box.add_child(emp)
	else:
		for a_idx in range(gm.active_orders.size()):
			var ord = gm.active_orders[a_idx]
			var row = HBoxContainer.new()
			row.add_theme_constant_override("separation", 8)
			content_box.add_child(row)

			var olbl = Label.new()
			olbl.text = "• " + ord["client"] + ": " + ord["wish"] + " | Награда: " + str(ord["reward"]) + " ₽"
			olbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			olbl.autowrap_mode = TextServer.AUTOWRAP_WORD
			row.add_child(olbl)

			var btn_drop = Button.new()
			btn_drop.text = "✖"
			btn_drop.pressed.connect(func():
				gm.active_orders.remove_at(a_idx)
				gm.update_hud()
				gm.save_game()
				call_deferred("show_orders_tab")
			)
			row.add_child(btn_drop)

	if not gm.finished_pcs.is_empty() and not gm.active_orders.is_empty():
		content_box.add_child(HSeparator.new())
		for p_i in range(gm.finished_pcs.size()):
			var pc = gm.finished_pcs[p_i]
			for o_i in range(gm.active_orders.size()):
				var target_ord = gm.active_orders[o_i]
				var b_ship = Button.new()
				b_ship.text = "🚚 Сдать «" + pc["title"] + "» (" + str(pc["score"]) + " б. | " + pc["case_color"] + ") -> " + target_ord["client"]
				b_ship.pressed.connect(func(): try_ship_pc(p_i, o_i))
				content_box.add_child(b_ship)

	content_box.add_child(HSeparator.new())
	var av_hdr = Label.new()
	av_hdr.text = "📩 Доступные контракты:"
	av_hdr.add_theme_color_override("font_color", Color("#facc15"))
	content_box.add_child(av_hdr)

	for i in range(gm.available_orders.size()):
		var av = gm.available_orders[i]
		var btn_take = Button.new()
		btn_take.text = "➕ Взять [" + av["client"] + "]: " + av["wish"] + " — " + str(av["reward"]) + " ₽"
		btn_take.pressed.connect(func():
			var msg = gm.take_order(i)
			status_lbl.text = msg
			call_deferred("show_orders_tab")
		)
		content_box.add_child(btn_take)

func try_ship_pc(pc_index: int, order_index: int):
	var gm = get_tree().get_first_node_in_group("game_manager")
	var ord = gm.active_orders[order_index]
	var pc = gm.finished_pcs[pc_index]
	if pc["score"] < ord["min_score"]:
		status_lbl.text = "❌ Отказ! Сборка слабая (" + str(pc["score"]) + " из " + str(ord["min_score"]) + " б.)!"
		return
	if ord["color_req"] != "Любой" and pc["case_color"] != ord["color_req"]:
		status_lbl.text = "❌ Отказ! Клиент просил цвет: " + ord["color_req"] + "!"
		return
	if ord["gpu_req"] != "" and not pc["title"].contains(ord["gpu_req"]):
		status_lbl.text = "❌ Отказ! Клиент просил видеокарту: " + ord["gpu_req"] + "!"
		return
	var reward = ord["reward"]
	if ord.get("is_bootcamp", false) and ord.get("time_left", 0.0) > 0.0:
		reward *= 2
	gm.finished_pcs.remove_at(pc_index)
	gm.active_orders.remove_at(order_index)
	gm.add_coins(reward)
	var decor = get_tree().current_scene.find_child("Decor", true, false)
	if decor and decor.has_method("refresh_2nd_floor_pcs"):
		decor.refresh_2nd_floor_pcs(gm.finished_pcs)
	status_lbl.text = "🎉 Контракт выполнен! Получено +" + str(reward) + " ₽!"
	call_deferred("show_orders_tab")

func show_shop_tab():
	clear_content()
	var gm = get_tree().get_first_node_in_group("game_manager")
	status_lbl.text = "🛒 КиберЛавка (Баланс: " + str(gm.coins) + " ₽) — Выберите категорию деталей:"

	var filter_bar = HBoxContainer.new()
	filter_bar.add_theme_constant_override("separation", 4)
	content_box.add_child(filter_bar)

	var filters = [
		{"id": "ALL", "label": "Все"},
		{"id": "CASE", "label": "Корпуса"},
		{"id": "MOBO", "label": "Платы"},
		{"id": "CPU", "label": "Процы"},
		{"id": "COOLER", "label": "СЖО/Кулеры"},
		{"id": "GPU", "label": "Видео"},
		{"id": "RAM", "label": "ОЗУ"},
		{"id": "OTHER", "label": "SSD/БП"},
		{"id": "KB", "label": "⌨️ Клавы"},
		{"id": "PAINT", "label": "🎨 Краски/Жидкость"}
	]
	for f in filters:
		var fbtn = Button.new()
		fbtn.text = f["label"]
		fbtn.pressed.connect(func():
			current_shop_filter = f["id"]
			if current_shop_filter != "CASE":
				current_color_filter = "ALL"
			call_deferred("show_shop_tab")
		)
		filter_bar.add_child(fbtn)

	# Фильтр по цветам показываем ТОЛЬКО внутри вкладки «Корпуса», чтобы он не прятал другие детали
	if current_shop_filter == "CASE":
		var color_bar = HBoxContainer.new()
		color_bar.add_theme_constant_override("separation", 4)
		content_box.add_child(color_bar)
		var colors = [
			{"id": "ALL", "label": "🎨 Все цвета"},
			{"id": "Черный", "label": "⬛ Черный"},
			{"id": "Белый", "label": "⬜ Белый"},
			{"id": "Золотой", "label": "🟨 Золотой"},
			{"id": "Розовый", "label": "🩷 Розовый"},
			{"id": "Красный", "label": "🟥 Красный"},
			{"id": "Синий", "label": "🟦 Синий"},
			{"id": "Желтый", "label": "🟡 Желтый"},
			{"id": "Зеленый", "label": "🟩 Зеленый"},
			{"id": "Бежевый", "label": "🟫 Бежевый"}
		]
		for c in colors:
			var cbtn = Button.new()
			cbtn.text = c["label"]
			cbtn.pressed.connect(func():
				current_color_filter = c["id"]
				call_deferred("show_shop_tab")
			)
			color_bar.add_child(cbtn)

	for item in PartsCatalog.get_all_parts():
		if current_shop_filter != "ALL" and item["cat"] != current_shop_filter:
			continue
		if item["cat"] == "ES":
			continue
		if current_shop_filter == "CASE" and current_color_filter != "ALL" and item["col_n"] != current_color_filter:
			continue
		var extra = ""
		if item["cat"] == "CASE":
			extra += " [Цвет: " + item["col_n"] + "]"
		if item["sock"] != "" and not item["sock"].begins_with("KB") and item["sock"] not in ["PAINT", "COOLANT", "CUSTOM_LOOP"]:
			extra += " [" + item["sock"] + "]"
		if item["ram"] != "":
			extra += " [" + item["ram"] + "]"
		if item.get("watts", 0) > 0:
			extra += " [" + str(item["watts"]) + "W]"
		if item["score"] > 0:
			extra += " (+" + str(item["score"]) + " б.)"
		var btn = Button.new()
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.text = "Купить: " + item["brand"] + " " + item["name"] + extra + " — " + str(item["price"]) + " ₽"
		btn.pressed.connect(func():
			if gm.coins >= item["price"]:
				gm.add_coins(-item["price"])
				gm.buy_part(item)
				status_lbl.text = "✅ Куплено и разложено на стеллаж: " + item["name"] + " (Баланс: " + str(gm.coins) + " ₽)"
			else:
				status_lbl.text = "❌ Недостаточно монет!"
		)
		content_box.add_child(btn)

func show_pallets_tab():
	clear_content()
	var gm = get_tree().get_first_node_in_group("game_manager")
	status_lbl.text = "📦 Таинственные паллеты (3 случайные детали на склад + шанс выбить секретное ES-железо!):"
	for p in [
		{"tier": 1, "title": "📦 Паллета «Списанный офис» (Бюджетные детали DDR3/AM4)", "cost": 750},
		{"tier": 2, "title": "📦 Паллета «Закрытый киберклуб» (Игровые RTX/AM5/LGA1700)", "cost": 2500},
		{"tier": 3, "title": "🕵️ Паллета «Секретная лаборатория» (Шанс выбить INTEL CONFIDENTIAL / RTX 6090 ES!)", "cost": 6500}
	]:
		var btn = Button.new()
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.text = p["title"] + " — Купить за " + str(p["cost"]) + " ₽"
		btn.pressed.connect(func(): status_lbl.text = gm.open_mystery_pallet(p["tier"]))
		content_box.add_child(btn)

func show_upgrades_tab():
	clear_content()
	var gm = get_tree().get_first_node_in_group("game_manager")
	status_lbl.text = "🏪 Прокачка и тюнинг мастерской (Баланс: " + str(gm.coins) + " ₽):"
	var upgs = [
		{"id": "ROBOT", "name": "🤖 Робот-доставщик (Сам переносит готовый ПК с верстака на 2-й этаж)", "cost": 3500, "done": gm.has_auto_robot},
		{"id": "BIOS", "name": "⚡ Турбо-паяльник BIOS (Усиливает разгон процессора до +900 баллов)", "cost": 4500, "done": gm.has_turbo_bios},
		{"id": "BOOTCAMP", "name": "🏆 VIP-лицензия Буткемпа (Срочные контракты x2 появляются вдвое чаще)", "cost": 5500, "done": gm.has_bootcamp_license}
	]
	for u in upgs:
		var btn = Button.new()
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.text = ("✅ КУПЛЕНО: " + u["name"]) if u["done"] else (u["name"] + " — " + str(u["cost"]) + " ₽")
		btn.pressed.connect(func():
			var res = gm.buy_workshop_upgrade(u["id"], u["cost"])
			status_lbl.text = res
			call_deferred("show_upgrades_tab")
		)
		content_box.add_child(btn)

func show_website_tab():
	clear_content()
	var gm = get_tree().get_first_node_in_group("game_manager")
	status_lbl.text = "🌐 RigStore.ru — Ваш интернет-магазин (Сфоткайте сборку на [F] у верстака и выставьте цену!):"
	if not gm.finished_pcs.is_empty():
		for i in range(gm.finished_pcs.size()):
			var pc = gm.finished_pcs[i]
			var hbox = HBoxContainer.new()
			hbox.add_theme_constant_override("separation", 8)
			content_box.add_child(hbox)
			var photo_tag = "📸 [Фото готово]" if pc.get("has_photo", false) else "🚫 [Нет фото! Нажмите F]"
			var lbl = Label.new()
			lbl.text = pc["title"] + " (" + pc["case_color"] + ") " + photo_tag
			lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			hbox.add_child(lbl)
			var price_in = LineEdit.new()
			price_in.text = str(int(max(pc["score"] * 1.4, 900)))
			price_in.custom_minimum_size = Vector2(110, 0)
			hbox.add_child(price_in)
			var btn_pub = Button.new()
			btn_pub.text = "Выставить"
			btn_pub.pressed.connect(func():
				var res = gm.publish_to_website(i, int(price_in.text))
				status_lbl.text = res
				call_deferred("show_website_tab")
			)
			hbox.add_child(btn_pub)
	content_box.add_child(HSeparator.new())
	for r in gm.store_reviews:
		var rlbl = Label.new()
		rlbl.text = r["rating"] + " " + r["author"] + ": «" + r["text"] + "»"
		rlbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		content_box.add_child(rlbl)

func show_bios_tab():
	clear_content()
	var wb = get_tree().current_scene.get_node_or_null("Workbench")
	var gm = get_tree().get_first_node_in_group("game_manager")
	status_lbl.text = "⚡ RigBIOS v3.0 — Разгон процессора на верстаке:"
	if not wb or wb.installed_parts["cpu"] == null or not wb.cables_connected:
		var lbl = Label.new()
		lbl.text = "Сначала соберите ПК на верстаке и включите питание!"
		content_box.add_child(lbl)
		return
	var oc_val = 900 if (gm and gm.has_turbo_bios) else 450
	var btn_oc = Button.new()
	btn_oc.text = "🔥 Активировать XMP + Turbo Overclock (+" + str(oc_val) + " баллов)"
	btn_oc.pressed.connect(func():
		wb.overclock_bonus = oc_val
		status_lbl.text = "✅ Разгон применён (+" + str(oc_val) + " баллов)!"
		call_deferred("show_bios_tab")
	)
	content_box.add_child(btn_oc)

func show_sell_tab():
	clear_content()
	var gm = get_tree().get_first_node_in_group("game_manager")
	status_lbl.text = "📦 Склад готовых ПК (2-й этаж) и продажа лишних деталей (70% цены):"
	for i in range(gm.finished_pcs.size()):
		var pc = gm.finished_pcs[i]
		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		content_box.add_child(row)
		var lbl = Label.new()
		lbl.text = "#" + str(i + 1) + " " + pc["title"] + " (" + str(pc["score"]) + " б. | " + pc["case_color"] + ")"
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(lbl)
		if not pc.get("is_kb", false):
			var btn_back = Button.new()
			btn_back.text = "🛠️ Вернуть на верстак"
			btn_back.pressed.connect(func():
				var msg = gm.return_pc_to_workbench(i)
				status_lbl.text = msg
				call_deferred("show_sell_tab")
			)
			row.add_child(btn_back)
	content_box.add_child(HSeparator.new())
	for j in range(gm.warehouse_parts.size()):
		var part = gm.warehouse_parts[j]
		var sell_val = int(part["price"] * 0.7)
		var btn_sell = Button.new()
		btn_sell.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn_sell.text = "💰 Продать: " + part["brand"] + " " + part["name"] + " [Цвет: " + part["col_n"] + "] (+" + str(sell_val) + " ₽)"
		btn_sell.pressed.connect(func():
			var earned = gm.sell_warehouse_part(j)
			status_lbl.text = "✅ Продано! +" + str(earned) + " ₽"
			call_deferred("show_sell_tab")
		)
		content_box.add_child(btn_sell)

func show_promo_tab():
	clear_content()
	var gm = get_tree().get_first_node_in_group("game_manager")
	status_lbl.text = "🎁 Активация промокодов (TIKTOK2027 или СВЯЗЬИШАКДЫРЯВЫЙ):"
	var promo_input = LineEdit.new()
	promo_input.placeholder_text = "Введите промокод..."
	promo_input.custom_minimum_size = Vector2(400, 42)
	content_box.add_child(promo_input)
	var btn_activate = Button.new()
	btn_activate.text = "✨ Активировать"
	btn_activate.pressed.connect(func():
		status_lbl.text = gm.redeem_promo(promo_input.text)
		promo_input.text = ""
	)
	content_box.add_child(btn_activate)
