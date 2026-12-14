extends Node2D

const W := 640
const H := 360
const INK := Color("202334")
const CREAM := Color("fff4df")
const GOLD := Color("f3bd61")

var mode := "room"
var cat_pos := Vector2(320, 218)
var cat_target := Vector2(320, 218)
var cat_action := "idle"
var pet_hand_texture: Texture2D
var cat_sad_texture: Texture2D
var cat_happy_texture: Texture2D
var cat_sleep_texture: Texture2D
var heart_texture: Texture2D
var happiness_texture: Texture2D
var action_time := 0.0
var coins := 12
var hunger := 68.0
var happy := 64.0
var energy := 82.0
var message := "Mňau! Vitaj doma!"
var message_time := 3.0
var run_time := 0.0
var run_score := 0
var jump_time := 0.0
var obstacles: Array[float] = []
var sort_drag := -1
var sort_pointer := Vector2.ZERO
var sort_done: Array[bool] = [false, false, false, false]
var sort_score := 0
var sort_items := ["Klubko", "Myška", "Rybka", "Ponožky"]
var sort_icons := ["yarn", "mouse", "fish", "socks"]
var cat_spot := "bed"

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var hand_image := Image.new()
	if hand_image.load(ProjectSettings.globalize_path("res://spritehand.png")) == OK:
		pet_hand_texture = ImageTexture.create_from_image(hand_image)
	cat_sad_texture = load("res://spritecat.png")
	cat_happy_texture = load("res://spritecat1.png")
	cat_sleep_texture = load("res://spritecatsleep.png")
	heart_texture = load("res://heartsprite.png")
	happiness_texture = load("res://spritehappiness.png")
	cat_pos = Vector2(319, 218)
	cat_target = cat_pos
	for i in range(4): obstacles.append(780.0 + i * 220.0)
	randomize()
	queue_redraw()

func _process(delta: float) -> void:
	if message_time > 0: message_time -= delta
	if action_time > 0: action_time -= delta
	if cat_action == "walk":
		cat_pos = cat_pos.move_toward(cat_target, delta * 130.0)
		if cat_pos.distance_to(cat_target) < 2: cat_action = "idle"
	else:
		cat_pos.x += sin(Time.get_ticks_msec() / 520.0) * delta * 2.5
	if cat_action in ["eat", "pet", "play", "sleep"] and action_time <= 0:
		cat_action = "idle"
	if mode == "runner":
		run_time += delta
		for i in range(obstacles.size()):
			obstacles[i] -= delta * (145.0 + min(run_time * 3.0, 110.0))
			if obstacles[i] < -24:
				obstacles[i] = 690.0 + randf_range(0.0, 100.0)
				run_score += 1
			if obstacles[i] < 136 and obstacles[i] > 95 and jump_time <= 0:
				_finish_runner(false)
		if run_score >= 8: _finish_runner(true)
		if jump_time > 0: jump_time -= delta
	queue_redraw()

func _draw() -> void:
	if mode == "room": _draw_room()
	elif mode == "runner": _draw_runner()
	else: _draw_sorting()

func _draw_room() -> void:
	# кровать
	draw_rect(Rect2(0, 0, W, H), Color("f7ead7"))
	draw_rect(Rect2(0, 0, W, 258), Color("fff8ed"))
	draw_rect(Rect2(0, 254, W, 106), Color("bd8a65"))
	for x in range(0, W, 32): draw_rect(Rect2(x, 254, 1, 106), Color("a97859"))
	for y in [277, 310, 343]: draw_rect(Rect2(0, y, W, 1), Color("a97859"))
	# стена окно
	draw_rect(Rect2(0, 0, 10, 254), Color("f2ddc6")); draw_rect(Rect2(630, 0, 10, 254), Color("f2ddc6"))
	draw_rect(Rect2(416, 31, 174, 116), Color("725344")); draw_rect(Rect2(422, 37, 162, 100), Color("bfe9ef"))
	draw_rect(Rect2(422, 88, 162, 49), Color("d8f3ef"))
	draw_rect(Rect2(499, 37, 7, 100), Color("fff5e1")); draw_rect(Rect2(422, 82, 162, 7), Color("fff5e1"))
	draw_rect(Rect2(406, 140, 194, 10), Color("c58e62")); draw_rect(Rect2(416, 150, 174, 7), Color("a97452"))
	
	draw_rect(Rect2(44, 50, 56, 52), Color("af7d60")); draw_rect(Rect2(49, 55, 46, 42), Color("d8eee1")); draw_circle(Vector2(72, 72), 11, Color("efc676")); draw_rect(Rect2(53, 84, 38, 13), Color("91aa82"))
	draw_rect(Rect2(111, 45, 4, 52), Color("c58e62")); draw_rect(Rect2(107, 47, 12, 7), Color("c58e62")); draw_rect(Rect2(105, 97, 16, 5), Color("c58e62"))
	# шкаф
	draw_rect(Rect2(20, 118, 123, 138), Color("95654e")); draw_rect(Rect2(26, 124, 111, 126), Color("c38c67")); draw_rect(Rect2(80, 124, 4, 126), Color("9e6f54"))
	draw_rect(Rect2(33, 135, 40, 91), Color("d1a17a")); draw_rect(Rect2(88, 135, 40, 91), Color("d1a17a")); draw_circle(Vector2(72, 181), 3, GOLD); draw_circle(Vector2(94, 181), 3, GOLD)
	# столик
	draw_rect(Rect2(500, 194, 79, 56), Color("a97554")); draw_rect(Rect2(495, 189, 89, 9), Color("c38d66")); draw_rect(Rect2(508, 211, 63, 25), Color("c48e67")); draw_circle(Vector2(540, 223), 2, GOLD)
	draw_rect(Rect2(532, 158, 7, 31), Color("82614f")); draw_rect(Rect2(517, 151, 37, 8), Color("f1d28c")); draw_rect(Rect2(523, 143, 25, 9), Color("f7e3b3"))
	# кровать
	draw_rect(Rect2(158, 194, 318, 77), Color("95654e")); draw_rect(Rect2(150, 184, 331, 24), Color("c18b65")); draw_rect(Rect2(166, 206, 297, 57), Color("e8b6b0")); draw_rect(Rect2(179, 207, 83, 40), Color("fff0dc")); draw_rect(Rect2(270, 206, 193, 50), Color("d99e9c")); draw_rect(Rect2(150, 267, 11, 14), Color("8c5f48")); draw_rect(Rect2(464, 267, 11, 14), Color("8c5f48"))
	
	draw_rect(Rect2(112, 280, 258, 60), Color("819b86")); draw_rect(Rect2(122, 288, 238, 44), Color("9eb49a"));
	for x in range(134, 355, 26): draw_rect(Rect2(x, 297, 12, 3), Color("d1d7ad"))
	
	_draw_cat(cat_pos, 1.0)
	if cat_action == "pet" and heart_texture != null:
		draw_texture_rect(heart_texture, Rect2(cat_pos + Vector2(17, -63), Vector2(40, 40)), false)
	if cat_action == "pet":
		var t := (sin(Time.get_ticks_msec() / 100.0) + 1.0) * 0.5
		var hand_pos := cat_pos + Vector2(-32 + t * 3, -57 + t * 3)
		if pet_hand_texture != null:
			draw_texture_rect(pet_hand_texture, Rect2(hand_pos, Vector2(64, 64)), false)
	if cat_action == "eat":
		_draw_fish(cat_pos + Vector2(29, -17), 0.8)
	if cat_action == "play":
		_draw_mouse(cat_pos + Vector2(43, 8), 0.8)
	# hud top
	draw_rect(Rect2(0, 0, W, 40), Color(0.16, 0.15, 0.19, 0.94)); _label("TAMAGOCHI", 15, 27, 17, Color("fff4df"))
	_label("♥  sýtosť %d" % int(hunger), 143, 25, 13, Color("f7d88b"))
	draw_colored_polygon(PackedVector2Array([Vector2(238, 8), Vector2(231, 20), Vector2(237, 20), Vector2(233, 32), Vector2(245, 16), Vector2(239, 16)]), Color("f6cf79"))
	_label("energia %d" % int(energy), 247, 25, 13, Color("b9d1e3"))
	if happiness_texture != null:
		draw_texture_rect(happiness_texture, Rect2(350, 9, 20, 20), false)
	_label("nálada %d" % int(happy), 374, 25, 13, Color("c6e5bd")); _label("◈  %d" % coins, 520, 25, 15, Color("f6cf79"))
	if message_time > 0: _bubble(message, 18, 52, 360)
	_button(Rect2(17, 310, 119, 38), "Kŕmiť · 3 ◈", "feed", Color("d88f70"))
	_button(Rect2(143, 310, 100, 38), "Pohladkať", "pet", Color("d5a884"))
	_button(Rect2(250, 310, 92, 38), "Hrať", "play", Color("90a988"))
	_button(Rect2(349, 310, 91, 38), "Spať", "sleep", Color("859caa"))
	_button(Rect2(447, 310, 88, 38), "Behať", "runner", Color("7ca0ad"))
	_button(Rect2(542, 310, 83, 38), "Upratať", "sorting", Color("ab8dac"))

func _draw_cat(p: Vector2, s: float) -> void:
	var texture: Texture2D = cat_sleep_texture if cat_action == "sleep" else (cat_sad_texture if happy < 50.0 else cat_happy_texture)
	if texture == null: return
	draw_texture_rect(texture, Rect2(p - Vector2(32, 32) * s, Vector2(64, 64) * s), false)
	if cat_action == "sleep":
		var t := Time.get_ticks_msec() / 600.0
		for i in range(3):
			var progress := fposmod(t + float(i) * 0.45, 1.5) / 1.5
			var z_pos := p + Vector2(24.0 + progress * 18.0, -23.0 - progress * 34.0)
			_label("z", int(z_pos.x), int(z_pos.y), 12 + i * 2, Color(1.0, 1.0, 1.0, 1.0 - progress))
func _draw_fish(p: Vector2, s: float) -> void:
	draw_rect(Rect2(p.x-14*s,p.y-6*s,23*s,12*s),Color("efa65e")); draw_colored_polygon(PackedVector2Array([p+Vector2(9,-6)*s,p+Vector2(18,0)*s,p+Vector2(9,6)*s]),Color("efa65e")); draw_circle(p+Vector2(-6,-1)*s,1.4*s,Color("282331"))

func _draw_mouse(p: Vector2, s: float) -> void:
	draw_rect(Rect2(p.x-10*s,p.y-5*s,19*s,12*s),Color("d6c5b4")); draw_circle(p+Vector2(-5,-6)*s,4*s,Color("d6c5b4")); draw_circle(p+Vector2(1,-6)*s,4*s,Color("d6c5b4")); draw_rect(Rect2(p.x+8*s,p.y+1*s,8*s,2*s),Color("d9787b")); draw_circle(p+Vector2(-4,-1)*s,1*s,INK)

func _draw_runner() -> void:
	draw_rect(Rect2(0,0,W,H),Color("8fa8b9")); draw_rect(Rect2(0,0,W,190),Color("8fb4c5"))
	# rain streaks, clouds, distant homes
	for x in range(15, 650, 38): draw_rect(Rect2(x, 49 + (x%4)*12, 2, 13), Color("d9eef0"))
	for x in range(0, W, 90): draw_rect(Rect2(x,145,58,77),Color("657989")); draw_rect(Rect2(x+9,158,10,14),Color("a8c5ca")); draw_rect(Rect2(x+33,158,10,14),Color("a8c5ca"))
	draw_rect(Rect2(0,210,W,150),Color("424c5c")); draw_rect(Rect2(0,210,W,7),Color("65717e"))
	for x in range(0,W,44): draw_rect(Rect2(x,283,23,4),Color("e6d58e"))
	for x in range(0,W,95):
		draw_rect(Rect2(x,231,57,6),Color("83b7c0")); draw_rect(Rect2(x+7,237,45,3),Color("6a9ba8"))
	for obstacle in obstacles: _draw_puddle(Vector2(obstacle, 292))
	var lift := 0.0
	if jump_time > 0: lift = sin((jump_time / 0.65) * PI) * 55
	_draw_cat(Vector2(137, 267-lift), 0.86)
	draw_rect(Rect2(0,0,W,40),Color(0.13,0.16,0.2,0.94)); _label("BEH V DAŽDI",15,27,18,CREAM); _label("Kaluže: %d     ◈ %d" % [run_score, coins],410,26,16,Color("f6d27b"))
	_button(Rect2(220,308,200,42),"SKOK   ↑","jump",Color("e2aa6e")); _button(Rect2(17,308,105,42),"Späť domov","home",Color("8197a1"))
	_label("Medzerníkom alebo tlačidlom preskoč kaluže!",175,354,13,CREAM)

func _draw_puddle(p: Vector2) -> void:
	draw_rect(Rect2(p.x-20,p.y-5,42,8),Color("76aeb9")); draw_rect(Rect2(p.x-13,p.y-9,25,4),Color("a4d3d2")); draw_rect(Rect2(p.x-3,p.y-2,12,2),Color("d2e8df"))

func _draw_sorting() -> void:
	draw_rect(Rect2(0,0,W,H),Color("f4e8d8")); draw_rect(Rect2(0,0,W,42),Color(0.16,0.15,0.19,0.95)); _label("UPRATOVANIE IZBY",15,28,18,CREAM); _label("Za vec v skrini: +2 ◈",395,27,13,Color("f6d27b"))
	# шкаф внутри
	draw_rect(Rect2(294,66,306,225),Color("91674f")); draw_rect(Rect2(301,73,292,211),Color("d0a47f")); draw_rect(Rect2(315,86,265,185),Color("f0d8bd")); draw_rect(Rect2(320,95,254,7),Color("8d6955"))
	for i in range(5):
		var x := 330 + i*47
		draw_rect(Rect2(x+14,104,3,8),Color("795d4f")); draw_arc(Vector2(x+15,104),6,0,PI,16,Color("795d4f"),2)
		var shirt: Color = [Color("cba6b7"),Color("88a7a3"),Color("e1bc78"),Color("9f9cbd"),Color("d28e73")][i]
		draw_rect(Rect2(x,116,31,57),shirt); draw_rect(Rect2(x+5,173,8,2),Color("a77b5e"))
	# four draggable bits of room clutter
	var spots := [Vector2(45,145),Vector2(116,196),Vector2(43,239),Vector2(180,151)]
	var labels := ["Klubko priadze","Hračkárska myška","Rybka","Ponožky"]
	for i in range(4):
		if not sort_done[i]:
			var item_pos: Vector2 = sort_pointer if sort_drag == i else spots[i]
			draw_rect(Rect2(item_pos.x-8,item_pos.y+16,101,25),Color(0.15,0.15,0.19,0.88)); _label(labels[i],int(item_pos.x-2),int(item_pos.y+33),11,CREAM)
			_draw_sort_icon(sort_icons[i],item_pos)
			if sort_drag == i: draw_rect(Rect2(item_pos.x-13,item_pos.y-28,81,67),Color(1,1,1,0.16),false,2)
	if sort_done.count(true) == 4: _bubble("Výborne! Všetko je na svojom mieste",220,48,390)
	else: _bubble("Odlož 4 veci do skrine!",238,49,300)
	_button(Rect2(17,308,118,39),"Späť domov","home",Color("8197a1")); _label("V skrini: %d / 4" % sort_done.count(true),370,330,16,INK)

func _draw_sort_icon(kind: String, p: Vector2) -> void:
	if kind == "fish": _draw_fish(p,1.0)
	elif kind == "mouse": _draw_mouse(p,1.0)
	elif kind == "yarn":
		draw_circle(p,12,Color("d98592")); draw_arc(p,8,0,TAU,16,Color("f5c2ba"),2); draw_arc(p,5,0,TAU,16,Color("f5c2ba"),2); draw_line(p+Vector2(9,7),p+Vector2(24,17),Color("d98592"),2)
	else:
		draw_rect(Rect2(p.x-9,p.y-12,18,23),Color("d7dce7")); draw_rect(Rect2(p.x-9,p.y-12,18,5),Color("e99c9d")); draw_rect(Rect2(p.x-5,p.y+9,4,7),Color("d7dce7")); draw_rect(Rect2(p.x+2,p.y+9,4,7),Color("d7dce7"))

func _button(r: Rect2, title: String, _key: String, fill: Color) -> void:
	draw_rect(r,Color("33303b")); draw_rect(Rect2(r.position.x+2,r.position.y+2,r.size.x-4,r.size.y-4),fill); _label(title,int(r.position.x+7),int(r.position.y+r.size.y/2+5),13,Color("fffaf0"))

func _label(text: String, x: int, y: int, size: int = 14, color: Color = INK) -> void:
	draw_string(ThemeDB.fallback_font,Vector2(x,y),text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func _bubble(text: String, x: int, y: int, width: int) -> void:
	draw_rect(Rect2(x,y,width,28),Color(0.13,0.14,0.18,0.9)); _label(text,x+9,y+19,12,CREAM)

func _say(text: String) -> void:
	message = text; message_time = 2.6

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if mode == "runner" and (event.keycode == KEY_SPACE or event.keycode == KEY_UP): _jump()
		elif event.keycode == KEY_ESCAPE: _go_room()
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and mode == "sorting":
			if event.pressed: _sort_press(event.position)
			else: _sort_release(event.position)
		elif event.button_index == MOUSE_BUTTON_LEFT and event.pressed: _click(event.position)
	if event is InputEventMouseMotion and mode == "sorting" and sort_drag >= 0:
		sort_pointer = event.position
		queue_redraw()

func _click(p: Vector2) -> void:
	if mode == "room":
		if Rect2(cat_pos - Vector2(32, 32), Vector2(64, 64)).has_point(p):
			_move_cat_to_next_spot()
			return
		if Rect2(17,310,119,38).has_point(p): _feed()
		elif Rect2(143,310,100,38).has_point(p): _pet()
		elif Rect2(250,310,92,38).has_point(p): _play()
		elif Rect2(349,310,91,38).has_point(p): _sleep()
		elif Rect2(447,310,88,38).has_point(p): _start_runner()
		elif Rect2(542,310,83,38).has_point(p): _start_sorting()
	elif mode == "runner":
		if Rect2(220,308,200,42).has_point(p): _jump()
		elif Rect2(17,308,105,42).has_point(p): _go_room()
	elif mode == "sorting" and Rect2(17,308,118,39).has_point(p): _go_room()

func _move_cat_to_next_spot() -> void:
	var next_spot := "window"
	if cat_spot == "window": next_spot = "rug"
	elif cat_spot == "rug": next_spot = "bed"
	match next_spot:
		# Подоконник — точка в центре окна
		"window": cat_target = Vector2(503, 138)
		# Зелёный ковёр — точка в его центре
		"rug": cat_target = Vector2(188, 295)
		# Кровать — точка на матрасе
		"bed": cat_target = Vector2(320, 218)
	cat_spot = next_spot
	cat_action = "walk"
	action_time = 1.2
	_say("Mačka ide na " + ("parapet" if next_spot == "window" else ("koberec" if next_spot == "rug" else "posteľ")))
func _feed() -> void:
	if coins < 3: _say("Nemáš dosť mincízah - hraj si minihru!"); return
	coins -= 3; hunger = min(100.0,hunger+28); energy = min(100.0,energy+3); cat_action="eat"; action_time=2.3; _say("Mňam! Rybka je najobľúbenejšia pochúťka")

func _pet() -> void:
	happy=min(100.0,happy+16); cat_action="pet"; action_time=2.0; _say("Mačka spokojne pradie")

func _play() -> void:
	happy=min(100.0,happy+22); energy=max(0.0,energy-8); cat_action="play"; action_time=2.5; _say("Chyť myšku!")

func _sleep() -> void:
	energy=min(100.0,energy+24); cat_action="sleep"; action_time=3.0; _say("Sladké sny, mačička")

func _start_runner() -> void:
	mode="runner"; run_score=0; run_time=0; jump_time=0
	for i in range(4): obstacles[i]=510.0+i*205.0
	_say("Skáč cez kaluže a zbieraj mince!")

func _start_sorting() -> void:
	mode="sorting"; sort_done=[false,false,false,false]; sort_score=0; sort_drag=-1; _say("Upratovanie sa začalo")

func _jump() -> void:
	if mode == "runner" and jump_time <= 0: jump_time=0.68

func _finish_runner(_win: bool) -> void:
	mode="room"; _say("Beh sa skončil! +%d ◈" % maxi(4,run_score)); coins+=maxi(4,run_score)

func _go_room() -> void:
	mode="room"; sort_drag=-1; _say("Mačka sa vrátila domov")

func _sort_press(p: Vector2) -> void:
	var spots = [Vector2(45,145),Vector2(116,196),Vector2(43,239),Vector2(180,151)]
	for i in range(4):
		if not sort_done[i] and Rect2(spots[i].x-18,spots[i].y-22,91,66).has_point(p): sort_drag=i; sort_pointer=p; return

func _sort_release(p: Vector2) -> void:
	if sort_drag < 0: return
	if Rect2(294,66,306,225).has_point(p):
		if not sort_done[sort_drag]:
			sort_done[sort_drag]=true; sort_score+=1; coins+=2; happy=min(100.0,happy+2); _say("Na svoje miesto! +2 mince")
	sort_drag=-1; queue_redraw()
