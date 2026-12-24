-- Comprehension Forever
-- Botón que apunta al siguiente pergamino sin traducir que tu Comprensión ya puede leer.
-- Como con Desencantar, el juego no deja lanzar un hechizo sobre un objeto sin un clic
-- del jugador, así que toca un clic por pergamino.

local ADDON, ns = ...

local PREFIX = "|cff69ccf0Comprehension Forever|r: "
local COMPREHEND_SPELL = 1296017    -- Entender pergamino (esES), Analizar pergamino (esMX)
local SCROLL_ICON = "Interface\\Icons\\INV_Scroll_03"
local SCROLLS = ns.scrolls          -- itemID -> Comprensión que hace falta para leerlo

local DEFAULTS = {
    mando    = false,   -- modo mando: oculto sigue apuntando, para pulsarlo con una macro
    locked   = false,
    alarma   = true,    -- sirena y cartel cuando sale un azul (Registro.lua)
    point    = "CENTER",
    relPoint = "CENTER",
    x        = 200,
    y        = -90,     -- debajo del de Disenchant Forever, que sale en 200, 0
    minimapaAngulo = 175,   -- los de Alters y Commerce Forever van en 225 y 200
    -- hidden: true/false si el jugador eligió ocultarlo o mostrarlo; sin elegir (nil)
    -- se ve solo si el personaje sabe Entender pergamino. No va aquí: el nil es un valor.
    -- minimapa: lo mismo, para el botón del minimapa.
}

local db
local button, optionsButton, icon, countText, nameText, skillText
local options
local spellName
local current           -- el pergamino al que apunta el botón
local pending           -- refresco pendiente hasta salir de combate
local positionPending   -- recolocar pendiente hasta salir de combate
local skillRank, skillMax   -- Comprensión del personaje; nil si no se encuentra
local skillFolded           -- estaba bajo una cabecera plegada, para /comp status

-- se llaman entre ellas
local Refresh, RefreshOptions, PrintState, ToggleLog

-- La clave es el inglés. Idioma sin traducir -> se ve la clave.
local L = setmetatable({}, { __index = function(_, key) return key end })

for key, value in pairs(ns.L[(GetLocale and GetLocale()) or "enUS"] or {}) do
    L[key] = value
end

-- frase con una cantidad delante; con 1, la que lleve "#1" en Locales.lua si la hay
local function Count(key, count, ...)
    return string.format(count == 1 and rawget(L, key .. "#1") or L[key], count, ...)
end

local S = ns.style

-- traducir antes de formatear, que el orden cambia según el idioma
local function Say(text, ...)
    local message = L[text]
    if select("#", ...) > 0 then
        message = string.format(message, ...)
    end
    DEFAULT_CHAT_FRAME:AddMessage(PREFIX .. message)
end

-- en este cliente unas están en C_Item/C_Container y otras sueltas
local NumSlots       = (C_Container and C_Container.GetContainerNumSlots) or _G.GetContainerNumSlots
local ContainerInfo  = (C_Container and C_Container.GetContainerItemInfo) or _G.GetContainerItemInfo
local GetInfoInstant = (C_Item and C_Item.GetItemInfoInstant) or _G.GetItemInfoInstant

local function SpellName(spellID)
    if C_Spell and C_Spell.GetSpellInfo then
        local info = C_Spell.GetSpellInfo(spellID)
        if type(info) == "table" then return info.name end
        return info
    end
    if _G.GetSpellInfo then
        return (_G.GetSpellInfo(spellID))
    end
    return nil
end

local function SpellIcon()
    local texture
    if C_Spell and C_Spell.GetSpellTexture then
        texture = C_Spell.GetSpellTexture(COMPREHEND_SPELL)
    elseif _G.GetSpellTexture then
        texture = _G.GetSpellTexture(COMPREHEND_SPELL)
    end
    return texture or SCROLL_ICON
end

local function InCombat()
    return InCombatLockdown and InCombatLockdown()
end

-- nil si la función no existe, falla o da un valor secreto
local function Ask(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, value = pcall(fn, ...)
    if not ok or (issecretvalue and issecretvalue(value)) then return nil end
    return value
end

local function IsMage()
    if not UnitClass then return nil end
    local _, class = UnitClass("player")
    return class == "MAGE"
end

-- el hechizo aprendido; si nada responde, la clase: Comprensión es solo de magos
local function KnowsComprehend()
    local spellbook = C_SpellBook and C_SpellBook.IsSpellKnown
    local checks = {
        function() return Ask(_G.IsPlayerSpell, COMPREHEND_SPELL) end,
        function() return Ask(spellbook, COMPREHEND_SPELL) end,
        function() return Ask(_G.IsSpellKnown, COMPREHEND_SPELL) end,
    }
    local answered = false
    for _, check in ipairs(checks) do
        local known = check()
        if known == true then return true end
        if known ~= nil then answered = true end
    end
    if answered then return false end
    return IsMage() ~= false
end

-- enlace, icono, id y cantidad; dos firmas posibles según la versión
local function SlotContents(bag, slot)
    if not ContainerInfo then return nil end

    local info = ContainerInfo(bag, slot)
    if type(info) == "table" then
        return info.hyperlink, info.iconFileID, info.itemID, info.stackCount
    end

    -- firma antigua
    local texture, count, _, _, _, _, link, _, _, itemID = ContainerInfo(bag, slot)
    return link, texture, itemID, count
end

local function ItemIDOf(link)
    if not link then return nil end

    if GetInfoInstant then
        local itemID = GetInfoInstant(link)
        if itemID then return itemID end
    end

    -- del enlace, por si acaso
    return tonumber(string.match(tostring(link), "item:(%d+)"))
end

-- ------------------------------------------------------------- Comprensión
-- La lista de habilidades: en este cliente está en C_SkillInfo y da una tabla; en
-- los clásicos, GetSkillLineInfo suelta. Se busca por el id de la habilidad si el
-- cliente lo da, y si no por el nombre que tiene en cada idioma (Scrolls.lua).
-- Una habilidad bajo una cabecera plegada no sale en la lista: se despliegan las
-- plegadas, se lee y se dejan como estaban.
-- No se escucha SKILL_LINES_CHANGED: desplegar lo dispara y se leería en bucle.

local SKILL_NAMES = {}
for _, name in pairs(ns.skillNames) do SKILL_NAMES[name] = true end

local function SkillName()
    return ns.skillNames[(GetLocale and GetLocale()) or "enUS"] or ns.skillNames.enUS or "Comprehension"
end

-- "C_SkillInfo", "legacy" o nil si el cliente no tiene ninguna
local function SkillAPI()
    if C_SkillInfo and type(C_SkillInfo.GetSkillLineInfo) == "function"
        and type(C_SkillInfo.GetNumSkillLines) == "function" then
        return "C_SkillInfo"
    end
    if type(GetNumSkillLines) == "function" and type(GetSkillLineInfo) == "function" then
        return "legacy"
    end
    return nil
end

local function NumSkillLines()
    if SkillAPI() == "C_SkillInfo" then return C_SkillInfo.GetNumSkillLines() or 0 end
    return GetNumSkillLines() or 0
end

-- nombre, cabecera, desplegada, rango, máximo y el id de la habilidad si lo da
local function SkillLineAt(index)
    if SkillAPI() == "C_SkillInfo" then
        local info = C_SkillInfo.GetSkillLineInfo(index)
        if type(info) ~= "table" then return nil end
        return info.name, info.isHeader, not info.isCollapsed, info.rank, info.maxRank, info.skillLineID
    end
    local name, isHeader, isExpanded, rank, _, _, maxRank = GetSkillLineInfo(index)
    return name, isHeader, isExpanded, rank, maxRank, nil
end

-- desplegar y plegar cabeceras; nil si el cliente no deja
local function FoldFunctions()
    if SkillAPI() == "C_SkillInfo" then
        if type(C_SkillInfo.ExpandSkillHeader) == "function" and type(C_SkillInfo.CollapseSkillHeader) == "function" then
            return C_SkillInfo.ExpandSkillHeader, C_SkillInfo.CollapseSkillHeader
        end
        return nil
    end
    if type(ExpandSkillHeader) == "function" and type(CollapseSkillHeader) == "function" then
        return ExpandSkillHeader, CollapseSkillHeader
    end
    return nil
end

local function ScanSkill()
    for i = 1, NumSkillLines() do
        local name, isHeader, _, rank, maxRank, skillLine = SkillLineAt(i)
        if not isHeader and (skillLine == ns.SKILL_LINE or (name and SKILL_NAMES[name])) then
            return rank, maxRank
        end
    end
    return nil
end

-- rango, máximo y si estaba plegada; nil si el personaje no la tiene
local function ReadSkill()
    if not SkillAPI() then return nil end

    local ok, rank, maxRank = pcall(ScanSkill)
    if ok and rank then return rank, maxRank, false end
    local Expand, Collapse = FoldFunctions()
    if not Expand then return nil end

    -- de abajo arriba: al desplegar una cabecera, las de encima no cambian de número
    local folded, any = {}, false
    ok, rank, maxRank = pcall(function()
        for i = NumSkillLines(), 1, -1 do
            local name, isHeader, isExpanded = SkillLineAt(i)
            if isHeader and not isExpanded then
                folded[name or ""] = true
                any = true
                Expand(i)
            end
        end
        if any then return ScanSkill() end
        return nil
    end)

    -- se vuelven a plegar por el nombre: los números han cambiado
    if any then
        pcall(function()
            for i = NumSkillLines(), 1, -1 do
                local name, isHeader, isExpanded = SkillLineAt(i)
                if isHeader and isExpanded and folded[name or ""] then Collapse(i) end
            end
        end)
    end

    if ok and rank then return rank, maxRank, true end
    return nil
end

-- true si ha cambiado
local function UpdateSkill()
    local rank, maxRank, folded = ReadSkill()
    local changed = rank ~= skillRank or maxRank ~= skillMax
    skillRank, skillMax, skillFolded = rank, maxRank, folded
    return changed
end

-- tras subir un punto o aprender algo, con margen: la lista puede ir por detrás del mensaje
local skillTimer = 0
local function ScheduleSkill(delay)
    if not (C_Timer and C_Timer.After) then
        if UpdateSkill() then Refresh() end
        return
    end
    skillTimer = skillTimer + 1
    local mine = skillTimer
    C_Timer.After(delay, function()
        if mine ~= skillTimer or not db then return end
        if UpdateSkill() then Refresh() end
    end)
end

local function SkillLine()
    if not skillRank then return "" end
    return string.format("%s %d/%d", SkillName(), skillRank, skillMax or 0)
end

local function RequiresText(need)
    -- la misma frase que la ventanita del juego, si el cliente la tiene
    if type(ITEM_MIN_SKILL) == "string" then
        local ok, text = pcall(string.format, ITEM_MIN_SKILL, SkillName(), need)
        if ok then return text end
    end
    return string.format(L["Requires %s (%d)"], SkillName(), need)
end

-- ---------------------------------------------------------------- pergaminos

-- Con la habilidad conocida, primero el más difícil que ya puedes leer: es el que
-- más puntos da. Sin ella no se sabe cuáles puedes leer: del más fácil al más difícil.
local function Before(need, other)
    if skillRank then return need > other end
    return need < other
end

-- el siguiente, cuántos se pueden leer, cuántos esperan más habilidad y desde cuánto
local function FindNext()
    if not NumSlots then return nil, 0, 0, nil end

    local first, readable, waiting, nextNeed = nil, 0, 0, nil
    for bag = 0, 4 do
        for slot = 1, (NumSlots(bag) or 0) do
            local link, texture, itemID = SlotContents(bag, slot)
            itemID = itemID or ItemIDOf(link)
            local need = link and itemID and SCROLLS[itemID]
            if need then
                if skillRank and need > skillRank then
                    waiting = waiting + 1
                    if not nextNeed or need < nextNeed then nextNeed = need end
                else
                    readable = readable + 1
                    if not first or Before(need, first.need) then
                        first = { bag = bag, slot = slot, link = link, texture = texture, need = need }
                    end
                end
            end
        end
    end
    return first, readable, waiting, nextNeed
end

-- ------------------------------------------------------------------ botón

-- lo que lleva el botón, y la macro en modo mando: el hechizo y luego el pergamino
local function Order(target)
    return string.format("/cast %s\n/use %d %d", spellName, target.bag, target.slot)
end

-- deja el botón sin orden; en combate no se puede, se hace al salir
local function Disarm()
    current = nil
    local macro = button:GetAttribute("macrotext")
    if not macro or macro == "" then return end
    if InCombat() then
        pending = true
        return
    end
    pending = nil
    button:SetAttribute("macrotext", "")
end

-- ------------------------------------------------------- la macro del mando
-- Para jugar con mando o con una tecla: el addon reescribe una macro normal con
-- la orden del botón cada vez que cambian las bolsas. Funciona oculto o visible.
-- (Un /click al botón no sirve: este cliente no deja que llegue.)

local MACRO_NAME = "Comp. Forever"  -- 16 letras como mucho; igual en todos los idiomas
local MACRO_ICON = "INV_MISC_QUESTIONMARK"  -- la interrogación: el icono lo pone #showtooltip

local macroPending      -- macro por poner al día: en combate o con la ventana de macros abierta

local function MacroIndex()
    return GetMacroIndexByName and GetMacroIndexByName(MACRO_NAME) or 0
end

-- icono y ventanita del hechizo; la orden, solo en modo mando y con algo que leer
local function MacroBody(target)
    local head = spellName and ("#showtooltip " .. spellName) or "#showtooltip"
    if not db.mando or not target or not spellName then return head end
    return head .. "\n" .. Order(target)
end

-- pone al día la macro si existe; crearla es cosa del jugador.
-- Sin modo mando se vacía: es general y otro personaje pudo dejarla
-- apuntando a un hueco de sus bolsas.
local function SyncMacro(target)
    local index = MacroIndex()
    if index == 0 then
        macroPending = nil
        return
    end
    local body = MacroBody(target)
    local _, _, now = GetMacroInfo(index)
    if now == body then
        macroPending = nil
        return
    end
    -- con la ventana de macros abierta se pisaría lo que el jugador escribe
    if InCombat() or (MacroFrame and MacroFrame:IsShown()) then
        macroPending = true
        return
    end
    macroPending = nil
    -- nombre e icono sin tocar, como hace la ventana de macros
    pcall(EditMacro, index, nil, nil, body)
end

function Refresh()
    if not button then return end
    if RefreshOptions then RefreshOptions() end

    local shown = button:IsShown()

    -- oculto y sin modo mando no hace falta mirar las bolsas: al mostrarlo se refresca
    local target, readable, waiting, nextNeed
    if shown or db.mando then target, readable, waiting, nextNeed = FindNext() end

    SyncMacro(target)

    -- oculto, sin orden: si algo lo pulsara, usaría lo que haya ahora en ese hueco
    if not shown then
        Disarm()
        return
    end

    -- en combate no se puede tocar; se hace al salir
    if InCombat() then
        pending = true
        return
    end
    pending = nil

    skillText:SetText(SkillLine())

    if not target or not spellName then
        current = nil
        button:SetAttribute("macrotext", "")
        icon:SetTexture(SpellIcon())
        icon:SetDesaturated(true)
        countText:SetText("")
        if not spellName then
            nameText:SetText("|cffff5555" .. L["no spell"] .. "|r")
        elseif waiting > 0 then
            nameText:SetText(Count("%d need %s %d", waiting, SkillName(), nextNeed))
        else
            nameText:SetText(L["no scrolls to decipher"])
        end
    else
        current = target
        button:SetAttribute("macrotext", Order(target))

        icon:SetTexture(target.texture or SCROLL_ICON)
        icon:SetDesaturated(false)
        countText:SetText(readable > 1 and readable or "")
        nameText:SetText(target.link)
    end

    -- con el ratón encima, que la ventanita siga al pergamino nuevo.
    -- Oculta puede seguir teniendo dueño: sin IsShown volvería a salir sola.
    if GameTooltip:IsShown() and GameTooltip:IsOwned(button) then
        button:GetScript("OnEnter")(button)
    end
end

-- ----------------------------------------------------- mostrar y colocar
-- El botón es seguro: en combate el juego no deja mostrarlo, ocultarlo ni
-- moverlo. Se guarda lo que se quiere y se aplica al salir del combate.

-- lo que eligió el jugador; si no eligió, solo si el personaje sabe Entender pergamino
local function WantShown()
    if db.hidden ~= nil then return not db.hidden end
    return KnowsComprehend()
end

-- false si se queda pendiente del combate
local function ApplyVisibility()
    if not button then return true end
    local want = WantShown()
    if (button:IsShown() and true or false) == want then return true end
    if InCombat() then return false end
    if want then button:Show() else button:Hide() end
    Refresh()
    return true
end

-- elección del jugador, guardada por personaje
local function SetShownByChoice(show)
    db.hidden = not show
    if ApplyVisibility() then return true end
    Say(show and "the button will show when combat ends." or "the button will hide when combat ends.")
    return false
end

local function ApplyPosition()
    if InCombat() then
        positionPending = true
        return
    end
    positionPending = nil
    button:ClearAllPoints()
    button:SetPoint(db.point, UIParent, db.relPoint, db.x, db.y)
end

local function ResetPosition()
    db.point, db.relPoint = DEFAULTS.point, DEFAULTS.relPoint
    db.x, db.y = DEFAULTS.x, DEFAULTS.y
    ApplyPosition()
end

-- una vez por personaje, y solo a magos que aún no lo saben: los demás no lo necesitan
local function NoticeHidden()
    if db.hidden ~= nil or db.avisoOculto or IsMage() ~= true or KnowsComprehend() then return end
    db.avisoOculto = true
    Say("this mage does not know %s yet (mage trainer, level 6), so the button stays hidden until then. |cffffd100/comp|r shows it.",
        spellName or "Comprehend Scroll")
end

-- --------------------------------------------------------- crear la macro

-- la crea si no está; nil si no se pudo (y lo dice)
local function EnsureMacro()
    local index = MacroIndex()
    if index > 0 then return index end
    if InCombat() then
        Say("macros cannot be made in combat.")
        return nil
    end

    -- generales, que valen para todos los personajes; si no caben, del personaje
    local limits = (Constants and Constants.MacroConsts) or {}
    local maxGeneral = limits.MAX_ACCOUNT_MACROS or MAX_ACCOUNT_MACROS or 120
    local maxOwn = limits.MAX_CHARACTER_MACROS or MAX_CHARACTER_MACROS or 18
    local general, own = 0, 0
    if GetNumMacros then general, own = GetNumMacros() end
    local perCharacter
    if (general or 0) >= maxGeneral then
        if (own or 0) >= maxOwn then
            Say("no free macro slots: delete one in /macro and try again.")
            return nil
        end
        perCharacter = true
    end

    local ok, err = pcall(CreateMacro, MACRO_NAME, MACRO_ICON, MacroBody(nil), perCharacter)
    if not ok then
        Say("the game did not let me make the macro: %s", tostring(err))
        return nil
    end
    index = MacroIndex()
    return index > 0 and index or nil
end

local function SetGamepad(on)
    db.mando = on and true or false
    local ready = not db.mando or EnsureMacro()
    Refresh()
    if not db.mando then
        Say("gamepad mode off: the macro \"%s\" does nothing until you turn it back on.", MACRO_NAME)
    elseif ready then
        Say("gamepad mode on: the macro \"%s\" follows the next scroll, with the button shown or hidden.", MACRO_NAME)
    end
end

-- la crea si hace falta y la deja en el cursor, para soltarla en la barra
local function MakeMacro()
    if not db.mando then
        Say("turn on gamepad mode first: |cffffd100/comp gamepad|r or the options window.")
        return
    end
    if InCombat() then
        Say("macros cannot be made in combat.")
        return
    end
    if not EnsureMacro() then return end
    Refresh()

    local index = MacroIndex()
    if index > 0 and PickupMacro then PickupMacro(index) end
    Say("macro \"%s\" ready and on your cursor: drop it on an action bar. It is also in /macro.", MACRO_NAME)
end

-- la ventana de macros se carga al abrirla; al cerrarla, lo que quedó pendiente
local macroFrameHooked
local function HookMacroFrame()
    if macroFrameHooked or not MacroFrame then return end
    macroFrameHooked = true
    MacroFrame:HookScript("OnHide", function()
        if macroPending and db then Refresh() end
    end)
end

-- ----------------------------------------------------- botón del minimapa
-- Como el de Alters Forever. No es seguro: en combate también se puede tocar.

local minimapButton
local ToggleOptions

-- lo que eligió el jugador; si no eligió, solo si el personaje sabe Entender pergamino
local function WantMinimap()
    if db.minimapa ~= nil then return db.minimapa end
    return KnowsComprehend()
end

local function PlaceMinimap()
    local angle = math.rad(db.minimapaAngulo)
    local x, y = math.cos(angle), math.sin(angle)
    if GetMinimapShape and GetMinimapShape() == "SQUARE" then
        local reach = math.max(math.abs(x), math.abs(y))
        x, y = x / reach, y / reach
    end
    local radius = Minimap:GetWidth() / 2 + 5
    minimapButton:ClearAllPoints()
    minimapButton:SetPoint("CENTER", Minimap, "CENTER", x * radius, y * radius)
end

local function UpdateMinimap()
    if not minimapButton then return end
    if WantMinimap() then
        PlaceMinimap()
        minimapButton:Show()
    else
        minimapButton:Hide()
    end
end

local function SetMinimap(show)
    db.minimapa = show and true or false
    UpdateMinimap()
end

local function FollowCursor()
    local mx, my = Minimap:GetCenter()
    local px, py = GetCursorPosition()
    local scale = Minimap:GetEffectiveScale()
    db.minimapaAngulo = math.deg(math.atan2(py / scale - my, px / scale - mx)) % 360
    PlaceMinimap()
end

-- muestra u oculta el botón de descifrar, y lo dice
local function ToggleButton()
    -- sobre lo elegido, no sobre lo que se ve: en combate puede ir por detrás
    local show = not WantShown()
    if SetShownByChoice(show) then
        Say(show and "button shown." or "button hidden. |cffffd100/comp|r brings it back.")
    end
    RefreshOptions()
end

local function BuildMinimap()
    if minimapButton or not Minimap then return end
    minimapButton = CreateFrame("Button", "ComprehensionForeverMinimapa", Minimap)
    minimapButton:SetSize(31, 31)
    minimapButton:SetFrameStrata("MEDIUM")
    minimapButton:SetFrameLevel(8)
    minimapButton:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    minimapButton:RegisterForDrag("LeftButton")
    minimapButton:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

    local background = minimapButton:CreateTexture(nil, "BACKGROUND")
    background:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
    background:SetSize(20, 20)
    background:SetPoint("TOPLEFT", 7, -5)

    local image = minimapButton:CreateTexture(nil, "ARTWORK")
    image:SetTexture(SpellIcon())
    image:SetSize(17, 17)
    image:SetPoint("TOPLEFT", 7, -6)
    image:SetTexCoord(0.05, 0.95, 0.05, 0.95)

    local border = minimapButton:CreateTexture(nil, "OVERLAY")
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    border:SetSize(53, 53)
    border:SetPoint("TOPLEFT")

    minimapButton:SetScript("OnClick", function(_, mouse)
        if mouse == "RightButton" then ToggleOptions() else ToggleButton() end
    end)
    minimapButton:SetScript("OnDragStart", function(self)
        self:SetScript("OnUpdate", FollowCursor)
        GameTooltip:Hide()
    end)
    minimapButton:SetScript("OnDragStop", function(self)
        self:SetScript("OnUpdate", nil)
    end)
    minimapButton:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:AddLine("Comprehension Forever")
        if skillRank then GameTooltip:AddLine(SkillLine(), 1, 0.82, 0) end
        GameTooltip:AddLine(L["Click: show or hide the button"], 1, 1, 1)
        GameTooltip:AddLine(L["Right click: options"], 1, 1, 1)
        GameTooltip:AddLine(L["Drag: move it around the minimap"], 0.8, 0.8, 0.8)
        GameTooltip:Show()
    end)
    minimapButton:SetScript("OnLeave", function() GameTooltip:Hide() end)

    UpdateMinimap()
end

-- ------------------------------------------------------ ventana de opciones
-- Marcos y texturas a pelo. Una plantilla de Blizzard que no exista tumba
-- el addon entero al cargar, así que mejor no depender de ninguna.

local function MakeCheck(parent, labelKey, getter, setter, tooltip)
    local check = CreateFrame("Button", nil, parent)
    check:SetSize(18, 18)

    local mark = check:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    mark:SetPoint("CENTER", 0, 0)

    local label = check:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    label:SetPoint("LEFT", check, "RIGHT", 6, 0)
    label:SetText(L[labelKey])
    label:SetTextColor(unpack(S.colors.text))

    check:SetScript("OnClick", function()
        setter(not getter())
        Refresh()
        RefreshOptions()
    end)
    -- antes de S.Check, que engancha su brillo detrás
    if tooltip then
        check:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            tooltip(GameTooltip)
            GameTooltip:Show()
        end)
        check:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end
    S.Check(check)

    check.Update = function()
        mark:SetText(getter() and S.TICK or "")
    end
    return check
end

local function MakeButton(parent, width, labelKey, onClick)
    local btn = CreateFrame("Button", nil, parent)
    btn:SetSize(width, 22)

    local label = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    label:SetPoint("CENTER")
    label:SetText(L[labelKey])

    label:SetTextColor(unpack(S.colors.text))
    btn:SetScript("OnClick", onClick)
    return S.Button(btn)
end

local function GamepadTooltip(tooltip)
    tooltip:AddLine(L["Gamepad mode (macro)"])
    tooltip:AddLine(string.format(
        L["Keeps the macro \"%s\" aimed at the next scroll, with the button shown or hidden."], MACRO_NAME),
        1, 1, 1, true)
    tooltip:AddLine(L["Put it on an action bar or bind it to a gamepad button."], 1, 1, 1, true)
    tooltip:AddLine(L["\"Create macro\" makes it and puts it on your cursor."], 1, 1, 1, true)
    tooltip:AddLine(L["The addon rewrites it whenever your bags change."], 0.6, 0.6, 0.6, true)
end

local function BuildOptions()
    options = CreateFrame("Frame", "ComprehensionForeverOpciones", UIParent)
    options:SetSize(330, 274)
    options:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    options:SetFrameStrata("DIALOG")
    options:SetClampedToScreen(true)
    options:SetMovable(true)
    options:EnableMouse(true)
    options:RegisterForDrag("LeftButton")
    options:SetScript("OnDragStart", options.StartMoving)
    options:SetScript("OnDragStop", options.StopMovingOrSizing)

    S.Window(options, "Comprehension Forever", -36)

    local close = MakeButton(options, 22, "x", function() options:Hide() end)
    close:SetPoint("TOPRIGHT", -8, -8)

    -- lo elegido, no lo que se ve: en combate puede ir por detrás
    local showCheck = MakeCheck(options, "Show the button", WantShown, SetShownByChoice)
    showCheck:SetPoint("TOPLEFT", 16, -44)

    local gamepadCheck = MakeCheck(options, "Gamepad mode (macro)",
        function() return db.mando end, SetGamepad, GamepadTooltip)
    gamepadCheck:SetPoint("TOPLEFT", 16, -70)

    -- solo sirve con el modo mando: sin él, apagado
    local macroButton = MakeButton(options, 110, "Create macro", MakeMacro)
    macroButton:SetPoint("TOPRIGHT", -16, -68)
    macroButton.SetActive = function(self, on)
        self:SetEnabled(on)
        self:SetAlpha(on and 1 or 0.35)
    end

    local lockCheck = MakeCheck(options, "Lock in place",
        function() return db.locked end,
        function(value) db.locked = value end)
    lockCheck:SetPoint("TOPLEFT", 16, -96)

    local logButton = MakeButton(options, 110, "Log", function() ToggleLog() end)
    logButton:SetPoint("TOPRIGHT", -16, -94)

    local alarmCheck = MakeCheck(options, "Alarm on a rare one",
        function() return db.alarma end,
        function(value) db.alarma = value end,
        function(tooltip)
            tooltip:AddLine(L["Alarm on a rare one"])
            tooltip:AddLine(L["A ship's horn, a big sign and blue screen edges when a scroll gives a rare (blue) item. It stays until you click it."],
                1, 1, 1, true)
        end)
    alarmCheck:SetPoint("TOPLEFT", 16, -122)

    local tryButton = MakeButton(options, 110, "Try it", function()
        if ns.TestAlarm then ns.TestAlarm() end
    end)
    tryButton:SetPoint("TOPRIGHT", -16, -120)

    local minimapCheck = MakeCheck(options, "Minimap button", WantMinimap, SetMinimap)
    minimapCheck:SetPoint("TOPLEFT", 16, -148)

    local resetButton = MakeButton(options, 120, "Reset position", ResetPosition)
    resetButton:SetPoint("TOPLEFT", 16, -178)

    local diagButton = MakeButton(options, 150, "Diagnosis to chat", function()
        PrintState()
    end)
    diagButton:SetPoint("TOPLEFT", 146, -178)

    -- estado
    local statusTitle = S.Header(options:CreateFontString(nil, "OVERLAY", "GameFontNormal"), 16)
    statusTitle:SetPoint("TOPLEFT", 16, -212)
    statusTitle:SetText(SkillName())

    local skill = options:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    skill:SetPoint("TOPLEFT", 16, -234)
    skill:SetTextColor(unpack(S.colors.text))

    local status = options:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    status:SetPoint("TOPLEFT", 16, -250)
    status:SetTextColor(unpack(S.colors.dim))

    options.checks = { showCheck, gamepadCheck, lockCheck, alarmCheck, minimapCheck }
    options.macro = macroButton
    options.skill = skill
    options.status = status
    options:Hide()
end

function RefreshOptions()
    if not options or not options:IsShown() then return end

    for _, check in ipairs(options.checks) do
        check.Update()
    end
    options.macro:SetActive(db.mando)

    if skillRank then
        options.skill:SetText(string.format(L["Skill: %d / %d"], skillRank, skillMax or 0))
    else
        options.skill:SetText("|cffff5555" .. L["Skill not found on this character."] .. "|r")
    end

    local _, readable, waiting, nextNeed = FindNext()
    local text = string.format(L["%d to decipher now"], readable)
    if waiting > 0 then
        text = text .. "  ·  " .. Count("%d waiting for %d", waiting, nextNeed)
    end
    options.status:SetText(text)
end

function ToggleOptions()
    if not options then return end
    if options:IsShown() then
        options:Hide()
    else
        -- al abrirla, la habilidad al día por si la lista ha cambiado
        UpdateSkill()
        options:Show()
        RefreshOptions()
        -- si el registro ya estaba abierto, que se aparte
        if ns.PlaceLog then ns.PlaceLog() end
    end
end

local function Build()
    button = CreateFrame("Button", "ComprehensionForeverBoton", UIParent, "SecureActionButtonTemplate")
    button:SetSize(44, 44)
    button:SetAttribute("type", "macro")
    -- solo el izquierdo: el derecho es para moverlo.
    -- Las dos direcciones sí hacen falta o este cliente no responde.
    button:RegisterForClicks("LeftButtonUp", "LeftButtonDown")
    button:SetClampedToScreen(true)
    button:SetMovable(true)

    button:RegisterForDrag("RightButton")
    button:SetScript("OnDragStart", function(self)
        -- en combate el juego no deja mover un botón seguro
        if db.locked or InCombat() then return end
        self.moving = true
        self:StartMoving()
    end)
    button:SetScript("OnDragStop", function(self)
        if not self.moving then return end
        self.moving = nil
        self:StopMovingOrSizing()
        local point, _, relPoint, x, y = self:GetPoint()
        db.point, db.relPoint, db.x, db.y = point, relPoint, x, y
    end)

    icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetAllPoints()
    icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)

    countText = button:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
    countText:SetPoint("BOTTOMRIGHT", -2, 2)

    nameText = button:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    nameText:SetPoint("TOP", button, "BOTTOM", 0, -4)
    nameText:SetWidth(180)
    nameText:SetWordWrap(false)

    skillText = button:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    skillText:SetPoint("TOP", nameText, "BOTTOM", 0, -2)
    -- va sobre el juego, sin fondo: claro y con sombra, que el gris se pierde contra el cielo
    skillText:SetTextColor(unpack(S.colors.text))
    skillText:SetShadowColor(0, 0, 0, 1)
    skillText:SetShadowOffset(1, -1)

    button:SetScript("OnEnter", function(self)
        local gold, text, dim = S.colors.gold, S.colors.text, S.colors.dim
        local _, readable, waiting, nextNeed = FindNext()

        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine("Comprehension Forever")
        if current then
            GameTooltip:AddLine(current.link)
            GameTooltip:AddLine(RequiresText(current.need), text[1], text[2], text[3])
        end
        GameTooltip:AddLine(" ")
        if skillRank then
            GameTooltip:AddDoubleLine(SkillName(), string.format("%d/%d", skillRank, skillMax or 0),
                gold[1], gold[2], gold[3], text[1], text[2], text[3])
        else
            GameTooltip:AddLine(string.format(L["%s not found: every scroll counts, easiest first."], SkillName()),
                1, 0.6, 0.2, true)
        end
        GameTooltip:AddDoubleLine(L["To decipher now"], readable,
            text[1], text[2], text[3], text[1], text[2], text[3])
        if waiting > 0 then
            GameTooltip:AddDoubleLine(L["Need more skill"], waiting,
                text[1], text[2], text[3], text[1], text[2], text[3])
            GameTooltip:AddLine(string.format(L["The next ones open at %s %d."], SkillName(), nextNeed),
                dim[1], dim[2], dim[3])
        end
        if ns.LogToday then
            local opened, rare = ns.LogToday()
            GameTooltip:AddLine(string.format(L["Today: %s, %s"], Count("%d deciphered", opened), Count("%d rare", rare)),
                text[1], text[2], text[3])
        end
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine(L["Left click: decipher the scroll shown."], 1, 1, 1)
        if skillRank then
            GameTooltip:AddLine(L["The hardest one you can read goes first: it gives the most skill."], 1, 1, 1, true)
        end
        GameTooltip:AddLine(L["Right click and drag: move the button."], 1, 1, 1)
        GameTooltip:AddLine(L["If it backfires you spend a few seconds as a sheep, and the scroll is kept."],
            dim[1], dim[2], dim[3], true)
        GameTooltip:AddLine(L["/comp options opens the options window."], dim[1], dim[2], dim[3])
        GameTooltip:AddLine(L["/comp log: what each scroll gave you."], dim[1], dim[2], dim[3])
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function() GameTooltip:Hide() end)
    S.IconFrame(button)

    -- engranaje, arriba a la izquierda
    optionsButton = CreateFrame("Button", nil, button)
    optionsButton:SetSize(18, 18)
    optionsButton:SetPoint("TOPLEFT", button, "TOPLEFT", -6, 6)
    optionsButton:SetFrameLevel(button:GetFrameLevel() + 2)

    -- si la textura faltara queda el cuadro, que se sigue pulsando
    local gear = optionsButton:CreateTexture(nil, "ARTWORK")
    gear:SetPoint("TOPLEFT", 2, -2)
    gear:SetPoint("BOTTOMRIGHT", -2, 2)
    gear:SetTexture("Interface\\Buttons\\UI-OptionsButton")
    gear:SetVertexColor(1, 0.85, 0.4)

    optionsButton:SetScript("OnClick", function() ToggleOptions() end)
    optionsButton:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(L["Options"])
        GameTooltip:Show()
    end)
    optionsButton:SetScript("OnLeave", function() GameTooltip:Hide() end)
    S.Corner(optionsButton)
end

-- ------------------------------------------------- para Registro.lua
-- Registro.lua es nuevo: con un /reload sin reiniciar el juego aún no está cargado,
-- así que aquí todo lo suyo se usa con "si existe".

ns.T = L
ns.Count = Count
ns.Say = Say
ns.SkillName = SkillName
ns.SkillRank = function() return skillRank end
ns.Target = function() return current end
ns.COMPREHEND_SPELL = COMPREHEND_SPELL
ns.NumSlots = NumSlots
ns.SlotContents = SlotContents
ns.ItemIDOf = ItemIDOf

function ToggleLog()
    if ns.ToggleLog then
        ns.ToggleLog()
    else
        Say("the log arrives after restarting the game: a /reload is not enough this time.")
    end
end

-- --------------------------------------------------------------- comandos

function PrintState()
    local yes, no = L["yes"], L["no"]
    local noLoud = "|cffff5555" .. L["no"] .. "|r"

    UpdateSkill()
    Say("status:")
    Say("  spell: %s", spellName or ("|cffff5555" .. L["not found"] .. "|r"))
    if skillRank then
        Say("  skill: %s %d/%d%s", SkillName(), skillRank, skillMax or 0, skillFolded and " (folded header)" or "")
    else
        Say("  skill: |cffff5555not found|r (looked for \"%s\")", SkillName())
    end
    local target, readable, waiting, nextNeed = FindNext()
    Say("  to decipher now: %d | waiting for more skill: %d%s", readable, waiting,
        nextNeed and (" (next at " .. nextNeed .. ")") or "")
    Say("  next: %s", target and (target.link .. " (" .. target.need .. ")") or L["none"])
    Say("  functions: bags=%s item=%s skills=%s",
        (NumSlots and ContainerInfo) and yes or noLoud,
        GetInfoInstant and yes or noLoud,
        SkillAPI() or noLoud)
    Say("  log: %s", ns.LogStatus and ns.LogStatus() or "|cffff5555not loaded (restart the game)|r")

    -- lo útil cuando el clic no hace nada
    if not button then
        Say("  |cffff5555the button does not exist|r")
        return
    end

    local macro = button:GetAttribute("macrotext")
    if macro and macro ~= "" then
        Say("  button order:")
        for line in string.gmatch(macro, "[^\n]+") do
            Say("    |cffffd100" .. line .. "|r")
        end
    else
        Say("  button order: |cffff5555empty|r")
    end

    Say("  visibility: %s | knows %s: %s",
        db.hidden == nil and "auto" or (db.hidden and "hidden by choice" or "shown by choice"),
        spellName or "Comprehend Scroll", KnowsComprehend() and yes or no)
    local index = MacroIndex()
    Say("  gamepad mode: %s | macro \"%s\": %s%s", db.mando and yes or no, MACRO_NAME,
        index > 0 and ("#" .. index) or L["none"], macroPending and " (pending)" or "")
    if index > 0 then
        local _, _, body = GetMacroInfo(index)
        for line in string.gmatch(body or "", "[^\n]+") do
            Say("    |cffffd100" .. line .. "|r")
        end
    end
    Say("  type=%s shown=%s enabled=%s",
        tostring(button:GetAttribute("type")),
        button:IsShown() and yes or no,
        (button.IsEnabled and button:IsEnabled()) and yes or no)
end

local function HandleSlash(msg)
    local cmd = strlower(strtrim(msg or ""))

    -- órdenes solo en inglés; se traduce la explicación, no la palabra
    if cmd == "" then
        ToggleButton()

    elseif cmd == "options" or cmd == "config" then
        ToggleOptions()

    elseif cmd == "status" then
        PrintState()

    elseif cmd == "lock" then
        db.locked = not db.locked
        Say(db.locked and "button locked." or "button loose: move it with the right button.")

    elseif cmd == "reset" then
        ResetPosition()
        Say("button put back.")

    elseif cmd == "gamepad" then
        SetGamepad(not db.mando)

    elseif cmd == "minimap" then
        SetMinimap(not WantMinimap())
        Say(db.minimapa and "minimap button shown." or "minimap button hidden. |cffffd100/comp minimap|r brings it back.")
        RefreshOptions()

    elseif cmd == "macro" then
        MakeMacro()

    elseif cmd == "log" then
        ToggleLog()

    elseif cmd == "alarm" then
        if ns.TestAlarm then ns.TestAlarm() end

    else
        Say("commands:")
        Say("  |cffffd100/comp options|r - open the options window")
        Say("  |cffffd100/comp|r - show or hide the button")
        Say("  |cffffd100/comp lock|r / |cffffd100reset|r - fix and reposition the button")
        Say("  |cffffd100/comp minimap|r - show or hide the minimap button")
        Say("  |cffffd100/comp gamepad|r - gamepad mode: a macro that follows the next scroll")
        Say("  |cffffd100/comp macro|r - make that macro and put it on your cursor")
        Say("  |cffffd100/comp log|r - what each scroll gave you, by tier")
        Say("  |cffffd100/comp alarm|r - try the alarm for rare ones")
        Say("  |cffffd100/comp status|r - diagnosis")
    end
end

-- ---------------------------------------------------------------- arranque

local loader = CreateFrame("Frame")
loader:RegisterEvent("ADDON_LOADED")
loader:RegisterEvent("PLAYER_LOGIN")
loader:RegisterEvent("BAG_UPDATE_DELAYED")
loader:RegisterEvent("PLAYER_REGEN_ENABLED")
loader:RegisterEvent("SPELLS_CHANGED")
loader:RegisterEvent("CHAT_MSG_SKILL")
loader:SetScript("OnEvent", function(self, event, name)
    if event == "ADDON_LOADED" then
        if name == "Blizzard_MacroUI" then HookMacroFrame() end
        if name ~= ADDON then return end
        ComprehensionForeverDB = ComprehensionForeverDB or {}
        db = ComprehensionForeverDB
        for key, value in pairs(DEFAULTS) do
            if db[key] == nil then db[key] = value end
        end

    elseif event == "PLAYER_LOGIN" then
        spellName = SpellName(COMPREHEND_SPELL)
        UpdateSkill()
        Build()
        BuildOptions()
        BuildMinimap()
        ApplyPosition()
        ApplyVisibility()
        Refresh()
        HookMacroFrame()      -- por si otro addon ya cargó la ventana de macros

        -- con margen: nada más entrar puede que el libro de hechizos y las habilidades aún no estén
        if C_Timer and C_Timer.After then
            C_Timer.After(5, function()
                UpdateSkill()
                ApplyVisibility()
                UpdateMinimap()
                Refresh()
                NoticeHidden()
            end)
        else
            NoticeHidden()
        end

        SLASH_COMPREHENSIONFOREVER1 = "/comp"
        SLASH_COMPREHENSIONFOREVER2 = "/comprehension"
        SlashCmdList.COMPREHENSIONFOREVER = HandleSlash

        if not spellName then
            Say("|cffff5555I cannot find the Comprehend Scroll spell|r. Type |cffffd100/comp status|r and send me what it says.")
        end

    elseif event == "BAG_UPDATE_DELAYED" then
        if db then Refresh() end

    elseif event == "PLAYER_REGEN_ENABLED" then
        -- al salir de combate, lo que quedó pendiente
        if not db or not button then return end
        if positionPending then ApplyPosition() end
        ApplyVisibility()
        if pending or macroPending then Refresh() end

    elseif event == "SPELLS_CHANGED" then
        if not db or not button then return end
        -- aprender Entender pergamino: si el jugador no eligió, el botón aparece solo
        if db.hidden == nil then ApplyVisibility() end
        if db.minimapa == nil then UpdateMinimap() end
        ScheduleSkill(1)

    elseif event == "CHAT_MSG_SKILL" then
        -- "Tu habilidad en Comprensión ha aumentado a X": puede que un pergamino nuevo ya se pueda leer
        if db and button then ScheduleSkill(0.5) end
    end
end)
