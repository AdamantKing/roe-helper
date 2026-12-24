--[[
Window skins: the game's own menu window backgrounds (Window1 - Window8), drawn as a textured background with the
L-shaped border pieces around it.

The textures in assets/backgrounds are taken from the XIUI addon (https://github.com/tirem/XIUI, GPL-3.0); see
assets/backgrounds/NOTICE.txt. The game artwork they show belongs to Square Enix.
]]

local ffi   = require('ffi')
local d3d8  = require('d3d8')
local imgui = require('imgui')

local M = {}

-- name and rough colour of the 8 window styles (used for /rf theme list)
M.names = {
    'Violet blue', 'Slate', 'Navy blue', 'Charcoal', 'Grey', 'Midnight and gold', 'Sand', 'Teal',
}

local CORNER = 21 / 491              -- the corner piece is 21 px of the 491 px source images
local cache = {}                     -- 'Window1-bg' -> texture pointer (number) or false when it could not be loaded

local function load_ptr(piece)
    local key = piece
    if cache[key] ~= nil then return cache[key] or nil end
    cache[key] = false
    local ok = pcall(function()
        local dev = d3d8.get_device()
        if not dev then return end
        local path = ('%s\\assets\\backgrounds\\%s.png'):format(addon.path:gsub('[\\/]$', ''), piece)
        local p = ffi.new('IDirect3DTexture8*[1]')
        if ffi.C.D3DXCreateTextureFromFileA(dev, path, p) ~= ffi.C.S_OK then return end
        local tex = d3d8.gc_safe_release(ffi.cast('IDirect3DTexture8*', p[0]))
        M[piece] = tex                                -- keep the object alive
        cache[key] = tonumber(ffi.cast('uint32_t', tex))
    end)
    if not ok then cache[key] = false end
    return cache[key] or nil
end

function M.reset() cache = {} end

-- Draw a window background with borders into the rectangle (x1,y1)-(x2,y2). Returns false when the textures are
-- missing so the caller can draw its own flat look instead.
function M.draw(dl, x1, y1, x2, y2, theme, alpha, k, shade)
    local n = math.floor(theme or 1)
    if n < 1 or n > 8 then return false end
    local name = 'Window' .. n
    local bg = load_ptr(name .. '-bg')
    if not bg then return false end
    local a = alpha or 1
    local sh = shade or 1                             -- below 1 darkens the background texture
    local white = imgui.GetColorU32({ sh, sh, sh, a })
    local solid = imgui.GetColorU32({ 1, 1, 1, 1 })

    dl:AddImage(bg, { x1, y1 }, { x2, y2 }, { 0, 0 }, { 1, 1 }, white)

    local tl, tr, bl, br = load_ptr(name .. '-tl'), load_ptr(name .. '-tr'), load_ptr(name .. '-bl'), load_ptr(name .. '-br')
    local ps = math.max(10, 21 * (k or 1))            -- size of a border piece
    local off = 1
    local brX, brY = x2 - math.floor(ps - off), y2 - math.floor(ps - off)
    local tlX, tlY = x1 - off, y1 - off
    local trX, trY = brX, y1 - off
    local trH = brY - trY
    local tlW = trX - tlX
    if br then dl:AddImage(br, { brX, brY }, { brX + ps, brY + ps }, { 0, 0 }, { 1, 1 }, solid) end
    if tr then
        dl:AddImage(tr, { trX, trY }, { trX + ps, trY + ps }, { 0, 0 }, { 1, CORNER }, solid)
        if trH - ps > 0 then dl:AddImage(tr, { trX, trY + ps }, { trX + ps, trY + trH }, { 0, CORNER }, { 1, 1 }, solid) end
    end
    if tl then
        dl:AddImage(tl, { tlX, tlY }, { tlX + ps, tlY + ps }, { 0, 0 }, { CORNER, CORNER }, solid)
        if tlW - ps > 0 then dl:AddImage(tl, { tlX + ps, tlY }, { tlX + tlW, tlY + ps }, { CORNER, 0 }, { 1, CORNER }, solid) end
        if trH - ps > 0 then dl:AddImage(tl, { tlX, tlY + ps }, { tlX + ps, tlY + trH }, { 0, CORNER }, { CORNER, 1 }, solid) end
    end
    if bl then
        dl:AddImage(bl, { tlX, brY }, { tlX + ps, brY + ps }, { 0, 0 }, { CORNER, 1 }, solid)
        if tlW - ps > 0 then dl:AddImage(bl, { tlX + ps, brY }, { tlX + tlW, brY + ps }, { CORNER, 0 }, { 1, 1 }, solid) end
    end
    return true
end

return M
