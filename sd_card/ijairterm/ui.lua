print("HTTP/1.1 200 OK")
print("Content-Type: text/html; charset=utf-8")
print("Cache-Control: no-store")
print("Connection: close")
print("")

local f = io.open("/index.html", "rb")
if f then
  while true do
    local chunk = f:read(1024)
    if not chunk then break end
    io.write(chunk)
  end
  f:close()
else
  print("<h1>index.html not found</h1>")
end
