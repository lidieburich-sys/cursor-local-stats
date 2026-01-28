#!/bin/bash
#
# Cursor Local Stats - 本地使用量监控工具
# https://github.com/lidieburich-sys/cursor-local-stats
#
# 完全基于本地数据，不调用任何 API
# 适用于无法使用官方插件的用户
#

VERSION="1.0.0"

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
GRAY='\033[0;90m'
NC='\033[0m'
BOLD='\033[1m'

# 默认配置
DB="$HOME/Library/Application Support/Cursor/User/globalStorage/state.vscdb"
LOG_DIR="$HOME/Library/Application Support/Cursor/logs"

# 默认起始日期：本月1号
DEFAULT_START_DATE=$(date +%Y-%m-01)
START_DATE="${1:-$DEFAULT_START_DATE}"

# 模型价格在 Python 代码中定义（见费用估算部分）

# 帮助信息
show_help() {
    echo -e "${CYAN}Cursor Local Stats v${VERSION}${NC}"
    echo ""
    echo "用法: $0 [选项] [起始日期]"
    echo ""
    echo "选项:"
    echo "  -h, --help     显示此帮助信息"
    echo "  -v, --version  显示版本号"
    echo "  -q, --quick    快速模式（跳过模型统计）"
    echo ""
    echo "参数:"
    echo "  起始日期       格式: YYYY-MM-DD (默认: 本月1号)"
    echo ""
    echo "示例:"
    echo "  $0                    # 统计本月数据"
    echo "  $0 2026-01-01         # 统计从1月1日起的数据"
    echo "  $0 -q 2026-01-28      # 快速模式，从1月28日起"
    echo ""
    echo "说明:"
    echo "  本工具完全基于本地数据，不调用任何 Cursor API。"
    echo "  适用于账号受限或无法使用官方插件的用户。"
    echo "  费用估算仅供参考，实际费用以 Cursor 账单为准。"
    echo ""
}

# 版本信息
show_version() {
    echo "Cursor Local Stats v${VERSION}"
}

# 检查依赖
check_dependencies() {
    if ! command -v sqlite3 &> /dev/null; then
        echo -e "${RED}错误: 需要安装 sqlite3${NC}"
        exit 1
    fi
    if ! command -v python3 &> /dev/null; then
        echo -e "${RED}错误: 需要安装 python3${NC}"
        exit 1
    fi
}

# 检查 Cursor 数据库
check_database() {
    if [ ! -f "$DB" ]; then
        echo -e "${RED}错误: 找不到 Cursor 数据库${NC}"
        echo -e "${GRAY}路径: $DB${NC}"
        echo ""
        echo "可能的原因:"
        echo "  1. Cursor 尚未安装"
        echo "  2. 从未使用过 Cursor"
        echo "  3. 数据库路径已更改"
        exit 1
    fi
}

# 解析参数
QUICK_MODE=false
while [[ $# -gt 0 ]]; do
    case $1 in
        -h|--help)
            show_help
            exit 0
            ;;
        -v|--version)
            show_version
            exit 0
            ;;
        -q|--quick)
            QUICK_MODE=true
            shift
            ;;
        *)
            if [[ $1 =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]]; then
                START_DATE=$1
            fi
            shift
            ;;
    esac
done

# 主程序
check_dependencies
check_database

clear

# 标题
echo -e "${PURPLE}"
echo "╔═══════════════════════════════════════════════════════════════════╗"
echo "║                                                                   ║"
echo "║   ██████╗██╗   ██╗██████╗ ███████╗ ██████╗ ██████╗               ║"
echo "║  ██╔════╝██║   ██║██╔══██╗██╔════╝██╔═══██╗██╔══██╗              ║"
echo "║  ██║     ██║   ██║██████╔╝███████╗██║   ██║██████╔╝              ║"
echo "║  ██║     ██║   ██║██╔══██╗╚════██║██║   ██║██╔══██╗              ║"
echo "║  ╚██████╗╚██████╔╝██║  ██║███████║╚██████╔╝██║  ██║              ║"
echo "║   ╚═════╝ ╚═════╝ ╚═╝  ╚═╝╚══════╝ ╚═════╝ ╚═╝  ╚═╝              ║"
echo "║                                                                   ║"
echo -e "║          ${WHITE}📊 Local Stats v${VERSION}${PURPLE}                                  ║"
echo "╚═══════════════════════════════════════════════════════════════════╝"
echo -e "${NC}"

echo -e "${GRAY}统计起始日期: ${WHITE}$START_DATE${NC}"
echo -e "${GRAY}当前时间: ${WHITE}$(date '+%Y-%m-%d %H:%M:%S')${NC}"
echo ""

# ═══════════════════════════════════════════════════════════
# 会话统计
# ═══════════════════════════════════════════════════════════
echo -e "${CYAN}┌─────────────────────────────────────────────────────────────────┐${NC}"
echo -e "${CYAN}│${NC}  ${BOLD}📂 会话统计${NC}                                                   ${CYAN}│${NC}"
echo -e "${CYAN}└─────────────────────────────────────────────────────────────────┘${NC}"

STATS=$(sqlite3 "$DB" "SELECT value FROM cursorDiskKV WHERE key LIKE 'composerData:%'" 2>/dev/null | python3 -c "
import sys, json
from datetime import datetime

start_date = '$START_DATE'
total_sessions = 0
total_messages = 0
sessions_since = 0
messages_since = 0

for line in sys.stdin:
    try:
        data = json.loads(line.strip())
        total_sessions += 1
        headers = data.get('fullConversationHeadersOnly', [])
        msg_count = len(headers)
        total_messages += msg_count
        
        created = data.get('createdAt', 0)
        if created:
            dt = datetime.fromtimestamp(created / 1000)
            if dt.strftime('%Y-%m-%d') >= start_date:
                sessions_since += 1
                messages_since += msg_count
    except:
        pass

print(f'{total_sessions}|{total_messages}|{sessions_since}|{messages_since}')
" 2>/dev/null)

IFS='|' read -r TOTAL_SESSIONS TOTAL_MESSAGES SESSIONS_SINCE MESSAGES_SINCE <<< "$STATS"

echo ""
echo -e "  ${WHITE}历史总计${NC}"
echo -e "  ├── 会话数: ${GREEN}${TOTAL_SESSIONS:-0}${NC}"
echo -e "  └── 消息数: ${GREEN}${TOTAL_MESSAGES:-0}${NC}"
echo ""
echo -e "  ${WHITE}自 $START_DATE 起${NC}"
echo -e "  ├── 新建会话: ${YELLOW}${SESSIONS_SINCE:-0}${NC}"
echo -e "  └── 消息数量: ${YELLOW}${MESSAGES_SINCE:-0}${NC}"
echo ""

# ═══════════════════════════════════════════════════════════
# 使用详情（按日期）
# ═══════════════════════════════════════════════════════════
echo -e "${CYAN}┌─────────────────────────────────────────────────────────────────┐${NC}"
echo -e "${CYAN}│${NC}  ${BOLD}📈 使用详情 (自 $START_DATE)${NC}                                  ${CYAN}│${NC}"
echo -e "${CYAN}└─────────────────────────────────────────────────────────────────┘${NC}"
echo ""

sqlite3 "$DB" "SELECT value FROM cursorDiskKV WHERE key LIKE 'composerData:%'" 2>/dev/null | python3 -c "
import sys, json
from datetime import datetime
from collections import defaultdict

start_date = '$START_DATE'
daily_stats = defaultdict(lambda: {'sessions': 0, 'messages': 0})
total_sessions = 0
total_messages = 0

for line in sys.stdin:
    try:
        data = json.loads(line.strip())
        created = data.get('createdAt', 0)
        if created:
            dt = datetime.fromtimestamp(created / 1000)
            date_str = dt.strftime('%Y-%m-%d')
            if date_str >= start_date:
                headers = data.get('fullConversationHeadersOnly', [])
                msg_count = len(headers)
                daily_stats[date_str]['sessions'] += 1
                daily_stats[date_str]['messages'] += msg_count
                total_sessions += 1
                total_messages += msg_count
    except:
        pass

if daily_stats:
    print('  日期           会话    消息')
    print('  ' + '─' * 35)
    for date in sorted(daily_stats.keys()):
        s = daily_stats[date]
        bar_len = min(s['messages'] // 5, 20)
        bar = '█' * bar_len
        print(f'  {date}    {s[\"sessions\"]:>4}    {s[\"messages\"]:>5}  {bar}')
    print('  ' + '─' * 35)
    print(f'  合计           {total_sessions:>4}    {total_messages:>5}')
else:
    print('  暂无数据')
"
echo ""

# ═══════════════════════════════════════════════════════════
# 模型使用统计（可选）
# ═══════════════════════════════════════════════════════════
if [ "$QUICK_MODE" = false ]; then
    echo -e "${CYAN}┌─────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${NC}  ${BOLD}🤖 模型使用分布 (历史数据)${NC}                                   ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────────────────┘${NC}"
    echo ""

    MODEL_STATS=$(find "$LOG_DIR" -name "*.log" -type f -exec grep -h '"model":' {} \; 2>/dev/null | \
        grep -oE '"model": "[^"]+"' | \
        sed 's/"model": "//g' | sed 's/"//g' | \
        sort | uniq -c | sort -rn)

    if [ -n "$MODEL_STATS" ]; then
        echo "$MODEL_STATS" | while read count model; do
            # 根据模型类型选择颜色和图标
            if [[ "$model" == *"opus"* ]]; then
                icon="🟣"
                color=$PURPLE
            elif [[ "$model" == *"sonnet"* ]]; then
                icon="🔵"
                color=$BLUE
            elif [[ "$model" == *"haiku"* ]]; then
                icon="🟢"
                color=$GREEN
            elif [[ "$model" == *"gpt-4"* ]]; then
                icon="🟡"
                color=$YELLOW
            elif [[ "$model" == *"gpt-3"* ]]; then
                icon="🟠"
                color=$YELLOW
            elif [[ "$model" == *"o1"* ]]; then
                icon="🔴"
                color=$RED
            elif [[ "$model" == *"gemini"* ]]; then
                icon="💎"
                color=$CYAN
            else
                icon="⚪"
                color=$WHITE
            fi
            
            max_width=30
            bar_width=$((count * max_width / 300))
            [ $bar_width -gt $max_width ] && bar_width=$max_width
            [ $bar_width -lt 1 ] && bar_width=1
            bar=$(printf '█%.0s' $(seq 1 $bar_width))
            spaces=$(printf ' %.0s' $(seq 1 $((max_width - bar_width))))
            
            printf "  %s ${color}%-40s${NC} %s%s ${WHITE}%4d${NC} 次\n" "$icon" "$model" "$bar" "$spaces" "$count"
        done
    else
        echo -e "  ${GRAY}暂无模型使用数据${NC}"
    fi
    echo ""

    # ═══════════════════════════════════════════════════════════
    # 费用估算
    # ═══════════════════════════════════════════════════════════
    echo -e "${CYAN}┌─────────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${CYAN}│${NC}  ${BOLD}💰 费用估算 (仅供参考)${NC}                                       ${CYAN}│${NC}"
    echo -e "${CYAN}└─────────────────────────────────────────────────────────────────┘${NC}"
    echo ""

    COST_ESTIMATE=$(echo "$MODEL_STATS" | python3 -c "
import sys

prices = {
    'opus': 0.15,
    'sonnet': 0.03,
    'haiku': 0.005,
    'gpt-4o': 0.08,
    'gpt-4-turbo': 0.10,
    'gpt-4': 0.10,
    'gpt-3.5': 0.002,
    'gpt-3': 0.002,
    'o1-preview': 0.15,
    'o1-mini': 0.05,
    'cursor-small': 0.001,
    'gemini': 0.02,
    'default': 0.05
}

total_cost = 0
details = []

for line in sys.stdin:
    line = line.strip()
    if not line:
        continue
    parts = line.split()
    if len(parts) >= 2:
        count = int(parts[0])
        model = ' '.join(parts[1:]).lower()
        
        price = prices['default']
        for key in prices:
            if key in model:
                price = prices[key]
                break
        
        cost = count * price
        total_cost += cost
        details.append(f'{parts[1]}: \${cost:.2f}')

print(f'TOTAL:{total_cost:.2f}')
for d in details[:5]:
    print(d)
" 2>/dev/null)

    TOTAL_COST=$(echo "$COST_ESTIMATE" | grep "^TOTAL:" | cut -d: -f2)
    echo -e "  ${WHITE}预估总费用: ${GREEN}\$${TOTAL_COST:-0.00} USD${NC}"
    echo ""
    echo "$COST_ESTIMATE" | grep -v "^TOTAL:" | while read line; do
        echo -e "  ${GRAY}├── $line${NC}"
    done
    echo ""
    echo -e "  ${GRAY}⚠️  以上为粗略估算，实际费用以 Cursor 账单为准${NC}"
    echo ""
fi

# ═══════════════════════════════════════════════════════════
# 其他统计
# ═══════════════════════════════════════════════════════════
echo -e "${CYAN}┌─────────────────────────────────────────────────────────────────┐${NC}"
echo -e "${CYAN}│${NC}  ${BOLD}🔗 账号信息${NC}                                                   ${CYAN}│${NC}"
echo -e "${CYAN}└─────────────────────────────────────────────────────────────────┘${NC}"
echo ""

REQUEST_COUNT=$(sqlite3 "$DB" "SELECT COUNT(*) FROM cursorDiskKV WHERE key LIKE 'messageRequestContext%'" 2>/dev/null)
ACCOUNT_INFO=$(sqlite3 "$DB" "SELECT value FROM ItemTable WHERE key = 'cursorAuth/cachedEmail'" 2>/dev/null)
MEMBERSHIP=$(sqlite3 "$DB" "SELECT value FROM ItemTable WHERE key = 'cursorAuth/stripeMembershipType'" 2>/dev/null)

echo -e "  API 请求记录: ${WHITE}${REQUEST_COUNT:-0}${NC} 条"
echo -e "  账号: ${WHITE}${ACCOUNT_INFO:-未知}${NC}"
echo -e "  会员类型: ${GREEN}${MEMBERSHIP:-未知}${NC}"
echo ""

# ═══════════════════════════════════════════════════════════
# 底部
# ═══════════════════════════════════════════════════════════
echo -e "${GRAY}═══════════════════════════════════════════════════════════════════${NC}"
echo -e "${GRAY}Cursor Local Stats v${VERSION} - 完全本地，隐私安全${NC}"
echo -e "${GRAY}GitHub: https://github.com/lidieburich-sys/cursor-local-stats${NC}"
echo ""
