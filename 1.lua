local ui = require "ui"

local win = ui.createWindow("记忆解密助手", 340, 540)
win:setBgColor(0xFF161625)
win:setPos(80, 180)

win:addLabel("title", "持续扫描解密", 22, 0xFFE6E6E6, 0, 20, 340, 40)
win:setLabelAlign("title", "center")

win:addLabel("lab1", "网格坐标", 14, 0xFFA0A0B0, 24, 70, 280, 24)
win:addEdit("left", "100", 12, 0xFFFFFFFF, 0xFF252540, 24, 100, 130, 38)
win:addEdit("top", "300", 12, 0xFFFFFFFF, 0xFF252540, 166, 100, 130, 38)
win:addEdit("right", "920", 12, 0xFFFFFFFF, 0xFF252540, 24, 145, 130, 38)
win:addEdit("bottom", "620", 12, 0xFFFFFFFF, 0xFF252540, 166, 145, 130, 38)

win:addLabel("lab2", "目标 RGB", 14, 0xFFA0A0B0, 24, 195, 280, 24)
win:addEdit("r", "115", 12, 0xFFFFFFFF, 0xFF252540, 24, 225, 90, 38)
win:addEdit("g", "168", 12, 0xFFFFFFFF, 0xFF252540, 115, 225, 90, 38)
win:addEdit("b", "224", 12, 0xFFFFFFFF, 0xFF252540, 206, 225, 90, 38)

win:addLabel("lab4", "容差", 14, 0xFFA0A0B0, 24, 275, 100, 24)
win:addEdit("offset", "25", 12, 0xFFFFFFFF, 0xFF252540, 130, 275, 80, 38)

win:addLabel("status", "状态：就绪", 14, 0xFFA0A0B0, 24, 325, 280, 24)
win:addLabel("countLabel", "已点击：0", 14, 0xFFA0A0B0, 24, 355, 280, 24)

win:addButton("startBtn", "开始扫描", 16, 0xFFFFFFFF, 0xFF1E5AA8, 24, 395, 130, 46)
win:addButton("stopBtn", "停止扫描", 16, 0xFFFFFFFF, 0xFFAA1E1E, 186, 395, 130, 46)

local running = false
local clickedCount = 0

function colorToRGB(color)
    return (color >> 16) & 0xFF, (color >> 8) & 0xFF, color & 0xFF
end

function startScan()
    if running then
        toast("已在运行中")
        return
    end

    local left = tonumber(win:getEditText("left")) or 100
    local top = tonumber(win:getEditText("top")) or 300
    local right = tonumber(win:getEditText("right")) or 920
    local bottom = tonumber(win:getEditText("bottom")) or 620
    local tarR = tonumber(win:getEditText("r")) or 115
    local tarG = tonumber(win:getEditText("g")) or 168
    local tarB = tonumber(win:getEditText("b")) or 224
    local offset = tonumber(win:getEditText("offset")) or 25

    local rows, cols = 4, 8
    local cellW = (right - left) / cols
    local cellH = (bottom - top) / rows
    local target = {}
    clickedCount = 0
    running = true

    win:setLabelText("status", "状态：扫描中...")
    win:setLabelText("countLabel", "已点击：0")
    toast("开始持续扫描，点“停止”结束")
    win:hide()

    while running do
        for r = 0, rows - 1 do
            for c = 0, cols - 1 do
                if not running then break end
                local x = left + cellW * (c + 0.5)
                local y = top + cellH * (r + 0.5)
                local color = getPixelColor(x, y)
                local cr, cg, cb = colorToRGB(color)
                local key = r .. "-" .. c
                if not target[key] and
                   math.abs(cr - tarR) <= offset and
                   math.abs(cg - tarG) <= offset and
                   math.abs(cb - tarB) <= offset then
                    tap(x, y)
                    target[key] = true
                    clickedCount = clickedCount + 1
                    win:setLabelText("countLabel", "已点击：" .. clickedCount)
                    toast("点击 " .. key)
                    mSleep(250)
                end
            end
        end
        mSleep(30)
    end

    win:show()
    win:setLabelText("status", "状态：已停止")
    toast("停止，共点击 " .. clickedCount .. " 个方块")
end

function stopScan()
    if running then
        running = false
        toast("正在停止...")
    else
        toast("未在运行")
    end
end

win:onButtonClick("startBtn", startScan)
win:onButtonClick("stopBtn", stopScan)

win:show()

while true do
    mSleep(1000)
end
