-- Pergaminos sin traducir: los objetos que piden la habilidad Comprension (3012),
-- con el rango que hace falta para leerlos (RequiredSkillRank de ItemSparse).
-- Generado por herramientas/actualizar_datos.py con la build 1.60.1.71542: no tocar a mano.

local _, ns = ...

ns.SKILL_LINE = 3012

ns.scrolls = {
    [211780] = 1,   -- Scroll: KWYJIBO
    [211785] = 1,   -- Scroll: CWAL
    [211786] = 1,   -- Scroll: CHAP BALK WELLES
    [211787] = 1,   -- Scroll: LOWER PING WHOMEVER
    [211784] = 15,  -- Scroll: WUBBA WUBBA
    [211853] = 15,  -- Scroll: VOCE WELL
    [211854] = 15,  -- Scroll: OMIT KESA
    [211855] = 15,  -- Scroll: STHENIC LUNATE
    [213543] = 50,  -- Scroll: UPDOG
    [213544] = 50,  -- Scroll: TOPAZ YORAK
    [213545] = 50,  -- Scroll: PEATCHY ATTAX
    [213546] = 50,  -- Scroll: SHOOBEEDOOP
    [213547] = 50,  -- Scroll: THAW WORDS
    [281015] = 175, -- Scroll: DOST OREM
    [281016] = 175, -- Scroll: FORGOT HOOF THUD
    [281017] = 175, -- Scroll: KEEP CLEF FOCI
    [281018] = 175, -- Scroll: RARE SERVICHI RADAR
}

-- el nombre de la habilidad en cada idioma: GetSkillLineInfo solo da el traducido
ns.skillNames = {
    enUS = "Comprehension",
    esES = "Comprensión",
    esMX = "Comprensión",
    deDE = "Verständnis",
    frFR = "Compréhension",
    itIT = "Comprehension",
    ptBR = "Compreensão",
    ruRU = "Понимание",
    koKR = "이해",
    zhCN = "理解",
    zhTW = "理解",
}
