# Sudoku Telnet Server

A multi-transport Sudoku game server built using the [chuk-protocol-server](../chuk-protocol-server) framework.

## Features

- Classic Sudoku gameplay with three difficulty levels (easy, medium, hard)
- Multiple transport protocols:
  - **Telnet** (port 8023)
  - **TCP** (port 8024)
  - **WebSocket** (port 8025)
  - **WebSocket-Telnet** (port 8026)
- Interactive text-based interface
- Hint system for when you're stuck
- Solution checker
- Automatic puzzle generation
- Move tracking

## Game Commands

### Starting and Managing Games
- `start [easy|medium|hard]` - Start a new game (default: easy)
- `show` - Display the current grid
- `help` - Show all available commands
- `quit` - Exit the game

### Playing the Game
- `place <row> <col> <num>` - Place a number on the grid
  - Example: `place 1 5 7` (places 7 at row 1, column 5)
- `clear <row> <col>` - Clear a cell you've filled
- `hint` - Get a hint for the next move
- `check` - Check your progress
- `solve` - Show the solution (ends current game)

## Quick Start

### Using Make (Recommended)

```bash
# Install dependencies and run
make dev-install
make run

# Or just see all available commands
make help
```

### Manual Setup

1. Install the chuk-protocol-server dependency:
```bash
cd ../chuk-protocol-server
pip install -e .
cd ../sudoku-telnet-server
```

2. Install requirements:
```bash
pip install -r requirements.txt
```

3. Run the server:
```bash
chuk-protocol-server server-launcher -c config.yaml
```

Or run directly:
```bash
python sudoku_handler.py
```

### Docker Setup

Build and run with Docker:

```bash
# Using Make
make docker-run

# Or manually
docker build -t sudoku-telnet-server .
docker run -p 8023:8023 -p 8024:8024 -p 8025:8025 -p 8026:8026 sudoku-telnet-server
```

## Deployment to Fly.io

### Using Make (Recommended)

```bash
# Deploy to Fly.io
make fly-deploy

# Check status
make fly-status

# View logs
make fly-logs
```

### Manual Deployment

1. Install the Fly CLI: https://fly.io/docs/hands-on/install-flyctl/

2. Login to Fly:
```bash
fly auth login
```

3. Create and deploy the app:
```bash
# First deployment (creates the app)
fly launch --config fly.toml --now

# Subsequent deployments
fly deploy
```

4. Check the status:
```bash
fly status
```

5. View logs:
```bash
fly logs
```

6. Connect to your Sudoku server:
```bash
# Get your app's hostname
fly info

# Connect via telnet
telnet <your-app>.fly.dev 8023

# Or use netcat
nc <your-app>.fly.dev 8023
```

## Connecting to the Server

### Via Telnet
```bash
telnet localhost 8023
```

### Via Netcat (TCP)
```bash
nc localhost 8024
```

### Via WebSocket
Use a WebSocket client to connect to `ws://localhost:8025/ws`

### Via WebSocket-Telnet
Use a WebSocket client to connect to `ws://localhost:8026/ws` (with Telnet protocol negotiation)

## Game Rules

Sudoku is a logic-based number puzzle. The objective is to fill a 9×9 grid with digits so that:

1. Each **row** contains the digits 1-9 without repetition
2. Each **column** contains the digits 1-9 without repetition
3. Each **3×3 box** contains the digits 1-9 without repetition

Some cells are pre-filled (these cannot be modified) and your task is to fill the remaining cells.

## Difficulty Levels

- **Easy**: 35 cells removed from the solved puzzle
- **Medium**: 45 cells removed from the solved puzzle
- **Hard**: 55 cells removed from the solved puzzle

## Example Gameplay

```
> start medium

==================================================
SUDOKU - MEDIUM MODE
==================================================
Fill the grid so that every row, column, and 3x3 box
contains the digits 1-9 without repetition.

Type 'help' for commands or 'hint' for a clue.
==================================================

    1 2 3   4 5 6   7 8 9
  -------------------------
1 | . . 3 | . 2 . | 6 . . |
2 | 9 . . | 3 . 5 | . . 1 |
3 | . . 1 | 8 . 6 | 4 . . |
  -------------------------
4 | . . 8 | 1 . 2 | 9 . . |
5 | 7 . . | . . . | . . 8 |
6 | . . 6 | 7 . 8 | 2 . . |
  -------------------------
7 | . . 2 | 6 . 9 | 5 . . |
8 | 8 . . | 2 . 3 | . . 9 |
9 | . . 5 | . 1 . | 3 . . |
  -------------------------
Moves made: 0
==================================================

> hint
Hint: Try placing 4 at row 1, column 1

> place 1 1 4
Number placed successfully!

> check
Empty cells: 50
All filled cells are correct so far!
```

## Architecture

This server is built on the [chuk-protocol-server](../chuk-protocol-server) framework, which provides:

- Multiple transport protocol support
- Telnet protocol negotiation
- WebSocket handling
- Connection management
- Asynchronous I/O with Python asyncio

The Sudoku game logic includes:
- Puzzle generation using backtracking algorithm
- Move validation according to Sudoku rules
- Automatic solution generation
- Difficulty-based cell removal

## Development

For detailed development instructions, testing, and deployment workflows, see [DEVELOPMENT.md](DEVELOPMENT.md).

Quick development commands:

```bash
# Install dev dependencies
make dev-install

# Run tests
make test
make test-cov

# Code quality checks
make check
make lint
make format

# Run example clients
make example-telnet
make example-ws
```

See `make help` for all available commands.

## Project Structure

```
sudoku-telnet-server/
├── sudoku_handler.py         # Main server implementation
├── config.yaml               # Server configuration
├── Dockerfile                # Docker build instructions
├── fly.toml                  # Fly.io deployment config
├── Makefile                  # Development commands
├── requirements.txt          # Production dependencies
├── requirements-dev.txt      # Development dependencies
├── tests/                    # Test suite
│   ├── test_sudoku_game.py
│   └── test_sudoku_handler.py
├── examples/                 # Example clients
│   ├── simple_client.py
│   ├── websocket_client.py
│   └── README.md
├── README.md                 # This file
└── DEVELOPMENT.md            # Development guide
```

## License

See the main chuk-protocol-server license.

## Credits

Built using the chuk-protocol-server framework.
