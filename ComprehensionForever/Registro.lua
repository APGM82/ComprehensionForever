-- Registro de lo que se descifra: qué pergaminos abres, qué da cada uno según la Comprensión
-- que pide (1, 15, 50, 175), con cantidades y proporciones, y cada azul que sale.
-- El juego no guarda nada de esto: cuenta desde que el addon empieza a apuntarlo.
--
-- Entender pergamino es instantáneo, pero solo arranca otro hechizo del mismo nombre que
-- tarda 5 segundos: el pergamino se gasta y da lo suyo al acabar ese. Así que no se cuenta
-- por tiempo sino por lo que pasa: desde que se lanza se vigilan las bolsas, y cuando falta
-- un pergamino, ese es el descifrado, y lo que llega a la vez (por el chat, por la ventana
-- de botín o a las bolsas sin más) es lo que ha dado. Si sale mal, el juego pone su propio
-- hechizo, el de la oveja. Si no pasa nada de eso (te mueves y se corta), no se apunta.
--
-- Cada pergamino es una línea corta en ComprehensionForeverDB.registro.lineas:
--   "hora,pergamino,nivel,comprensión,resultado"
-- resultado: "objeto:cantidad+objeto:cantidad", "" si no dio nada o "F" si salió mal.

local _, ns = ...

local S, L, Count = ns.style, ns.T, ns.Count
local SPELL = ns.COMPREHEND_SPELL
local SCROLLS = ns.scrolls
local RARE = 3                  -- calidad azul (raro); morado y naranja también cuentan
local DECIPHER = { [1309965] = true, [1309973] = true, [1310029] = true, [1310030] = true } -- los de 5 segundos
local FAILURE = 1297068         -- "Comprehension Failure": la oveja
local LIMIT = 15                -- lo más que puede tardar un descifrado, con margen
local SETTLE = 1                -- gastado el pergamino, lo que se espera por si falta botín
local NEAR = 2                  -- botín a más de esto de cuando se gastó: es de otra cosa
local VERSION = 2               -- de los datos guardados
local TRACE_LINES = 60
local ROW_HEIGHT = 18
local MAX_ROWS = 16             -- caben los cuatro pergaminos de un rango y todo lo que dan, sin rueda
local WIDTH, HEIGHT, GAP = 420, 498, 8   -- la ventana, y lo que se separa de lo demás

-- los rangos de Comprensión que piden los pergaminos, de menor a mayor
local TIERS = {}
do
    local seen = {}
    for _, need in pairs(SCROLLS) do
        if not seen[need] then
            seen[need] = true
            TIERS[#TIERS + 1] = need
        end
    end
    table.sort(TIERS)
end

local LOCALE = (GetLocale and GetLocale()) or "enUS"
local COMMA = { esES = true, esMX = true, deDE = true, frFR = true, itIT = true, ptBR = true, ruRU = true }
local QUALITY_HEX = { [0] = "9d9d9d", "ffffff", "1eff00", "0070dd", "a335ee", "ff8000", "e6cc80" }
local HEX_QUALITY = {}
for q, hex in pairs(QUALITY_HEX) do HEX_QUALITY[hex] = q end

local GetInfo = (C_Item and C_Item.GetItemInfo) or _G.GetItemInfo
local GetInstant = (C_Item and C_Item.GetItemInfoInstant) or _G.GetItemInfoInstant

local function Readable(value)
    return not (issecretvalue and issecretvalue(value))
end

local function Safe(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b, c = pcall(fn, ...)
    if not ok or not Readable(a) then return nil end
    return a, b, c
end

-- ------------------------------------------------------------------- datos

local function Data()
    local db = ComprehensionForeverDB
    if type(db) ~= "table" then return nil end
    local log = db.registro
    if type(log) ~= "table" then
        log = { desde = time(), lineas = {}, calidad = {}, version = VERSION }
        db.registro = log
    end
    log.lineas = log.lineas or {}
    log.calidad = log.calidad or {}
    return log
end

local function Parse(line)
    local t, scroll, level, skill, result = string.match(line, "^(%d+),(%d+),(%d+),(%d+),(.*)$")
    if not t then return nil end
    local entry = { t = tonumber(t), scroll = tonumber(scroll), level = tonumber(level),
        skill = tonumber(skill), items = {} }
    if result == "F" then
        entry.backfire = true
    else
        for id, qty in string.gmatch(result, "(%d+):(%d+)") do
            entry.items[#entry.items + 1] = { id = tonumber(id), qty = tonumber(qty) }
        end
    end
    return entry
end

-- calidad: la guardada, la del juego o la del color del enlace
local function Quality(itemID, link)
    local log = Data()
    local q = log and log.calidad[itemID]
    if q then return q end
    q = Safe(C_Item and C_Item.GetItemQualityByID, itemID)
    if not q and GetInfo then
        local _, _, quality = Safe(GetInfo, itemID)
        q = quality
    end
    if not q and type(link) == "string" then
        local hex = string.match(link, "|c%x%x(%x%x%x%x%x%x)")
        q = hex and HEX_QUALITY[string.lower(hex)]
    end
    if q and log then log.calidad[itemID] = q end
    return q
end

local function ItemName(itemID)
    local name = GetInfo and Safe(GetInfo, itemID)
    if not name and C_Item and C_Item.RequestLoadItemDataByID then
        pcall(C_Item.RequestLoadItemDataByID, itemID)
    end
    return name
end

local function ItemIcon(itemID)
    local icon = Safe(C_Item and C_Item.GetItemIconByID, itemID) or Safe(_G.GetItemIcon, itemID)
    if not icon and GetInstant then
        local ok, _, _, _, _, texture = pcall(GetInstant, itemID)
        if ok then icon = texture end
    end
    return icon or "Interface\\Icons\\INV_Misc_QuestionMark"
end

local function Colored(itemID)
    local hex = QUALITY_HEX[Quality(itemID) or 1] or "ffffff"
    return "|cff" .. hex .. (ItemName(itemID) or ("#" .. itemID)) .. "|r"
end

local function Percent(part, whole)
    local p = (whole and whole > 0) and part * 100 / whole or 0
    local text
    if p >= 10 or p == 0 then
        text = string.format("%d%%", math.floor(p + 0.5))
    else
        text = string.format("%.1f%%", p)
    end
    if COMMA[LOCALE] then text = (string.gsub(text, "%.", ",")) end
    return text
end

-- "1 de cada 37"
local function OneIn(part, whole)
    if part == 0 then return "-" end
    local n = whole / part
    local text
    if n >= 10 or n == math.floor(n) then
        text = tostring(math.floor(n + 0.5))
    else
        text = string.format("%.1f", n)
    end
    if COMMA[LOCALE] then text = (string.gsub(text, "%.", ",")) end
    return text
end

local function Midnight()
    local now = date("*t")
    return time({ year = now.year, month = now.month, day = now.day, hour = 0, min = 0, sec = 0 })
end

-- ------------------------------------------------------------ resúmenes
-- Se recalculan desde las líneas al cambiar algo; mientras, se guardan.

local cache = {}

local function Collect(tier, since)
    local key = tostring(tier) .. ":" .. since
    if cache[key] then return cache[key] end

    local st = { opened = 0, backfires = 0, nothing = 0, scrolls = {}, items = {}, rares = {} }
    local log = Data()
    for _, line in ipairs(log and log.lineas or {}) do
        local e = Parse(line)
        if e and e.t >= since and (not tier or SCROLLS[e.scroll] == tier) then
            if e.backfire then
                st.backfires = st.backfires + 1
            else
                st.opened = st.opened + 1
                st.scrolls[e.scroll] = (st.scrolls[e.scroll] or 0) + 1
                if #e.items == 0 then st.nothing = st.nothing + 1 end
                for _, it in ipairs(e.items) do
                    local rec = st.items[it.id]
                    if not rec then
                        rec = { times = 0, qty = 0 }
                        st.items[it.id] = rec
                    end
                    rec.times, rec.qty = rec.times + 1, rec.qty + it.qty
                    if (Quality(it.id) or 0) >= RARE then
                        st.rares[#st.rares + 1] = { id = it.id, qty = it.qty, t = e.t, scroll = e.scroll,
                            level = e.level, skill = e.skill }
                    end
                end
            end
        end
    end
    cache[key] = st
    return st
end

local RefreshWindow

local function Changed()
    cache = {}
    if RefreshWindow then RefreshWindow() end
end

-- hoy: descifrados y azules, para la ventanita del botón
function ns.LogToday()
    local st = Collect(nil, Midnight())
    return st.opened, #st.rares
end

-- para /comp status
local attempt
function ns.LogStatus()
    local log = Data()
    local st = Collect(nil, 0)
    return string.format("%d lines, %d deciphered, %d backfired, %d rare%s",
        log and #log.lineas or 0, st.opened, st.backfires, #st.rares, attempt and ", cast pending" or "")
end

-- -------------------------------------------------------------- alarma
-- Cuando sale un azul: la sirena de los barcos, un cartel grande y los bordes de la
-- pantalla parpadeando en azul. El cartel no se va solo, hay que pulsarlo: si no estabas
-- mirando, sigue ahí al volver. No tapa el botón ni recoge clics fuera del cartel.

local HORN, HORN_FILE = 5495, 566652    -- Sound/Doodad/BoatDockedWarning: como sonido del juego y como archivo
local WARNING = 8959                    -- el aviso de banda, para el primer golpe
local HORNS, HORN_GAP = 5, 4            -- cuántas veces suena y cada cuánto

local alert, horn
local alertRound = 0

-- por el canal general: suena aunque los efectos estén apagados
local function Sound(kit, file)
    local ok, playing, handle
    if PlaySound then ok, playing, handle = pcall(PlaySound, kit, "Master") end
    if not (ok and playing) and file and PlaySoundFile then
        ok, playing, handle = pcall(PlaySoundFile, file, "Master")
    end
    return ok and playing and handle or nil
end

local function CloseAlert()
    alertRound = alertRound + 1
    if horn and StopSound then pcall(StopSound, horn) end
    horn = nil
    alert:Hide()
end

local function BuildAlert()
    alert = CreateFrame("Frame", "ComprehensionForeverAviso", UIParent)
    alert:SetAllPoints(UIParent)
    alert:SetFrameStrata("FULLSCREEN_DIALOG")
    alert:EnableMouse(false)

    -- en un marco aparte: parpadea el marco entero y los degradados no se tocan
    local edges = CreateFrame("Frame", nil, alert)
    edges:SetAllPoints(alert)
    edges:EnableMouse(false)
    for _, side in ipairs({ "TOP", "BOTTOM", "LEFT", "RIGHT" }) do
        local edge = S.Plain(edges, "BACKGROUND")
        local r, g, b = 0, 0.44, 0.87
        if side == "TOP" or side == "BOTTOM" then
            edge:SetPoint(side .. "LEFT")
            edge:SetPoint(side .. "RIGHT")
            edge:SetHeight(90)
        else
            edge:SetPoint("TOP" .. side)
            edge:SetPoint("BOTTOM" .. side)
            edge:SetWidth(90)
        end
        -- lleno en el borde y nada hacia dentro; el degradado va de abajo arriba y de izquierda a derecha
        local first, last = 0, 0.9
        if side == "BOTTOM" or side == "LEFT" then first, last = 0.9, 0 end
        S.Gradient(edge, (side == "TOP" or side == "BOTTOM") and "VERTICAL" or "HORIZONTAL",
            r, g, b, first, r, g, b, last)
    end

    local sign = CreateFrame("Button", nil, alert)
    sign:SetSize(520, 150)
    sign:SetPoint("TOP", 0, -110)
    S.Window(sign, "Comprehension Forever")
    sign:SetScript("OnClick", CloseAlert)

    alert.icon = sign:CreateTexture(nil, "ARTWORK")
    alert.icon:SetSize(72, 72)
    alert.icon:SetPoint("LEFT", 24, -8)
    alert.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)

    local function Line(template, size, y, color)
        local fs = sign:CreateFontString(nil, "OVERLAY", template)
        if size then S.Header(fs, size) end
        fs:SetPoint("TOPLEFT", 114, y)
        fs:SetPoint("TOPRIGHT", -16, y)
        fs:SetJustifyH("LEFT")
        fs:SetWordWrap(false)
        fs:SetTextColor(color[1], color[2], color[3])
        return fs
    end
    alert.title = Line("GameFontNormalHuge", 40, -34, { 0.35, 0.72, 1 })
    alert.item = Line("GameFontNormalLarge", 22, -78, S.colors.text)
    alert.from = Line("GameFontNormal", nil, -106, S.colors.text)
    alert.hint = Line("GameFontNormalSmall", nil, -126, S.colors.dim)
    alert.title:SetText(L["RARE!"])
    alert.hint:SetText(L["Click to close"])
    alert.sign = sign

    alert:SetScript("OnUpdate", function(self, elapsed)
        self.elapsed = (self.elapsed or 0) + elapsed
        local alpha = 0.55 + 0.45 * math.sin(self.elapsed * 6)
        edges:SetAlpha(alpha)
        self.title:SetAlpha(0.6 + 0.4 * alpha)
    end)
    alert:Hide()
end

-- el nombre puede llegar después: se repinta con GET_ITEM_INFO_RECEIVED
local function PaintAlert()
    alert.icon:SetTexture(ItemIcon(alert.itemID))
    alert.item:SetText(Colored(alert.itemID))
end

local function Alarm(itemID, from)
    if not alert then BuildAlert() end
    alertRound = alertRound + 1
    local mine = alertRound
    alert.itemID = itemID
    alert.from:SetText(from)
    PaintAlert()
    alert:Show()

    Sound(WARNING)
    horn = Sound(HORN, HORN_FILE)
    if C_Timer and C_Timer.After then
        for i = 1, HORNS - 1 do
            C_Timer.After(i * HORN_GAP, function()
                if mine == alertRound then horn = Sound(HORN, HORN_FILE) end
            end)
        end
    end
    if FlashClientIcon then pcall(FlashClientIcon) end      -- con el juego minimizado, en la barra de tareas
end

local SABER = 277490    -- Pergamino del sable, para la prueba

function ns.TestAlarm()
    Alarm(SABER, L["This is only a test."])
end

-- ------------------------------------------------------------- apuntar

-- lo último que ha visto el registro: si algún día no cuenta, aquí se ve por qué
local function Trace(text, ...)
    local log = Data()
    if not log then return end
    log.rastro = log.rastro or {}
    if select("#", ...) > 0 then text = string.format(text, ...) end
    table.insert(log.rastro, string.format("%.1f %s", GetTime(), text))
    while #log.rastro > TRACE_LINES do table.remove(log.rastro, 1) end
end

local function After(delay, fn)
    if C_Timer and C_Timer.After then C_Timer.After(delay, fn) end
end

-- cuánto hay de cada cosa en las bolsas
local function BagCounts()
    local counts = {}
    if not ns.NumSlots then return counts end
    for bag = 0, 4 do
        for slot = 1, (ns.NumSlots(bag) or 0) do
            local link, _, itemID, count = ns.SlotContents(bag, slot)
            itemID = itemID or ns.ItemIDOf(link)
            if itemID then counts[itemID] = (counts[itemID] or 0) + (tonumber(count) or 1) end
        end
    end
    return counts
end

local function Sheep()
    return Safe(C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID, FAILURE) ~= nil
end

local function AddLoot(itemID, quantity, link)
    attempt.loot[#attempt.loot + 1] = { id = itemID, qty = quantity or 1, link = link, t = GetTime() }
end

-- lo que ha dado: lo llegado por el chat o la ventana de botín alrededor de cuando se gastó
-- el pergamino; si no ha llegado nada por ahí, lo que hay de más en las bolsas.
-- Los pergaminos sin traducir no cuentan: son del correo o de la subasta.
local function Gather(a)
    local items, links = {}, {}
    local at = a.usedAt or a.craftedAt or GetTime()
    for _, got in ipairs(a.loot) do
        if not SCROLLS[got.id] and math.abs(got.t - at) <= NEAR then
            items[got.id] = (items[got.id] or 0) + got.qty
            links[got.id] = got.link
        end
    end
    if next(items) then return items, links, a.window and "window" or "chat" end

    for itemID, count in pairs(BagCounts()) do
        local more = count - (a.before[itemID] or 0)
        if more > 0 and not SCROLLS[itemID] then items[itemID] = more end
    end
    return items, links, "bags"
end

local Finish

-- ya hay resultado: un momento más por si falta algo por llegar, y se apunta
local function Settle(a)
    if a.settling then return end
    a.settling = true
    After(SETTLE, function()
        if attempt == a then Finish() end
    end)
end

-- ¿se ha gastado ya el pergamino? Se compara con la vez anterior y no con el principio:
-- sacar más del correo mientras tanto lo taparía
local function Check()
    local a = attempt
    if not a or a.used then return end
    local now = BagCounts()
    for itemID in pairs(SCROLLS) do
        if (now[itemID] or 0) < (a.last[itemID] or 0) and (not a.used or itemID == a.hint) then
            a.used, a.usedAt = itemID, GetTime()
        end
    end
    a.last = now
    if a.used then
        Trace("used %d", a.used)
        Settle(a)
    end
end

-- cierra el descifrado en curso. Solo se apunta con pruebas: se gastó el pergamino y dio
-- algo, o salió la oveja. Un lanzamiento cancelado o sin terminar no es nada.
function Finish()
    Check()
    local a = attempt
    attempt = nil
    if not a then return end
    local log = Data()
    if not log then return end

    local items, links, source = {}, {}, nil
    if a.used or a.crafted then items, links, source = Gather(a) end

    local result
    if next(items) then
        local parts = {}
        for itemID, qty in pairs(items) do parts[#parts + 1] = itemID .. ":" .. qty end
        table.sort(parts)
        result = table.concat(parts, "+")
    elseif a.failed then
        result = "F"
    elseif a.used and a.crafted then
        result = ""
    else
        Trace("nothing to log")
        return
    end

    local scroll = a.used or a.hint or 0
    local level = (UnitLevel and Safe(UnitLevel, "player")) or 0
    local skill = (ns.SkillRank and ns.SkillRank()) or 0
    log.lineas[#log.lineas + 1] = string.format("%d,%d,%d,%d,%s", time(), scroll, level, skill, result)
    Trace("logged %d %s (%s)", scroll, result, source or "-")

    -- cada azul, al chat y con la alarma
    for itemID, qty in pairs(items) do
        if (Quality(itemID, links[itemID]) or 0) >= RARE then
            local link = links[itemID] or Colored(itemID)
            if qty > 1 then link = link .. "x" .. qty end
            local from = (scroll > 0 and ItemName(scroll)) or "?"
            ns.Say("rare! %s from %s", link, from)
            if ComprehensionForeverDB.alarma ~= false then
                Alarm(itemID, string.format(L["From %s · scroll %d in the log"], from, #log.lineas))
            end
        end
    end
    Changed()
end

local function Open()
    Finish()
    local target = ns.Target and ns.Target()
    local counts = BagCounts()
    local a = {
        before = counts,            -- las bolsas al empezar
        last = counts,              -- las bolsas la última vez que se miraron
        hint = target and ns.ItemIDOf(target.link),
        sheep = Sheep(),            -- si ya era oveja, esa no es de este
        loot = {},
    }
    attempt = a
    After(LIMIT, function()
        if attempt == a then Finish() end
    end)
end

local function Backfired()
    if not attempt or attempt.failed then return end
    attempt.failed = true
    Trace("sheep")
    Settle(attempt)
end

-- "Recibes objeto: %s." -> patrón; %s es el enlace y %d la cantidad
local function ToPattern(format)
    local p = string.gsub(format, "%%%d*%$?s", "\001")
    p = string.gsub(p, "%%%d*%$?d", "\002")
    p = string.gsub(p, "[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0")
    p = string.gsub(p, "\001", "(.+)")
    p = string.gsub(p, "\002", "(%%d+)")
    return "^" .. p .. "$"
end

-- primero los de cantidad: el de una sola cosa también casaría con "enlacex5"
local SELF_LOOT = {}
for _, key in ipairs({ "LOOT_ITEM_SELF_MULTIPLE", "LOOT_ITEM_PUSHED_SELF_MULTIPLE", "LOOT_ITEM_CREATED_SELF_MULTIPLE",
    "LOOT_ITEM_SELF", "LOOT_ITEM_PUSHED_SELF", "LOOT_ITEM_CREATED_SELF" }) do
    if type(_G[key]) == "string" then SELF_LOOT[#SELF_LOOT + 1] = ToPattern(_G[key]) end
end

local function OnLootMessage(text)
    if not attempt or attempt.window or not Readable(text) or type(text) ~= "string" then return end
    for _, pattern in ipairs(SELF_LOOT) do
        local link, quantity = string.match(text, pattern)
        if link then
            local itemID = tonumber(string.match(link, "item:(%d+)"))
            if itemID then
                Trace("chat %d", itemID)
                AddLoot(itemID, tonumber(quantity) or 1, link)
            end
            return
        end
    end
end

-- si el juego abre la ventana de botín, manda ella: lo del chat sería lo mismo otra vez
local function OnLootWindow()
    if not attempt or attempt.window then return end
    local slots = Safe(GetNumLootItems) or 0
    if slots == 0 then return end
    attempt.window = true
    attempt.loot = {}
    for slot = 1, slots do
        local link = Safe(GetLootSlotLink, slot)
        local itemID = type(link) == "string" and tonumber(string.match(link, "item:(%d+)"))
        if itemID then
            local _, _, quantity = Safe(GetLootSlotInfo, slot)
            Trace("window %d", itemID)
            AddLoot(itemID, tonumber(quantity) or 1, link)
        end
    end
end

local events = CreateFrame("Frame")
for _, event in ipairs({ "UNIT_SPELLCAST_SENT", "UNIT_SPELLCAST_SUCCEEDED", "UNIT_AURA" }) do
    if events.RegisterUnitEvent then
        events:RegisterUnitEvent(event, "player")
    else
        events:RegisterEvent(event)
    end
end
events:RegisterEvent("BAG_UPDATE_DELAYED")
events:RegisterEvent("CHAT_MSG_LOOT")
events:RegisterEvent("LOOT_READY")
events:RegisterEvent("LOOT_OPENED")
events:RegisterEvent("GET_ITEM_INFO_RECEIVED")
events:SetScript("OnEvent", function(_, event, ...)
    if event == "BAG_UPDATE_DELAYED" then
        Check()
    elseif event == "CHAT_MSG_LOOT" then
        OnLootMessage(...)
    elseif event == "LOOT_READY" or event == "LOOT_OPENED" then
        OnLootWindow()
    elseif event == "GET_ITEM_INFO_RECEIVED" then
        if RefreshWindow then RefreshWindow() end
        if alert and alert:IsShown() then PaintAlert() end
    elseif (...) ~= "player" then
        return
    elseif event == "UNIT_AURA" then
        if attempt and not attempt.failed and not attempt.sheep and Sheep() then Backfired() end
    elseif event == "UNIT_SPELLCAST_SENT" then
        local spellID = select(4, ...)
        if Readable(spellID) and spellID == SPELL then Open() end
    else
        local spellID = select(3, ...)
        if not Readable(spellID) then return end
        if spellID == SPELL then
            -- lanzado mientras acababa el anterior: ese ya tiene su resultado
            if not attempt or attempt.used or attempt.crafted or attempt.failed then Open() end
            Trace("cast")
        elseif DECIPHER[spellID] then
            Trace("deciphered %d", spellID)
            if attempt then attempt.crafted, attempt.craftedAt = true, GetTime() end
        elseif spellID == FAILURE then
            Backfired()
        end
    end
end)

-- -------------------------------------------------------------- ventana

local window, tabs, periods, summary, rows, more, empty, clearButton
local view = "all"              -- "all", un rango (número) o "rare"
local period = "always"         -- "always" o "today"
local offset = 0
local confirmClear = 0

local function Text(parent, template, color)
    local fs = parent:CreateFontString(nil, "OVERLAY", template or "GameFontNormalSmall")
    fs:SetJustifyH("LEFT")
    local c = color or S.colors.text
    fs:SetTextColor(c[1], c[2], c[3])
    return fs
end

local function Button(parent, width, label, onClick)
    local btn = CreateFrame("Button", nil, parent)
    btn:SetSize(width, 22)
    btn.label = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    btn.label:SetPoint("CENTER")
    btn.label:SetText(label)
    btn.label:SetTextColor(unpack(S.colors.text))
    btn:SetScript("OnClick", onClick)
    return S.Button(btn)
end

local function Since()
    if period == "today" then return Midnight() end
    return 0
end

local function PeriodText()
    if period == "today" then return L["today"] end
    local log = Data()
    return string.format(L["since %s"], date("%d/%m/%Y", (log and log.desde) or time()))
end

local function ByCount(list, field)
    table.sort(list, function(a, b)
        if a[field] ~= b[field] then return a[field] > b[field] end
        return a.id < b.id
    end)
end

local function Content()
    local tier = type(view) == "number" and view or nil
    local st = Collect(tier, Since())
    local lines, list = {}, {}
    local tried = st.opened + st.backfires

    if view == "rare" then
        lines[1] = L["Rare items"] .. " · " .. PeriodText()
        lines[2] = Count("%d rare in %d scrolls deciphered: 1 in %s", #st.rares, st.opened,
            OneIn(#st.rares, st.opened))
        lines[3] = L["% = out of every 100 scrolls deciphered"]

        local byItem = {}
        for itemID, rec in pairs(st.items) do
            if (Quality(itemID) or 0) >= RARE then
                byItem[#byItem + 1] = { kind = "item", id = itemID, qty = rec.qty, times = rec.times,
                    pct = Percent(rec.times, st.opened) }
            end
        end
        if #byItem > 0 then
            ByCount(byItem, "times")
            list[#list + 1] = { kind = "header", text = L["By item"] }
            for _, row in ipairs(byItem) do list[#list + 1] = row end
            list[#list + 1] = { kind = "header", text = L["One by one"] }
            for i = #st.rares, 1, -1 do
                local r = st.rares[i]
                list[#list + 1] = { kind = "drop", id = r.id, qty = r.qty, t = r.t, scroll = r.scroll,
                    level = r.level, skill = r.skill }
            end
        end
        return lines, list, L["No rare items yet."]
    end

    lines[1] = tier and string.format(L["Scrolls that need %s %d"], ns.SkillName(), tier) or L["Every scroll"]
    lines[1] = lines[1] .. " · " .. PeriodText()
    lines[2] = Count("%d deciphered", st.opened)
        .. " · " .. Count("%d backfired (%s)", st.backfires, Percent(st.backfires, tried))
        .. " · " .. Count("%d rare (%s)", #st.rares, Percent(#st.rares, st.opened))
    lines[3] = L["% = out of every 100 scrolls deciphered"]

    local scrolls = {}
    for scroll, count in pairs(st.scrolls) do
        scrolls[#scrolls + 1] = { kind = "scroll", id = scroll, count = count, tier = SCROLLS[scroll] or 0,
            pct = Percent(count, st.opened) }
    end
    table.sort(scrolls, function(a, b)
        if a.tier ~= b.tier then return a.tier > b.tier end
        if a.count ~= b.count then return a.count > b.count end
        return a.id < b.id
    end)
    if #scrolls > 0 then
        list[#list + 1] = { kind = "header", text = L["Scrolls"] }
        for _, row in ipairs(scrolls) do
            row.showTier = not tier
            list[#list + 1] = row
        end
    end

    local items = {}
    for itemID, rec in pairs(st.items) do
        items[#items + 1] = { kind = "item", id = itemID, qty = rec.qty, times = rec.times,
            pct = Percent(rec.times, st.opened) }
    end
    ByCount(items, "times")
    if #items > 0 or st.nothing > 0 then
        list[#list + 1] = { kind = "header", text = L["What they gave"] }
        for _, row in ipairs(items) do list[#list + 1] = row end
        if st.nothing > 0 then
            list[#list + 1] = { kind = "nothing", count = st.nothing, pct = Percent(st.nothing, st.opened) }
        end
    end
    return lines, list, L["Nothing yet. Decipher a scroll!"]
end

function RefreshWindow()
    if not window or not window:IsShown() then return end
    local lines, list, emptyText = Content()
    for i = 1, 3 do summary[i]:SetText(lines[i] or "") end

    offset = math.max(0, math.min(offset, #list - MAX_ROWS))
    for i = 1, MAX_ROWS do
        local row = rows[i]
        local entry = list[i + offset]
        row.entry = entry
        if entry then
            row.icon:SetShown(entry.id ~= nil)
            if entry.id then row.icon:SetTexture(ItemIcon(entry.id)) end
            if entry.kind == "header" then
                row.name:SetText("|cffffd100" .. entry.text .. "|r")
                row.count:SetText("")
                row.extra:SetText("")
            elseif entry.kind == "scroll" then
                local name = Colored(entry.id)
                if entry.showTier then name = name .. " |cff999999(" .. entry.tier .. ")|r" end
                row.name:SetText(name)
                row.count:SetText(entry.count)
                row.extra:SetText(entry.pct)
            elseif entry.kind == "item" then
                row.name:SetText(Colored(entry.id))
                row.count:SetText(entry.qty)
                row.extra:SetText(entry.pct)
            elseif entry.kind == "nothing" then
                row.name:SetText("|cff999999" .. L["nothing"] .. "|r")
                row.count:SetText(entry.count)
                row.extra:SetText(entry.pct)
            else -- un azul suelto
                row.name:SetText(Colored(entry.id))
                row.count:SetText(entry.qty > 1 and ("x" .. entry.qty) or "")
                row.extra:SetText(date("%d/%m %H:%M", entry.t))
            end
            row:Show()
        else
            row:Hide()
        end
    end
    empty:SetText(emptyText)
    empty:SetShown(#list == 0)
    more:SetText(#list > MAX_ROWS + offset
        and string.format(L["%d more (mouse wheel)"], #list - MAX_ROWS - offset) or "")

    for key, btn in pairs(tabs) do
        btn.label:SetTextColor(unpack(key == view and S.colors.gold or S.colors.text))
    end
    for key, btn in pairs(periods) do
        btn.label:SetTextColor(unpack(key == period and S.colors.gold or S.colors.text))
    end
    clearButton.label:SetText(confirmClear > GetTime() and L["Sure? Click again"] or L["Clear everything"])
end

local function RowTooltip(self)
    local e = self.entry
    if not e or not e.id then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetItemByID(e.id)
    local dim = S.colors.dim
    if e.kind == "item" then
        GameTooltip:AddLine(string.format(L["Times: %d · in total: %d"], e.times, e.qty), 1, 1, 1)
    elseif e.kind == "drop" then
        GameTooltip:AddLine(string.format(L["From %s"], Colored(e.scroll)), 1, 1, 1)
        GameTooltip:AddLine(string.format(L["%s %d · level %d"], ns.SkillName(), e.skill, e.level),
            dim[1], dim[2], dim[3])
    end
    GameTooltip:Show()
end

-- lo que ocupa algo que no hay que tapar, con lo que le cuelga a los lados y por debajo
local function AddObstacle(list, frame, side, below)
    if not frame or not frame:IsShown() then return end
    local left, right, top, bottom = frame:GetLeft(), frame:GetRight(), frame:GetTop(), frame:GetBottom()
    if not (left and right and top and bottom) then return end
    list[#list + 1] = { left = left - side, right = right + side, top = top, bottom = bottom - below }
end

local function Covered(x, y, obstacles)
    local area = 0
    for _, o in ipairs(obstacles) do
        local width = math.min(x + WIDTH, o.right) - math.max(x, o.left)
        local height = math.min(y + HEIGHT, o.top) - math.max(y, o.bottom)
        if width > 0 and height > 0 then area = area + width * height end
    end
    return area
end

-- donde la dejó el jugador; si no la ha movido, en el hueco más centrado que no tape
-- las opciones ni el botón, para poder ir descifrando con ella abierta
local function Place()
    window:ClearAllPoints()
    local saved = ComprehensionForeverDB and ComprehensionForeverDB.registroPos
    if saved then
        window:SetPoint(saved.point, UIParent, saved.relPoint, saved.x, saved.y)
        return
    end

    local obstacles = {}
    AddObstacle(obstacles, ComprehensionForeverOpciones, 0, 0)
    AddObstacle(obstacles, ComprehensionForeverBoton, 70, 40)   -- debajo van el nombre y la habilidad

    local room = UIParent:GetWidth() - WIDTH
    local center, y = room / 2, (UIParent:GetHeight() - HEIGHT) / 2
    local best, bestCovered = center, Covered(center, y, obstacles)
    for _, o in ipairs(obstacles) do
        for _, x in ipairs({ o.left - GAP - WIDTH, o.right + GAP }) do
            x = math.max(0, math.min(x, room))
            local covered = Covered(x, y, obstacles)
            if covered < bestCovered
                or (covered == bestCovered and math.abs(x - center) < math.abs(best - center)) then
                best, bestCovered = x, covered
            end
        end
    end
    window:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", math.floor(best + 0.5), math.floor(y + 0.5))
end

function ns.PlaceLog()
    if window and window:IsShown() then Place() end
end

local function Build()
    window = CreateFrame("Frame", "ComprehensionForeverRegistro", UIParent)
    window:SetSize(WIDTH, HEIGHT)
    window:SetFrameStrata("DIALOG")
    window:SetClampedToScreen(true)
    window:SetMovable(true)
    window:EnableMouse(true)
    window:RegisterForDrag("LeftButton")
    window:SetScript("OnDragStart", window.StartMoving)
    window:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local point, _, relPoint, x, y = self:GetPoint()
        if ComprehensionForeverDB then
            ComprehensionForeverDB.registroPos = { point = point, relPoint = relPoint, x = x, y = y }
        end
    end)
    window:SetToplevel(true)    -- si se cruza con otra, delante la que se toca
    S.Window(window, L["Log"], -36)

    local close = Button(window, 22, "x", function() window:Hide() end)
    close:SetPoint("TOPRIGHT", -8, -8)

    -- pestañas: todos, cada rango y los azules
    tabs = {}
    local x = 16
    local function Tab(key, width, label, tooltip)
        local btn = Button(window, width, label, function()
            view, offset = key, 0
            RefreshWindow()
        end)
        btn:SetPoint("TOPLEFT", x, -44)
        x = x + width + 4
        if tooltip then
            btn:HookScript("OnEnter", function(self)
                GameTooltip:SetOwner(self, "ANCHOR_TOP")
                GameTooltip:AddLine(tooltip)
                GameTooltip:Show()
            end)
            btn:HookScript("OnLeave", function() GameTooltip:Hide() end)
        end
        tabs[key] = btn
    end
    Tab("all", 64, L["All"])
    for _, tier in ipairs(TIERS) do
        Tab(tier, 44, tostring(tier), string.format(L["Scrolls that need %s %d"], ns.SkillName(), tier))
    end
    Tab("rare", 70, L["Rare items"])

    summary = {}
    for i = 1, 3 do
        local fs = Text(window, nil, i == 3 and S.colors.dim or nil)
        fs:SetPoint("TOPLEFT", 18, -76 - (i - 1) * 15)
        fs:SetPoint("TOPRIGHT", -18, -76 - (i - 1) * 15)
        fs:SetWordWrap(false)
        summary[i] = fs
    end

    local listEdge = window:CreateTexture(nil, "BACKGROUND")
    listEdge:SetPoint("TOPLEFT", 14, -124)
    listEdge:SetPoint("TOPRIGHT", -14, -124)
    listEdge:SetHeight(MAX_ROWS * ROW_HEIGHT + 8)
    S.Inset(window, listEdge)

    rows = {}
    for i = 1, MAX_ROWS do
        local row = CreateFrame("Button", nil, window)
        row:SetHeight(ROW_HEIGHT)
        row:SetPoint("TOPLEFT", listEdge, "TOPLEFT", 4, -4 - (i - 1) * ROW_HEIGHT)
        row:SetPoint("TOPRIGHT", listEdge, "TOPRIGHT", -4, -4 - (i - 1) * ROW_HEIGHT)
        row:SetHighlightTexture("Interface\\Buttons\\UI-Listbox-Highlight2", "ADD")
        row.icon = row:CreateTexture(nil, "ARTWORK")
        row.icon:SetSize(15, 15)
        row.icon:SetPoint("LEFT", 2, 0)
        row.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        row.name = Text(row)
        row.name:SetPoint("LEFT", 22, 0)
        row.name:SetPoint("RIGHT", -110, 0)
        row.name:SetWordWrap(false)
        row.count = Text(row, "GameFontHighlightSmall")
        row.count:SetPoint("RIGHT", -62, 0)
        row.count:SetJustifyH("RIGHT")
        row.extra = Text(row, nil, { 0.6, 0.6, 0.6 })
        row.extra:SetPoint("RIGHT", -4, 0)
        row.extra:SetJustifyH("RIGHT")
        row:SetScript("OnEnter", RowTooltip)
        row:SetScript("OnLeave", function() GameTooltip:Hide() end)
        rows[i] = row
    end

    empty = Text(window, nil, { 0.6, 0.6, 0.6 })
    empty:SetPoint("CENTER", listEdge, "CENTER")
    empty:SetJustifyH("CENTER")

    more = Text(window, nil, { 0.6, 0.6, 0.6 })
    more:SetPoint("TOPRIGHT", listEdge, "BOTTOMRIGHT", -2, -4)
    more:SetJustifyH("RIGHT")

    window:EnableMouseWheel(true)
    window:SetScript("OnMouseWheel", function(_, delta)
        offset = math.max(0, offset - delta * 3)
        RefreshWindow()
    end)

    periods = {}
    periods.always = Button(window, 80, L["All time"], function()
        period, offset = "always", 0
        RefreshWindow()
    end)
    periods.always:SetPoint("BOTTOMLEFT", 16, 14)
    periods.today = Button(window, 80, L["Today"], function()
        period, offset = "today", 0
        RefreshWindow()
    end)
    periods.today:SetPoint("BOTTOMLEFT", 100, 14)

    -- dos clics para borrar: el registro no se puede recuperar
    clearButton = Button(window, 150, L["Clear everything"], function()
        if confirmClear > GetTime() then
            confirmClear = 0
            if ComprehensionForeverDB then ComprehensionForeverDB.registro = nil end
            Data()
            Changed()
            ns.Say("log cleared.")
        else
            confirmClear = GetTime() + 4
            if C_Timer and C_Timer.After then C_Timer.After(4.1, RefreshWindow) end
        end
        RefreshWindow()
    end)
    clearButton:SetPoint("BOTTOMRIGHT", -16, 14)

    window:Hide()

    -- para la prueba fuera del juego
    window.rows, window.summary, window.tabs, window.periods, window.clear = rows, summary, tabs, periods, clearButton
end

function ns.ToggleLog()
    if not window then Build() end
    if window:IsShown() then
        window:Hide()
    else
        window:Show()
        Place()
        RefreshWindow()
    end
end
