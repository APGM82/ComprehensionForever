-- Prueba fuera del juego: carga el addon con una API de WoW simulada y comprueba a
-- qué pergamino apunta el botón según la Comprensión del personaje, con la habilidad
-- visible, bajo una cabecera plegada o sin encontrar; en combate y fuera; con y sin
-- el hechizo aprendido; la macro del modo mando; y el registro de lo que da cada
-- pergamino (por el chat, por la ventana de botín, cuando sale mal) con su ventana.
-- Como el juego, bloquea en combate lo que no se puede hacer con un botón seguro
-- (mostrar, ocultar, mover, atributos).
-- Uso: lua5.1 herramientas/prueba_boton.lua [carpeta del addon]

local here = arg[0]:match("^(.*)/") or "."
local dir = arg[1] or (here .. "/../ComprehensionForever")

local function Link(itemID, name)
    return ("|cffffffff|Hitem:%d::::::::22:::::::|h[Scroll: %s]|h|r"):format(itemID, name)
end
local KWYJIBO = Link(211780, "KWYJIBO")         -- pide 1
local WUBBA   = Link(211784, "WUBBA WUBBA")     -- pide 15
local UPDOG   = Link(213543, "UPDOG")           -- pide 50
local DOST    = Link(281015, "DOST OREM")       -- pide 175
local LINEN   = "|cffffffff|Hitem:2589::::::::22:::::::|h[Linen Cloth]|h|r"

-- nombre y calidad de lo que sale de los pergaminos
local ITEMS = {
    [211780] = { "Scroll: KWYJIBO", 1 }, [211784] = { "Scroll: WUBBA WUBBA", 1 },
    [213543] = { "Scroll: UPDOG", 1 }, [281015] = { "Scroll: DOST OREM", 1 },
    [277483] = { "Scroll of Frog Familiar", 1 }, [277485] = { "Scroll of Frost Imbue", 2 },
    [277490] = { "Scroll of the Saber", 3 },
}
local HEX = { [1] = "ffffff", [2] = "1eff00", [3] = "0070dd" }
local function ItemLink(itemID)
    local item = ITEMS[itemID]
    return ("|cff%s|Hitem:%d::::::::22:::::::|h[%s]|h|r"):format(HEX[item[2]], itemID, item[1])
end

local state, frames, timers, printed, blocked
local macros, cursor = {}, nil    -- las macros del juego: sobreviven a /reload y son de la cuenta
local skillToggles = 0

-- ------------------------------------------------------------------ marcos

local Frame = {}
Frame.__index = function(_, key)
    local method = rawget(Frame, key)
    if method then return method end
    -- métodos que no importan aquí: no hacen nada. Los campos (en minúscula)
    -- quedan en nil, como en el juego.
    if type(key) == "string" and key:match("^%u") then return function() end end
end

local function NewFrame(name, template)
    local f = setmetatable({ shown = true, scripts = {}, attrs = {}, points = {}, strings = {}, lines = {},
        protected = template ~= nil and template:find("Secure") ~= nil }, Frame)
    if name then _G[name] = f end
    return f
end

local function Blocked(f, what)
    if f.protected and state.combat then
        blocked[#blocked + 1] = what
        return true
    end
end

function Frame:Show() if not Blocked(self, "Show") then self.shown = true end end
function Frame:Hide() if not Blocked(self, "Hide") then self.shown = false end end
function Frame:SetShown(v) if v then self:Show() else self:Hide() end end
function Frame:IsShown() return self.shown end
function Frame:SetScript(event, fn) self.scripts[event] = fn end
function Frame:HookScript(event, fn)
    local old = self.scripts[event]
    self.scripts[event] = old and function(...) old(...); fn(...) end or fn
end
function Frame:GetScript(event) return self.scripts[event] end
function Frame:RegisterEvent(event) self.events = self.events or {}; self.events[event] = true end
function Frame:RegisterUnitEvent(event) self.events = self.events or {}; self.events[event] = true end
function Frame:SetAttribute(k, v) if not Blocked(self, "SetAttribute") then self.attrs[k] = v end end
function Frame:GetAttribute(k) return self.attrs[k] end
function Frame:ClearAllPoints() if not Blocked(self, "ClearAllPoints") then self.points = {} end end
function Frame:SetPoint(...) if not Blocked(self, "SetPoint") then self.points[#self.points + 1] = { ... } end end
function Frame:GetPoint() local p = self.points[1]; if p then return unpack(p) end end
function Frame:StartMoving() if not Blocked(self, "StartMoving") then self.dragging = true end end
function Frame:StopMovingOrSizing() if not Blocked(self, "StopMovingOrSizing") then self.dragging = nil end end
function Frame:GetFrameLevel() return 1 end
function Frame:GetFrameStrata() return "MEDIUM" end
function Frame:GetWidth() return self.width or 100 end
function Frame:GetHeight() return self.height or 20 end
-- el sitio en la pantalla, solo de los marcos a los que la prueba se lo pone
function Frame:GetLeft() return self.rect and self.rect[1] end
function Frame:GetRight() return self.rect and self.rect[2] end
function Frame:GetBottom() return self.rect and self.rect[3] end
function Frame:GetTop() return self.rect and self.rect[4] end
function Frame:IsEnabled() return true end
function Frame:CreateTexture() return NewFrame() end
function Frame:CreateFontString()
    local fs = NewFrame()
    self.strings[#self.strings + 1] = fs
    return fs
end
function Frame:SetText(text) self.text = text end
function Frame:GetText() return self.text end
function Frame:SetTexture(t) self.texture = t end
function Frame:SetOwner(owner) self.owner = owner; self.lines = {}; self.shown = true end
function Frame:IsOwned(owner) return self.owner == owner end
function Frame:AddLine(text) self.lines[#self.lines + 1] = tostring(text) end
function Frame:AddDoubleLine(left, right) self.lines[#self.lines + 1] = tostring(left) .. " | " .. tostring(right) end

-- ------------------------------------------------------------- habilidades
-- Lista como la de la ventana de habilidades: cabeceras que se pliegan y esconden
-- lo que llevan debajo. Los índices son los de las filas visibles.

local function SkillList(opts)
    local list = {
        { name = "Class Skills", header = true, open = true },
        { name = "Frost", rank = 1, max = 1 },
        { name = opts.headerName or "Secondary Skills", header = true, open = not opts.folded },
    }
    if opts.skill then
        list[#list + 1] = { name = opts.skillName or "Comprehension", rank = opts.skill, max = 300, id = 3012 }
    end
    list[#list + 1] = { name = "Cooking", rank = 1, max = 75 }
    list[#list + 1] = { name = "Weapon Skills", header = true, open = false }
    list[#list + 1] = { name = "Staves", rank = 5, max = 5 }
    return list
end

local function Header(name)
    for _, row in ipairs(state.skills) do
        if row.header and row.name == name then return row end
    end
end

local function Visible()
    local out, open = {}, true
    for _, row in ipairs(state.skills) do
        if row.header then
            out[#out + 1] = row
            open = row.open
        elseif open then
            out[#out + 1] = row
        end
    end
    return out
end

-- ------------------------------------------------------------- API del juego

local function Setup(opts)
    state = { combat = false, knows = opts.knows ~= false, bags = opts.bags or {}, skills = SkillList(opts) }
    frames, timers, printed, blocked = {}, {}, {}, {}
    ComprehensionForeverBoton, ComprehensionForeverOpciones, ComprehensionForeverRegistro = nil, nil, nil
    ComprehensionForeverAviso = nil

    GetLocale = function() return opts.locale or "enUS" end
    DEFAULT_CHAT_FRAME = { AddMessage = function(_, m) printed[#printed + 1] = m end }
    UIParent = NewFrame()
    Minimap = NewFrame()
    Minimap.width = 140
    function Minimap:GetCenter() return 500, 500 end
    function Minimap:GetEffectiveScale() return 1 end
    GetCursorPosition = function() return 500, 600 end
    ComprehensionForeverMinimapa = nil
    GameTooltip, ItemRefTooltip = NewFrame(), NewFrame()
    GameTooltip.shown = false
    CreateFrame = function(_, name, _, template)
        local f = NewFrame(name, template)
        frames[#frames + 1] = f
        return f
    end
    CreateColor = function() return {} end
    C_Timer = { After = function(delay, fn) timers[#timers + 1] = { at = state.clock + delay, fn = fn } end }
    C_Spell = {
        GetSpellInfo = function(id)
            if id == 1296017 then
                return { name = opts.locale == "esES" and "Entender pergamino" or "Comprehend Scroll" }
            end
        end,
        GetSpellTexture = function() return 8188276 end,
    }
    UnitClass = function() return "Mage", opts.class or "MAGE" end
    C_Container = {
        GetContainerNumSlots = function(bag) return bag == 0 and 16 or (bag == 1 and 4 or 0) end,
        GetContainerItemInfo = function(bag, slot)
            local link, count = state.bags[bag .. ":" .. slot], 1
            if type(link) == "table" then link, count = link[1], link[2] end     -- un montón
            if link then
                return { hyperlink = link, quality = 1, iconFileID = 134937, stackCount = count,
                    itemID = tonumber(link:match("item:(%d+)")) }
            end
        end,
    }
    C_Item = {
        GetItemInfoInstant = function(link) return tonumber(tostring(link):match("item:(%d+)")) end,
    }
    InCombatLockdown = function() return state.combat end

    -- reloj, nivel, objetos y botín
    state.now, state.clock, state.loot, state.sheep = opts.now or 1797686772, 1000, nil, false
    C_UnitAuras = { GetPlayerAuraBySpellID = function(id)
        if id == 1297068 and state.sheep then return { spellId = id } end
    end }
    time = function(t) if t then return os.time(t) end return state.now end
    date = function(format, t) return os.date(format, t or state.now) end
    GetTime = function() return state.clock end
    UnitLevel = function() return opts.level or 25 end
    GetItemInfo = function(id)
        local item = ITEMS[id]
        if item then return item[1], ItemLink(id), item[2] end
    end
    C_Item.GetItemInfo = GetItemInfo
    C_Item.GetItemQualityByID = function(id) return ITEMS[id] and ITEMS[id][2] end
    C_Item.GetItemIconByID = function() return 134937 end
    C_Item.RequestLoadItemDataByID = function() end
    GetNumLootItems = function() return state.loot and #state.loot or 0 end
    GetLootSlotLink = function(i) return state.loot[i] and state.loot[i][1] end
    GetLootSlotInfo = function(i) return 134937, "x", state.loot[i] and state.loot[i][2] end
    if opts.locale == "esES" then
        LOOT_ITEM_SELF, LOOT_ITEM_SELF_MULTIPLE = "Recibes botín: %s.", "Recibes botín: %sx%d."
        LOOT_ITEM_PUSHED_SELF, LOOT_ITEM_PUSHED_SELF_MULTIPLE = "Recibes objeto: %s.", "Recibes objeto: %sx%d."
        LOOT_ITEM_CREATED_SELF, LOOT_ITEM_CREATED_SELF_MULTIPLE = "Creas: %s.", "Creas: %sx%d."
    else
        LOOT_ITEM_SELF, LOOT_ITEM_SELF_MULTIPLE = "You receive loot: %s.", "You receive loot: %sx%d."
        LOOT_ITEM_PUSHED_SELF, LOOT_ITEM_PUSHED_SELF_MULTIPLE = "You receive item: %s.", "You receive item: %sx%d."
        LOOT_ITEM_CREATED_SELF, LOOT_ITEM_CREATED_SELF_MULTIPLE = "You create: %s.", "You create: %sx%d."
    end
    C_SpellBook, IsSpellKnown = nil, nil
    issecretvalue = function() return false end
    state.sounds, state.stopped, state.mute = {}, 0, false
    PlaySound = function(kit, channel)
        if state.mute or state.noKit == kit then return false end
        state.sounds[#state.sounds + 1] = kit .. " " .. tostring(channel)
        return true, #state.sounds
    end
    PlaySoundFile = function(file, channel)
        if state.mute then return false end
        state.sounds[#state.sounds + 1] = "file " .. file .. " " .. tostring(channel)
        return true, #state.sounds
    end
    StopSound = function() state.stopped = state.stopped + 1 end
    IsPlayerSpell = function(id) return id == 1296017 and state.knows end
    if opts.noSpellApi then IsPlayerSpell = nil end

    local function Expand(i) Visible()[i].open = true; skillToggles = skillToggles + 1 end
    local function Collapse(i) Visible()[i].open = false; skillToggles = skillToggles + 1 end
    GetNumSkillLines, GetSkillLineInfo, ExpandSkillHeader, CollapseSkillHeader = nil, nil, nil, nil
    C_SkillInfo = nil
    if opts.legacySkills then
        -- los clásicos: funciones sueltas que devuelven valores
        GetNumSkillLines = function() return #Visible() end
        GetSkillLineInfo = function(i)
            local row = Visible()[i]
            if not row then return nil end
            if row.header then return row.name, true, row.open, 0, 0, 0, 0 end
            return row.name, false, nil, row.rank, 0, 0, row.max
        end
        ExpandSkillHeader, CollapseSkillHeader = Expand, Collapse
    else
        -- WoW Forever: C_SkillInfo con una tabla, como la lee AltersForever
        C_SkillInfo = {
            GetNumSkillLines = function() return #Visible() end,
            GetSkillLineInfo = function(i)
                local row = Visible()[i]
                if not row then return nil end
                return { name = row.name, isHeader = row.header or false, isCollapsed = row.header and not row.open,
                    rank = row.rank or 0, maxRank = row.max or 0, modifier = 0, parentSkillLineID = 0,
                    skillLineID = opts.withIDs and row.id or nil }
            end,
            ExpandSkillHeader = Expand,
            CollapseSkillHeader = Collapse,
        }
    end
    ITEM_MIN_SKILL = "Requires %s (%d)"

    MAX_ACCOUNT_MACROS, MAX_CHARACTER_MACROS = nil, nil
    Constants = { MacroConsts = { MAX_ACCOUNT_MACROS = 120, MAX_CHARACTER_MACROS = 30 } }
    MacroFrame = nil
    GetNumMacros = function() return #macros, 0 end
    GetMacroIndexByName = function(name)
        for i, m in ipairs(macros) do if m.name == name then return i end end
        return 0
    end
    GetMacroInfo = function(index)
        local m = macros[index]
        if m then return m.name, m.icon, m.body end
    end
    CreateMacro = function(name, icon, body, perCharacter)
        if state.combat then error("blocked in combat") end
        macros[#macros + 1] = { name = name, icon = icon, body = body, perCharacter = perCharacter }
        return #macros
    end
    EditMacro = function(index, name, icon, body)
        if state.combat then error("blocked in combat") end
        local m = macros[index]
        m.name, m.icon, m.body = name or m.name, icon or m.icon, body or m.body
        return index
    end
    PickupMacro = function(index) cursor = index end

    SlashCmdList = {}
    strlower = string.lower
    strtrim = function(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
end

-- los archivos en el orden del .toc
local FILES = {}
for line in io.lines(dir .. "/ComprehensionForever.toc") do
    local file = line:match("^([%w_]+%.lua)%s*$")
    if file then FILES[#FILES + 1] = file end
end

-- pasa el tiempo: salta cada temporizador a su hora y en orden, como en el juego
local function Advance(seconds)
    local limit = state.clock + seconds
    while true do
        local first
        for i, t in ipairs(timers) do
            if t.at <= limit and (not first or t.at < timers[first].at) then first = i end
        end
        if not first then break end
        local t = table.remove(timers, first)
        state.clock = math.max(state.clock, t.at)
        t.fn()
    end
    state.clock = limit
end
local function RunTimers() Advance(30) end

local function Login(saved, opts)
    opts = opts or {}
    Setup(opts)
    ComprehensionForeverDB = saved
    local ns = {}
    for _, file in ipairs(FILES) do
        -- sin Registro.lua: un /reload sin reiniciar tras ponerlo en el .toc
        if not (opts.noLog and file == "Registro.lua") then
            assert(loadfile(dir .. "/" .. file))("ComprehensionForever", ns)
        end
    end
    local function Fire(event, ...)
        for _, f in ipairs(frames) do
            if f.events and f.events[event] and f.scripts.OnEvent then f.scripts.OnEvent(f, event, ...) end
        end
    end
    Fire("ADDON_LOADED", "ComprehensionForever")
    Fire("SPELLS_CHANGED")      -- antes de PLAYER_LOGIN: el botón aún no existe
    Fire("PLAYER_LOGIN")
    Fire("SPELLS_CHANGED")
    RunTimers()
    local button = ComprehensionForeverBoton
    return {
        ns = ns,
        button = button,
        options = ComprehensionForeverOpciones,
        minimap = ComprehensionForeverMinimapa,
        Fire = Fire,
        Slash = function(msg) SlashCmdList.COMPREHENSIONFOREVER(msg) end,
        -- Descifrar como en el juego: Entender pergamino (1296017) es instantáneo y arranca otro
        -- hechizo de 5 segundos; al acabar ese se gasta el pergamino y llega lo que da.
        -- got: messages (chat), window (ventana de botín), bags (lo que queda en las bolsas),
        -- quiet (sin los avisos del segundo hechizo)
        Cast = function(guid, slot, got)
            got = got or {}
            Fire("UNIT_SPELLCAST_SENT", "player", "", guid, 1296017)
            Fire("UNIT_SPELLCAST_SUCCEEDED", "player", guid, 1296017)
            Advance(5)
            if not got.quiet then Fire("UNIT_SPELLCAST_SUCCEEDED", "player", guid .. "b", 1309973) end
            if got.window then
                state.loot = got.window
                Fire("LOOT_READY", true)
                Fire("LOOT_OPENED", true)
            end
            for _, m in ipairs(got.messages or {}) do Fire("CHAT_MSG_LOOT", m) end
            if slot then state.bags[slot] = nil end
            for where, what in pairs(got.bags or {}) do state.bags[where] = what end
            Fire("BAG_UPDATE_DELAYED")
            state.loot = nil
        end,
        Order = function() return button:GetAttribute("macrotext") or "" end,
        Name = function() return button.strings[2].text end,
        Count = function() return button.strings[1].text end,
        Skill = function() return button.strings[3].text end,
    }
end

local function Copy(value)
    if type(value) ~= "table" then return value end
    local out = {}
    for k, v in pairs(value) do out[k] = Copy(v) end
    return out
end
local function Saved() return Copy(ComprehensionForeverDB) end

-- ------------------------------------------------------------ comprobaciones

local failures = 0
local function expect(what, got, want)
    if got ~= want then
        failures = failures + 1
        print(("FALLO %s: se esperaba [%s] y salió [%s]"):format(what, tostring(want), tostring(got)))
    else
        print("ok  " .. what .. " -> " .. tostring(got))
    end
end

local function Said(text)
    for _, m in ipairs(printed) do
        if m:find(text, 1, true) then return true end
    end
    return false
end

local function Has(lines, text)
    for _, line in ipairs(lines) do
        if line:find(text, 1, true) then return true end
    end
    return false
end

local BAGS = { ["0:1"] = KWYJIBO, ["0:2"] = WUBBA, ["0:3"] = LINEN, ["1:4"] = UPDOG, ["0:9"] = DOST }

print("-- mago con Comprensión 20 a la vista")
local ui = Login(nil, { skill = 20, bags = Copy(BAGS) })
expect("se ve", ui.button:IsShown(), true)
expect("apunta al más difícil que puede leer (15)", ui.Order(), "/cast Comprehend Scroll\n/use 0 2")
expect("cuenta los que puede leer", ui.Count(), 2)
expect("nombre del pergamino", ui.Name(), WUBBA)
expect("habilidad bajo el botón", ui.Skill(), "Comprehension 20/300")
expect("sin desplegar nada", skillToggles, 0)

print("-- ventanita del botón")
ui.button.scripts.OnEnter(ui.button)
expect("el pergamino", Has(GameTooltip.lines, WUBBA), true)
expect("su requisito", Has(GameTooltip.lines, "Requires Comprehension (15)"), true)
expect("la habilidad", Has(GameTooltip.lines, "Comprehension | 20/300"), true)
expect("los que esperan", Has(GameTooltip.lines, "Need more skill | 2"), true)
expect("desde cuánto", Has(GameTooltip.lines, "The next ones open at Comprehension 50."), true)

print("-- descifra uno: pasa al siguiente")
ui.button.scripts.OnEnter(ui.button)
state.bags["0:2"] = nil
ui.Fire("BAG_UPDATE_DELAYED")
expect("ahora el de 1", ui.Order(), "/cast Comprehend Scroll\n/use 0 1")
expect("con uno no se pone número", ui.Count(), "")
expect("la ventanita sigue al nuevo", Has(GameTooltip.lines, KWYJIBO), true)

print("-- sube a 50: se abre UPDOG")
state.skills[4].rank = 50
ui.Fire("CHAT_MSG_SKILL", "Your skill in Comprehension has increased to 50.")
expect("espera a que la lista se ponga al día", ui.Order(), "/cast Comprehend Scroll\n/use 0 1")
RunTimers()
expect("apunta a UPDOG", ui.Order(), "/cast Comprehend Scroll\n/use 1 4")
expect("habilidad al día", ui.Skill(), "Comprehension 50/300")

print("-- nada que leer todavía")
state.bags = { ["0:9"] = DOST }
ui.Fire("BAG_UPDATE_DELAYED")
expect("sin orden", ui.Order(), "")
expect("dice cuánto falta", ui.Name(), "1 needs Comprehension 175")
state.bags = {}
ui.Fire("BAG_UPDATE_DELAYED")
expect("bolsas sin pergaminos", ui.Name(), "no scrolls to decipher")

print("-- la habilidad bajo una cabecera plegada")
skillToggles = 0
ui = Login(nil, { skill = 60, folded = true, bags = Copy(BAGS) })
expect("la encuentra", ui.Skill(), "Comprehension 60/300")
expect("apunta a UPDOG (50)", ui.Order(), "/cast Comprehend Scroll\n/use 1 4")
expect("la cabecera vuelve a quedar plegada", Header("Secondary Skills").open, false)
expect("y la que ya estaba plegada también", Header("Weapon Skills").open, false)
expect("la abierta sigue abierta", Header("Class Skills").open, true)

print("-- sin la habilidad: todos cuentan, del más fácil al más difícil")
ui = Login(nil, { bags = Copy(BAGS) })
expect("apunta al de 1", ui.Order(), "/cast Comprehend Scroll\n/use 0 1")
expect("cuenta los cuatro", ui.Count(), 4)
expect("sin línea de habilidad", ui.Skill(), "")
expect("lo deja todo como estaba", Header("Weapon Skills").open, false)

print("-- cliente clásico, con GetSkillLineInfo suelta")
ui = Login(nil, { legacySkills = true, skill = 20, folded = true, bags = Copy(BAGS) })
expect("la encuentra", ui.Skill(), "Comprehension 20/300")
expect("apunta al de 15", ui.Order(), "/cast Comprehend Scroll\n/use 0 2")
expect("la deja plegada", Header("Secondary Skills").open, false)

print("-- por el id de la habilidad, aunque el nombre no cuadre")
ui = Login(nil, { withIDs = true, skill = 20, skillName = "Otro nombre", bags = Copy(BAGS) })
expect("la encuentra por el id", ui.Order(), "/cast Comprehend Scroll\n/use 0 2")

print("-- cliente en español")
ui = Login(nil, { locale = "esES", skill = 20, skillName = "Comprensión", bags = Copy(BAGS) })
expect("orden con el nombre del hechizo", ui.Order(), "/cast Entender pergamino\n/use 0 2")
expect("habilidad por su nombre en español", ui.Skill(), "Comprensión 20/300")
ui.Slash("nada")
expect("ayuda traducida", Said("abre la ventana de opciones"), true)

print("-- los demás idiomas")
do
    local ns = {}
    assert(loadfile("ComprehensionForever/Locales.lua"))("ComprehensionForever", ns)
    -- los huecos y los colores, en orden: string.format falla si no casan
    local function Marks(text)
        local list = {}
        for mark in text:gsub("|c%x%x%x%x%x%x%x%x", "%%c"):gmatch("%%[dsc]") do list[#list + 1] = mark end
        return table.concat(list)
    end
    for _, locale in ipairs({ "deDE", "frFR", "itIT", "ptBR", "ruRU", "koKR", "zhCN", "zhTW" }) do
        local bad = {}
        for key in pairs(ns.L.esES) do
            local text = ns.L[locale][key]
            if not text and not key:find("#1$") then bad[#bad + 1] = "falta " .. key end
            if text and Marks(text) ~= Marks(key) then bad[#bad + 1] = "huecos " .. key end
        end
        for key in pairs(ns.L[locale]) do
            if not ns.L.esES[key] then bad[#bad + 1] = "sobra " .. key end
        end
        expect(locale .. " completo", table.concat(bad, "; "), "")
        ui = Login(nil, { locale = locale, skill = 20, bags = Copy(BAGS) })
        ui.Slash("options")
        ui.Slash("log")
        ui.Slash("nada")
        expect(locale .. " ayuda traducida", Said(ns.L[locale]["commands:"]), true)
        expect(locale .. " en las opciones", ui.options.strings[#ui.options.strings].text:find("2", 1, true) ~= nil, true)
    end
end

print("-- personajes que no son magos")
ui = Login(nil, { class = "WARRIOR", knows = false })
expect("oculto", ui.button:IsShown(), false)
expect("sin aviso", Said("does not know"), false)
ui = Login(nil, { class = "WARRIOR", noSpellApi = true })
expect("sin API del hechizo, por la clase: oculto", ui.button:IsShown(), false)
ui = Login(nil, { class = "MAGE", noSpellApi = true })
expect("sin API del hechizo, un mago lo ve", ui.button:IsShown(), true)

print("-- mago que aún no sabe el hechizo")
ui = Login(nil, { knows = false })
expect("oculto", ui.button:IsShown(), false)
expect("avisa", Said("does not know Comprehend Scroll yet"), true)
local saved = Saved()
ui = Login(saved, { knows = false })
expect("el aviso no se repite", Said("does not know"), false)
state.knows = true
ui.Fire("SPELLS_CHANGED")
expect("al aprenderlo aparece", ui.button:IsShown(), true)

print("-- ocultar y mostrar")
ui = Login(nil, { skill = 20, bags = Copy(BAGS) })
ui.Slash("")
expect("/comp lo oculta", ui.button:IsShown(), false)
expect("y vacía la orden", ui.Order(), "")
ui = Login(Saved(), { skill = 20, bags = Copy(BAGS) })
expect("sigue oculto tras /reload", ui.button:IsShown(), false)
ui.Slash("options")
local showCheck = ui.options.checks[1]
showCheck.scripts.OnClick(showCheck)
expect("la casilla lo muestra", ui.button:IsShown(), true)
expect("y vuelve a apuntar", ui.Order(), "/cast Comprehend Scroll\n/use 0 2")
expect("estado en la ventana", ui.options.strings[#ui.options.strings].text, "2 to decipher now  ·  2 waiting for 50")

print("-- combate")
ui = Login(nil, { skill = 20, bags = Copy(BAGS) })
state.combat = true
state.bags["0:2"] = nil
ui.Fire("BAG_UPDATE_DELAYED")
ui.Slash("")
ui.Slash("reset")
ui.button.scripts.OnDragStart(ui.button)
expect("nada bloqueado", #blocked, 0)
expect("la orden espera", ui.Order(), "/cast Comprehend Scroll\n/use 0 2")
expect("avisa de que se oculta luego", Said("hide when combat ends"), true)
state.combat = false
ui.Fire("PLAYER_REGEN_ENABLED")
expect("al salir se oculta", ui.button:IsShown(), false)
expect("y queda sin orden", ui.Order(), "")
expect("nada bloqueado", #blocked, 0)

print("-- botón del minimapa")
ui = Login(nil, { skill = 20, bags = Copy(BAGS) })
local function MiniClick(mouse) ui.minimap.scripts.OnClick(ui.minimap, mouse) end
expect("un mago lo ve", ui.minimap:IsShown(), true)
MiniClick("LeftButton")
expect("clic izquierdo oculta el botón", ui.button:IsShown(), false)
expect("el del minimapa sigue", ui.minimap:IsShown(), true)
MiniClick("LeftButton")
expect("otro clic lo muestra", ui.button:IsShown(), true)
expect("y vuelve a apuntar", ui.Order(), "/cast Comprehend Scroll\n/use 0 2")
MiniClick("RightButton")
expect("clic derecho abre las opciones", ui.options:IsShown(), true)
expect("sin tocar el botón", ui.button:IsShown(), true)
MiniClick("RightButton")
expect("otro las cierra", ui.options:IsShown(), false)
ui.minimap.scripts.OnEnter(ui.minimap)
expect("la ventanita lo explica", Has(GameTooltip.lines, "Right click: options"), true)
ui.minimap.scripts.OnDragStart(ui.minimap)
ui.minimap.scripts.OnUpdate(ui.minimap)
ui.minimap.scripts.OnDragStop(ui.minimap)
expect("se arrastra alrededor", ComprehensionForeverDB.minimapaAngulo, 90)
expect("al soltar deja de seguir al ratón", ui.minimap.scripts.OnUpdate, nil)
state.combat = true
MiniClick("LeftButton")
expect("en combate no hay nada bloqueado", #blocked, 0)
expect("y el botón espera", ui.button:IsShown(), true)
state.combat = false
ui.Fire("PLAYER_REGEN_ENABLED")
expect("al salir se oculta", ui.button:IsShown(), false)
ui.Slash("minimap")
expect("/comp minimap lo quita", ui.minimap:IsShown(), false)
ui = Login(Saved(), { skill = 20, bags = Copy(BAGS) })
expect("sigue quitado tras /reload", ui.minimap:IsShown(), false)
expect("y recuerda su sitio", ComprehensionForeverDB.minimapaAngulo, 90)
ui.Slash("options")
ui.options.checks[5].scripts.OnClick(ui.options.checks[5])
expect("la casilla lo devuelve", ui.minimap:IsShown(), true)
ui = Login(nil, { class = "WARRIOR", knows = false })
expect("sin el hechizo no sale", ui.minimap:IsShown(), false)
state.knows = true
ui.Fire("SPELLS_CHANGED")
expect("al aprenderlo aparece", ui.minimap:IsShown(), true)

print("-- modo mando")
macros, cursor = {}, nil
ui = Login({ hidden = true }, { skill = 20, bags = Copy(BAGS) })
ui.Slash("gamepad")
expect("crea la macro", #macros, 1)
expect("con nombre corto", macros[1].name, "Comp. Forever")
expect("oculto, la macro apunta", macros[1].body, "#showtooltip Comprehend Scroll\n/cast Comprehend Scroll\n/use 0 2")
state.bags["0:2"] = nil
ui.Fire("BAG_UPDATE_DELAYED")
expect("sigue al siguiente", macros[1].body, "#showtooltip Comprehend Scroll\n/cast Comprehend Scroll\n/use 0 1")
ui.Slash("macro")
expect("en el cursor", cursor, 1)
ui.Slash("gamepad")
expect("sin modo mando se vacía", macros[1].body, "#showtooltip Comprehend Scroll")

print("-- diagnóstico")
ui = Login(nil, { skill = 20, bags = Copy(BAGS) })
ui.Slash("status")
expect("dice la habilidad", Said("skill: Comprehension 20/300"), true)
expect("y lo que hay", Said("to decipher now: 2 | waiting for more skill: 2 (next at 50)"), true)
expect("y qué API usa", Said("skills=C_SkillInfo"), true)
expect("y la orden", Said("/use 0 2"), true)

print("-- registro: lo que da cada pergamino")
ui = Login(nil, { skill = 20, bags = Copy(BAGS) })
local function Lines() return ComprehensionForeverDB.registro and ComprehensionForeverDB.registro.lineas or {} end
local function Line(i) return (Lines()[i] or ""):match("^%d+,(.*)$") end
ui.Cast("c1", "0:2", { messages = { "You receive item: " .. ItemLink(277485) .. ".",
    "Pepe receives loot: " .. ItemLink(277490) .. "." } })
RunTimers()
expect("tarda 5 segundos y aun así lo apunta; lo de otro no", Line(1), "211784,25,20,277485:1")

ui.Cast("c2", "0:1", { messages = { "You receive loot: " .. ItemLink(277483) .. "x2." },
    window = { { ItemLink(277483), 2 } } })
RunTimers()
expect("ventana de botín y chat cuentan una vez", Line(2), "211780,25,20,277483:2")
expect("y nada más", #Lines(), 2)

print("-- lo que no es un descifrado")
state.bags = Copy(BAGS)
ui.Fire("BAG_UPDATE_DELAYED")
ui.Fire("UNIT_SPELLCAST_SENT", "player", "", "c3", 1296017)
ui.Fire("UNIT_SPELLCAST_SUCCEEDED", "player", "c3", 1296017)
Advance(3)
expect("a los 3 segundos todavía no dice nada", #Lines(), 2)
RunTimers()
expect("cortado a medias (te mueves): no se apunta", #Lines(), 2)
ui.Fire("UNIT_SPELLCAST_SENT", "player", "", "c4", 1296017)
ui.Fire("UNIT_SPELLCAST_SUCCEEDED", "player", "c4", 1296017)
Advance(4)
state.bags["0:2"] = nil
ui.Fire("BAG_UPDATE_DELAYED")
RunTimers()
expect("cortado y el pergamino, al banco: tampoco", #Lines(), 2)
ui.Fire("UNIT_SPELLCAST_SENT", "player", "", "c4", 99999)
ui.Fire("UNIT_SPELLCAST_SUCCEEDED", "player", "c4", 99999)
ui.Fire("CHAT_MSG_LOOT", "You receive loot: " .. ItemLink(277483) .. ".")
RunTimers()
expect("otro hechizo no cuenta", #Lines(), 2)

print("-- sale mal: oveja, el pergamino se queda")
state.bags = Copy(BAGS)
ui.Fire("BAG_UPDATE_DELAYED")
ui.Fire("UNIT_SPELLCAST_SENT", "player", "", "c5", 1296017)
ui.Fire("UNIT_SPELLCAST_SUCCEEDED", "player", "c5", 1296017)
Advance(5)
state.sheep = true
ui.Fire("UNIT_SPELLCAST_SUCCEEDED", "player", "c5x", 1297068)
ui.Fire("UNIT_AURA", "player")
Advance(2)
expect("apunta el fallo con el pergamino del botón", Line(3), "211784,25,20,F")
ui.Fire("UNIT_SPELLCAST_SENT", "player", "", "c5y", 1296017)
ui.Fire("UNIT_AURA", "player")
Advance(5)
state.sheep = false
ui.Fire("UNIT_AURA", "player")
RunTimers()
expect("pulsar siendo oveja no lo repite", #Lines(), 3)

print("-- un azul, y lanzar seguido sin esperar")
ui.Cast("c6", "0:2", { messages = { "You receive item: " .. ItemLink(277490) .. "." } })
Advance(0.3)
ui.Cast("c7", "0:1", { messages = { "You receive item: " .. ItemLink(277485) .. "." } })
expect("al lanzar otro se apunta el anterior", Line(4), "211784,25,20,277490:1")
RunTimers()
expect("y el segundo al acabar", Line(5), "211780,25,20,277485:1")
expect("sin repetir", #Lines(), 5)
expect("el azul sale en el chat", Said("rare! " .. ItemLink(277490) .. " from Scroll: WUBBA WUBBA"), true)
expect("el verde no", Said("rare! " .. ItemLink(277485)), false)

print("-- otras formas de llegar")
local main = Saved()
local function Again(bags) ui = Login(nil, { skill = 20, bags = bags or Copy(BAGS) }) end
Again()
ui.Cast("d1", "0:2", { quiet = true, messages = { "You receive item: " .. ItemLink(277485) .. "." } })
RunTimers()
expect("sin avisos del segundo hechizo", Line(1), "211784,25,20,277485:1")
Again({ ["0:2"] = WUBBA, ["0:5"] = { ItemLink(277485), 3 } })
ui.Cast("d2", "0:2", { bags = { ["0:5"] = { ItemLink(277485), 4 } } })
RunTimers()
expect("sin chat ni ventana: por las bolsas", Line(1), "211784,25,20,277485:1")
Again()
ui.Fire("UNIT_SPELLCAST_SENT", "player", "", "d3", 1296017)
ui.Fire("UNIT_SPELLCAST_SUCCEEDED", "player", "d3", 1296017)
Advance(2)
state.bags["0:5"], state.bags["0:6"] = WUBBA, WUBBA     -- saca dos más del correo
ui.Fire("CHAT_MSG_LOOT", "You receive item: " .. WUBBA .. ".")
ui.Fire("BAG_UPDATE_DELAYED")
Advance(3)
state.bags["0:2"] = nil
ui.Fire("CHAT_MSG_LOOT", "You receive item: " .. ItemLink(277485) .. ".")
ui.Fire("BAG_UPDATE_DELAYED")
RunTimers()
expect("sacando pergaminos del correo a la vez", Line(1), "211784,25,20,277485:1")
Again()
ui.Fire("UNIT_SPELLCAST_SENT", "player", "", "d4", 1296017)
ui.Fire("UNIT_SPELLCAST_SUCCEEDED", "player", "d4", 1296017)
for _ = 1, 4 do     -- machacar el botón mientras lee
    Advance(1.2)
    ui.Fire("UNIT_SPELLCAST_SENT", "player", "", "d4x", 1296017)
end
Advance(0.2)
ui.Fire("UNIT_SPELLCAST_SUCCEEDED", "player", "d4b", 1309973)
ui.Fire("CHAT_MSG_LOOT", "You receive item: " .. ItemLink(277485) .. ".")
state.bags["0:2"] = nil
ui.Fire("BAG_UPDATE_DELAYED")
ui.Fire("UNIT_SPELLCAST_SUCCEEDED", "player", "d4x", 1296017)   -- el último clic, encolado
RunTimers()
expect("machacando el botón, uno solo", #Lines(), 1)
expect("y el que es", Line(1), "211784,25,20,277485:1")
expect("deja rastro para mirar", #ComprehensionForeverDB.registro.rastro > 0, true)

print("-- vuelve a entrar con lo guardado")
ui = Login(main, { skill = 20, bags = Copy(BAGS) })
expect("los fallos siguen apuntados", Line(3), "211784,25,20,F")

print("-- la ventana del registro")
ComprehensionForeverDB.registro.lineas[#Lines() + 1] = "1000000000,213543,20,50,277485:3"  -- de otro día
ui.Slash("log")
local log = ComprehensionForeverRegistro
local function Row(i)
    local r = log.rows[i]
    if not r.shown then return "-" end
    return (r.name.text or "") .. " | " .. tostring(r.count.text) .. " | " .. tostring(r.extra.text)
end
expect("abierta", log:IsShown(), true)
expect("resumen", log.summary[2].text, "5 deciphered · 1 backfired (17%) · 1 rare (20%)")
expect("primero los pergaminos", Row(1), "|cffffd100Scrolls|r |  | ")
expect("el de 50", Row(2), "|cffffffffScroll: UPDOG|r |cff999999(50)|r | 1 | 20%")
expect("lo que dio, por veces", Row(5), "|cffffd100What they gave|r |  | ")
expect("el verde: 3 veces, 5 en total", Row(6), "|cff1eff00Scroll of Frost Imbue|r | 5 | 60%")
log.periods.today.scripts.OnClick(log.periods.today)
expect("hoy, sin lo de otro día", log.summary[2].text, "4 deciphered · 1 backfired (20%) · 1 rare (25%)")
log.tabs[15].scripts.OnClick(log.tabs[15])
expect("pestaña del 15", log.summary[1].text, "Scrolls that need Comprehension 15 · today")
expect("solo WUBBA", log.summary[2].text, "2 deciphered · 1 backfired (33%) · 1 rare (50%)")
log.tabs.rare.scripts.OnClick(log.tabs.rare)
expect("azules", log.summary[2].text, "1 rare in 4 scrolls deciphered: 1 in 4")
expect("por objeto", Row(2), "|cff0070ddScroll of the Saber|r | 1 | 25%")
expect("uno a uno, con la hora", Row(4), "|cff0070ddScroll of the Saber|r |  | " .. os.date("%d/%m %H:%M", 1797686772))
log.rows[4].scripts.OnEnter(log.rows[4])
expect("de qué pergamino salió", Has(GameTooltip.lines, "From |cffffffffScroll: WUBBA WUBBA|r"), true)

print("-- dónde se abre la ventana")
-- pantalla ancha (3440x1440), las opciones en el centro y el botón a su derecha
UIParent.width, UIParent.height = 1835, 768
local OPTIONS, BUTTON = { 752, 1082, 273, 495 }, { 1106, 1150, 418, 462 }
-- sitio de la ventana, y si tapa las opciones o el botón con su nombre debajo
local function Spot()
    local p = log.points[1]
    if #log.points ~= 1 or p[1] ~= "BOTTOMLEFT" then return "otro sitio" end
    local function Hits(r)
        return p[4] < r[2] and p[4] + 420 > r[1] and p[5] < r[4] and p[5] + 498 > r[3]
    end
    local on = p[4] >= 0 and p[4] + 420 <= UIParent.width and p[5] >= 0 and p[5] + 498 <= UIParent.height
    return (on and "dentro" or "fuera")
        .. ((ui.options:IsShown() and Hits(OPTIONS)) and ", tapa las opciones" or "")
        .. ((ui.button.rect and Hits({ 1036, 1220, 378, 462 })) and ", tapa el botón" or "")
end
local function Reopen() log:Hide(); ui.Slash("log") end
Reopen()
expect("sin nada que tapar, en el centro", log.points[1][4], 708)
ui.button.rect = BUTTON
Reopen()
expect("con el botón a la vista", Spot(), "dentro")
ui.options.rect = OPTIONS
ui.Slash("options")
expect("al abrir las opciones se aparta", Spot(), "dentro")
Reopen()
expect("y abierta desde ellas también", Spot(), "dentro")
ui.options:Hide()
log.points = { { "TOPLEFT", UIParent, "TOPLEFT", 30, -40 } }    -- arrastrada por el jugador
log.scripts.OnDragStop(log)
Reopen()
expect("si la mueves, se queda donde la dejas", log.points[1][1] .. log.points[1][4], "TOPLEFT30")

print("-- la ventanita del botón y el diagnóstico")
ui.button.scripts.OnEnter(ui.button)
expect("lo de hoy", Has(GameTooltip.lines, "Today: 4 deciphered, 1 rare"), true)
ui.Slash("status")
expect("cuántas líneas", Said("log: 6 lines, 5 deciphered, 1 backfired, 1 rare"), true)

print("-- se guarda")
saved = Saved()
ui = Login(saved, { skill = 20, bags = Copy(BAGS) })
expect("sigue tras /reload", #Lines(), 6)

print("-- borrar, con dos clics")
ui.Slash("log")
log = ComprehensionForeverRegistro
log.clear.scripts.OnClick(log.clear)
expect("el primero pregunta", #Lines(), 6)
expect("pregunta", log.clear.label.text, "Sure? Click again")
log.clear.scripts.OnClick(log.clear)
expect("el segundo borra", #Lines(), 0)
expect("vacío", log.summary[2].text, "0 deciphered · 0 backfired (0%) · 0 rare (0%)")

print("-- en español")
ui = Login(nil, { locale = "esES", skill = 20, skillName = "Comprensión", bags = Copy(BAGS) })
ui.Cast("e1", "0:2", { messages = { "Recibes objeto: " .. ItemLink(277485) .. "." } })
ui.Cast("e2", "0:1", { messages = { "Recibes botín: " .. ItemLink(277483) .. "x2." } })
RunTimers()
expect("chat en español", Line(1), "211784,25,20,277485:1")
expect("con cantidad", Line(2), "211780,25,20,277483:2")
state.bags = Copy(BAGS)
ui.Fire("BAG_UPDATE_DELAYED")
ui.Fire("UNIT_SPELLCAST_SENT", "player", "", "e3", 1296017)
state.sheep = true
ui.Fire("UNIT_AURA", "player")
RunTimers()
state.sheep = false
RunTimers()
ui.Slash("log")
log = ComprehensionForeverRegistro
expect("resumen traducido, con coma", log.summary[2].text, "2 descifrados · 1 salió mal (33%) · 0 azules (0%)")
local names = {}
for _, f in ipairs(frames) do
    for _, fs in ipairs(f.strings) do names[fs.text or ""] = true end
end
expect("nombre corto en el botón y la ventana", names["Registro"], true)
expect("y el largo ya no está", names["Registro de pergaminos"], nil)
log.tabs[15].scripts.OnClick(log.tabs[15])
expect("pestaña traducida", log.summary[1].text:match("^[^·]+"), "Pergaminos que piden Comprensión 15 ")

print("-- una sola cosa, en singular")
ui = Login({ registro = { version = 2, desde = 1, calidad = {}, lineas = { "1797686000,211784,25,20,277490:1" } } },
    { locale = "esES", skill = 20, skillName = "Comprensión", bags = { ["0:2"] = WUBBA, ["0:9"] = UPDOG } })
ui.Slash("log")
expect("resumen", ComprehensionForeverRegistro.summary[2].text, "1 descifrado · 0 salieron mal (0%) · 1 azul (100%)")
ComprehensionForeverRegistro.tabs.rare.scripts.OnClick(ComprehensionForeverRegistro.tabs.rare)
expect("azules", ComprehensionForeverRegistro.summary[2].text, "1 azul en 1 pergaminos descifrados: 1 de cada 1")
ui.button.scripts.OnEnter(ui.button)
expect("ventanita", Has(GameTooltip.lines, "Hoy: 1 descifrado, 1 azul"), true)
ui.Slash("options")
expect("opciones", ui.options.strings[#ui.options.strings].text, "1 para descifrar ya  ·  1 espera a 50")

print("-- cabe entera: cuatro pergaminos y las diez cosas que dan")
local full = {}
for i, item in ipairs({ 213550, 217495, 277483, 277484, 277485, 277486, 277487, 277488, 277489, 277490 }) do
    full[i] = ("1797686000,%d,25,20,%d:1"):format(({ 211784, 211853, 211854, 211855 })[i % 4 + 1], item)
end
ui = Login({ registro = { version = 2, desde = 1, calidad = {}, lineas = full } }, { skill = 20, bags = Copy(BAGS) })
ui.Slash("log")
local shownRows = 0
for _, r in ipairs(ComprehensionForeverRegistro.rows) do if r.shown then shownRows = shownRows + 1 end end
expect("dos cabeceras y catorce filas", shownRows, 16)

print("-- la alarma de los azules")
local function Horns()
    local n = 0
    for _, s in ipairs(state.sounds) do if s == "5495 Master" or s == "file 566652 Master" then n = n + 1 end end
    return n
end
ui = Login(nil, { locale = "esES", skill = 20, skillName = "Comprensión", bags = Copy(BAGS) })
ui.Cast("a1", "0:1", { messages = { "Recibes objeto: " .. ItemLink(277485) .. "." } })
RunTimers()
expect("con un verde, ni cartel ni ruido", tostring(ComprehensionForeverAviso) .. " " .. #state.sounds, "nil 0")
ui.Cast("a2", "0:2", { messages = { "Recibes objeto: " .. ItemLink(277490) .. "." } })
Advance(1)
local aviso = ComprehensionForeverAviso
expect("con un azul, el cartel", aviso and aviso:IsShown(), true)
expect("dice qué es", aviso.item.text, "|cff0070ddScroll of the Saber|r")
expect("y de dónde ha salido", aviso.from.text, "Salió de Scroll: WUBBA WUBBA · pergamino 2 del registro")
expect("suena la sirena por el canal general", Horns(), 1)
expect("con el aviso de banda delante", state.sounds[1], "8959 Master")
aviso.scripts.OnUpdate(aviso, 0.1)
Advance(9)
expect("se repite", Horns(), 3)
expect("el cartel sigue ahí", aviso:IsShown(), true)
aviso.sign.scripts.OnClick(aviso.sign)
expect("un clic lo cierra", aviso:IsShown(), false)
expect("y corta la sirena", state.stopped, 1)
Advance(30)
expect("no vuelve a sonar", Horns(), 3)
ui.Slash("alarm")
expect("/comp alarm la prueba", aviso:IsShown() and aviso.from.text, "Esto es solo una prueba.")
Advance(60)
expect("suena cinco veces como mucho", Horns(), 8)
expect("sin apuntar nada", #Lines(), 2)
aviso.sign.scripts.OnClick(aviso.sign)
state.noKit = 5495
ui.Slash("alarm")
expect("si falta ese sonido, por su archivo", state.sounds[#state.sounds], "file 566652 Master")
state.mute = true
Advance(20)
expect("con el sonido apagado queda el cartel", aviso:IsShown(), true)

ui = Login({ alarma = false }, { skill = 20, bags = Copy(BAGS) })
ui.Cast("a3", "0:2", { messages = { "You receive item: " .. ItemLink(277490) .. "." } })
RunTimers()
expect("apagada: solo el chat", tostring(ComprehensionForeverAviso) .. " " .. #state.sounds .. " " .. tostring(Said("rare! ")), "nil 0 true")
ui.Slash("options")
local alarmCheck = ui.options.checks[4]
alarmCheck.scripts.OnClick(alarmCheck)
expect("la casilla la enciende", ComprehensionForeverDB.alarma, true)

print("-- recién instalado con /reload: sin Registro.lua todavía")
ui = Login(nil, { skill = 20, bags = Copy(BAGS), noLog = true })
ui.Slash("log")
expect("avisa de reiniciar", Said("after restarting the game"), true)
ui.button.scripts.OnEnter(ui.button)
expect("la ventanita sigue", Has(GameTooltip.lines, "Left click: decipher the scroll shown."), true)
ui.Slash("status")
expect("el diagnóstico lo dice", Said("not loaded (restart the game)"), true)

print()
if failures > 0 then
    print(failures .. " FALLO(S)")
    os.exit(1)
end
print("todo bien")
