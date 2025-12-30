# Bug Reproduction: transfer() stack_count_limit Issue

Minimal reproduction project for a bug in `rubonnek.inventory_manager` v1.2.2

## Bug Summary

The `transfer()` method incorrectly validates `stack_count_limit` against the **source** inventory instead of the **destination** inventory, preventing valid transfers when the source has reached its limit.

## Setup Instructions

### 1. Install the Plugin

Download and install `rubonnek.inventory_manager` v1.2.2:

**Option A - From Source:**
```bash
git clone https://github.com/Rubonnek/inventory-manager.git
cd inventory-manager
git checkout v1.2.2  # Or the commit for v1.2.2
cp -r addons/rubonnek.inventory_manager /path/to/this/project/addons/
```

**Option B - Manual:**
1. Download the plugin from: https://github.com/Rubonnek/inventory-manager
2. Extract the `addons/rubonnek.inventory_manager/` folder to this project's `addons/` directory

### 2. Enable the Plugin

1. Open this project in Godot 4.5.1 (or compatible version)
2. Go to: **Project → Project Settings → Plugins**
3. Enable **"Inventory Manager Viewer"**

## Run the Demo

1. Press **F5** to run the project (or click the Play button)
2. Click the **"Run Bug Test"** button
3. Observe the console output and on-screen messages

## Expected Behavior

When transferring items with `stack_count_limit` set, the validation should check if the **destination** inventory can accept more stacks, not the source.

## Actual Behavior (Bug)

The `transfer()` method checks the **source** inventory's stack count, causing transfers to fail even when the destination has space.

**Console Warning You'll See:**
```
InventoryManager: Attempted partial item amount transfer on item id (1) from slot '0' to slot '1' 
but this transfer violates the item's maximum stack count (10). 
After the transfer the stack count would have been 11. Ignoring call.
```

## Technical Details

**Bug Location:**
- File: `addons/rubonnek.inventory_manager/runtime/inventory_manager.gd`
- Lines: 463-467

**Problematic Code:**
```gdscript
var current_stack_count : int = _m_item_stack_count_tracker[first_item_id]  # Source inventory!
var max_stack_count : int = _m_item_registry.get_stack_count(first_item_id)
var is_stack_count_limited : bool = _m_item_registry.is_stack_count_limited(first_item_id)
if is_stack_count_limited and current_stack_count + 1 > max_stack_count:
    push_warning("...violates the item's maximum stack count...")
    return
```

## Workaround

Use `remove()` + `add()` instead of `transfer()` for cross-inventory moves:

```gdscript
var removed = chest_inventory.remove(ITEM_ID, 1)
if not removed:
    var excess = player_inventory.add(ITEM_ID, 1)
    # Handle excess if needed
```

## Related Issue

GitHub Issue: [Link will be added after submission]

## Project Structure

```
bug_reproduction_demo/
├── project.godot           # Godot project file
├── bug_demo.gd             # Main script demonstrating the bug
├── bug_demo.tscn           # Scene with UI for testing
├── README.md               # This file
└── addons/                 # (You need to add the plugin here)
    └── rubonnek.inventory_manager/
```

## Environment

- **Plugin Version**: 1.2.2
- **Godot Version**: 4.5.1 (compatible with 4.3+)
- **OS**: Windows 11 (tested), should work on all platforms

## License

This reproduction project is provided as-is for bug reporting purposes.
