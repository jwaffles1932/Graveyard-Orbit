# Graveyard Orbit – Design & Task Document

> **Note:** The checkboxes below are for **reference only**. Progress should be tracked via **GitHub Issues** and the **Project Board**. They are not interactive in this Markdown file.

==================================================
<details>
<summary>🕹 Mechanics</summary>
==================================================

### Player Mechanics
- [ ] Player State Machine: Idle, movement, attack, jump, etc. → Jordan Sierp
- [ ] Player has a health system
- [ ] Hit Detection
- [ ] Movement System (Directional, Jump, Dash/Double Jump, Slide/Crouch)
- [ ] Aiming System
- [ ] Game Over / Death State

---

### Enemy Mechanics / Stats
- [ ] Enemy State Machine: Idle, follow, attack, etc. → Jordan Sierp
- [ ] Resistance & Vulnerability System
- [ ] Standard Enemy
- [ ] Crawler
- [ ] Sniper
- [ ] Armored Tank
- [ ] Shielded Enemy
- [ ] Flying Enemy
- [ ] AI Tracking / Pathfinding
- [ ] Ranged Tactical Positioning

---

### Weapon Mechanics / Stats
- [ ] Weapon Swapping
- [ ] Sword Implementation
- [ ] Shotgun Implementation
- [ ] Rifle / Sniper Implementation
- [ ] Damage Balancing
- [ ] Knockback System

---

### Projectile Mechanics
- [ ] Projectile Spawning
- [ ] Projectile Collision Detection
- [ ] Damage Falloff (Shotgun)
- [ ] Projectile Deflection (Shielded Enemy)

---

### Enemy Spawning
- [ ] Spawn Logic
- [ ] Enemy Count Tracking
- [ ] Spawn Locations

---

### Wave Management
- [ ] Wave Counter
- [ ] Difficulty Scaling
- [ ] Arena Effects (e.g., zero gravity, debuffs)
- [ ] Wave Start Sound Queue

</details>

==================================================
<details>
<summary>🖥 UI</summary>
==================================================

### Player UI
- [ ] Player Health Display
- [ ] Weapon Indicator
- [ ] Damage Feedback

---

### Enemy UI
- [ ] Enemy Health Indicators (if applicable)

---

### Level / Gamestate UI
- [ ] Current Wave Display
- [ ] Enemies Remaining Counter
- [ ] Score System (if implemented)

---

### Menus
- [ ] Main Menu
- [ ] Pause Menu
- [ ] Game Over Screen

---

### Transition Screens
- [ ] Wave Transition Screen
- [ ] Intro / Story Screen

</details>

==================================================
<details>
<summary>🔊 Audio</summary>
==================================================

### Music
- [ ] Background Music
- [ ] Combat Music
- [ ] Menu Music

---

### Sound Effects
- [ ] Player Attack Sounds
- [ ] Enemy Attack Sounds
- [ ] Enemy Death Sounds
- [ ] Player Damage Sounds
- [ ] UI Interaction Sounds
- [ ] Pickup Sounds

</details>

==================================================
<details>
<summary>🎨 Animations & Pixel Art</summary>
==================================================

### Player Animations / Sprites
- [ ] Idle
- [ ] Movement
- [ ] Attack
- [ ] Jump
- [ ] Death

---

### Enemy Animations / Sprites
- [ ] Standard Enemy
- [ ] Crawler
- [ ] Sniper
- [ ] Armored Tank
- [ ] Shielded Enemy
- [ ] Flying Enemy

---

### Level Tilesets
- [ ] Arena Base Tiles
- [ ] Platform Tiles
- [ ] Hazard Tiles

---

### Pickup Item Animations / Sprites
- [ ] Health Pickup
- [ ] Powerup Pickup
- [ ] Special Weapon Pickup

---

### Weapon Sprites
- [ ] Sword
- [ ] Shotgun
- [ ] Rifle / Sniper
> **Note:** Separate weapon sprites may not be necessary if weapons are fully integrated into player animations.

---

### UI Elements / Textures
- [ ] Health Bar Assets
- [ ] Wave Counter Assets
- [ ] Menu UI Assets

---

### Text Fonts
- [ ] Primary Font
- [ ] Stylized / Title Font

---

### Shaders
- [ ] Damage Flash
- [ ] Arena Effects Shader
- [ ] Lighting Effects (Optional)

---

### Other Assets
- [ ] Background Art
- [ ] Environmental Props

</details>

==================================================
<details>
<summary>🏗 Level Design</summary>
==================================================

### Tutorial Levels / Test Levels
- [ ] Basic level for testing mechanics

---

### Main Levels
- [ ] Final Arena Layout
- [ ] Hazard Placement
- [ ] Pickup Placement

</details>

==================================================
<details>
<summary>✅ QA</summary>
==================================================

### Needs Testing
- [ ] Player Movement
- [ ] Combat Balance
- [ ] Enemy AI Behavior
- [ ] Wave Scaling
- [ ] Arena Effects
- [ ] Performance / Optimization

---

### Bugs
- [ ] (Add known bugs here)

</details>
