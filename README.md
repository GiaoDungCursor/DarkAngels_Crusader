# DarkAngels: Crusader 🛡️⚔️

A turn-based tactical strategy game built with **Flutter** and the **Flame Engine**. 

Command an elite squad of Space Marines through intense grid-based combat. Manage your Command Points (CP), utilize directional cover, secure strategic objectives, and call in reinforcements via thrilling Orbital Drops!

![Project Setup](https://img.shields.io/badge/Made_with-Flutter_%26_Flame-02569B?style=for-the-badge&logo=flutter&logoColor=white)

## ✨ Key Features

* **Tactical Grid Combat:** Engage in deep, turn-based warfare where positioning is everything.
* **Smart Environment:** Utilize directional cover mechanics (indicated by shield icons) to protect your Marines.
* **Threat Preview & Intent:** The movement system automatically calculates threat levels (Safe, Warning, Danger) based on enemy reach. Enemies also telegraph their intended targets before activating!
* **Orbital Drop Reinforcements:** Establish Tactical Beacons mid-battle to call down reserve Marines directly onto the front lines, complete with cinematic camera cutscenes.
* **Dynamic Objectives:** Complete varying mission types including Survival, Base Destruction, Elimination, and Extraction across uniquely designed maps (e.g., 3-lane choke-point setups).

## 🚀 Getting Started & Installation

### Prerequisites
Before you begin, ensure you have the following installed on your machine:
* [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.38.10 is used by CI; Dart 3.10.4 or newer is required)
* An IDE with Flutter support (like VS Code, Android Studio, or IntelliJ IDEA)

### How to Run Locally

1. **Clone the repository:**
   ```bash
   git clone https://github.com/GiaoDungCursor/DarkAngels_Crusader.git
   ```

2. **Navigate to the project directory:**
   ```bash
   cd DarkAngels_Crusader
   ```

3. **Fetch dependencies:**
   ```bash
   flutter pub get
   ```

4. **Run the game:**
   * **For Windows (Recommended for Desktop experience):**
     ```bash
     flutter run -d windows
     ```
   * **For Web:**
     ```bash
     flutter run -d chrome
     ```
   * **For Mobile (Android/iOS):**
     Ensure your emulator is running or device is connected, then run:
     ```bash
     flutter run
     ```

## 🎮 How to Play
* **Marine Phase:** Select a Marine, choose an Action (Move, Shoot, Melee, Overwatch, Deploy Beacon), and click on the grid to execute. Pay attention to your Command Points (CP) when using special abilities!
* **Enemy Phase:** Watch out for the red dashed lines! Enemies will telegraph their intent before moving and attacking.
* **Win Conditions:** Keep an eye on the Objective Bar at the top of the screen to know exactly what needs to be done to achieve Victory.

---
*For the Emperor!*

## Visual rebuild

The campaign interface now uses a shared forest-green, brass, and ivory theme,
bundled fonts, and responsive layouts. Existing game artwork is reused.

- New menu, strategium, mission selection, and mission-specific briefing.
- Quick Deploy enters the first battlefield directly.
- Commands sit below the battlefield. The squad panel becomes a drawer on narrow screens.
- Health and AP indicators, damage feedback, camera bounds, fit-to-map, and focus controls.
- Rejected orders no longer play successful attack effects.
- Armory equipment carries into the next mission.
- Repeated Overwatch and abilities without AP are rejected.
- Grid pathfinding and threat getters are evaluated once per frame.

### Controls

| Input | Action |
| --- | --- |
| 1–9 / Tab | Select a brother / next brother with AP |
| Q / W / E / R | Move / shoot / melee / ability |
| O / B / X | Overwatch / deploy beacon / plant bomb |
| F | Focus selected brother |
| Space | End squad turn |
| Escape | Pause |
| Middle mouse drag / touch drag | Pan |
| Mouse wheel | Zoom |

### Review builds

The **Crusade build and review** workflow runs on pull requests and can be started
manually. It analyzes Dart, runs the gameplay and responsive UI tests, and builds
Windows and web artifacts. The Windows download must be extracted in full;
keep its DLLs and data directory beside the executable.

UI tests render real Flutter screens into the **crusade-ui-review** artifact at
desktop, portrait, and compact landscape sizes. To run locally:

```bash
flutter pub get --enforce-lockfile
flutter analyze --no-fatal-infos
flutter test --reporter expanded
flutter build windows --release
```

Settings apply to the current app session. This change does not introduce campaign
save files or replace the existing sprites with 3D assets. Font licensing is in
assets/fonts/LICENSE-DejaVu.txt.
