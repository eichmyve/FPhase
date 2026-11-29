# Fuehrt ein Lua-Testskript mit Lua 5.3 aus (pip install lupa).
# Aufruf: python runlua.py <skript.lua> <pfad/zu/FPhase.lua> [de|en]
import sys
from lupa import lua53

lua = lua53.LuaRuntime(unpack_returned_tuples=True)
lua.globals().APP_PATH = sys.argv[2]
if len(sys.argv) > 3:
    lua.globals().LOCALE_ARG = sys.argv[3]   # z. B. "de" oder "en"
with open(sys.argv[1], encoding="utf-8-sig") as f:
    lua.execute(f.read())
