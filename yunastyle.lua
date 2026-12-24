--[[
Rune Fencer - the "yuna" look.

This file is based on YunaUI by Yunas - https://github.com/YunasXI/yunaui
(Copyright (C) 2026 Yunas, GPL-3.0 with an additional attribution term; see NOTICE-YunaUI.txt and LICENSE.)
The palette, the tooltip card, the theme colours, the diamond mark, the letter-spaced section names and the font
handling below are taken from YunaUI's yunaui.lua and adapted for this addon.
]]

local imgui = require('imgui')

local M = {}

-- the palette (YunaUI's C table)
M.C = {
    bg = { 0.086, 0.098, 0.145, 1.00 }, frame = { 0.176, 0.196, 0.271, 1.00 }, frame_hi = { 0.220, 0.243, 0.333, 1.00 },
    border = { 0.560, 0.620, 1.000, 0.12 }, ice = { 0.550, 0.880, 1.000, 1.00 },
    text = { 0.910, 0.922, 0.957, 1.00 }, muted = { 0.545, 0.576, 0.667, 1.00 },
    acc = { 0.74, 0.66, 0.95, 1.00 },                        -- the soft lavender accent
    pbg = { 0.068, 0.066, 0.088 }, pframe = { 0.165, 0.158, 0.205 },   -- the panel: near-black with a hint of violet
    hp = { 1.000, 0.36, 0.62 }, hp2 = { 0.86, 0.24, 0.86 },            -- pink to magenta
    mp = { 0.40, 0.55, 1.00 }, mp2 = { 0.62, 0.40, 1.00 },             -- blue to violet
}
M.NEON, M.NEON2 = { 0.86, 0.24, 0.86 }, { 1.00, 0.42, 0.72 }

local function u32(c) return imgui.GetColorU32(c) end

-- Tooltips in YunaUI's style: a dark violet card with rounded corners, a thin violet edge, a pink-to-violet line along
-- the top; the first line white, the rest softer.
function M.tip(t)
    t = tostring(t or '')
    if not (imgui.BeginTooltip and imgui.EndTooltip) then imgui.SetTooltip(t) return end
    imgui.PushStyleVar(ImGuiStyleVar_WindowRounding, 6)
    imgui.PushStyleVar(ImGuiStyleVar_WindowPadding, { 7, 3 })
    imgui.PushStyleVar(ImGuiStyleVar_WindowBorderSize, 1)
    imgui.PushStyleColor(ImGuiCol_PopupBg, { 0.045, 0.040, 0.065, 0.96 })
    imgui.PushStyleColor(ImGuiCol_Border, { 0.62, 0.40, 1.00, 0.55 })
    imgui.PushStyleColor(ImGuiCol_Text, { 0.93, 0.92, 0.98, 1 })
    if imgui.BeginTooltip() ~= false then
        imgui.SetWindowFontScale(0.88)
        local first = true
        for line in (t .. '\n'):gmatch('([^\n]*)\n') do
            if first then imgui.Text(line) else imgui.TextColored({ 0.70, 0.68, 0.80, 1 }, line) end
            first = false
        end
        pcall(function()                                             -- the line along the top
            local dl = imgui.GetWindowDrawList()
            local wx, wy = imgui.GetWindowPos()
            local ww = imgui.GetWindowSize()
            if type(wx) == 'table' then wx, wy = wx.x or wx[1], wx.y or wx[2] end
            if type(ww) == 'table' then ww = ww.x or ww[1] end
            local p1, p2 = u32({ 1.0, 0.36, 0.62, 0.9 }), u32({ 0.62, 0.40, 1.0, 0.9 })
            dl:AddRectFilledMultiColor({ wx + 6, wy + 1 }, { wx + ww - 6, wy + 2 }, p1, p2, p2, p1)
        end)
        imgui.SetWindowFontScale(1)
        imgui.EndTooltip()
    end
    imgui.PopStyleColor(3)
    imgui.PopStyleVar(3)
end

-- the colours of YunaUI's panel theme (its push_theme), without the window background and padding that this addon
-- lays out itself. Returns the number of colours and style variables pushed, for the matching Pop calls.
function M.push_colors()
    local C = M.C
    local cols = {
        { ImGuiCol_Border, { 1, 1, 1, 0.08 } }, { ImGuiCol_Text, C.text }, { ImGuiCol_TextDisabled, C.muted },
        { ImGuiCol_Button, { 1, 1, 1, 0.035 } }, { ImGuiCol_ButtonHovered, { 1, 1, 1, 0.08 } }, { ImGuiCol_ButtonActive, { 1, 1, 1, 0.12 } },
        { ImGuiCol_Separator, { 1, 1, 1, 0.07 } },
    }
    local nc = 0
    for _, c in ipairs(cols) do if c[1] ~= nil then imgui.PushStyleColor(c[1], c[2]) nc = nc + 1 end end
    return nc, 0
end

-- a small diamond (the panel's mark): an outline, and a filled one inside when it is lit
function M.diamond(dl, cx, cy, r, lit, alpha)
    alpha = alpha or 1
    local c = u32({ lit and M.NEON2[1] or 0.62, lit and M.NEON2[2] or 0.60, lit and M.NEON2[3] or 0.70, alpha })
    dl:AddLine({ cx, cy - r }, { cx + r, cy }, c, 1.4)
    dl:AddLine({ cx + r, cy }, { cx, cy + r }, c, 1.4)
    dl:AddLine({ cx, cy + r }, { cx - r, cy }, c, 1.4)
    dl:AddLine({ cx - r, cy }, { cx, cy - r }, c, 1.4)
    local q = r * 0.45
    local f = u32(lit and { 0.95, 0.85, 1, alpha } or { 0.55, 0.52, 0.65, alpha * 0.8 })
    dl:AddTriangleFilled({ cx, cy - q }, { cx + q, cy }, { cx, cy + q }, f)
    dl:AddTriangleFilled({ cx, cy + q }, { cx - q, cy }, { cx, cy - q }, f)
end

-- the font: TeX Gyre Adventor (the AvantGarde-style font of YunaUI), from the fonts folder
M.font = nil
function M.load_fonts(path)
    if M.font ~= nil then return end
    M.font = false
    pcall(function()
        local file = (path:gsub('[\\/]$', '')) .. '\\fonts\\texgyreadventor-regular.otf'
        local f = io.open(file, 'rb')
        if not f then return end
        f:close()
        local ok, font = pcall(imgui.AddFontFromFileTTF, file, 15)
        if ok and font then M.font = font end
    end)
end

local pushed = 0
function M.push_font()
    if not M.font then return false end
    local ok = pcall(imgui.PushFont, M.font)
    if ok then pushed = pushed + 1 end
    return ok
end
function M.pop_font()
    if pushed > 0 then pcall(imgui.PopFont) pushed = pushed - 1 end
end

return M
