-- ============= 配置区 =============
local CONFIG = {
    CollectTime = 5,      -- 采集闪烁总时长（秒）
    TapInterval = 0.25,   -- 每次点击间隔（秒）
    -- 目标蓝色的RGB色值（可根据游戏实际显示微调）
    TargetColor = Color3.fromRGB(115, 168, 224),
    -- 颜色匹配容差（0-1，数值越大越宽松）
    ColorTolerance = 0.15,
    -- 解密网格UI的路径（找不到请自行用 Dex 查看UI层级修改）
    GridPath = "PlayerGui.ScreenGui.MemoryPanel.Grid"
}
-- ===================================

local Players = game:GetService("Players")
local Player = Players.LocalPlayer
local PlayerGui = Player.PlayerGui

-- 颜色匹配判断
local function matchColor(c1, c2, tol)
    return math.abs(c1.R - c2.R) <= tol
       and math.abs(c1.G - c2.G) <= tol
       and math.abs(c1.B - c2.B) <= tol
end

-- 查找网格UI
local function getGrid()
    local ok, grid = pcall(function()
        return PlayerGui:FindFirstChild(CONFIG.GridPath:match("^[^%.]+"))
            and PlayerGui[CONFIG.GridPath:match("^[^%.]+")]
            :FindFirstChild(CONFIG.GridPath:match("%.([^%.]+)$"), true)
    end)
    if not ok or not grid then
        warn("找不到解密网格UI，请修改 CONFIG.GridPath")
        return nil
    end
    return grid
end

-- 主逻辑
local function startAutoSolve()
    local grid = getGrid()
    if not grid then return end

    local cells = grid:GetChildren()
    local targetCells = {}

    print("开始采集闪烁位置，时长"..CONFIG.CollectTime.."秒")
    local start = os.clock()

    -- 采集阶段：记录所有闪烁过的蓝色方块
    while os.clock() - start < CONFIG.CollectTime do
        for _, cell in ipairs(cells) do
            if cell:IsA("GuiObject") and not targetCells[cell] then
                if matchColor(cell.BackgroundColor3, CONFIG.TargetColor, CONFIG.ColorTolerance) then
                    targetCells[cell] = true
                end
            end
        end
        task.wait(0.02)
    end

    print("采集完成，共识别到 "..#targetCells.." 个目标方块，开始点击")
    task.wait(0.5)

    -- 点击阶段：逐个点击目标
    for cell, _ in pairs(targetCells) do
        if cell and cell.Parent then
            -- 模拟鼠标点击
            local virtualInput = game:GetService("VirtualInputManager")
            local absPos = cell.AbsolutePosition + cell.AbsoluteSize / 2
            virtualInput:SendMouseButtonEvent(absPos.X, absPos.Y, 0, true, game, 1)
            task.wait()
            virtualInput:SendMouseButtonEvent(absPos.X, absPos.Y, 0, false, game, 1)
            task.wait(CONFIG.TapInterval)
        end
    end

    print("自动解密执行完成")
end

-- 执行
startAutoSolve()
