extends Control

var ammo = 1
var enemy_ammo = 1
var your_wins = 0       
var enemy_wins = 0      
var match_over = false  

func _ready():
	$RestartButton.visible = false  
	update_labels()

func update_labels():
	$AmmoLabel.text = "Your ammo: " + str(ammo)
	$EnemyAmmoLabel.text = "Enemy ammo: " + str(enemy_ammo)
	$ScoreLabel.text = "You " + str(your_wins) + " - " + str(enemy_wins) + " Enemy"  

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

# this should return as true if the attack hits (the guys defence doesnt block it)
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

# the enemy dude picks a random move he can afford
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


func play_round(action):
	if match_over:  
		return 

	if get_cost(action) > ammo:
		$ResultLabel.text = "Aw Naw! Not enough ammo!"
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
		text += "\nBoth got hit! Round continues."
	elif you_dead:
		text += "\nYou ded!"
		enemy_wins += 1  
		ammo = 1
		enemy_ammo = 1
	elif enemy_dead:
		text += "\nEnemy ded!"
		your_wins += 1  # just added
		ammo = 1
		enemy_ammo = 1

	#  check if someone won the match (hopefully its me lmao)
	if your_wins >= 2:
		text += "\nYOU WIN THE MATCH!"
		match_over = true
	elif enemy_wins >= 2:
		text += "\nYOU LOSE THE MATCH!"
		match_over = true

	if match_over:
		$RestartButton.visible = true

	$ResultLabel.text = text
	update_labels()

# ts runs when you press the play again button
func _on_restart_button_pressed():
	ammo = 1
	enemy_ammo = 1
	your_wins = 0
	enemy_wins = 0
	match_over = false
	$RestartButton.visible = false
	$ResultLabel.text = "Pick a move"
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
