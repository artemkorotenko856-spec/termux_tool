#!/bin/bash

echo "[1]"
read choice

case $choice in
    1)
        echo "Проверка точки доступа..."
        
        # Проверяем все возможные интерфейсы для хотспота
        HOTSPOT_IFACE=$(ip addr show 2>/dev/null | grep -E "^[0-9]+:" | awk -F': ' '{print $2}' | grep -E "wlan|ap|swlan|hotspot|p2p" | head -1)
        
        if [[ -z "$HOTSPOT_IFACE" ]]; then
            echo "Точка доступа выключена"
            exit 0
        fi
        
        IP_CHECK=$(ip addr show $HOTSPOT_IFACE 2>/dev/null | grep -E "192.168.4[3-9]|192.168.137")
        
        if [[ -z "$IP_CHECK" ]]; then
            echo "Точка доступа выключена"
            exit 0
        else
            echo "Точка доступа включена. Мониторинг..."
            SUBNET=$(echo "$IP_CHECK" | grep -oP '(?<=inet\s)\d+\.\d+\.\d+' | head -1)
            [[ -z "$SUBNET" ]] && SUBNET="192.168.43"
            
            while true; do
                nmap -sn $SUBNET.0/24 2>/dev/null | grep -E "Nmap scan report for" | grep -v "192.168.43.1"
                sleep 5
            done
        fi
        ;;
esac
