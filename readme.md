# 🏎️ ESX RC Bandito (Advanced Physics)

An immersive, RC Bandito script for FiveM (ESX Legacy).

![Aperçu du Script](./preview.gif)

## ✨ Features

* **🏎️ Physics-Based Driving:** Uses torque and force application instead of simple velocity setting. The car reacts to terrain, gravity, and inertia.
* **📶 Dynamic Signal System:**
    * Visual line drawn between the controller and the RC Car.
    * **Green:** Excellent Signal (< 20m).
    * **Orange:** Medium Signal (20m - 40m).
    * **Red:** Weak Signal (40m - 50m).
    * **Grey:** **SIGNAL LOST** (> 50m).
* **📡 Range Limitation:** If the car goes beyond 50m, controls are disabled until the player moves closer.
* **🚀 Jump Mechanic:** Press `Space` to make the RC Car jump (only works when wheels are on the ground).
* **🎥 Camera System:** Toggle between Player View and RC Car View (GoPro style).
* **🎭 Immersive Animations:**
    * Player performs a "placing object" animation before the car spawns.
    * Player holds a physical remote controller prop (`prop_controller_01`).
    * Realistic two-handed control animation.
* **🔒 Safety & Anti-Grief:**
    * Player attacks and jumping are disabled while controlling the RC Car.
    * **Pickup Limit:** You must be within 2 meters of the car to pick it up.

## 📋 Requirements

* [es_extended](https://github.com/esx-framework/esx_core) (Legacy)

## ⚙️ Installation

1.  **Download** the resource and place it in your `resources` folder.
2.  **Add the item** to `ox_inventory/data/items.lua`:

```lua
['rcbandito'] = {
    label = 'RC Bandito',
    weight = 2000,
    stack = false,
    close = true,
    description = "A remote-controlled car with advanced handling.",
},

```

3. **Add to server.cfg**:
```cfg
ensure esx_rcbandito

```



## 🎮 Controls

| Key | Action |
| --- | --- |
| **Arrow Up** | Accelerate |
| **Arrow Down** | Brake / Reverse |
| **Arrow Left/Right** | Steer |
| **Space** | Jump |
| **C** | Toggle Camera View |
| **X** | Pick up / Stop (Must be close) |

## 🔧 Configuration

You can adjust the driving physics and limits in the configuration file:

```lua
Config = {}

Config.torque = 0.3             -- Acceleration power (Engine torque)
Config.steeringSmoothness = 3.0 -- Steering handling smoothness (Lower is snappier)
Config.maxSteeringAngle = 30.0  -- Maximum wheel angle
Config.jumpForce = 6.0          -- Jump power (Space bar)
Config.maxSpeed = 20.0          -- Maximum speed limit (km/h)

```