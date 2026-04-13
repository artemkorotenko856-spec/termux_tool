#!/bin/bash

# DODO TOOL
# Author: dodo_paca

RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

clear

# Шапка
echo -e "${BLUE}╔════════════════════════════════════╗${NC}"
echo -e "${BLUE}║${NC}     ${RED}DODO TOOL${NC} by ${YELLOW}dodo_paca${NC}       ${BLUE}║${NC}"
echo -e "${BLUE}╚════════════════════════════════════╝${NC}"
echo ""

# Меню
echo -e "${GREEN}[1]${NC} Отслеживать подключения к точке доступа"
echo -e "${GREEN}[0]${NC} Выход"
echo ""
echo -n "Выбери действие: "
read choice

case $choice in
    1)
        echo ""
        echo -e "${YELLOW}➤ Проверка точки доступа...${NC}"

        # Проверяем, включена ли точка доступа
        # Android сохраняет настройки хотспота в системных свойствах
        HOTSPOT_CHECK=$(settings get global tethering_dun_required 2>/dev/null)
        
        # Альтернативная проверка через ip-адрес интерфейса wlan0
        IP_CHECK=$(ip addr show wlan0 2>/dev/null | grep -E "192.168.4[3-9]|192.168.137")

        if [[ -z "$IP_CHECK" ]]; then
            echo -e "${RED}❌ Точка доступа НЕ включена!${NC}"
            echo -e "${YELLOW}➤ Включи точку доступа в настройках телефона и попробуй снова.${NC}"
            echo ""
            echo -n "Нажми Enter, чтобы выйти..."
            read
            exit 0
        else
            echo -e "${GREEN}✅ Точка доступа включена${NC}"
            echo ""
            echo -e "${YELLOW}➤ Запуск мониторинга...${NC}"
            echo -e "${YELLOW}➤ Для выхода нажми Ctrl+C${NC}"
            echo ""
            sleep 2

            # Определяем подсеть
            SUBNET=$(echo "$IP_CHECK" | grep -oP '(?<=inet\s)\d+\.\d+\.\d+' | head -1)
            if [[ -z "$SUBNET" ]]; then
                SUBNET="192.168.43"
            fi

            echo -e "${GREEN}✓ Отслеживается сеть: $SUBNET.0/24${NC}"
            echo ""

            while true; do
                DEVICES=$(nmap -sn $SUBNET.0/24 2>/dev/null | grep -E "Nmap scan report for" | grep -v "192.168.43.1" | awk '{print $NF}' | sed 's/(//g; s/)//g')
                
                if [[ -n "$DEVICES" ]]; then
                    clear
                    echo -e "${RED}⚠️  ПОДКЛЮЧИЛСЯ КЛИЕНТ! ⚠️${NC}"
                    echo -e "${BLUE}════════════════════════════════════${NC}"
                    echo "$DEVICES"
                    echo -e "${BLUE}════════════════════════════════════${NC}"
                    echo ""
                    echo -e "${YELLOW}Ожидание новых подключений...${NC}"
                fi
                sleep 5
            done
        fi
        ;;
    0)
        echo -e "${GREEN}Выход. Пока!${NC}"
        exit 0
        ;;
    *)
        echo -e "${RED}Неверный выбор. Запусти скрипт снова.${NC}"
        exit 1
        ;;
esac
