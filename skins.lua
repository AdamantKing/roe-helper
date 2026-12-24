-- skins.lua  -  the looks of Rune Fencer for my other Ashita v4 addons (ChainFinder, Reimmanence, Dual Chains, RoE Helper)
--
--   Modern   the classic dark-and-gold theme
--   Aurora   deep ink panels, teal-to-violet accents (the look these addons had so far)
--   Game     the game's own menu windows (textures from XIUI), cream text with a shadow
--   YunaUI   near-black violet panels, lavender edges, a pink-to-violet line on top, spaced capitals, TeX Gyre Adventor
--   VenGo    the same family with VenGo's colour themes (7 accents, 6 backgrounds)
--
-- Pick one with the "Look" button at the bottom left of any window; the choice is remembered in
-- config\addons\<addon>\skin.cfg.
--
-- Usage (replaces the old  require('aurora')(theme)  line):
--     local theme = require('theme')
--     require('skins')(theme)
--     theme.persist_scale('myaddon')           -- optional, as before
--
-- Needs next to it: aurora.lua (scale bar), and for the extra looks windowskin.lua, yunastyle.lua, assets\backgrounds\ and
-- fonts\.  Without those files the Game / YunaUI / VenGo looks fall back to flat panels and the normal font.
--
-- Credits: the YunaUI look is based on YunaUI by Yunas - https://github.com/YunasXI/yunaui (GPL-3.0, see NOTICE-YunaUI.txt).
-- The VenGo colour themes are based on VenGo by ChadBrowick - https://github.com/ChadBrowick/VenGo (GPL-3.0, see NOTICE-VenGo.txt).
-- The window textures come from XIUI - https://github.com/tirem/XIUI (GPL-3.0, see assets\backgrounds\NOTICE.txt).

local imgui = require('imgui')

local function try_require(name)
    local ok, m = pcall(require, name)
    if ok and type(m) == 'table' then return m end
    return nil
end

local function lerp(a, b, t) return a + (b - a) * t end
local function mix(c1, c2, t, a)
    return { lerp(c1[1], c2[1], t), lerp(c1[2], c2[2], t), lerp(c1[3], c2[3], t), a or 1 }
end
local function col4(c, a) return { c[1], c[2], c[3], a or c[4] or 1 } end
local function xy(a, b)
    if type(a) == 'table' then return a.x or a[1] or 0, a.y or a[2] or 0 end
    return a or 0, b or 0
end

-- VenGo's colour themes: accent = { key, name, main, second, soft }; bg = { key, name, window, frames, panel, wells }
local VG_ACCENTS = {
    { 'pink',    'Pink & violet', { 1.00, 0.42, 0.72 }, { 0.62, 0.40, 1.00 }, { 0.74, 0.66, 0.95 } },
    { 'ocean',   'Ocean',         { 0.35, 0.70, 1.00 }, { 0.25, 0.90, 0.85 }, { 0.66, 0.82, 0.98 } },
    { 'emerald', 'Emerald',       { 0.40, 0.92, 0.60 }, { 0.25, 0.78, 0.92 }, { 0.70, 0.92, 0.80 } },
    { 'sunset',  'Sunset',        { 1.00, 0.55, 0.25 }, { 1.00, 0.32, 0.45 }, { 1.00, 0.80, 0.66 } },
    { 'gold',    'Gold',          { 0.98, 0.78, 0.30 }, { 0.95, 0.52, 0.20 }, { 0.98, 0.88, 0.66 } },
    { 'crimson', 'Crimson',       { 1.00, 0.30, 0.36 }, { 0.72, 0.22, 0.50 }, { 0.98, 0.72, 0.76 } },
    { 'ice',     'Ice',           { 0.80, 0.90, 1.00 }, { 0.50, 0.62, 0.85 }, { 0.82, 0.86, 0.94 } },
}
local VG_BGS = {
    { 'violet',   'Violet black', { 0.068, 0.066, 0.088 }, { 0.165, 0.158, 0.205 }, { 0.090, 0.084, 0.115 }, { 0.060, 0.056, 0.080 } },
    { 'black',    'Black',        { 0.045, 0.045, 0.048 }, { 0.140, 0.140, 0.150 }, { 0.065, 0.065, 0.070 }, { 0.035, 0.035, 0.040 } },
    { 'navy',     'Navy',         { 0.045, 0.065, 0.105 }, { 0.130, 0.170, 0.240 }, { 0.065, 0.090, 0.140 }, { 0.035, 0.050, 0.085 } },
    { 'charcoal', 'Charcoal',     { 0.105, 0.105, 0.115 }, { 0.210, 0.210, 0.230 }, { 0.130, 0.130, 0.142 }, { 0.080, 0.080, 0.090 } },
    { 'plum',     'Plum',         { 0.090, 0.050, 0.085 }, { 0.215, 0.140, 0.205 }, { 0.120, 0.070, 0.112 }, { 0.070, 0.038, 0.066 } },
    { 'forest',   'Forest',       { 0.045, 0.075, 0.060 }, { 0.130, 0.190, 0.160 }, { 0.065, 0.100, 0.082 }, { 0.035, 0.058, 0.046 } },
}
local function find(list, key) for _, e in ipairs(list) do if e[1] == key then return e end end return list[1] end

local STYLES = {
    { 'modern', 'Modern' }, { 'aurora', 'Aurora' }, { 'ffxi', 'Game' }, { 'yuna', 'YunaUI' }, { 'vengo', 'VenGo' },
}
local function style_name(key) for _, s in ipairs(STYLES) do if s[1] == key then return s[2] end end return key end

return function(M)
    require('aurora')(M)                       -- the scale bar and the remembered scale
    local C = M.C
    local wskin = try_require('windowskin')
    local yui   = try_require('yunastyle')

    local sk = { style = 'aurora', theme = 2, accent = 'pink', bg = 'violet' }
    M.skin = sk

    if yui and ashita and ashita.events then
        ashita.events.register('load', 'skins_fonts', function()
            pcall(yui.load_fonts, addon.path)
        end)
    end

    -- remembered look ------------------------------------------------------------
    local loaded = false
    local function cfg_dir() return ('%sconfig\\addons\\%s\\'):format(AshitaCore:GetInstallPath(), addon.name) end
    local function load_skin()
        if loaded then return end
        loaded = true
        pcall(function()
            local chunk = loadfile(cfg_dir() .. 'skin.cfg')
            local t = chunk and chunk()
            if type(t) ~= 'table' then return end
            for _, s in ipairs(STYLES) do if t.style == s[1] then sk.style = s[1] end end
            if type(t.theme) == 'number' and t.theme >= 0 and t.theme <= 8 then sk.theme = math.floor(t.theme) end
            if type(t.accent) == 'string' then sk.accent = find(VG_ACCENTS, t.accent)[1] end
            if type(t.bg) == 'string' then sk.bg = find(VG_BGS, t.bg)[1] end
        end)
    end
    local function save_skin()
        pcall(function()
            ashita.fs.create_dir(cfg_dir())
            local f = io.open(cfg_dir() .. 'skin.cfg', 'w')
            if f then
                f:write(('return { style = %q, theme = %d, accent = %q, bg = %q }\n'):format(sk.style, sk.theme, sk.accent, sk.bg))
                f:close()
            end
        end)
    end
    function M.set_style(key)
        for _, s in ipairs(STYLES) do if s[1] == key then sk.style = key save_skin() return true end end
        return false
    end

    -- palettes -------------------------------------------------------------------
    local TEAL, VIOLET = { 0.27, 0.92, 0.80, 1 }, { 0.66, 0.50, 1.00, 1 }
    local function palette()
        local k = sk.style
        if k == 'aurora' then
            return { kind = k, a1 = TEAL, a2 = VIOLET, pop = { 0.050, 0.060, 0.105, 0.99 },
                bg = { 0.030, 0.038, 0.070, 0.965 }, card = { 0.058, 0.070, 0.118, 1 }, frame = { 0.078, 0.092, 0.150, 1 },
                frame_hi = { 0.115, 0.135, 0.215, 1 }, border = { 0.30, 0.85, 0.80, 0.20 }, line = { 0.45, 0.70, 1.00, 0.10 },
                gold = TEAL, gold_dim = col4(TEAL, 0.62), gold_bg = col4(TEAL, 0.95), amber = { 1.00, 0.78, 0.36, 1 }, violet = VIOLET,
                text = { 0.89, 0.93, 0.99, 1 }, muted = { 0.47, 0.53, 0.68, 1 }, green = { 0.55, 0.95, 0.50, 1 }, dark = { 0.020, 0.030, 0.050, 1 } }
        elseif k == 'ffxi' then
            local cream = { 1.0, 0.95, 0.78, 1 }
            return { kind = k, a1 = { 1.0, 0.90, 0.60, 1 }, a2 = { 0.55, 0.65, 1.0, 1 }, pop = { 0.03, 0.04, 0.17, 0.98 },
                bg = { 0.03, 0.04, 0.16, 0.96 }, card = { 0.07, 0.09, 0.30, 0.55 }, frame = { 0.07, 0.09, 0.30, 0.75 },
                frame_hi = { 0.13, 0.16, 0.45, 0.90 }, border = { 0.80, 0.84, 0.96, 1 }, line = { 0.45, 0.52, 0.85, 0.8 },
                gold = cream, gold_dim = col4(cream, 0.62), gold_bg = { 1.0, 0.90, 0.60, 0.95 }, amber = { 1.00, 0.78, 0.36, 1 }, violet = { 0.55, 0.65, 1.0, 1 },
                text = { 0.97, 0.96, 0.92, 1 }, muted = { 0.62, 0.66, 0.86, 1 }, green = { 0.55, 0.95, 0.50, 1 }, dark = { 0.03, 0.04, 0.12, 1 } }
        elseif k == 'yuna' then
            local acc = { 0.74, 0.66, 0.95, 1 }
            return { kind = k, a1 = { 1.000, 0.36, 0.62, 1 }, a2 = { 0.62, 0.40, 1.00, 1 }, pop = { 0.045, 0.040, 0.065, 0.98 },
                bg = { 0.068, 0.066, 0.088, 0.95 }, card = { 0.090, 0.084, 0.115, 1 }, frame = { 0.130, 0.124, 0.170, 1 },
                frame_hi = { 0.200, 0.190, 0.260, 1 }, border = { 0.74, 0.66, 0.95, 0.25 }, line = { 1, 1, 1, 0.07 },
                gold = acc, gold_dim = col4(acc, 0.62), gold_bg = col4(acc, 0.95), amber = { 1.00, 0.78, 0.36, 1 }, violet = { 0.62, 0.40, 1.00, 1 },
                text = { 0.910, 0.922, 0.957, 1 }, muted = { 0.545, 0.576, 0.667, 1 }, green = { 0.45, 0.90, 0.60, 1 }, dark = { 0.050, 0.045, 0.070, 1 } }
        elseif k == 'vengo' then
            local a, b = find(VG_ACCENTS, sk.accent), find(VG_BGS, sk.bg)
            local m, s2, soft = a[3], a[4], a[5]
            local pink = { math.min(1, m[1]), m[2] * 0.86, m[3] * 0.86, 1 }
            local acc = { math.min(1, soft[1] * 1.03), math.min(1, soft[2] * 1.06), math.min(1, soft[3] * 1.03), 1 }
            local fh = { math.min(1, b[4][1] * 1.4), math.min(1, b[4][2] * 1.4), math.min(1, b[4][3] * 1.4), 1 }
            return { kind = k, a1 = pink, a2 = { s2[1], s2[2], s2[3], 1 }, pop = { b[6][1], b[6][2], b[6][3], 0.98 },
                bg = { b[3][1], b[3][2], b[3][3], 0.95 }, card = { b[5][1], b[5][2], b[5][3], 1 }, frame = { b[4][1], b[4][2], b[4][3], 1 },
                frame_hi = fh, border = { soft[1] * 0.74, soft[2] * 0.70, soft[3] * 0.89, 0.45 }, line = { 1, 1, 1, 0.07 },
                gold = acc, gold_dim = col4(acc, 0.62), gold_bg = col4(acc, 0.95), amber = { 1.00, 0.78, 0.36, 1 }, violet = { s2[1], s2[2], s2[3], 1 },
                text = { 0.93, 0.92, 0.98, 1 }, muted = { 0.60, 0.58, 0.70, 1 }, green = { 0.45, 0.90, 0.60, 1 }, dark = { b[6][1] * 0.6, b[6][2] * 0.6, b[6][3] * 0.6, 1 } }
        end
        local gold = { 0.940, 0.770, 0.420, 1 }                -- 'modern': the classic gold theme
        return { kind = 'modern', a1 = gold, a2 = gold, pop = { 0.075, 0.079, 0.092, 0.99 },
            bg = { 0.052, 0.055, 0.064, 0.97 }, card = { 0.082, 0.087, 0.101, 1 }, frame = { 0.110, 0.116, 0.134, 1 },
            frame_hi = { 0.150, 0.157, 0.180, 1 }, border = { 1, 1, 1, 0.06 }, line = { 1, 1, 1, 0.07 },
            gold = gold, gold_dim = col4(gold, 0.62), gold_bg = col4(gold, 0.92), amber = { 1.00, 0.78, 0.36, 1 }, violet = { 0.66, 0.50, 1.00, 1 },
            text = { 0.910, 0.918, 0.935, 1 }, muted = { 0.500, 0.528, 0.590, 1 }, green = { 0.450, 0.900, 0.600, 1 }, dark = { 0.060, 0.060, 0.070, 1 } }
    end
    local function apply()
        for k, v in pairs(palette()) do C[k] = v end
    end
    local function kind() return C.kind or 'modern' end
    local function textured() return kind() == 'ffxi' and sk.theme > 0 and wskin ~= nil end
    local function use_font() return (kind() == 'yuna' or kind() == 'vengo') and yui ~= nil end

    -- tooltips in YunaUI's card for the yuna and vengo looks
    if not imgui.__skin_tip then
        imgui.__skin_tip = true
        local raw = imgui.SetTooltip
        imgui.SetTooltip = function(t)
            if (kind() == 'yuna' or kind() == 'vengo') and yui then
                local ok = pcall(yui.tip, t)
                if ok then return end
            end
            return raw(t)
        end
    end

    -- global style ---------------------------------------------------------------
    local font_on = false
    function M.push()
        M.load_scale()
        load_skin()
        apply()
        local k = kind()
        local glass = (k == 'yuna' or k == 'vengo')
        local border = C.border
        if textured() then border = { 0, 0, 0, 0 } end
        local cols = {
            { ImGuiCol_WindowBg, textured() and { 0, 0, 0, 0 } or C.bg }, { ImGuiCol_ChildBg, { 0, 0, 0, 0 } },
            { ImGuiCol_PopupBg, C.pop },
            { ImGuiCol_Border, border }, { ImGuiCol_Text, C.text }, { ImGuiCol_TextDisabled, C.muted },
            { ImGuiCol_FrameBg, C.frame }, { ImGuiCol_FrameBgHovered, C.frame_hi }, { ImGuiCol_FrameBgActive, C.frame_hi },
            { ImGuiCol_Button, glass and { 1, 1, 1, 0.035 } or C.frame }, { ImGuiCol_ButtonHovered, glass and { 1, 1, 1, 0.08 } or C.frame_hi },
            { ImGuiCol_ButtonActive, glass and { 1, 1, 1, 0.12 } or C.frame_hi },
            { ImGuiCol_Header, col4(C.a1, 0.14) }, { ImGuiCol_HeaderHovered, col4(C.a1, 0.10) }, { ImGuiCol_HeaderActive, col4(C.a1, 0.20) },
            { ImGuiCol_SliderGrab, C.a1 }, { ImGuiCol_SliderGrabActive, C.a2 }, { ImGuiCol_CheckMark, C.a1 },
            { ImGuiCol_PlotHistogram, C.a1 }, { ImGuiCol_Separator, C.line },
            { ImGuiCol_ScrollbarBg, { 0, 0, 0, 0 } }, { ImGuiCol_ScrollbarGrab, col4(C.a1, 0.22) },
            { ImGuiCol_ScrollbarGrabHovered, col4(C.a1, 0.40) }, { ImGuiCol_ScrollbarGrabActive, col4(C.a2, 0.60) },
            { ImGuiCol_TableRowBg, { 0, 0, 0, 0 } },
        }
        for _, c in ipairs(cols) do imgui.PushStyleColor(c[1], c[2]) end
        local wr, cr, fr, pad, fpad
        if k == 'aurora' then wr, cr, fr, pad, fpad = 16, 10, 10, { 18, 16 }, { 11, 6 }
        elseif k == 'ffxi' then wr, cr, fr, pad, fpad = 3, 3, 3, { 16, 14 }, { 10, 6 }
        elseif k == 'yuna' then wr, cr, fr, pad, fpad = 12, 8, 7, { 16, 14 }, { 10, 6 }
        elseif k == 'vengo' then wr, cr, fr, pad, fpad = 12, 10, 9, { 16, 14 }, { 10, 6 }
        else wr, cr, fr, pad, fpad = 12, 8, 6, { 16, 14 }, { 10, 6 } end
        local vars = {
            { ImGuiStyleVar_WindowRounding, wr }, { ImGuiStyleVar_ChildRounding, cr }, { ImGuiStyleVar_FrameRounding, fr },
            { ImGuiStyleVar_GrabRounding, fr }, { ImGuiStyleVar_PopupRounding, cr }, { ImGuiStyleVar_ScrollbarRounding, cr },
            { ImGuiStyleVar_WindowPadding, pad }, { ImGuiStyleVar_FramePadding, fpad },
            { ImGuiStyleVar_ItemSpacing, { 8, 8 } }, { ImGuiStyleVar_WindowBorderSize, 1 }, { ImGuiStyleVar_ScrollbarSize, 7 },
        }
        for _, v in ipairs(vars) do imgui.PushStyleVar(v[1], v[2]) end
        font_on = false
        if use_font() then font_on = yui.push_font() and true or false end
        return #cols, #vars
    end

    local base_pop = M.pop
    function M.pop(nc, nv)
        base_pop(nc, nv)
        if font_on then
            font_on = false
            pcall(yui.pop_font)
        end
    end

    -- windows: the game's textures / the line on top ------------------------------
    local function decorate()
        local k = kind()
        if k ~= 'ffxi' and k ~= 'yuna' and k ~= 'vengo' then return end
        local dl = imgui.GetWindowDrawList()
        local wx, wy = xy(imgui.GetWindowPos())
        local ww, wh = xy(imgui.GetWindowSize())
        if k == 'ffxi' then
            if sk.theme > 0 and wskin then
                local shade = (sk.theme == 2) and 0.50 or 1
                if not wskin.draw(dl, wx, wy, wx + ww, wy + wh, sk.theme, 0.96, 1, shade) then
                    dl:AddRectFilled({ wx, wy }, { wx + ww, wy + wh }, imgui.GetColorU32(C.bg), 3)
                    dl:AddRect({ wx, wy }, { wx + ww, wy + wh }, imgui.GetColorU32(C.border), 3, 0, 1.2)
                end
            end
        else
            local c1, c2 = imgui.GetColorU32(col4(C.a1, 0.95)), imgui.GetColorU32(col4(C.a2, 0.95))
            local y = (k == 'vengo') and (wy + 3) or (wy + 1)
            dl:AddRectFilledMultiColor({ wx + 14, y }, { wx + ww - 14, y + 2 }, c1, c2, c2, c1)
        end
    end

    function M.begin(name, open, extra)
        local flags = bit.bor(ImGuiWindowFlags_NoTitleBar, ImGuiWindowFlags_NoCollapse,
            ImGuiWindowFlags_NoScrollbar, ImGuiWindowFlags_NoScrollWithMouse)
        if extra then flags = bit.bor(flags, extra) end
        M._body = false
        local vis = imgui.Begin(name, open, flags)
        if vis then
            imgui.SetWindowFontScale(M.ui_scale)
            pcall(decorate)
        end
        return vis
    end

    -- the game's own menu buttons (the "Yes / No" Commands menu): a bevelled slab with a bright top edge, a dark drop shadow on
    -- the right and bottom, a glossy left cap. Blue normally, orange-gold when it is on / chosen.
    local slab_hot = {}                                      -- label -> hovered / pressed on the last frame
    local function slab_button(label, size, on)
        local K = M.ui_scale or 1
        local shown = label:gsub('##.*$', '')
        local tw, th = 0, imgui.GetTextLineHeight()
        pcall(function() tw, th = xy(imgui.CalcTextSize(shown)) end)
        local w, h = 0, 0
        if type(size) == 'table' then w, h = size[1] or size.x or 0, size[2] or size.y or 0 end
        if w <= 0 then w = tw + 20 * K end
        if h <= 0 then h = th + 12 * K end
        local sx, sy = xy(imgui.GetCursorScreenPos())
        local hot = slab_hot[label] or {}
        pcall(function()
            local dl = imgui.GetWindowDrawList()
            local u = imgui.GetColorU32
            local x1, y1, x2, y2 = sx, sy, sx + w, sy + h
            local r = 3 * K
            local tint = hot.hover and 1.18 or 1
            local function t(c) return { math.min(1, c[1] * tint), math.min(1, c[2] * tint), math.min(1, c[3] * tint), 1 } end
            local top, bot, hi, lo
            if on then
                top, bot, hi, lo = { 0.38, 0.27, 0.16 }, { 0.20, 0.15, 0.10 }, { 0.82, 0.58, 0.44 }, { 0.42, 0.29, 0.18 }
            else
                top, bot, hi, lo = { 0.42, 0.48, 0.76 }, { 0.17, 0.25, 0.55 }, { 0.82, 0.86, 1.00 }, { 0.30, 0.40, 0.76 }
            end
            if hot.press then top, bot = { top[1] * 0.8, top[2] * 0.8, top[3] * 0.8 }, { bot[1] * 0.8, bot[2] * 0.8, bot[3] * 0.8 } end
            dl:AddRectFilled({ x1 + 3 * K, y1 + 3 * K }, { x2 + 3 * K, y2 + 3 * K }, u({ 0, 0, 0, 0.85 }), r)        -- drop shadow
            local ct, cb = u(t(top)), u(t(bot))
            dl:AddRectFilledMultiColor({ x1, y1 }, { x2, y2 }, ct, ct, cb, cb)
            dl:AddRectFilled({ x1 + 3 * K, y1 + 1 }, { x2 - 3 * K, y1 + 2.5 * K }, u(t(hi)))                           -- bright top edge
            dl:AddRectFilled({ x1 + 3 * K, y2 - 2.5 * K }, { x2 - 3 * K, y2 - 1 }, u(t(lo)))                           -- lit bottom edge
            dl:AddRectFilled({ x1 + 1, y1 + 1 }, { x1 + 7 * K, y2 - 1 }, u({ 1, 1, 1, 0.16 }), r)                      -- glossy left cap
            dl:AddRect({ x1, y1 }, { x2, y2 }, u({ 0, 0, 0, 1 }), r, 0, 1.3)
            if hot.hover and w > 56 * K then                                                                          -- the menu cursor
                local cx, cy = x1 + 10 * K, (y1 + y2) / 2
                dl:AddCircleFilled({ cx, cy }, 7.5 * K, u({ 0.05, 0.06, 0.12, 0.9 }), 20)
                dl:AddCircle({ cx, cy }, 7.5 * K, u({ 0.95, 0.96, 1, 1 }), 20, 1.4)
                dl:AddTriangleFilled({ cx - 2.5 * K, cy - 4 * K }, { cx - 2.5 * K, cy + 4 * K }, { cx + 4 * K, cy }, u({ 1, 1, 1, 1 }))
            end
        end)
        imgui.PushStyleColor(ImGuiCol_Button, { 0, 0, 0, 0 })
        imgui.PushStyleColor(ImGuiCol_ButtonHovered, { 0, 0, 0, 0 })
        imgui.PushStyleColor(ImGuiCol_ButtonActive, { 0, 0, 0, 0 })
        imgui.PushStyleColor(ImGuiCol_Border, { 0, 0, 0, 0 })
        imgui.PushStyleColor(ImGuiCol_Text, on and { 1.0, 0.72, 0.32, 1 } or { 1, 1, 1, 1 })
        local hit = imgui.Button(label, { w, h })
        imgui.PopStyleColor(5)
        slab_hot[label] = { hover = imgui.IsItemHovered(), press = imgui.IsItemActive() }
        return hit
    end

    local base_accent = M.accent
    function M.accent(label, size, active)
        if kind() == 'ffxi' then return slab_button(label, size, active and true or false) end
        return base_accent(label, size, active)
    end

    -- toggles ----------------------------------------------------------------------
    function M.toggle(label, id, selected, size)
        local text = label .. '##' .. id
        if kind() == 'ffxi' then return slab_button(text, size, selected and true or false) end
        if selected then
            imgui.PushStyleColor(ImGuiCol_Button, C.gold_bg)
            imgui.PushStyleColor(ImGuiCol_ButtonHovered, mix(C.a1, { 1, 1, 1, 1 }, 0.3))
            imgui.PushStyleColor(ImGuiCol_ButtonActive, C.a2)
            imgui.PushStyleColor(ImGuiCol_Text, C.dark)
            local hit = M._button(text, size)
            imgui.PopStyleColor(4)
            return hit
        end
        imgui.PushStyleColor(ImGuiCol_Button, { 1, 1, 1, 0.03 })
        imgui.PushStyleColor(ImGuiCol_ButtonHovered, col4(C.a1, 0.14))
        imgui.PushStyleColor(ImGuiCol_ButtonActive, col4(C.a2, 0.30))
        imgui.PushStyleColor(ImGuiCol_Text, { C.text[1], C.text[2], C.text[3], 0.80 })
        imgui.PushStyleColor(ImGuiCol_Border, col4(C.a1, (kind() == 'modern') and 0.10 or 0.22))
        imgui.PushStyleVar(ImGuiStyleVar_FrameBorderSize, 1)
        local hit = M._button(text, size)
        imgui.PopStyleVar(1)
        imgui.PopStyleColor(5)
        return hit
    end

    -- header -----------------------------------------------------------------------
    local function cursor_screen()
        local a, b = imgui.GetCursorScreenPos()
        return xy(a, b)
    end

    local function spaced(text, col, scale)
        imgui.SetWindowFontScale(scale * M.ui_scale)
        for i = 1, #text do
            if i > 1 then imgui.SameLine(0, 1.6) end
            imgui.TextColored(col, text:sub(i, i))
        end
        imgui.SetWindowFontScale(M.ui_scale)
    end

    local function grad_text(text, scale)
        imgui.SetWindowFontScale(scale * M.ui_scale)
        local n = #text
        for i = 1, n do
            if i > 1 then imgui.SameLine(0, 1) end
            imgui.TextColored(mix(C.a1, C.a2, (n > 1) and ((i - 1) / (n - 1)) or 0), text:sub(i, i))
        end
        imgui.SetWindowFontScale(M.ui_scale)
    end

    local function shadow_text(text, scale)
        imgui.SetWindowFontScale(scale * M.ui_scale)
        local cx, cy = imgui.GetCursorPosX(), imgui.GetCursorPosY()
        imgui.SetCursorPos({ cx + 1, cy + 1 })
        imgui.TextColored({ 0, 0, 0, 0.9 }, text)
        imgui.SetCursorPos({ cx, cy })
        imgui.TextColored({ 1, 0.95, 0.78, 1 }, text)
        imgui.SetWindowFontScale(M.ui_scale)
    end

    -- the rule under the title
    local function rule()
        local k = kind()
        if k == 'modern' then imgui.Separator() return end
        local ok = pcall(function()
            local dl = imgui.GetWindowDrawList()
            local x, y = cursor_screen()
            local w = imgui.GetWindowWidth() - imgui.GetCursorPosX() * 2
            if k == 'ffxi' then
                dl:AddRectFilled({ x, y }, { x + w, y + 1 }, imgui.GetColorU32({ 0.80, 0.84, 0.96, 0.9 }))
                dl:AddRectFilled({ x, y + 1 }, { x + w, y + 2 }, imgui.GetColorU32({ 0.20, 0.25, 0.60, 0.9 }))
            elseif k == 'aurora' then
                local segs = 36
                local sw = w / segs
                for i = 0, segs - 1 do
                    local t = i / (segs - 1)
                    dl:AddRectFilled({ x + i * sw, y }, { x + (i + 1) * sw + 1, y + 2 },
                        imgui.GetColorU32(mix(C.a1, C.a2, t, 0.85 * (1 - t * t) + 0.06)))
                end
            else
                local c1, c2 = imgui.GetColorU32(col4(C.a1, 0.9)), imgui.GetColorU32(col4(C.a2, 0.9))
                dl:AddRectFilledMultiColor({ x, y }, { x + w, y + 1.5 }, c1, c2, c2, c1)
            end
        end)
        if ok then imgui.Dummy({ 1, 5 }) else imgui.Separator() end
    end

    function M.header(open, a, b, sub, mini)
        local mini_hit = false
        local pad_x = imgui.GetCursorPosX()
        local y0 = imgui.GetCursorPosY()
        if open then
            local bs = 24
            local th = imgui.GetTextLineHeight() * 1.35
            imgui.SetCursorPos({ imgui.GetWindowWidth() - pad_x - bs, y0 + (th - bs) / 2 })
            imgui.PushStyleVar(ImGuiStyleVar_FramePadding, { 0, 0 })
            imgui.PushStyleColor(ImGuiCol_ButtonHovered, { 1.0, 0.42, 0.50, 0.28 })
            local hit = M.ghost('X##hdr_close', { bs, bs })
            imgui.PopStyleColor(1)
            imgui.PopStyleVar(1)
            if hit then open[1] = false end
            if mini ~= nil then
                imgui.SetCursorPos({ imgui.GetWindowWidth() - pad_x - bs * 2 - 6, y0 + (th - bs) / 2 })
                imgui.PushStyleVar(ImGuiStyleVar_FramePadding, { 0, 0 })
                imgui.PushStyleColor(ImGuiCol_ButtonHovered, col4(C.a1, 0.25))
                local mh = M.ghost((mini and '+' or '-') .. '##hdr_mini', { bs, bs })
                imgui.PopStyleColor(1)
                imgui.PopStyleVar(1)
                if imgui.IsItemHovered() then imgui.SetTooltip(mini and 'Show controls' or 'Hide controls (compact)') end
                if mh then mini_hit = true end
            end
        end
        imgui.SetCursorPos({ pad_x, y0 })
        local k = kind()
        local full = (a or '') .. ((b and b ~= '') and (' ' .. b) or '')
        if k == 'modern' then
            M.title_text(a or '', 1.35, C.text)
            if b and b ~= '' then
                imgui.SameLine(0, 5)
                M.title_text(b, 1.35, C.gold)
            end
        elseif k == 'aurora' then
            grad_text(full, 1.35)
        elseif k == 'ffxi' then
            shadow_text(full, 1.35)
        else
            pcall(function()                                  -- the diamond mark, then the spaced name
                local dl = imgui.GetWindowDrawList()
                local sx, sy = cursor_screen()
                local th = imgui.GetTextLineHeight() * 1.15
                yui.diamond(dl, sx + 6, sy + th / 2, 4, false, 1)
            end)
            imgui.SetCursorPosX(pad_x + 20)
            if k == 'vengo' then spaced(full:upper(), C.gold, 1.1) else spaced(full, C.text, 1.1) end
        end
        if sub and sub ~= '' then
            imgui.SetCursorPosX(pad_x)
            imgui.SetWindowFontScale(0.9 * M.ui_scale)
            imgui.TextColored(C.muted, sub)
            imgui.SetWindowFontScale(M.ui_scale)
        end
        rule()
        -- the body scrolls; the last 40 px of the window are left for the Look button and the scale bar
        imgui.BeginChild('##theme_body', { 0, -40 }, false)
        imgui.SetWindowFontScale(M.ui_scale)
        M._body = true
        return mini_hit
    end

    -- the Look picker ----------------------------------------------------------------
    local function pick(label, id, selected)
        local hit = imgui.Button((selected and '> ' or '') .. label .. '##sk_' .. id)
        imgui.SameLine()
        return hit
    end
    local function look_popup()
        if not imgui.BeginPopup('##skin_pop') then return end
        M.child_scale()
        imgui.TextColored(C.muted, 'LOOK')
        for _, s in ipairs(STYLES) do
            if pick(s[2], s[1], sk.style == s[1]) then sk.style = s[1] save_skin() end
        end
        imgui.NewLine()
        if sk.style == 'ffxi' and wskin then
            imgui.TextColored(C.muted, 'Window')
            if pick('Flat', 'w0', sk.theme == 0) then sk.theme = 0 save_skin() end
            for i, n in ipairs(wskin.names or {}) do
                if pick(i .. ' ' .. n, 'w' .. i, sk.theme == i) then sk.theme = i save_skin() end
                if i % 4 == 0 then imgui.NewLine() end
            end
            imgui.NewLine()
        elseif sk.style == 'vengo' then
            imgui.TextColored(C.muted, 'Accent')
            for i, e in ipairs(VG_ACCENTS) do
                if pick(e[2], 'a' .. e[1], sk.accent == e[1]) then sk.accent = e[1] save_skin() end
                if i % 4 == 0 then imgui.NewLine() end
            end
            imgui.NewLine()
            imgui.TextColored(C.muted, 'Background')
            for i, e in ipairs(VG_BGS) do
                if pick(e[2], 'b' .. e[1], sk.bg == e[1]) then sk.bg = e[1] save_skin() end
                if i % 3 == 0 then imgui.NewLine() end
            end
            imgui.NewLine()
        end
        imgui.EndPopup()
    end

    -- closes the scrolling body, the Look button at the bottom left, the scale bar at the bottom right, ends the window
    function M.finish()
        if M._body then
            imgui.EndChild()
            M._body = false
            imgui.SetWindowFontScale(1.0)
            local fh = 28
            local y = imgui.GetWindowHeight() - fh - 8
            imgui.SetCursorPos({ 20, y })
            if M.ghost('Look: ' .. style_name(sk.style) .. '##skin_btn') then imgui.OpenPopup('##skin_pop') end
            imgui.SameLine()
            M.scale_footer()
            look_popup()
        end
        imgui.End()
    end
end
