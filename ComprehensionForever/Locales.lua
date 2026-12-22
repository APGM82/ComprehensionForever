-- Traducciones. La clave es el inglés; lo que falte aquí se ve en inglés.
-- Casi todas las líneas de diagnóstico (/comp status) se quedan en inglés a propósito:
-- están para pegarlas en un informe de fallo.

local _, ns = ...

ns.L = {}

-- Una clave terminada en "#1" es la misma frase cuando la cantidad es 1. Solo hace falta
-- donde cambia algo más que el número.
ns.L.enUS = {
    ["%d need %s %d#1"] = "%d needs %s %d",
}

ns.L.esES = {
    ["yes"] = "sí",
    ["no"] = "no",
    ["none"] = "ninguno",
    ["not found"] = "no encontrado",
    ["no spell"] = "sin hechizo",
    ["no scrolls to decipher"] = "ningún pergamino que descifrar",
    ["%d need %s %d"] = "%d piden %s %d",
    ["%d need %s %d#1"] = "%d pide %s %d",
    ["Requires %s (%d)"] = "Requiere %s (%d)",
    ["Options"] = "Opciones",

    ["Left click: decipher the scroll shown."] = "Clic izquierdo: descifra el pergamino mostrado.",
    ["The hardest one you can read goes first: it gives the most skill."] =
        "Primero va el más difícil que ya puedes leer: es el que más habilidad da.",
    ["Right click and drag: move the button."] = "Clic derecho y arrastrar: mover el botón.",
    ["If it backfires you spend a few seconds as a sheep, and the scroll is kept."] =
        "Si sale mal pasas unos segundos convertido en oveja, y el pergamino no se pierde.",
    ["/comp options opens the options window."] = "/comp options abre la ventana de opciones.",
    ["%s not found: every scroll counts, easiest first."] =
        "No encuentro %s: cuentan todos los pergaminos, del más fácil al más difícil.",
    ["To decipher now"] = "Para descifrar ya",
    ["Need more skill"] = "Piden más habilidad",
    ["The next ones open at %s %d."] = "Los siguientes se abren con %s %d.",

    ["button hidden. |cffffd100/comp|r brings it back."] = "botón oculto. |cffffd100/comp|r para volver.",
    ["button shown."] = "botón visible.",
    ["button locked."] = "botón fijado.",
    ["button loose: move it with the right button."] = "botón suelto: muévelo con el botón derecho.",
    ["button put back."] = "botón recolocado.",
    ["the button will show when combat ends."] = "el botón aparecerá al acabar el combate.",
    ["the button will hide when combat ends."] = "el botón se ocultará al acabar el combate.",
    ["this mage does not know %s yet (mage trainer, level 6), so the button stays hidden until then. |cffffd100/comp|r shows it."] =
        "este mago aún no sabe %s (instructor de magos, nivel 6), así que el botón queda oculto hasta entonces. |cffffd100/comp|r lo muestra.",
    ["|cffff5555I cannot find the Comprehend Scroll spell|r. Type |cffffd100/comp status|r and send me what it says."] =
        "|cffff5555no encuentro el hechizo de Comprensión|r. Escribe |cffffd100/comp status|r y pásame lo que salga.",

    ["status:"] = "estado:",
    ["  spell: %s"] = "  hechizo: %s",
    ["  next: %s"] = "  siguiente: %s",

    ["Show the button"] = "Mostrar el botón",
    ["Lock in place"] = "Fijar en su sitio",
    ["Reset position"] = "Recolocar botón",
    ["Diagnosis to chat"] = "Diagnóstico al chat",
    ["Skill: %d / %d"] = "Habilidad: %d / %d",
    ["Skill not found on this character."] = "Este personaje no tiene la habilidad.",
    ["%d to decipher now"] = "%d para descifrar ya",
    ["%d waiting for %d"] = "%d esperan a %d",
    ["%d waiting for %d#1"] = "%d espera a %d",

    ["Gamepad mode (macro)"] = "Modo mando (macro)",
    ["Create macro"] = "Crear macro",
    ["Keeps the macro \"%s\" aimed at the next scroll, with the button shown or hidden."] =
        "Mantiene la macro \"%s\" apuntando al siguiente pergamino, con el botón visible u oculto.",
    ["Put it on an action bar or bind it to a gamepad button."] =
        "Ponla en una barra de acción o asígnala a un botón del mando.",
    ["\"Create macro\" makes it and puts it on your cursor."] =
        "\"Crear macro\" la crea y te la deja en el cursor.",
    ["The addon rewrites it whenever your bags change."] =
        "El addon la reescribe cada vez que cambian tus bolsas.",
    ["gamepad mode on: the macro \"%s\" follows the next scroll, with the button shown or hidden."] =
        "modo mando activado: la macro \"%s\" sigue al siguiente pergamino, con el botón visible u oculto.",
    ["gamepad mode off: the macro \"%s\" does nothing until you turn it back on."] =
        "modo mando desactivado: la macro \"%s\" no hace nada hasta que lo vuelvas a activar.",
    ["turn on gamepad mode first: |cffffd100/comp gamepad|r or the options window."] =
        "activa antes el modo mando: |cffffd100/comp gamepad|r o la ventana de opciones.",
    ["macro \"%s\" ready and on your cursor: drop it on an action bar. It is also in /macro."] =
        "macro \"%s\" lista y en tu cursor: suéltala en una barra de acción. También está en /macro.",
    ["macros cannot be made in combat."] = "no se pueden crear macros en combate.",
    ["no free macro slots: delete one in /macro and try again."] =
        "no quedan huecos de macro: borra una en /macro y vuelve a probar.",
    ["the game did not let me make the macro: %s"] = "el juego no me ha dejado crear la macro: %s",

    ["commands:"] = "comandos:",
    ["  |cffffd100/comp options|r - open the options window"] = "  |cffffd100/comp options|r - abre la ventana de opciones",
    ["  |cffffd100/comp|r - show or hide the button"] = "  |cffffd100/comp|r - muestra u oculta el botón",
    ["  |cffffd100/comp lock|r / |cffffd100reset|r - fix and reposition the button"] =
        "  |cffffd100/comp lock|r / |cffffd100reset|r - fijar y recolocar el botón",
    ["  |cffffd100/comp gamepad|r - gamepad mode: a macro that follows the next scroll"] =
        "  |cffffd100/comp gamepad|r - modo mando: una macro que sigue al siguiente pergamino",
    ["  |cffffd100/comp macro|r - make that macro and put it on your cursor"] =
        "  |cffffd100/comp macro|r - crea esa macro y te la deja en el cursor",
    ["  |cffffd100/comp status|r - diagnosis"] = "  |cffffd100/comp status|r - diagnóstico",
    ["  |cffffd100/comp log|r - what each scroll gave you, by tier"] =
        "  |cffffd100/comp log|r - lo que te ha dado cada pergamino, por rango",

    -- alarma
    ["Alarm on a rare one"] = "Alarma con los azules",
    ["Try it"] = "Probar",
    ["A ship's horn, a big sign and blue screen edges when a scroll gives a rare (blue) item. It stays until you click it."] =
        "La sirena de un barco, un cartel grande y los bordes de la pantalla en azul cuando un pergamino da un objeto azul. Se queda hasta que lo pulses.",
    ["RARE!"] = "¡AZUL!",
    ["Click to close"] = "Clic para cerrar",
    ["This is only a test."] = "Esto es solo una prueba.",
    ["From %s · scroll %d in the log"] = "Salió de %s · pergamino %d del registro",
    ["  |cffffd100/comp alarm|r - try the alarm for rare ones"] =
        "  |cffffd100/comp alarm|r - prueba la alarma de los azules",

    -- registro
    ["Log"] = "Registro",
    ["All"] = "Todos",
    ["Rare items"] = "Azules",
    ["All time"] = "Siempre",
    ["Today"] = "Hoy",
    ["today"] = "hoy",
    ["since %s"] = "desde el %s",
    ["Every scroll"] = "Todos los pergaminos",
    ["Scrolls that need %s %d"] = "Pergaminos que piden %s %d",
    ["%d deciphered"] = "%d descifrados",
    ["%d deciphered#1"] = "%d descifrado",
    ["%d backfired (%s)"] = "%d salieron mal (%s)",
    ["%d backfired (%s)#1"] = "%d salió mal (%s)",
    ["%d rare (%s)"] = "%d azules (%s)",
    ["%d rare (%s)#1"] = "%d azul (%s)",
    ["% = out of every 100 scrolls deciphered"] = "% = de cada 100 pergaminos descifrados",
    ["%d rare in %d scrolls deciphered: 1 in %s"] = "%d azules en %d pergaminos descifrados: 1 de cada %s",
    ["%d rare in %d scrolls deciphered: 1 in %s#1"] = "%d azul en %d pergaminos descifrados: 1 de cada %s",
    ["Scrolls"] = "Pergaminos",
    ["What they gave"] = "Lo que han dado",
    ["By item"] = "Por objeto",
    ["One by one"] = "Uno a uno",
    ["nothing"] = "nada",
    ["Nothing yet. Decipher a scroll!"] = "Nada todavía. ¡Descifra un pergamino!",
    ["No rare items yet."] = "Todavía no ha salido ningún azul.",
    ["%d more (mouse wheel)"] = "%d más (rueda del ratón)",
    ["Times: %d · in total: %d"] = "Veces: %d · en total: %d",
    ["From %s"] = "Salió de %s",
    ["%s %d · level %d"] = "%s %d · nivel %d",
    ["Clear everything"] = "Borrar todo",
    ["Sure? Click again"] = "¿Seguro? Pulsa otra vez",
    ["log cleared."] = "registro borrado.",
    ["rare! %s from %s"] = "¡azul! %s de %s",
    ["Today: %s, %s"] = "Hoy: %s, %s",
    ["%d rare"] = "%d azules",
    ["%d rare#1"] = "%d azul",
    ["/comp log: what each scroll gave you."] = "/comp log: lo que te ha dado cada pergamino.",
    ["the log arrives after restarting the game: a /reload is not enough this time."] =
        "el registro llega al reiniciar el juego: esta vez no basta con /reload.",
}

-- en México el hechizo se llama Analizar pergamino, pero ese nombre lo da el juego
ns.L.esMX = ns.L.esES
