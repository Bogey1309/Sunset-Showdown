extends Control

var ammo = 1
var enemy_ammo = 1

func _ready():
	update_labels()

func update_labels():
	$AmmoLabel.text = "Your ammo: " + str(ammo)
	$EnemyAmmoLabel.text = "Enemy ammo: " + str(enemy_ammo)

# hwo much ammo each shot costs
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

# returns true if the attack hits (the defence dont block it)
func is_hit(attack, defence):
	if attack == "single" and defence != "single_shield":
		return true
	if attack == "double" and defence != "double_shield":
		return true
	if attack == "head" and defence != "head_shield":
		return true
	if attack == "bazooka":
		return true
	return false

# the enemy guy picks a random move he can use
func get_enemy_action():
	var options = ["reload", "single_shield", "double_shield", "head_shield"]
	if enemy_ammo >= 1:
		options.append("single")
	if enemy_ammo >= 2:
		options.append("double")
	if enemy_ammo >= 3:
		options.append("head")
	if enemy_ammo >= 5:
		options.append("bazooka")
	return options.pick_random()

# ts runs every time i press any action button
func play_round(action):
	if get_cost(action) > ammo:
		$ResultLabel.text = "Not enough ammo!"
		return

	var enemy_action = get_enemy_action()

	var you_dead = is_hit(enemy_action, action)
	var enemy_dead = is_hit(action, enemy_action)

	if action == "reload":
		ammo += 1
	ammo -= get_cost(action)
	if enemy_action == "reload":
		enemy_ammo += 1
	enemy_ammo -= get_cost(enemy_action)

	var text = "You: " + action + "  |  Enemy: " + enemy_action
	if you_dead and enemy_dead:
		text += "\nBoth hit! Round continues."
	elif you_dead:
		text += "\nYou died!"
		ammo = 1
		enemy_ammo = 1
	elif enemy_dead:
		text += "\nEnemy died!"
		ammo = 1
		enemy_ammo = 1
	$ResultLabel.text = text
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
