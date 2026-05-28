#!/usr/bin/env bash
set -e

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$DIR"

GREEN='\033[0;32m'; BLUE='\033[0;34m'; RED='\033[0;31m'; YELLOW='\033[1;33m'; NC='\033[0m'

echo -e "${BLUE}"
echo "  ██████╗  █████╗ ████████╗ █████╗ ██╗  ██╗   ██╗███████╗███████╗"
echo "  ██╔══██╗██╔══██╗╚══██╔══╝██╔══██╗██║  ╚██╗ ██╔╝╚════██║██╔════╝"
echo "  ██║  ██║███████║   ██║   ███████║██║   ╚████╔╝     ██╔╝█████╗  "
echo "  ██║  ██║██╔══██║   ██║   ██╔══██║██║    ╚██╔╝     ██╔╝ ██╔══╝  "
echo "  ██████╔╝██║  ██║   ██║   ██║  ██║███████╗██║      ██║  ███████╗"
echo "  ╚═════╝ ╚═╝  ╚═╝   ╚═╝   ╚═╝  ╚═╝╚══════╝╚═╝      ╚═╝  ╚══════╝"
echo -e "${NC}"

# ── Checks ────────────────────────────────────────────────────────────────────
check() { command -v "$1" &>/dev/null || { echo -e "${RED}[ERROR] $1 not found. Install it first.${NC}"; exit 1; }; }
check python3
check node
check npm

PYTHON=python3
$PYTHON -c "import sys; assert sys.version_info >= (3,10)" 2>/dev/null || {
    echo -e "${RED}[ERROR] Python 3.10+ required.${NC}"; exit 1; }

# ── Backend ───────────────────────────────────────────────────────────────────
echo -e "\n${YELLOW}[1/4]${NC} Setting up backend..."
cd "$DIR/backend"

if [ ! -d venv ]; then
    $PYTHON -m venv venv
    source venv/bin/activate
    pip install -r requirements.txt -q
    pip install pandasql gunicorn -q
    echo -e "${GREEN}  ✓ Dependencies installed${NC}"
else
    source venv/bin/activate
fi

[ ! -f .env ] && cp .env.example .env && echo -e "${YELLOW}  ℹ Created .env — edit to customise${NC}"

echo -e "${YELLOW}[2/4]${NC} Starting backend..."
python app.py &
BACKEND_PID=$!
echo -e "${GREEN}  ✓ Backend PID: $BACKEND_PID${NC}"

# ── Frontend ──────────────────────────────────────────────────────────────────
echo -e "\n${YELLOW}[3/4]${NC} Setting up frontend..."
cd "$DIR/frontend"

if [ ! -d node_modules ]; then
    echo "  Installing packages (first run only)..."
    npm install --silent
fi

echo -e "${YELLOW}[4/4]${NC} Starting frontend..."
npm run dev &
FRONTEND_PID=$!
echo -e "${GREEN}  ✓ Frontend PID: $FRONTEND_PID${NC}"

# ── Wait & open ───────────────────────────────────────────────────────────────
sleep 3
URL="http://localhost:5173"

echo -e "\n${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}  ✅ Datalyze is running!${NC}"
echo -e "     Web app  → ${BLUE}$URL${NC}"
echo -e "     API      → ${BLUE}http://localhost:5000${NC}"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"

# Open browser
if [[ "$OSTYPE" == "darwin"* ]]; then
    open "$URL"
elif command -v xdg-open &>/dev/null; then
    xdg-open "$URL"
fi

# ── Trap cleanup ──────────────────────────────────────────────────────────────
cleanup() {
    echo -e "\n${YELLOW}Stopping services...${NC}"
    kill $BACKEND_PID $FRONTEND_PID 2>/dev/null || true
    echo -e "${GREEN}Stopped. Goodbye!${NC}"
}
trap cleanup INT TERM EXIT

echo -e "Press ${RED}Ctrl+C${NC} to stop all services.\n"
wait
