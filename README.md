# Grow A Farm - Roblox Game

A comprehensive farming simulation game for Roblox where players can plant crops, harvest produce, buy equipment, and grow their farming empire!

## Features

### Core Gameplay
- **Planting System**: Plant various crops with different growth times and values
- **Harvesting**: Collect mature crops for coins
- **Equipment**: Purchase tools and vehicles to improve farming efficiency
- **Progression**: Unlock new seeds, equipment, and farm expansions

### Plants & Crops
| Category | Plants | Growth Time | Base Value |
|----------|--------|-------------|------------|
| Basic | Wheat, Corn, Carrots, Potatoes | 30s-2min | $5-$25 |
| Intermediate | Tomatoes, Peppers, Onions, Lettuce | 2-5min | $30-$75 |
| Advanced | Strawberries, Watermelon, Pumpkin | 5-10min | $100-$250 |
| Premium | Golden Wheat, Crystal Corn, Rainbow Vegetables | 15-30min | $500-$2000 |
| Legendary | Money Tree, Diamond Melon, Cosmic Crops | 1-2hr | $5000-$25000 |

### Equipment
- **Hand Tools**: Rake, Shovel, Hoe, Watering Can
- **Power Tools**: Sprinkler Systems, Auto-Harvesters
- **Vehicles**: Tractor, Combine Harvester, Crop Duster
- **Upgrades**: Speed boosts, yield multipliers, auto-collectors

### Events System
- **Seasonal Events**: Spring Planting Festival, Summer Harvest, Fall Festival, Winter Wonderland
- **Limited Edition Items**: Event-exclusive seeds, equipment, and cosmetics
- **Special Challenges**: Time-limited objectives with unique rewards

## Project Structure

```
src/
├── server/           # Server-side scripts
│   ├── Services/     # Core game services
│   ├── Handlers/     # Event handlers
│   └── init.server.lua
├── client/           # Client-side scripts
│   ├── Controllers/  # UI and input controllers
│   └── init.client.lua
├── shared/           # Shared modules
│   ├── Data/         # Game data definitions
│   ├── Utils/        # Utility functions
│   └── Constants.lua
└── gui/              # UI components
    ├── HUD/          # Heads-up display
    ├── Shop/         # Shop interface
    └── Inventory/    # Inventory interface
```

## Installation

1. Install [Rojo](https://rojo.space/)
2. Clone this repository
3. Run `rojo serve` in the project directory
4. Connect Roblox Studio to Rojo

## Development

### Building
```bash
rojo build -o GrowAFarm.rbxlx
```

### Serving (Live Sync)
```bash
rojo serve
```

## Game Systems

### Data Persistence
- Player progress saved via DataStoreService
- Includes coins, inventory, equipment, farm plots, and statistics

### Economy
- Earn coins by selling harvested crops
- Spend coins on seeds, equipment, and upgrades
- Premium currency (Gems) for special items

### Multiplayer
- Visit friends' farms
- Trade crops and items
- Cooperative farming events

## License

This project is created for educational purposes.
