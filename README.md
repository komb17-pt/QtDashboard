# QtDashboard

Real-time macOS system monitor built with Qt 6.9 / QML + C++.

![Screenshot](asset/Screenshot.png)

## What it does

Reads live system metrics from the macOS kernel and displays them in an animated dark-themed dashboard:

- **CPU gauge** -- circular arc with color-coded thresholds (blue/amber/red)
- **CPU chart** -- scrolling 60-second line chart
- **Per-core bars** -- grid of individual core utilization bars
- **Memory panel** -- usage percentage, used/total GB, wired/compressed breakdown
- **Network chart** -- dual-line download/upload with EMA smoothing and auto-scaling
- **Process list** -- top 20 processes sorted by CPU usage, updated every 3 seconds

## Architecture

MVVM pattern with reactive property bindings:

```
macOS Kernel APIs          C++ ViewModel              QML View
─────────────────         ────────────────           ──────────
host_processor_info() ──► CpuProvider      ────────► CpuGauge / CpuChart / CpuCores
host_statistics64()   ──► MemoryProvider   ────────► MemoryBar
getifaddrs()          ──► NetworkProvider  ────────► NetworkChart
proc_pidinfo()        ──► ProcessModel     ────────► ProcessList
```

C++ providers collect data on independent timers and expose it via `Q_PROPERTY`. QML binds to those properties -- the UI updates automatically when signals fire. No polling from QML side.

## Requirements

- macOS (uses Mach and BSD kernel APIs)
- Qt 6.9+ with modules: Core, Gui, Qml, Quick, QuickControls2, Graphs
- CMake 3.16+
- Ninja (recommended)

## Build and run

```bash
./scripts/build.sh            # debug build (default)
./scripts/build.sh --release  # release build
./scripts/build.sh --clean    # clean + rebuild
./scripts/run.sh              # builds if needed, then launches
```

## Project structure

```
QtDashboard/
├── src/
│   ├── main.cpp                # Entry point, Material Dark theme
│   ├── systemmonitor.h/cpp     # Facade: owns all providers
│   ├── cpuprovider.h/cpp       # CPU % via Mach host_processor_info()
│   ├── memoryprovider.h/cpp    # Memory via host_statistics64() + sysctl
│   ├── networkprovider.h/cpp   # Network via getifaddrs() + AF_LINK
│   └── processmodel.h/cpp      # Process list via libproc
├── qml/
│   ├── Main.qml                # Root window + layout
│   ├── CpuGauge.qml            # Circular arc gauge (Shape + PathArc)
│   ├── CpuChart.qml            # Scrolling line chart (Qt Graphs)
│   ├── CpuCores.qml            # Per-core utilization grid
│   ├── MemoryBar.qml           # Usage bar with GB breakdown
│   ├── NetworkChart.qml        # Dual-line chart with EMA smoothing
│   └── ProcessList.qml         # Top processes table
├── scripts/
│   ├── build.sh
│   └── run.sh
└── CMakeLists.txt
```

## Key technical details

**C++ backend:**
- Each provider runs on its own QTimer (CPU 1s, memory 2s, network 1s, processes 3s)
- All types exposed to QML via `QML_ELEMENT` -- no manual registration
- `ProcessModel` inherits `QAbstractListModel` with role-based data access
- Delta-based calculations for CPU percentage and network throughput
- Structured error logging via `Q_LOGGING_CATEGORY`

**QML frontend:**
- `pragma ComponentBehavior: Bound` for compile-time type safety
- Typed `required property` declarations (no `var`)
- GPU-accelerated gauge rendering via `Shape` + `PathArc` with `CurveRenderer`
- Charts use Qt Graphs module (`GraphsView` + `LineSeries`)
- Smooth transitions via `Behavior` animations on value changes

## License

MIT
