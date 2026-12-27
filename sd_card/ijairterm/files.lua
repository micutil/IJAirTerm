-- IJAirTerm: List or read .bas files from /bas on FlashAir
-- GET /ijairterm/files.lua           -> {"ok":1,"files":["hello.bas",...]}
-- GET /ijairterm/files.lua?get=name  -> raw file content (text/plain)

local qs = (arg and arg[1]) and string.gsub(arg[1], "[\r\n]+", "") or ""
local get_name = string.match(qs, "get=([^&]+)")

if get_name then
  -- Sanitize filename (prevent directory traversal)
  get_name = string.gsub(get_name, "%.%.", "")
  get_name = string.gsub(get_name, "/", "")
  local f = io.open("/bas/" .. get_name, "r")
  if not f then
    print("HTTP/1.1 404 Not Found")
    print("Content-Type: text/plain")
    print("Connection: close")
    print("")
    print("Not Found")
    return
  end
  local body = f:read("*a") or ""
  f:close()
  print("HTTP/1.1 200 OK")
  print("Content-Type: text/plain; charset=utf-8")
  print("Cache-Control: no-store")
  print("Connection: close")
  print("")
  io.write(body)
  return
end

print("HTTP/1.1 200 OK")
print("Content-Type: application/json")
print("Cache-Control: no-store")
print("Connection: close")
print("")

local list = {}
for fname in lfs.dir("/bas") do
  if fname ~= "." and fname ~= ".." then
    local attr = lfs.attributes("/bas/" .. fname)
    if attr and attr.mode == "file" then
      list[#list + 1] = '"' .. string.gsub(fname, '"', '\\"') .. '"'
    end
  end
end

print('{"ok":1,"files":[' .. table.concat(list, ",") .. ']}')
