print("HTTP/1.1 200 OK")
local qs = (arg and arg[1]) and string.gsub(arg[1], "[\r\n]+", "") or ""

local function read_file(path)
  local f = io.open(path, "rb")
  if not f then return "" end
  local s = f:read("*a") or ""
  f:close()
  return s
end

local function json_esc(s)
  s = string.gsub(s, "\\", "\\\\")
  s = string.gsub(s, '"', '\\"')
  s = string.gsub(s, "\r", "")
  s = string.gsub(s, "\n", "\\n")
  return s
end

if string.find(qs, "api=1") then
  print("Content-Type: application/json")
  print("Cache-Control: no-store")
  print("Connection: close")
  print("")
  local cfg_raw = read_file("/SD_WLAN/CONFIG")
  local baud_raw = read_file("/ijairterm/baud.txt")
  local baud = string.match(baud_raw, "%d+") or "9600"
  print('{"ok":1,"baud":"' .. json_esc(baud) .. '","cfg":"' .. json_esc(cfg_raw) .. '"}')
  return
end

print("Content-Type: text/html; charset=utf-8")
print("Cache-Control: no-store")
print("Connection: close")
print("")

local f = io.open("/ijairterm/setup.html", "rb")
if f then
  while true do
    local chunk = f:read(1024)
    if not chunk then break end
    io.write(chunk)
  end
  f:close()
else
  print("<h1>setup.html not found</h1>")
end
