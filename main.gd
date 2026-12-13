extends Control

var ammo = 1
var enemy_ammo = 1
var your_wins = 0
var enemy_wins = 0
var match_over = false

# the enemy remembers what you do
var single_count = 0
var double_count = 0
var head_count = 0
var single_shield_count = 0
var double_shield_count = 0
var head_shield_count = 0

# where the cowboys stand, so they go back here after shaking
var you_start
var enemy_start


func _ready():
	you_start = %YouSprite.position
	enemy_start = %EnemySprite.position

	# button colours
	color_button(%ReloadButton, Color("6b7f2a"))
	color_button(%SingleButton, Color("a63d2a"))
	color_button(%DoubleButton, Color("a63d2a"))
	color_button(%HeadButton, Color("a63d2a"))
	color_button(%BazookaButton, Color("a63d2a"))
	color_button(%SingleShieldButton, Color("4a6b82"))
	color_button(%DoubleShieldButton, Color("4a6b82"))
	color_button(%HeadShieldButton, Color("4a6b82"))
	color_button(%RestartButton, Color("c9902a"))

	# wood panel at the bottom
	var wood = StyleBoxFlat.new()
	wood.bg_color = Color("5a3a22")
	wood.border_width_top = 6
	wood.border_color = Color("3a2412")
	%BottomPanel.add_theme_stylebox_override("panel", wood)

	%ReloadButton.pressed.connect(_on_reload_button_pressed)
	%SingleButton.pressed.connect(_on_single_button_pressed)
	%DoubleButton.pressed.connect(_on_double_button_pressed)
	%HeadButton.pressed.connect(_on_head_button_pressed)
	%BazookaButton.pressed.connect(_on_bazooka_button_pressed)
	%SingleShieldButton.pressed.connect(_on_single_shield_button_pressed)
	%DoubleShieldButton.pressed.connect(_on_double_shield_button_pressed)
	%HeadShieldButton.pressed.connect(_on_head_shield_button_pressed)
	%RestartButton.pressed.connect(_on_restart_button_pressed)

	%RestartButton.visible = false
	update_labels()

	# background music, loops forever
	var music = load("res://sounds/music.ogg")
	music.loop = true
	%Music.stream = music
	%Music.play()


func make_box(color):
	var box = StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(6)
	box.set_border_width_all(3)
	box.border_color = color.darkened(0.45)
	box.content_margin_left = 12
	box.content_margin_right = 12
	return box


func color_button(button, color):
	button.add_theme_stylebox_override("normal", make_box(color))
	button.add_theme_stylebox_override("hover", make_box(color.lightened(0.15)))
	button.add_theme_stylebox_override("pressed", make_box(color.darkened(0.2)))
	button.add_theme_stylebox_override("disabled", make_box(color.darkened(0.55)))
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	button.add_theme_color_override("font_color", Color("fbe9c8"))
	button.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.35))
	button.add_theme_font_size_override("font_size", 18)
	button.custom_minimum_size.y = 52


func update_labels():
	%ScoreLabel.text = "You " + str(your_wins) + "  -  " + str(enemy_wins) + " Enemy"
	%AmmoLabel.text = "Ammo: " + str(ammo)
	%EnemyAmmoLabel.text = "Ammo: " + str(enemy_ammo)
	draw_bullets(%YourPips, ammo)
	draw_bullets(%EnemyPips, enemy_ammo)

	# grey out the stuff you cant afford
	%ReloadButton.disabled = match_over
	%SingleButton.disabled = match_over or ammo < 1
	%DoubleButton.disabled = match_over or ammo < 2
	%HeadButton.disabled = match_over or ammo < 3
	%BazookaButton.disabled = match_over or ammo < 5
	%SingleShieldButton.disabled = match_over
	%DoubleShieldButton.disabled = match_over
	%HeadShieldButton.disabled = match_over


# little bullet pictures for ammo
func draw_bullets(box, count):
	for child in box.get_children():
		child.queue_free()
	for i in min(count, 10):
		var bullet = TextureRect.new()
		bullet.texture = load("res://art/bullet.png")
		bullet.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bullet.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		bullet.custom_minimum_size = Vector2(15, 30)
		box.add_child(bullet)


# how much ammo each action costs
func get_cost(action):
	if action == "single":
		return 1
	if action == "double":
		return 2
	if action == "head":
		return 3
	if action == "bazooka":
		return 5
	return 0


func is_attack(action):
	return get_cost(action) > 0


# true if the attack actually hits the other guy
func is_hit(attack, defence):
	if not is_attack(attack):
		return false
	# both shooting, bigger shot wins (same shot = nothing happens)
	if is_attack(defence):
		return get_cost(attack) > get_cost(defence)
	if attack == "single" and defence == "single_shield":
		return false
	if attack == "double" and defence == "double_shield":
		return false
	if attack == "head" and defence == "head_shield":
		return false
	# bazooka has no shield
	return true


func nice_name(action):
	if action == "reload":
		return "Reload"
	if action == "single":
		return "Single Shot"
	if action == "double":
		return "Double Shot"
	if action == "head":
		return "Headshot"
	if action == "bazooka":
		return "BAZOOKA"
	if action == "single_shield":
		return "Single Shield"
	if action == "double_shield":
		return "Double Shield"
	return "Head Shield"


# who is "you" or "enemy"
func get_picture(who, action):
	var pose = "reload"
	if action == "bazooka":
		pose = "bazooka"
	elif is_attack(action):
		pose = "shoot"
	elif action.ends_with("shield"):
		pose = "shield"
	return load("res://art/" + who + "_" + pose + ".png")


# goes red and shakes when hit
func hit_effect(sprite, start):
	sprite.modulate = Color(2, 0.5, 0.5)
	var fade = create_tween()
	fade.tween_property(sprite, "modulate", Color.WHITE, 0.5)
	var shake = create_tween()
	for i in 4:
		shake.tween_property(sprite, "position", start + Vector2(randf_range(-8, 8), 0), 0.04)
	shake.tween_property(sprite, "position", start, 0.04)


# kicks back a bit when shooting. dir is 1 for me and -1 for the enemy
func recoil(sprite, start, dir):
	sprite.position = start + Vector2(-10 * dir, 0)
	var tween = create_tween()
	tween.tween_property(sprite, "position", start, 0.15)


# the enemy picks the shot you block the least
func pick_shot():
	var best = "single"
	var lowest = single_shield_count
	if enemy_ammo >= 2 and double_shield_count < lowest:
		best = "double"
		lowest = double_shield_count
	if enemy_ammo >= 3 and head_shield_count < lowest:
		best = "head"
		lowest = head_shield_count

	# 30% of the time just random so hes not too predictable
	if randi() % 100 < 30:
		var options = ["single"]
		if enemy_ammo >= 2:
			options.append("double")
		if enemy_ammo >= 3:
			options.append("head")
		return options.pick_random()
	return best


# the enemy shields against the shot you use the most
func pick_shield():
	var best = "single_shield"
	var highest = single_count
	# dont care about shots i cant even afford
	if ammo >= 2 and double_count > highest:
		best = "double_shield"
		highest = double_count
	if ammo >= 3 and head_count > highest:
		best = "head_shield"
		highest = head_count

	if randi() % 100 < 30:
		return ["single_shield", "double_shield", "head_shield"].pick_random()
	return best


func get_enemy_action():
	var roll = randi() % 100   # 0 to 99

	# he has 5 ammo so he probably bazookas
	if enemy_ammo >= 5 and roll < 80:
		return "bazooka"

	# i have 5 ammo so he tries to shoot first
	if ammo >= 5 and enemy_ammo >= 1:
		return pick_shot()

	# i cant shoot so hes safe
	if ammo == 0:
		if enemy_ammo >= 1 and roll < 60:
			return pick_shot()
		return "reload"

	# he has nothing so reload or shield
	if enemy_ammo == 0:
		if roll < 50:
			return "reload"
		return pick_shield()

	# otherwise mix it up
	if roll < 35:
		return "reload"
	if roll < 70:
		return pick_shot()
	return pick_shield()


func play_round(action):
	if match_over:
		return

	if get_cost(action) > ammo:
		%ResultLabel.text = "Aw Naw! Not enough ammo!"
		return

	# enemy decides BEFORE counting so he cant see this rounds move
	var enemy_action = get_enemy_action()
	if action == "single":
		single_count += 1
	if action == "double":
		double_count += 1
	if action == "head":
		head_count += 1
	if action == "single_shield":
		single_shield_count += 1
	if action == "double_shield":
		double_shield_count += 1
	if action == "head_shield":
		head_shield_count += 1

	ammo -= get_cost(action)
	enemy_ammo -= get_cost(enemy_action)
	if action == "reload":
		ammo += 1
	if enemy_action == "reload":
		enemy_ammo += 1

	%YourMoveLabel.text = nice_name(action)
	%EnemyMoveLabel.text = nice_name(enemy_action)
	%YouSprite.texture = get_picture("you", action)
	%EnemySprite.texture = get_picture("enemy", enemy_action)
	# sounds for both moves
	%YouSound.stream = load("res://sounds/" + action + ".wav")
	%YouSound.play()
	%EnemySound.stream = load("res://sounds/" + enemy_action + ".wav")
	%EnemySound.play()

	if is_attack(action):
		recoil(%YouSprite, you_start, 1)
	if is_attack(enemy_action):
		recoil(%EnemySprite, enemy_start, -1)

	var you_dead = is_hit(enemy_action, action)
	var enemy_dead = is_hit(action, enemy_action)

	var text = "Nobody got hit."
	var color = Color.WHITE
	if you_dead:
		text = "You ded!"
		color = Color("ff8a7a")
		enemy_wins += 1
		%YouSprite.texture = load("res://art/you_dead.png")
		hit_effect(%YouSprite, you_start)
		ammo = 1
		enemy_ammo = 1
	elif enemy_dead:
		text = "Enemy ded!"
		color = Color("a8f08a")
		your_wins += 1
		%EnemySprite.texture = load("res://art/enemy_dead.png")
		hit_effect(%EnemySprite, enemy_start)
		ammo = 1
		enemy_ammo = 1
	elif is_attack(action) and is_attack(enemy_action):
		text = "Shots cancelled out!"

	# check if someone won the match (hopefully its me lmao)
	if your_wins >= 2:
		text += "\nYOU WIN THE MATCH!"
		match_over = true
	elif enemy_wins >= 2:
		text += "\nYOU LOSE THE MATCH!"
		match_over = true

	if match_over:
		%RestartButton.visible = true

	%ResultLabel.text = text
	%ResultLabel.add_theme_color_override("font_color", color)
	update_labels()


# ts runs when you press the play again button
func _on_restart_button_pressed():
	ammo = 1
	enemy_ammo = 1
	your_wins = 0
	enemy_wins = 0
	match_over = false
	%RestartButton.visible = false
	%ResultLabel.text = "Pick a move"
	%ResultLabel.add_theme_color_override("font_color", Color.WHITE)
	%YourMoveLabel.text = ""
	%EnemyMoveLabel.text = ""
	%YouSprite.texture = load("res://art/you_idle.png")
	%EnemySprite.texture = load("res://art/enemy_idle.png")
	update_labels()

func _on_reload_button_pressed():
	play_round("reload")

func _on_single_button_pressed():
	play_round("single")

func _on_double_button_pressed():
	play_round("double")

func _on_head_button_pressed():
	play_round("head")

func _on_bazooka_button_pressed():
	play_round("bazooka")

func _on_single_shield_button_pressed():
	play_round("single_shield")

func _on_double_shield_button_pressed():
	play_round("double_shield")

func _on_head_shield_button_pressed():
	play_round("head_shield")
