-- IJAirTerm: Poll UART RX ring buffer from SharedMemory
-- GET /ijairterm/poll.lua?r=<last_rx_r>
-- Response: {"ok":1,"w":<new_rx_w>,"hb":<hb>,"hex":"<hex_bytes>"}

print("HTTP/1.1 200 OK")
print("Content-Type: application/json")
print("Cache-Control: no-store")
print("Connection: close")
print("")

local ADDR_RX_W = 4
local ADDR_HB   = 7
local ADDR_RX_BUF = 16
local RX_SIZE     = 256

local qs = (arg and arg[1]) and string.gsub(arg[1], "%s+", "") or ""
local r_param = tonumber(string.match(qs, "r=(%d+)"))

local hdr = fa.sharedmemory("read", 0, 8)
if not hdr or #hdr < 8 or string.sub(hdr, 1, 4) ~= "IJAT" then
  print('{"ok":0,"err":"bridge not running"}')
  return
end

local rx_w = string.byte(hdr, 5)
local hb   = string.byte(hdr, 8)

if r_param == nil then
  -- Initial sync: return current write pointer with empty payload
  print('{"ok":1,"w":' .. rx_w .. ',"hb":' .. hb .. ',"hex":""}')
  return
end

local rx_r = r_param % RX_SIZE
if rx_r == rx_w then
  print('{"ok":1,"w":' .. rx_w .. ',"hb":' .. hb .. ',"hex":""}')
  return
end

local raw = ""
if rx_w > rx_r then
  raw = fa.sharedmemory("read", ADDR_RX_BUF + rx_r, rx_w - rx_r) or ""
else
  local p1 = fa.sharedmemory("read", ADDR_RX_BUF + rx_r, RX_SIZE - rx_r) or ""
  local p2 = (rx_w > 0) and (fa.sharedmemory("read", ADDR_RX_BUF, rx_w) or "") or ""
  raw = p1 .. p2
end

local hex = {}
for i = 1, #raw do
  hex[i] = string.format("%02x", string.byte(raw, i))
end

print('{"ok":1,"w":' .. rx_w .. ',"hb":' .. hb .. ',"hex":"' .. table.concat(hex) .. '"}')
