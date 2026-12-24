-- launcher.lua - a small draggable button that stands in for an addon's full window.
--
-- The addon shows the button instead of its window; clicking the button opens the window. The window's own close button
-- brings the button back. The button stays where you drag it (saved in a small file of its own, so it is in the same place
-- after a reboot) and every addon gets its own symbol, drawn with shapes (no font glyphs, so it looks the same everywhere).
--
-- Use:
--     local launcher = require('launcher')
--     local lb = launcher.new({ id = 'myaddon', title = 'My Addon', icon = 'medal', accent = { 0.94, 0.77, 0.42, 1 }, x = 24, y = 140,
--                               file = function() return 'C:\\...\\button.cfg' end })
--     lb:load()                                  -- once, at load: reads the saved position and the on / off choice
--     if window_is_open then draw_window() elseif lb.enabled then lb:draw(function() open_window() end) end
--
-- Icons: 'medal', 'bolt', 'duo'. lb.enabled is the "use the button" choice (lb:set_enabled(false) to go back to the plain window).

require('common')
local imgui = require('imgui')
local bit   = bit or require('bit')

local M = {}
local SIZE = 42

local function xy(a, b)
    if type(a) == 'table' then return a.x or a[1] or 0, a.y or a[2] or 0 end
    return a or 0, b or 0
end

----------------------------------------------------------------------
-- The symbols (cx, cy = centre, s = half size, a = accent colour, bg = the dark of the button)
----------------------------------------------------------------------
local ICONS = {}

function ICONS.medal(dl, cx, cy, s, u, a, bg)                      -- a medal on a ribbon: Records of Eminence
    dl:AddTriangleFilled({ cx - s * 0.75, cy - s }, { cx - s * 0.05, cy - s }, { cx + s * 0.25, cy }, u(a, 0.65))
    dl:AddTriangleFilled({ cx + s * 0.75, cy - s }, { cx + s * 0.05, cy - s }, { cx - s * 0.25, cy }, u(a, 0.65))
    dl:AddCircleFilled({ cx, cy + s * 0.28 }, s * 0.68, u(a, 1), 24)
    dl:AddCircle({ cx, cy + s * 0.28 }, s * 0.42, u(bg, 1), 20, 1.6)
    dl:AddCircleFilled({ cx, cy + s * 0.28 }, s * 0.14, u(bg, 1), 12)
end

function ICONS.bolt(dl, cx, cy, s, u, a, bg)                       -- a lightning bolt: Mana Burner
    dl:AddTriangleFilled({ cx + s * 0.30, cy - s }, { cx - s * 0.55, cy + s * 0.12 }, { cx + s * 0.12, cy + s * 0.12 }, u(a, 1))
    dl:AddTriangleFilled({ cx - s * 0.12, cy - s * 0.12 }, { cx + s * 0.55, cy - s * 0.12 }, { cx - s * 0.30, cy + s }, u(a, 1))
end

function ICONS.duo(dl, cx, cy, s, u, a, bg)                        -- two windows, the second one following: Dual Boxer
    dl:AddRect({ cx - s * 0.95, cy - s * 0.85 }, { cx + s * 0.25, cy + s * 0.25 }, u(a, 0.75), 3, 0, 2)
    dl:AddRectFilled({ cx - s * 0.25, cy - s * 0.25 }, { cx + s * 0.95, cy + s * 0.85 }, u(a, 1), 3)
    dl:AddTriangleFilled({ cx + s * 0.05, cy + s * 0.02 }, { cx + s * 0.05, cy + s * 0.58 }, { cx + s * 0.55, cy + s * 0.30 }, u(bg, 1))
end

M.icons = ICONS

----------------------------------------------------------------------
-- The button
----------------------------------------------------------------------
function M.new(opts)
    local L = {
        id = opts.id or 'addon', title = opts.title or 'Addon', icon = opts.icon or 'medal',
        accent = opts.accent or { 0.94, 0.77, 0.42, 1 },
        default = { opts.x or 24, opts.y or 120 },
        file = opts.file,
        enabled = true, pos = nil, placed = false, press = nil, loaded_path = nil,
    }

    local function path() local ok, p = pcall(L.file or function() return nil end) return ok and p or nil end

    function L:save()
        local p = path()
        if not p then return end
        pcall(function()
            local dir = p:match('^(.*)[\\/][^\\/]*$')
            if dir then ashita.fs.create_dir(dir) end
            local f = io.open(p, 'w')
            if f then
                local x, y = (self.pos or self.default)[1], (self.pos or self.default)[2]
                f:write(('return { x = %d, y = %d, on = %s }\n'):format(x, y, tostring(self.enabled)))
                f:close()
            end
        end)
    end

    -- read the saved position and the on / off choice (again when the file changes, e.g. another character logged in)
    function L:load()
        local p = path()
        if not p or p == self.loaded_path then return false end
        self.loaded_path = p
        pcall(function()
            local chunk = loadfile(p)
            local t = chunk and chunk()
            if type(t) == 'table' then
                if type(t.x) == 'number' and type(t.y) == 'number' then self.pos = { t.x, t.y } self.placed = false end
                if type(t.on) == 'boolean' then self.enabled = t.on end
            end
        end)
        return true
    end

    function L:set_enabled(on) self.enabled = on and true or false self:save() end

    function L:reset()                                          -- back to the default place
        self.pos, self.placed = nil, false
        self:save()
    end

    -- draw the button; on_click() is called once when it is clicked (not when it is dragged)
    function L:draw(on_click)
        if not self.enabled then return end
        self:load()
        local pos = self.pos or self.default
        local u = function(c, a) return imgui.GetColorU32({ c[1], c[2], c[3], a or c[4] or 1 }) end
        local bg, bg_hi = { 0.055, 0.060, 0.075, 0.96 }, { 0.115, 0.122, 0.150, 0.98 }

        if not self.placed then imgui.SetNextWindowPos({ pos[1], pos[2] }, ImGuiCond_Always) self.placed = true end
        imgui.SetNextWindowSize({ SIZE, SIZE }, ImGuiCond_Always)
        imgui.PushStyleVar(ImGuiStyleVar_WindowPadding, { 0, 0 })
        imgui.PushStyleVar(ImGuiStyleVar_WindowRounding, 9)
        imgui.PushStyleColor(ImGuiCol_WindowBg, { 0, 0, 0, 0 })
        imgui.PushStyleColor(ImGuiCol_Border, { 0, 0, 0, 0 })
        local flags = bit.bor(ImGuiWindowFlags_NoTitleBar, ImGuiWindowFlags_NoResize, ImGuiWindowFlags_NoScrollbar,
            ImGuiWindowFlags_NoScrollWithMouse, ImGuiWindowFlags_NoCollapse, ImGuiWindowFlags_NoSavedSettings, ImGuiWindowFlags_NoFocusOnAppearing)
        local clicked = false
        if imgui.Begin('##launcher_' .. self.id, { true }, flags) then
            local wx, wy = xy(imgui.GetWindowPos())
            local dl = imgui.GetWindowDrawList()
            local hovered = imgui.IsWindowHovered()
            dl:AddRectFilled({ wx, wy }, { wx + SIZE, wy + SIZE }, u(hovered and bg_hi or bg), 9)
            dl:AddRect({ wx, wy }, { wx + SIZE, wy + SIZE }, u(self.accent, hovered and 0.95 or 0.55), 9, 0, 1.6)
            local paint = ICONS[self.icon] or ICONS.medal
            paint(dl, wx + SIZE / 2, wy + SIZE / 2, SIZE / 2 - 9, u, self.accent, bg)

            -- click or drag? a press that moves less than a few pixels is a click; anything else was a drag (the window moves by itself)
            local ok, mx, my = pcall(imgui.GetMousePos)
            if ok then
                mx, my = xy(mx, my)
                if hovered and imgui.IsMouseClicked(0) then self.press = { mx, my } end
                if self.press and imgui.IsMouseReleased(0) then
                    local dx, dy = mx - self.press[1], my - self.press[2]
                    self.press = nil
                    if dx * dx + dy * dy < 25 then
                        clicked = true
                    else
                        self.pos = { math.floor(wx + 0.5), math.floor(wy + 0.5) }
                        self:save()
                    end
                end
            end
            if hovered and not self.press then imgui.SetTooltip(self.title .. '  -  click to open, drag to move') end
        end
        imgui.End()
        imgui.PopStyleColor(2)
        imgui.PopStyleVar(2)
        if clicked and on_click then on_click() end
    end

    return L
end

return M
