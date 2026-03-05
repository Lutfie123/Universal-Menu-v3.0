-- Universal Menu v3.0 Loader
local url = "https://raw.githubusercontent.com/Lutfie123/Universal-Menu-v3/main/"
local parts = {"Part1.lua", "Part2.lua", "Part3.lua", "Part4.lua"}

for _, part in ipairs(parts) do
    local success, result = pcall(function()
        return game:HttpGet(url .. part)
    end)
    
    if success and result then
        local func, err = loadstring(result)
        if func then
            local execSuccess, execErr = pcall(func)
            if not execSuccess then
                warn("Failed to execute " .. part .. ": " .. tostring(execErr))
            end
        else
            warn("Failed to compile " .. part .. ": " .. tostring(err))
        end
    else
        warn("Failed to fetch: " .. part)
    end
end
