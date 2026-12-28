-- IJAirTerm: FlashAir Resident Serial <-> SharedMemory Bridge
-- Runs automatically at boot via SD_WLAN/CONFIG: LUA_RUN_SCRIPT=/ijairterm/bridge.lua
-- Requires IFMODE=1 in SD_WLAN/CONFIG.
--
-- Shared Memory Layout (400 bytes total, fits in 512B W-03/W-04):
--   0..3   (4B): Magic "IJAT"
--   4      (1B): rx_w (0..255) - written by bridge.lua
--   5      (1B): tx_r (0..127) - updated by bridge.lua
--   6      (1B): tx_w (0..127) - written by send.lua
--   7      (1B): hb   (0..255) - heartbeat counter
--   8..15  (8B): reserved
--   16..271  (256B): RX ring buffer (IchigoJam OUT -> Browser)
--   272..399 (128B): TX ring buffer (Browser -> IchigoJam IN)

local MAGIC = "IJAT"
local ADDR_RX_W = 4
local ADDR_TX_R = 5
local ADDR_TX_W = 6
local ADDR_HB   = 7
local ADDR_RX_BUF = 16
local RX_SIZE     = 256
local ADDR_TX_BUF = 272
local TX_SIZE     = 128

local function read_baud()
  local f = io.open("/ijairterm/baud.txt", "r")
  if f then
    local s = f:read("*a")
    f:close()
    local n = tonumber(s and string.match(s, "%d+"))
    if n and n >= 1200 and n <= 230400 then
      return n
    end
  end
  return 115200
end

local function u8_read(addr)
  local s = fa.sharedmemory("read", addr, 1)
  if s and #s == 1 then
    return string.byte(s, 1)
  end
  return 0
end

local function u8_write(addr, val)
  fa.sharedmemory("write", addr, 1, string.char(val % 256))
end

-- Initialize shared memory header
fa.sharedmemory("write", 0, 16, MAGIC .. string.rep("\0", 12))
fa.sharedmemory("write", ADDR_RX_BUF, RX_SIZE, string.rep("\0", RX_SIZE))
fa.sharedmemory("write", ADDR_TX_BUF, TX_SIZE, string.rep("\0", TX_SIZE))

local baud = read_baud()
if baud ~= 115200 then
  -- IchigoJam boots at 115200bps by default; switch it to target baud automatically
  fa.serial("init", 115200)
  sleep(500)
  fa.serial("write", 10)
  sleep(30)
  local cmd = "BPS " .. tostring(baud) .. "\n"
  for i = 1, #cmd do
    fa.serial("write", string.byte(cmd, i))
    sleep(10)
  end
  sleep(50)
end
fa.serial("init", baud)
sleep(100)
for i = 1, 16 do
  fa.serial("write", 8)
  sleep(3)
end
sleep(30)
for i = 1, 256 do
  if fa.serial("read") == nil then break end
end

local rx_w = 0
local tx_r = 0
local hb = 0
local idle_loops = 0

while true do
  local did_work = false

  -- 1. Drain UART RX -> RX ring buffer
  local rx_chunks = {}
  for i = 1, 256 do
    local b = fa.serial("read")
    if b == nil then
      break
    end
    rx_chunks[#rx_chunks + 1] = string.char(b)
  end

  if #rx_chunks > 0 then
    did_work = true
    local data = table.concat(rx_chunks)
    local n = #data
    local first = math.min(n, RX_SIZE - rx_w)
    fa.sharedmemory("write", ADDR_RX_BUF + rx_w, first, string.sub(data, 1, first))
    if n > first then
      fa.sharedmemory("write", ADDR_RX_BUF, n - first, string.sub(data, first + 1))
    end
    rx_w = (rx_w + n) % RX_SIZE
    u8_write(ADDR_RX_W, rx_w)
  end

  -- 2. Drain TX ring buffer -> UART TX
  local tx_w = u8_read(ADDR_TX_W) % TX_SIZE
  if tx_r ~= tx_w then
    did_work = true
    local count
    if tx_w > tx_r then
      count = tx_w - tx_r
    else
      count = TX_SIZE - tx_r
    end
    if count > 32 then count = 32 end
    local chunk = fa.sharedmemory("read", ADDR_TX_BUF + tx_r, count)
    if chunk and #chunk > 0 then
      for i = 1, #chunk do
        local c = string.byte(chunk, i)
        fa.serial("write", c)
        local loops = (c == 10 or c == 13) and 15 or 4
        for w = 1, loops do
          for j = 1, 32 do
            local rb = fa.serial("read")
            if rb == nil then break end
            fa.sharedmemory("write", ADDR_RX_BUF + rx_w, 1, string.char(rb))
            rx_w = (rx_w + 1) % RX_SIZE
            u8_write(ADDR_RX_W, rx_w)
          end
          sleep(2)
        end
      end
      tx_r = (tx_r + #chunk) % TX_SIZE
      u8_write(ADDR_TX_R, tx_r)
    end
  end

  if did_work then
    idle_loops = 0
  else
    idle_loops = idle_loops + 1
    if idle_loops % 50 == 0 then
      hb = (hb + 1) % 256
      u8_write(ADDR_HB, hb)
    end
    if idle_loops % 400 == 0 then
      collectgarbage()
    end
    sleep(5)
  end
end
