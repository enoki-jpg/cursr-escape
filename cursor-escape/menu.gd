extends Control

func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var shop = Button.new()
	shop.text = "SHOP"
	shop.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	shop.pressed.connect(open_shop)
	$VBoxContainer.add_child(shop)

func _on_start_pressed():
	var choice = Cards.new()
	add_child(choice)
	choice.setup("Pick your difficulty", ["EASY", "NORMAL", "HARD"])
	var i = await choice.picked

	var main = load("res://main.gd")
	main.gap = [60, 30, 12][i]
	main.hit = [20, 30, 40][i]

	var how = Cards.new()
	add_child(how)
	how.setup("Click green, then reach yellow.\nYour old runs come back as ghosts.\nDon't touch them or the walls!", ["Got it!"])
	await how.picked
	get_tree().change_scene_to_file("res://main.tscn")

func open_shop():
	var items = [["Green", 5, Color(0.3, 1, 0.4)], ["Gold", 25, Color(1, 0.8, 0.1)], ["Shiny", 40, Color(2, 2, 2)], ["Ice", 10, Color(0.4, 0.8, 1)], ["Lava", 15, Color(1, 0.3, 0.1)], ["Shadow", 20, Color(0.2, 0.2, 0.3)]]
	seed(Time.get_date_string_from_system().hash())
	items.shuffle()
	randomize()

	var owned = Save.read("owned", [])
	var coins = Save.read("coins", 0)
	var labels = []
	for thing in items.slice(0, 3):
		var price = "owned" if thing[0] in owned else "%d coins" % thing[1]
		labels.append(thing[0] + "\n" + price)
	labels.append("Back")

	var cards = Cards.new()
	add_child(cards)
	cards.setup("Today's shop    Coins: %d" % coins, labels)
	var i = await cards.picked
	if i == 3:
		return

	var item = items[i]
	if not item[0] in owned and coins >= item[1]:
		Save.write("coins", coins - item[1])
		owned.append(item[0])
		Save.write("owned", owned)
	if item[0] in owned:
		Save.write("color", item[2])
	open_shop()
