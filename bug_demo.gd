extends Node
## Minimal reproduction of the stack_count_limit bug in transfer()
## Plugin: rubonnek.inventory_manager v1.2.2

var chest_inventory: InventoryManager
var item_registry: ItemRegistry

const ITEM_ID = 1
const STACK_CAPACITY = 1
const STACK_COUNT_LIMIT = 10

@onready var output_label: Label = $UI/VBoxContainer/ScrollContainer/OutputLabel
@onready var test_button: Button = $UI/VBoxContainer/TestButton


func _ready() -> void:
	test_button.pressed.connect(_on_test_button_pressed)
	_log("=== Bug Reproduction Demo ===")
	_log("Plugin: rubonnek.inventory_manager v1.2.2")
	_log("Godot: %s" % Engine.get_version_info().string)
	_log("\nClick 'Run Bug Test' to reproduce the issue\n")


func _on_test_button_pressed() -> void:
	output_label.text = ""
	_run_bug_test()


func _run_bug_test() -> void:
	# Setup inventory
	_log("=== SETUP ===")
	item_registry = ItemRegistry.new()
	item_registry.add_item(ITEM_ID, "Test Sword", "A test item", null, STACK_CAPACITY, STACK_COUNT_LIMIT)
	
	chest_inventory = InventoryManager.new(item_registry)
	
	_log("Item configuration:")
	_log("  - stack_capacity: %d (max 1 item per slot)" % STACK_CAPACITY)
	_log("  - stack_count_limit: %d (max 10 stacks total)" % STACK_COUNT_LIMIT)
	
	# Step 1: Add 10 items
	_log("\n=== STEP 1: Add Items ===")
	_log("Adding 10 items...")
	
	var added_count = 0
	for i in range(10):
		var excess = chest_inventory.add(ITEM_ID, 1)
		if excess == null:
			added_count += 1
		else:
			_log("Failed at item #%d" % (i+1))
			break
	
	_log("Added: %d items (expected 10)" % added_count)
	
	if added_count >= 10:
		_log("\n=== STEP 2: Test transfer() Bug ===")
		_log("Attempting transfer(0, 1, 1)")
		chest_inventory.transfer(0, 1, 1)
		_log("Check console for warning about stack limit violation")
	else:
		_log("\nCould not add 10 items - plugin has issues with stack_count_limit")


func _log(message: String) -> void:
	print(message)
	output_label.text += message + "\n"
