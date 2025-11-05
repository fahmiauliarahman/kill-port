# Kill Port

A simple and effective bash script to kill processes running on specified ports. This cross-platform utility works on both macOS and Linux systems.

## Features

- 🔪 Kill processes on multiple ports in one command
- 🔄 Cross-platform support (macOS and Linux)
- ✅ Port validation (1-65535 range)
- 🎯 Smart process termination (SIGTERM first, SIGKILL if needed)
- 📊 Detailed summary of operations
- 🔍 Dependency checking
- 🛡️ Safe operation with proper error handling

## Installation

1. Clone or download the repository:
```bash
git clone https://github.com/fahmiauliarahman/kill-port.git
cd kill-port
```

2. Make the script executable:
```bash
chmod +x kill-port.sh
```

3. (Optional) Add to your PATH for global access:
```bash
sudo cp kill-port.sh /usr/local/bin/kill-port
```

## Usage

### Basic Usage
```bash
./kill-port.sh <port>
```

### Multiple Ports
```bash
./kill-port.sh 8080 3000 5000
```

### Examples
```bash
# Kill process on port 8080
./kill-port.sh 8080

# Kill processes on multiple ports
./kill-port.sh 3000 8080 5000

# If installed globally
kill-port 8080
```

## How It Works

1. **Port Validation**: Validates that the port number is within the valid range (1-65535)
2. **Dependency Check**: Ensures `lsof` is installed on the system
3. **Process Detection**: Uses `lsof` to find PIDs of processes listening on the specified ports
4. **Graceful Termination**: First attempts normal termination (SIGTERM)
5. **Force Termination**: If process doesn't terminate gracefully, uses SIGKILL
6. **Summary Report**: Provides detailed feedback on successful and failed operations

## Requirements

- Bash shell
- `lsof` command (pre-installed on macOS, installable on Linux)

### Installing lsof on Linux

**Ubuntu/Debian:**
```bash
sudo apt-get install lsof
```

**CentOS/RHEL:**
```bash
sudo yum install lsof
```

**Fedora:**
```bash
sudo dnf install lsof
```

**Arch Linux:**
```bash
sudo pacman -S lsof
```

## Error Handling

The script handles various error scenarios:

- **Invalid port numbers**: Numbers outside 1-65535 range
- **Non-numeric input**: Validates input is numeric
- **Missing lsof**: Checks for required dependencies
- **Process kill failures**: Attempts both graceful and force termination
- **No processes found**: Informs when no processes are running on specified ports

## Output Examples

### Successful Operation
```
Operating System: Darwin
Processing 1 port(s)...
================================

Processing port: 8080
--------------------------------
Validating port 8080...
Checking processes on port 8080...
Found process(es) with PID(s): 12345 running on port 8080
Killing process 12345...
Successfully sent SIGTERM to process 12345
Process 12345 terminated successfully

================================
SUMMARY:
Successfully processed 1 out of 1 port(s)
All ports processed successfully!
```

### Multiple Ports with Mixed Results
```
Operating System: Linux
Processing 3 port(s)...
================================

Processing port: 8080
--------------------------------
Validating port 8080...
Checking processes on port 8080...
Found process(es) with PID(s): 12345 running on port 8080
Killing process 12345...
Successfully sent SIGTERM to process 12345
Process 12345 terminated successfully

Processing port: 3000
--------------------------------
Validating port 3000...
Checking processes on port 3000...
No process found running on port 3000

Processing port: 99999
--------------------------------
Validating port 99999...
Error: Port 99999 is out of valid range (1-65535)

================================
SUMMARY:
Successfully processed 2 out of 3 port(s)
Invalid ports provided: 99999
```

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request. For major changes, please open an issue first to discuss what you would like to change.

## Acknowledgments

- Built for developers who need a quick and reliable way to free up ports
- Inspired by the common need to kill processes during development
- Designed with cross-platform compatibility in mind
- Tested on macOS and Linux distributions