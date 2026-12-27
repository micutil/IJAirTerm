-- IJAirTerm: Queue bytes into UART TX ring buffer in SharedMemory
-- GET /ijairterm/send.lua?h=<hex_bytes>
-- Response: {"ok":1,"n":<queued_bytes>,"free":<free_bytes>}

print("HTTP/1.1 200 OK")
print("Content-Type: application/json")
print("Cache-Control: no-store")
print("Connection: close")
print("")

local ADDR_TX_R = 5
local ADDR_TX_W = 6
local ADDR_TX_BUF = 272
local TX_SIZE     = 128

local hdr = fa.sharedmemory("read", 0, 8)
if not hdr or #hdr < 8 or string.sub(hdr, 1, 4) ~= "IJAT" then
  print('{"ok":0,"err":"bridge not running"}')
  return
end

local qs = (arg and arg[1]) and string.gsub(arg[1], "%s+", "") or ""
local h_str = string.match(qs, "h=([0-9a-fA-F]+)") or ""

local bytes = {}
for i = 1, #h_str, 2 do
  local pair = string.sub(h_str, i, i + 1)
  if #pair == 2 then
    bytes[#bytes + 1] = string.char(tonumber(pair, 16))
  end
end

local tx_r = string.byte(hdr, 6) % TX_SIZE
local tx_w = string.byte(hdr, 7) % TX_SIZE

local used = (tx_w - tx_r) % TX_SIZE
local free = (TX_SIZE - 1) - used

local n = math.min(#bytes, free)
if n > 0 then
  local data = table.concat(bytes, "", 1, n)
  local first = math.min(n, TX_SIZE - tx_w)
  fa.sharedmemory("write", ADDR_TX_BUF + tx_w, first, string.sub(data, 1, first))
  if n > first then
    fa.sharedmemory("write", ADDR_TX_BUF, n - first, string.sub(data, first + 1))
  end
  tx_w = (tx_w + n) % TX_SIZE
  fa.sharedmemory("write", ADDR_TX_W, 1, string.char(tx_w))
end

print('{"ok":1,"n":' .. n .. ',"free":' .. (free - n) .. '}')
