# OSAGE UI

Roblox用UIライブラリ。

```lua
local OSAGE = loadstring(game:HttpGet("https://raw.githubusercontent.com/0rnx4/OSAGE-UI/main/main.lua"))()
local Window = OSAGE:CreateWindow({ Title = "OSAGE UI" })
local Tab = Window:Tab("メイン")
Tab:Toggle("機能", { Callback = function(v) end })
```
