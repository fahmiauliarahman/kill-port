#!/bin/bash

# Detect operating system
OS=$(uname -s)

if [ -z "$1" ]; then
    echo "Usage: $0 <port1> [port2] [port3] ..."
    echo "Example: $0 8080"
    echo "Example: $0 8080 3000 5000"
    exit 1
fi

# Function to validate if a port number is valid
is_valid_port() {
    local port=$1

    # Check if port is a number
    if ! [[ "$port" =~ ^[0-9]+$ ]]; then
        echo "Error: '$port' is not a valid number"
        return 1
    fi

    # Check if port is in valid range (1-65535)
    if [ "$port" -lt 1 ] || [ "$port" -gt 65535 ]; then
        echo "Error: Port $port is out of valid range (1-65535)"
        return 1
    fi

    return 0
}

# Function to check if lsof command exists
check_dependencies() {
    if ! command -v lsof &> /dev/null; then
        echo "Error: 'lsof' command not found. Please install it first:"
        echo "  On macOS: lsof should be pre-installed"
        echo "  On Linux (Ubuntu/Debian): sudo apt-get install lsof"
        echo "  On Linux (CentOS/RHEL): sudo yum install lsof"
        exit 1
    fi
}

# Function to kill process on a specific port
kill_port() {
    local port=$1

    echo "Validating port $port..."

    # Validate port number first
    if ! is_valid_port "$port"; then
        return 1
    fi

    echo "Checking processes on port $port..."

    # Find PIDs of processes using the port (compatible with both Linux and Mac)
    local pids=$(lsof -ti :$port 2>/dev/null)

    if [ -z "$pids" ]; then
        echo "No process found running on port $port"
        return 0
    fi

    echo "Found process(es) with PID(s): $pids running on port $port"

    # Kill all processes on the port
    for pid in $pids; do
        echo "Killing process $pid..."

        # Try normal kill first
        if kill "$pid" 2>/dev/null; then
            echo "Successfully sent SIGTERM to process $pid"

            # Wait a moment and check if process is still running
            sleep 1
            if kill -0 "$pid" 2>/dev/null; then
                echo "Process $pid is still running, sending SIGKILL..."
                kill -9 "$pid" 2>/dev/null
                if [ $? -eq 0 ]; then
                    echo "Successfully killed process $pid with SIGKILL"
                else
                    echo "Failed to kill process $pid with SIGKILL"
                    return 1
                fi
            else
                echo "Process $pid terminated successfully"
            fi
        else
            echo "Failed to kill process $pid"
            return 1
        fi
    done

    return 0
}

# Check dependencies first
check_dependencies

# Process each port argument
failed_ports=()
success_count=0
invalid_ports=()

echo "Operating System: $OS"
echo "Processing $# port(s)..."
echo "================================"

for port in "$@"; do
    echo ""
    echo "Processing port: $port"
    echo "--------------------------------"

    if kill_port "$port"; then
        ((success_count++))
    else
        # Check if it was an invalid port or failed kill
        if ! is_valid_port "$port"; then
            invalid_ports+=("$port")
        else
            failed_ports+=("$port")
        fi
    fi
done

# Summary
echo ""
echo "================================"
echo "SUMMARY:"
echo "Successfully processed $success_count out of $# port(s)"

if [ ${#invalid_ports[@]} -gt 0 ]; then
    echo "Invalid ports provided: ${invalid_ports[*]}"
fi

if [ ${#failed_ports[@]} -gt 0 ]; then
    echo "Failed to kill processes on ports: ${failed_ports[*]}"
fi

if [ ${#invalid_ports[@]} -gt 0 ] || [ ${#failed_ports[@]} -gt 0 ]; then
    exit 1
else
    echo "All ports processed successfully!"
fi