 # ⚡ KERNEL QUEST: The Last System

### A Story-Driven Operating System Simulation & Terminal Survival Game

<p align="center">
  <strong>Repair NEXUS. Save Meridian. One subsystem at a time.</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Bash-4.0%2B-4EAA25?style=for-the-badge&logo=gnubash&logoColor=white" alt="Bash">
  <img src="https://img.shields.io/badge/Platform-Linux-black?style=for-the-badge&logo=linux&logoColor=white" alt="Linux">
  <img src="https://img.shields.io/badge/Interface-Terminal-1f6feb?style=for-the-badge" alt="Terminal">
  <img src="https://img.shields.io/badge/Chapters-6-purple?style=for-the-badge" alt="Chapters">
  <img src="https://img.shields.io/badge/Algorithms-12-orange?style=for-the-badge" alt="Algorithms">
</p>

---

## 📌 Table of Contents

- [Overview](#-overview)
- [Project Highlights](#-project-highlights)
- [Game Features](#-game-features)
- [Algorithms Implemented](#-algorithms-implemented)
- [Game Chapters](#-game-chapters)
- [Technology Stack](#-technology-stack)
- [System Architecture](#-system-architecture)
- [Getting Started](#-getting-started)
- [How to Play](#-how-to-play)
- [Simulation Formulas](#-simulation-formulas)
- [Save System & Security](#-save-system--security)
- [Testing & Results](#-testing--results)
- [Known Limitations](#-known-limitations)
- [Future Improvements](#-future-improvements)
- [Academic Information](#-academic-information)
- [Contributors](#-contributors)

---

## 📖 Overview

**KERNEL QUEST: The Last System** is a story-driven, terminal-based survival game developed entirely in **Bash (4.0+)**. It transforms traditional Operating System laboratory algorithms into an interactive simulation experience across six narrative chapters.

### 🌆 The Story

The year is **2099**.

The city of Meridian depends on a powerful centralized system called **NEXUS**. Suddenly, a cascading system failure fractures its kernel, threatening the entire city.

You are the last root-access engineer.

Your mission is to enter kernel space, repair the broken subsystems, and restore the city's infrastructure using Operating System algorithms.

Every decision matters. Every algorithm has consequences.

**Can you restore NEXUS before the system collapses completely?**

### 🎯 Project Objective

The project aims to make Operating System concepts easier to understand through practical simulations, interactive decision-making, visual feedback, and game-based learning.

It combines:

- CPU Scheduling
- Contiguous Memory Allocation
- Fixed and Variable Partitioning
- Page Replacement Algorithms
- Player Progression and Game Mechanics
- Persistent Save/Load Management

> Built using pure Bash, ANSI escape sequences, and standard Linux utilities. No Python, C, Java, or ncurses is required for the terminal game.

---

## ✨ Project Highlights

| Highlight | Description |
|---|---|
| 🎮 Story-driven gameplay | Six chapters with a connected survival storyline |
| 🧠 OS simulation | Twelve core OS algorithms |
| 📊 Visual simulation | CPU Gantt charts and memory block visualization |
| ❤️ Player system | Health, energy, score, and achievements |
| 💾 Persistent progress | Atomic save/load with backup and validation |
| 🏆 Achievement system | Twelve unlockable achievements |
| ⚔️ Final Boss | Four mutation rounds with algorithmic challenges |
| 🌐 Offline dashboard | Separate browser-based interface |
| 🧪 Automated testing | Built-in self-test suite |

---

## 🎮 Game Features

### 1. Interactive Terminal Interface

- ANSI-based terminal styling.
- Dynamic menus and navigation.
- Typewriter text effects.
- Status bars and progress indicators.
- Scripted execution support.

### 2. Player Progression

| Attribute | Description |
|---|---|
| HP | Player health (0–100) |
| Energy | Available player energy (0–100) |
| Score | Performance-based scoring |
| Achievements | Twelve unlockable achievements |
| Fragments | Collected story fragments |
| Decisions | Recorded algorithm and strategy choices |

### 3. Multiple Game Modes

- **Story Mode:** Complete six chapters in sequence.
- **Practice Mode:** Experiment with algorithms without HP penalties.
- **Challenge Mode:** Solve randomly generated workloads.
- **Boss Mode:** Face four rounds of algorithm mutations.

### 4. Multiple Endings

Your final outcome depends on your performance, accumulated score, remaining HP, and decisions throughout the game.

---

## 🧠 Algorithms Implemented

The project covers four major areas of Operating System algorithm simulation.

### 1. CPU Scheduling

| Algorithm | Full Name | Approach |
|---|---|---|
| FCFS | First Come First Serve | Earliest arrival first |
| SJF | Shortest Job First | Shortest available burst |
| Priority | Priority Scheduling | Highest priority first |
| RR | Round Robin | Time-quantum-based execution |

**Features:**
- Completion Time (CT)
- Turnaround Time (TAT)
- Waiting Time (WT)
- Average TAT and WT
- CPU Idle Time
- Execution Gantt Chart

### 2. Memory Allocation

| Algorithm | Description |
|---|---|
| First Fit | Selects the first suitable memory block |
| Best Fit | Selects the smallest suitable memory block |
| Worst Fit | Selects the largest available memory block |

**Features:**
- Memory block allocation
- Process-to-block mapping
- Internal fragmentation calculation
- Unallocated process tracking

### 3. Memory Partitioning

| Method | Description |
|---|---|
| MFT | Multiple Fixed Partitioning |
| MVT | Multiple Variable Partitioning |

MFT uses predefined fixed-size partitions, whereas MVT dynamically creates, splits, and merges memory regions.

### 4. Page Replacement

| Algorithm | Description |
|---|---|
| FIFO | Replaces the oldest loaded page |
| LRU | Replaces the least recently used page |
| LFU | Replaces the least frequently used page |
| OPT | Uses future references to determine the theoretical minimum faults |

**Performance Metrics:**
- Page Hits
- Page Faults
- Hit Ratio
- Fault Ratio

---

## 📚 Game Chapters

The game contains six interconnected chapters.

| Chapter | Topic | Main Objective |
|---|---|---|
| Chapter 1 | CPU Scheduling | Repair the city's processing system |
| Chapter 2 | Memory Allocation | Restore efficient memory distribution |
| Chapter 3 | MFT & MVT | Choose the memory partitioning strategy |
| Chapter 4 | Page Replacement | Repair the virtual memory subsystem |
| Chapter 5 | Combined Challenge | Apply multiple OS algorithms together |
| Chapter 6 | Final Boss | Survive four algorithm mutation rounds |

### Difficulty Levels

Challenge Mode generates random workloads with three difficulty levels:

- 🟢 **Easy:** Basic simulation workloads.
- 🟡 **Medium:** Increased processes and complexity.
- 🔴 **Hard:** More demanding algorithmic scenarios.

---

## 🛠️ Technology Stack

| Technology | Purpose |
|---|---|
| Bash 4.0+ | Core programming language |
| ANSI Escape Sequences | Terminal colors and interface |
| `tput` | Terminal cursor and screen control |
| `awk` | Decimal calculations and comparisons |
| `stty` | Terminal state management |
| `sed`, `sort`, `tr` | Text processing |
| `mktemp` | Temporary file management |
| HTML | Separate offline browser dashboard |

---

## 🏗️ System Architecture

The project follows a **modular, router-driven architecture**. Its main loop manages screen navigation and dispatches chapters without relying on recursive screen calls.

### Project Directory Structure

```text
KERNEL-QUEST/
│
├── main.sh                 # Entry point and game router
├── config.sh               # Constants, themes and paths
├── utils.sh                # Validation and safe math
├── ui.sh                   # Terminal interface
├── player.sh               # Player state and achievements
├── save.sh                 # Save/load functionality
├── story.sh                # Storyline and endings
│
├── algorithms/
│   └──                    # 12 algorithm modules
│
├── chapters/
│   ├── chapter1.sh
│   ├── chapter2.sh
│   ├── chapter3.sh
│   ├── chapter4.sh
│   ├── chapter5.sh
│   └── chapter6.sh
│
├── web.sh                  # Browser launcher
├── web.html                # Offline web dashboard
│
├── data/
│   ├── savegame.txt
│   ├── decisions.txt
│   ├── achievements.txt
│   └── fragments.txt
│
└── README.md
```

---

## 🚀 Getting Started

### Prerequisites

Before running the project, ensure you have:

- Linux operating system or WSL.
- Bash 4.0 or higher.
- Standard Linux utilities:
  - `awk`
  - `sed`
  - `sort`
  - `tr`
  - `mktemp`
  - `tput`
  - `stty`

### Installation

**Step 1 — Clone the repository**

```bash
git clone https://github.com/reshad89/kernel-quest.git
```

**Step 2 — Navigate to the project**

```bash
cd kernel-quest
```

**Step 3 — Make the scripts executable**

```bash
chmod +x main.sh web.sh
```

**Step 4 — Launch the game**

```bash
./main.sh
```

### Run Automated Tests

```bash
./main.sh --selftest
```

### Launch the Offline Web Dashboard

```bash
./web.sh
```

Alternatively, open `web.html` directly in your browser.

> Note: The browser dashboard is a separate offline interface. It does not execute or communicate with the Bash game.

---

## 🕹️ How to Play

1. Launch the game using `./main.sh`.
2. Select **New Game** from the main menu.
3. Enter the story and read the prologue.
4. Choose an algorithm or memory strategy.
5. Observe the simulation results.
6. Earn points and restore city subsystems.
7. Complete all six chapters.
8. Face the final boss and unlock an ending.

### Controls

| Key | Action |
|---|---|
| `↑` / `↓` | Navigate menus |
| `W` / `S` | Menu navigation |
| `Enter` | Confirm selection |
| `S` | Toggle slow-motion mode |
| `Q` | Quit where available |

---

## 📐 Simulation Formulas

The project uses standard Operating System performance calculations.

### CPU Scheduling

**Turnaround Time**

```text
TAT = Completion Time - Arrival Time
```

**Waiting Time**

```text
WT = Turnaround Time - Burst Time
```

### Memory Management

**Internal Fragmentation**

```text
Internal Fragmentation = Block Size - Process Size
```

### Page Replacement

**Hit Ratio**

```text
Hit Ratio = Total Hits / Total References
```

**Fault Ratio**

```text
Fault Ratio = Total Faults / Total References
```

### CPU Performance

**Coherence**

```text
Coherence = 100 - round(100 × Idle Time / Makespan)
```

---

## 🔐 Save System & Security

The game includes a persistent save system designed to protect player progress.

### Key Features

- Atomic file saving.
- Previous save backup.
- Temporary-file writing before replacement.
- Regular-expression-based data validation.
- Field-by-field loading.
- No execution of save-file contents.

### Save Data

| File | Stored Information |
|---|---|
| `savegame.txt` | Player information, HP, energy, score and progress |
| `decisions.txt` | Previous algorithm and strategy choices |
| `achievements.txt` | Unlocked achievements |
| `fragments.txt` | Collected story fragments |

**Security consideration:** Save data is parsed and validated rather than executed through `eval` or `source`.

---

## 🧪 Testing & Results

The project includes an automated self-test suite and manual simulation testing.

### CPU Scheduling Comparison

Chapter 1 workload results:

| Algorithm | Average TAT | Average WT |
|---|---:|---:|
| FCFS | 10.25 | 5.75 |
| **SJF** | **8.50** | **4.00** |
| Priority | 8.75 | 4.25 |
| Round Robin (Q=2) | 11.75 | 7.25 |

**Observation:** SJF achieved the lowest average turnaround and waiting times for the tested workload.

### Page Replacement Comparison

Reference String: `1 2 3 1 4 2 5`

Number of Frames: `3`

| Algorithm | Page Faults | Page Hits |
|---|---:|---:|
| FIFO | 5 | 2 |
| LRU | 6 | 1 |
| LFU | 6 | 1 |
| OPT | 5 | 2 |

**Observation:** FIFO matched OPT on this particular reference string, while LRU and LFU produced more page faults.

### Automated Testing

Run the following command:

```bash
./main.sh --selftest
```

The test suite checks algorithm outputs, edge cases, and validation logic.

---

## 🐛 Known Limitations

- Requires Bash 4.0+.
- Primarily designed for Linux environments.
- Native Bash arithmetic supports integers; decimal calculations use `awk`.
- Very small terminal windows may affect interface layout.
- The browser dashboard works offline and does not integrate with the terminal game's execution.

---

## 🔮 Future Improvements

Potential improvements for future versions:

- [ ] Add preemptive SJF (SRTF).
- [ ] Implement Multilevel Feedback Queue scheduling.
- [ ] Add segmentation and paging with TLB simulation.
- [ ] Expand the achievement system.
- [ ] Export Gantt charts as SVG.
- [ ] Improve browser dashboard with simulation replay.
- [ ] Introduce optional sound effects.
- [ ] Add Bengali and English localization.

---

## 🎓 Academic Information

This project was developed as part of the Operating System Lab course.

| Field | Information |
|---|---|
| University | Green University of Bangladesh |
| Department | Computer Science and Engineering |
| Course | Operating System Lab |
| Course Code | CSE 402 |
| Program | B.Sc. in CSE |
| Semester | Spring 2026 |
| Course Teacher | Sanjida Akter |
| Submission Date | 25 December 2026 |

---

## 👨‍💻 Contributors

<table>
  <tr>
    <td align="center">
      <strong>Rahanul Islam</strong><br>
      Student ID: 232002089<br>
      Section: D2
    </td>
    <td align="center">
      <strong>Tasnima Tahrim Turna</strong><br>
      Student ID: 232002273<br>
      Section: D6
    </td>
  </tr>
</table>

---

## 📚 Reference

Silberschatz, A., Galvin, P. B., & Gagne, G. (2018). *Operating System Concepts* (10th Edition). Wiley.

---

## 🤝 Contributions

This project was developed as an academic project. Suggestions, feedback, and improvements are welcome.

If you find an issue or have an idea for improvement, feel free to open an issue or submit a pull request.

---

<p align="center">

### ⚡ KERNEL QUEST: THE LAST SYSTEM

**Repair NEXUS. Save Meridian. One subsystem at a time.**

*Built with ❤️ using Bash and Operating System concepts.*

</p>
