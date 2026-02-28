#!/bin/bash

# ============================================
# SYSTEM MONITORING SCRIPT
# Simple version that definitely works!
# Created for DevOps beginners
# ============================================

# === CONFIGURATION ===
DISK_LIMIT=80        # Alert when disk is 80% full
LOG_FILE="system_monitor.log"

# === COLORS ===
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# === FUNCTIONS ===

# Print colored message
print_color() {
    echo -e "${1}${2}${NC}"
}

# Write to log file
write_log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1 - $2" >> "$LOG_FILE"
}

# Show header
show_header() {
    clear
    echo "=========================================="
    print_color "$BLUE" "     SYSTEM MONITORING SCRIPT"
    echo "=========================================="
    echo "Starting check at: $(date)"
    echo "Log file: $LOG_FILE"
    echo "=========================================="
    write_log "INFO" "Script started"
}

# Show footer
show_footer() {
    echo "=========================================="
    echo "Check completed at: $(date)"
    print_color "$GREEN" "✅ Done! Check $LOG_FILE for details"
    echo "=========================================="
    write_log "INFO" "Script completed"
}

# 1. SYSTEM INFORMATION
check_system_info() {
    echo ""
    print_color "$BLUE" "ℹ️  SYSTEM INFORMATION"
    echo "----------------------------------------"
    
    # Hostname
    echo "Hostname: $(hostname)"
    
    # OS Info (simplified)
    echo "OS: Windows (Git Bash)"
    
    # Kernel
    echo "Kernel: $(uname -r)"
    
    # Current directory
    echo "Current Directory: $(pwd)"
    
    # Current user
    echo "Current User: $(whoami)"
    
    # Date
    echo "Date: $(date)"
    
    write_log "INFO" "System info displayed"
}

# 2. DISK USAGE (Simple version)
check_disk_usage() {
    echo ""
    print_color "$BLUE" "📁 DISK USAGE"
    echo "----------------------------------------"
    
    # Simple disk check for Windows drives
    df -h | grep -E '^[A-Z]:|^/dev/' | while read line; do
        if [ ! -z "$line" ]; then
            # Extract info
            filesystem=$(echo $line | awk '{print $1}')
            size=$(echo $line | awk '{print $2}')
            used=$(echo $line | awk '{print $3}')
            available=$(echo $line | awk '{print $4}')
            use_percent=$(echo $line | awk '{print $5}' | sed 's/%//g')
            mount=$(echo $line | awk '{print $6}')
            
            # Check if we got valid numbers
            if [[ "$use_percent" =~ ^[0-9]+$ ]]; then
                if [ $use_percent -gt $DISK_LIMIT ]; then
                    print_color "$RED" "⚠️  WARNING: $mount is ${use_percent}% full!"
                    print_color "$RED" "   Only $available left"
                    write_log "WARNING" "Disk $mount is ${use_percent}% full"
                else
                    print_color "$GREEN" "✅ $mount: ${use_percent}% used ($available free)"
                    write_log "INFO" "Disk $mount is ${use_percent}% full"
                fi
            fi
        fi
    done
}

# 3. MEMORY USAGE (Simple version)
check_memory_usage() {
    echo ""
    print_color "$BLUE" "💾 MEMORY USAGE"
    echo "----------------------------------------"
    
    # Try to get memory info from /proc/meminfo
    if [ -f "/proc/meminfo" ]; then
        total_mem=$(grep MemTotal /proc/meminfo | awk '{print $2}')
        free_mem=$(grep MemFree /proc/meminfo | awk '{print $2}')
        
        if [ ! -z "$total_mem" ] && [ ! -z "$free_mem" ]; then
            # Convert to MB
            total_mb=$((total_mem / 1024))
            free_mb=$((free_mem / 1024))
            used_mb=$((total_mb - free_mb))
            
            # Calculate percentage
            mem_percent=$((used_mb * 100 / total_mb))
            
            echo "Total: ${total_mb} MB"
            echo "Used:  ${used_mb} MB"
            echo "Free:  ${free_mb} MB"
            echo "Usage: ${mem_percent}%"
            
            if [ $mem_percent -gt 80 ]; then
                print_color "$RED" "⚠️  High memory usage!"
                write_log "WARNING" "Memory usage is ${mem_percent}%"
            else
                print_color "$GREEN" "✅ Memory usage is normal"
                write_log "INFO" "Memory usage is ${mem_percent}%"
            fi
        else
            echo "❌ Could not read memory info"
        fi
    else
        echo "❌ Memory info not available"
        echo "   (This is normal in some Git Bash setups)"
    fi
}

# 4. CPU USAGE (Simple version)
check_cpu_usage() {
    echo ""
    print_color "$BLUE" "🖥️  CPU USAGE"
    echo "----------------------------------------"
    
    # Try to get CPU info from /proc/stat
    if [ -f "/proc/stat" ]; then
        # Get CPU stats
        cpu_line=$(grep '^cpu ' /proc/stat)
        user=$(echo $cpu_line | awk '{print $2}')
        nice=$(echo $cpu_line | awk '{print $3}')
        system=$(echo $cpu_line | awk '{print $4}')
        idle=$(echo $cpu_line | awk '{print $5}')
        
        total=$((user + nice + system + idle))
        used=$((user + nice + system))
        
        if [ $total -gt 0 ]; then
            cpu_usage=$((used * 100 / total))
            echo "CPU Usage: ~${cpu_usage}%"
            
            if [ $cpu_usage -gt 80 ]; then
                print_color "$RED" "⚠️  High CPU usage!"
                write_log "WARNING" "CPU usage is ${cpu_usage}%"
            else
                print_color "$GREEN" "✅ CPU usage is normal"
                write_log "INFO" "CPU usage is ${cpu_usage}%"
            fi
        fi
    else
        echo "❌ CPU info not available"
    fi
}

# 5. TOP PROCESSES (Simple version)
check_processes() {
    echo ""
    print_color "$BLUE" "📊 TOP PROCESSES"
    echo "----------------------------------------"
    
    echo "Top 5 processes by CPU usage:"
    echo "----------------------------"
    
    # Use ps command (should work in Git Bash)
    if command -v ps &> /dev/null; then
        ps aux --sort=-%cpu | head -6 | tail -5 | while read line; do
            if [ ! -z "$line" ]; then
                pid=$(echo $line | awk '{print $2}')
                cpu=$(echo $line | awk '{print $3}')
                mem=$(echo $line | awk '{print $4}')
                cmd=$(echo $line | awk '{print $11}')
                echo "PID: $pid | CPU: $cpu% | MEM: $mem% | CMD: $cmd"
            fi
        done
    else
        echo "Process information not available"
    fi
    
    write_log "INFO" "Displayed top processes"
}

# 6. NETWORK CHECK (Simple)
check_network() {
    echo ""
    print_color "$BLUE" "🌐 NETWORK CHECK"
    echo "----------------------------------------"
    
    # Test internet connection
    echo "Testing internet connection..."
    if ping -c 1 google.com &> /dev/null; then
        print_color "$GREEN" "✅ Internet is working"
        write_log "INFO" "Internet connection OK"
    else
        print_color "$YELLOW" "⚠️  Cannot reach internet"
        write_log "WARNING" "Internet connection failed"
    fi
    
    # Show IP address (Windows compatible)
    if command -v ipconfig &> /dev/null; then
        echo ""
        echo "IP Configuration:"
        ipconfig | grep -A 10 "Ethernet" | head -5
    fi
}

# 7. UPTIME (Simple)
check_uptime() {
    echo ""
    print_color "$BLUE" "⏰ SYSTEM UPTIME"
    echo "----------------------------------------"
    
    if [ -f "/proc/uptime" ]; then
        uptime_seconds=$(cat /proc/uptime | awk '{print $1}' | cut -d'.' -f1)
        days=$((uptime_seconds / 86400))
        hours=$(( (uptime_seconds % 86400) / 3600 ))
        minutes=$(( (uptime_seconds % 3600) / 60 ))
        
        echo "System has been running for:"
        echo "  $days days, $hours hours, $minutes minutes"
    else
        echo "Uptime info not available"
    fi
}

# === MAIN PROGRAM ===

# Show header
show_header

# Run all checks one by one
check_system_info
sleep 1  # Small delay so you can see each section

check_disk_usage
sleep 1

check_memory_usage
sleep 1

check_cpu_usage
sleep 1

check_processes
sleep 1

check_network
sleep 1

check_uptime

# Show footer
show_footer

# Write final log
write_log "INFO" "Script finished"