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

    -- minimapa
    ["Minimap button"] = "Botón en el minimapa",
    ["Click: show or hide the button"] = "Clic: mostrar u ocultar el botón",
    ["Right click: options"] = "Clic derecho: opciones",
    ["Drag: move it around the minimap"] = "Arrastrar: moverlo por el minimapa",
    ["minimap button shown."] = "botón del minimapa visible.",
    ["minimap button hidden. |cffffd100/comp minimap|r brings it back."] =
        "botón del minimapa oculto. |cffffd100/comp minimap|r para volver.",
    ["  |cffffd100/comp minimap|r - show or hide the minimap button"] =
        "  |cffffd100/comp minimap|r - muestra u oculta el botón del minimapa",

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

ns.L.deDE = {
    ["yes"] = "ja",
    ["no"] = "nein",
    ["none"] = "keine",
    ["not found"] = "nicht gefunden",
    ["no spell"] = "kein Zauber",
    ["no scrolls to decipher"] = "nichts zu entziffern",
    ["%d need %s %d"] = "%d brauchen %s %d",
    ["%d need %s %d#1"] = "%d braucht %s %d",
    ["Requires %s (%d)"] = "Benötigt %s (%d)",
    ["Options"] = "Optionen",

    ["Left click: decipher the scroll shown."] = "Linksklick: entziffert die angezeigte Schriftrolle.",
    ["The hardest one you can read goes first: it gives the most skill."] =
        "Die schwierigste, die du lesen kannst, kommt zuerst: Sie bringt am meisten Fertigkeit.",
    ["Right click and drag: move the button."] = "Rechtsklick und ziehen: Schaltfläche verschieben.",
    ["If it backfires you spend a few seconds as a sheep, and the scroll is kept."] =
        "Geht es schief, bist du ein paar Sekunden lang ein Schaf, und die Schriftrolle bleibt erhalten.",
    ["/comp options opens the options window."] = "/comp options öffnet das Optionsfenster.",
    ["%s not found: every scroll counts, easiest first."] =
        "%s nicht gefunden: Alle Schriftrollen zählen, die leichteste zuerst.",
    ["To decipher now"] = "Jetzt zu entziffern",
    ["Need more skill"] = "Brauchen mehr Fertigkeit",
    ["The next ones open at %s %d."] = "Die nächsten gehen ab %s %d.",

    ["button hidden. |cffffd100/comp|r brings it back."] = "Schaltfläche versteckt. |cffffd100/comp|r holt sie zurück.",
    ["button shown."] = "Schaltfläche sichtbar.",
    ["button locked."] = "Schaltfläche fixiert.",
    ["button loose: move it with the right button."] = "Schaltfläche gelöst: mit der rechten Maustaste verschieben.",
    ["button put back."] = "Schaltfläche zurückgesetzt.",
    ["the button will show when combat ends."] = "die Schaltfläche erscheint nach dem Kampf.",
    ["the button will hide when combat ends."] = "die Schaltfläche verschwindet nach dem Kampf.",
    ["this mage does not know %s yet (mage trainer, level 6), so the button stays hidden until then. |cffffd100/comp|r shows it."] =
        "dieser Magier beherrscht %s noch nicht (Magierlehrer, Stufe 6), daher bleibt die Schaltfläche bis dahin versteckt. |cffffd100/comp|r zeigt sie an.",
    ["|cffff5555I cannot find the Comprehend Scroll spell|r. Type |cffffd100/comp status|r and send me what it says."] =
        "|cffff5555Ich finde den Zauber für Verständnis nicht|r. Gib |cffffd100/comp status|r ein und schick mir, was dort steht.",

    ["status:"] = "Status:",
    ["  spell: %s"] = "  Zauber: %s",
    ["  next: %s"] = "  nächste: %s",

    ["Show the button"] = "Schaltfläche anzeigen",
    ["Lock in place"] = "Position fixieren",
    ["Reset position"] = "Zurücksetzen",
    ["Diagnosis to chat"] = "Diagnose in den Chat",
    ["Skill: %d / %d"] = "Fertigkeit: %d / %d",
    ["Skill not found on this character."] = "Dieser Charakter hat die Fertigkeit nicht.",
    ["%d to decipher now"] = "%d jetzt zu entziffern",
    ["%d waiting for %d"] = "%d warten auf %d",
    ["%d waiting for %d#1"] = "%d wartet auf %d",

    ["Gamepad mode (macro)"] = "Gamepad-Modus (Makro)",
    ["Create macro"] = "Makro erstellen",
    ["Keeps the macro \"%s\" aimed at the next scroll, with the button shown or hidden."] =
        "Hält das Makro \"%s\" auf die nächste Schriftrolle gerichtet, ob die Schaltfläche sichtbar ist oder nicht.",
    ["Put it on an action bar or bind it to a gamepad button."] =
        "Leg es auf eine Aktionsleiste oder auf eine Gamepad-Taste.",
    ["\"Create macro\" makes it and puts it on your cursor."] =
        "\"Makro erstellen\" legt es an und hängt es an deinen Mauszeiger.",
    ["The addon rewrites it whenever your bags change."] =
        "Das Addon schreibt es neu, sobald sich deine Taschen ändern.",
    ["gamepad mode on: the macro \"%s\" follows the next scroll, with the button shown or hidden."] =
        "Gamepad-Modus an: Das Makro \"%s\" folgt der nächsten Schriftrolle, ob die Schaltfläche sichtbar ist oder nicht.",
    ["gamepad mode off: the macro \"%s\" does nothing until you turn it back on."] =
        "Gamepad-Modus aus: Das Makro \"%s\" tut nichts, bis du ihn wieder einschaltest.",
    ["turn on gamepad mode first: |cffffd100/comp gamepad|r or the options window."] =
        "schalte zuerst den Gamepad-Modus ein: |cffffd100/comp gamepad|r oder das Optionsfenster.",
    ["macro \"%s\" ready and on your cursor: drop it on an action bar. It is also in /macro."] =
        "Makro \"%s\" ist fertig und hängt an deinem Mauszeiger: Leg es auf eine Aktionsleiste. Du findest es auch unter /macro.",
    ["macros cannot be made in combat."] = "Im Kampf lassen sich keine Makros erstellen.",
    ["no free macro slots: delete one in /macro and try again."] =
        "kein freier Makroplatz: Lösche eines unter /macro und versuch es noch einmal.",
    ["the game did not let me make the macro: %s"] = "das Spiel hat mich das Makro nicht erstellen lassen: %s",

    ["commands:"] = "Befehle:",
    ["  |cffffd100/comp options|r - open the options window"] =
        "  |cffffd100/comp options|r - öffnet das Optionsfenster",
    ["  |cffffd100/comp|r - show or hide the button"] = "  |cffffd100/comp|r - Schaltfläche anzeigen oder verstecken",
    ["  |cffffd100/comp lock|r / |cffffd100reset|r - fix and reposition the button"] =
        "  |cffffd100/comp lock|r / |cffffd100reset|r - Schaltfläche fixieren und zurücksetzen",
    ["  |cffffd100/comp gamepad|r - gamepad mode: a macro that follows the next scroll"] =
        "  |cffffd100/comp gamepad|r - Gamepad-Modus: ein Makro, das der nächsten Schriftrolle folgt",
    ["  |cffffd100/comp macro|r - make that macro and put it on your cursor"] =
        "  |cffffd100/comp macro|r - erstellt dieses Makro und hängt es an deinen Mauszeiger",
    ["  |cffffd100/comp status|r - diagnosis"] = "  |cffffd100/comp status|r - Diagnose",
    ["  |cffffd100/comp log|r - what each scroll gave you, by tier"] =
        "  |cffffd100/comp log|r - was dir jede Schriftrolle gebracht hat, nach Rang",

    -- minimapa
    ["Minimap button"] = "Minimap-Schaltfläche",
    ["Click: show or hide the button"] = "Klick: Schaltfläche anzeigen oder verstecken",
    ["Right click: options"] = "Rechtsklick: Optionen",
    ["Drag: move it around the minimap"] = "Ziehen: um die Minimap verschieben",
    ["minimap button shown."] = "Minimap-Schaltfläche sichtbar.",
    ["minimap button hidden. |cffffd100/comp minimap|r brings it back."] =
        "Minimap-Schaltfläche versteckt. |cffffd100/comp minimap|r holt sie zurück.",
    ["  |cffffd100/comp minimap|r - show or hide the minimap button"] =
        "  |cffffd100/comp minimap|r - Minimap-Schaltfläche anzeigen oder verstecken",

    -- alarma
    ["Alarm on a rare one"] = "Alarm bei seltenen",
    ["Try it"] = "Testen",
    ["A ship's horn, a big sign and blue screen edges when a scroll gives a rare (blue) item. It stays until you click it."] =
        "Ein Schiffshorn, ein großes Schild und blaue Bildschirmränder, wenn eine Schriftrolle einen seltenen (blauen) Gegenstand bringt. Bleibt, bis du es anklickst.",
    ["RARE!"] = "SELTEN!",
    ["Click to close"] = "Klicken zum Schließen",
    ["This is only a test."] = "Das ist nur ein Test.",
    ["From %s · scroll %d in the log"] = "Aus %s · Schriftrolle %d im Protokoll",
    ["  |cffffd100/comp alarm|r - try the alarm for rare ones"] =
        "  |cffffd100/comp alarm|r - den Alarm für seltene testen",

    -- registro
    ["Log"] = "Protokoll",
    ["All"] = "Alle",
    ["Rare items"] = "Selten",
    ["All time"] = "Gesamt",
    ["Today"] = "Heute",
    ["today"] = "heute",
    ["since %s"] = "seit %s",
    ["Every scroll"] = "Alle Schriftrollen",
    ["Scrolls that need %s %d"] = "Schriftrollen, die %s %d brauchen",
    ["%d deciphered"] = "%d entziffert",
    ["%d backfired (%s)"] = "%d misslungen (%s)",
    ["%d rare (%s)"] = "%d selten (%s)",
    ["% = out of every 100 scrolls deciphered"] = "% = von je 100 entzifferten Schriftrollen",
    ["%d rare in %d scrolls deciphered: 1 in %s"] = "%d selten bei %d entzifferten Schriftrollen: 1 von %s",
    ["Scrolls"] = "Schriftrollen",
    ["What they gave"] = "Was sie gebracht haben",
    ["By item"] = "Nach Gegenstand",
    ["One by one"] = "Einzeln",
    ["nothing"] = "nichts",
    ["Nothing yet. Decipher a scroll!"] = "Noch nichts. Entziffere eine Schriftrolle!",
    ["No rare items yet."] = "Noch keine seltenen Gegenstände.",
    ["%d more (mouse wheel)"] = "%d weitere (Mausrad)",
    ["Times: %d · in total: %d"] = "Male: %d · insgesamt: %d",
    ["From %s"] = "Aus %s",
    ["%s %d · level %d"] = "%s %d · Stufe %d",
    ["Clear everything"] = "Alles löschen",
    ["Sure? Click again"] = "Sicher? Noch mal klicken",
    ["log cleared."] = "Protokoll gelöscht.",
    ["rare! %s from %s"] = "selten! %s aus %s",
    ["Today: %s, %s"] = "Heute: %s, %s",
    ["%d rare"] = "%d selten",
    ["/comp log: what each scroll gave you."] = "/comp log: was dir jede Schriftrolle gebracht hat.",
    ["the log arrives after restarting the game: a /reload is not enough this time."] =
        "das Protokoll kommt erst nach einem Neustart des Spiels: /reload reicht diesmal nicht.",
}

ns.L.frFR = {
    ["yes"] = "oui",
    ["no"] = "non",
    ["none"] = "aucun",
    ["not found"] = "introuvable",
    ["no spell"] = "pas de sort",
    ["no scrolls to decipher"] = "aucun parchemin à déchiffrer",
    ["%d need %s %d"] = "%d demandent %s %d",
    ["%d need %s %d#1"] = "%d demande %s %d",
    ["Requires %s (%d)"] = "Requiert %s (%d)",
    ["Options"] = "Options",

    ["Left click: decipher the scroll shown."] = "Clic gauche : déchiffre le parchemin affiché.",
    ["The hardest one you can read goes first: it gives the most skill."] =
        "Le plus difficile que vous pouvez lire passe en premier : c'est lui qui fait le plus progresser.",
    ["Right click and drag: move the button."] = "Clic droit et glisser : déplacer le bouton.",
    ["If it backfires you spend a few seconds as a sheep, and the scroll is kept."] =
        "En cas de raté, vous passez quelques secondes en mouton et le parchemin n'est pas perdu.",
    ["/comp options opens the options window."] = "/comp options ouvre la fenêtre des options.",
    ["%s not found: every scroll counts, easiest first."] =
        "%s introuvable : tous les parchemins comptent, du plus facile au plus difficile.",
    ["To decipher now"] = "À déchiffrer maintenant",
    ["Need more skill"] = "Demandent plus de compétence",
    ["The next ones open at %s %d."] = "Les suivants s'ouvrent à %s %d.",

    ["button hidden. |cffffd100/comp|r brings it back."] = "bouton masqué. |cffffd100/comp|r le fait revenir.",
    ["button shown."] = "bouton affiché.",
    ["button locked."] = "bouton verrouillé.",
    ["button loose: move it with the right button."] = "bouton libre : déplacez-le avec le bouton droit de la souris.",
    ["button put back."] = "bouton remis en place.",
    ["the button will show when combat ends."] = "le bouton apparaîtra à la fin du combat.",
    ["the button will hide when combat ends."] = "le bouton disparaîtra à la fin du combat.",
    ["this mage does not know %s yet (mage trainer, level 6), so the button stays hidden until then. |cffffd100/comp|r shows it."] =
        "ce mage ne connaît pas encore %s (maître des mages, niveau 6), le bouton reste donc masqué jusque-là. |cffffd100/comp|r l'affiche.",
    ["|cffff5555I cannot find the Comprehend Scroll spell|r. Type |cffffd100/comp status|r and send me what it says."] =
        "|cffff5555Je ne trouve pas le sort de Compréhension|r. Tapez |cffffd100/comp status|r et envoyez-moi ce qui s'affiche.",

    ["status:"] = "état :",
    ["  spell: %s"] = "  sort : %s",
    ["  next: %s"] = "  suivant : %s",

    ["Show the button"] = "Afficher le bouton",
    ["Lock in place"] = "Verrouiller la position",
    ["Reset position"] = "Replacer le bouton",
    ["Diagnosis to chat"] = "Diagnostic dans le chat",
    ["Skill: %d / %d"] = "Compétence : %d / %d",
    ["Skill not found on this character."] = "Ce personnage n'a pas la compétence.",
    ["%d to decipher now"] = "%d à déchiffrer maintenant",
    ["%d waiting for %d"] = "%d attendent %d",
    ["%d waiting for %d#1"] = "%d attend %d",

    ["Gamepad mode (macro)"] = "Mode manette (macro)",
    ["Create macro"] = "Créer la macro",
    ["Keeps the macro \"%s\" aimed at the next scroll, with the button shown or hidden."] =
        "Garde la macro \"%s\" pointée sur le parchemin suivant, que le bouton soit affiché ou masqué.",
    ["Put it on an action bar or bind it to a gamepad button."] =
        "Placez-la dans une barre d'action ou associez-la à un bouton de la manette.",
    ["\"Create macro\" makes it and puts it on your cursor."] =
        "\"Créer la macro\" la crée et la place sur votre curseur.",
    ["The addon rewrites it whenever your bags change."] = "L'addon la réécrit à chaque changement dans vos sacs.",
    ["gamepad mode on: the macro \"%s\" follows the next scroll, with the button shown or hidden."] =
        "mode manette activé : la macro \"%s\" suit le parchemin suivant, que le bouton soit affiché ou masqué.",
    ["gamepad mode off: the macro \"%s\" does nothing until you turn it back on."] =
        "mode manette désactivé : la macro \"%s\" ne fait rien tant que vous ne le réactivez pas.",
    ["turn on gamepad mode first: |cffffd100/comp gamepad|r or the options window."] =
        "activez d'abord le mode manette : |cffffd100/comp gamepad|r ou la fenêtre des options.",
    ["macro \"%s\" ready and on your cursor: drop it on an action bar. It is also in /macro."] =
        "macro \"%s\" prête et sur votre curseur : déposez-la dans une barre d'action. Elle est aussi dans /macro.",
    ["macros cannot be made in combat."] = "impossible de créer des macros en combat.",
    ["no free macro slots: delete one in /macro and try again."] =
        "plus d'emplacement de macro libre : supprimez-en une dans /macro et réessayez.",
    ["the game did not let me make the macro: %s"] = "le jeu ne m'a pas laissé créer la macro : %s",

    ["commands:"] = "commandes :",
    ["  |cffffd100/comp options|r - open the options window"] =
        "  |cffffd100/comp options|r - ouvre la fenêtre des options",
    ["  |cffffd100/comp|r - show or hide the button"] = "  |cffffd100/comp|r - affiche ou masque le bouton",
    ["  |cffffd100/comp lock|r / |cffffd100reset|r - fix and reposition the button"] =
        "  |cffffd100/comp lock|r / |cffffd100reset|r - verrouiller et replacer le bouton",
    ["  |cffffd100/comp gamepad|r - gamepad mode: a macro that follows the next scroll"] =
        "  |cffffd100/comp gamepad|r - mode manette : une macro qui suit le parchemin suivant",
    ["  |cffffd100/comp macro|r - make that macro and put it on your cursor"] =
        "  |cffffd100/comp macro|r - crée cette macro et la place sur votre curseur",
    ["  |cffffd100/comp status|r - diagnosis"] = "  |cffffd100/comp status|r - diagnostic",
    ["  |cffffd100/comp log|r - what each scroll gave you, by tier"] =
        "  |cffffd100/comp log|r - ce que chaque parchemin vous a donné, par rang",

    -- minimapa
    ["Minimap button"] = "Bouton de la minicarte",
    ["Click: show or hide the button"] = "Clic : afficher ou masquer le bouton",
    ["Right click: options"] = "Clic droit : options",
    ["Drag: move it around the minimap"] = "Glisser : le déplacer autour de la minicarte",
    ["minimap button shown."] = "bouton de la minicarte affiché.",
    ["minimap button hidden. |cffffd100/comp minimap|r brings it back."] =
        "bouton de la minicarte masqué. |cffffd100/comp minimap|r le fait revenir.",
    ["  |cffffd100/comp minimap|r - show or hide the minimap button"] =
        "  |cffffd100/comp minimap|r - affiche ou masque le bouton de la minicarte",

    -- alarma
    ["Alarm on a rare one"] = "Alarme pour les rares",
    ["Try it"] = "Essayer",
    ["A ship's horn, a big sign and blue screen edges when a scroll gives a rare (blue) item. It stays until you click it."] =
        "Une corne de navire, un grand panneau et les bords de l'écran en bleu quand un parchemin donne un objet rare (bleu). Reste affiché jusqu'à ce que vous cliquiez.",
    ["RARE!"] = "RARE !",
    ["Click to close"] = "Cliquez pour fermer",
    ["This is only a test."] = "Ce n'est qu'un essai.",
    ["From %s · scroll %d in the log"] = "Provient de %s · parchemin %d du journal",
    ["  |cffffd100/comp alarm|r - try the alarm for rare ones"] =
        "  |cffffd100/comp alarm|r - essayer l'alarme des objets rares",

    -- registro
    ["Log"] = "Journal",
    ["All"] = "Tous",
    ["Rare items"] = "Rares",
    ["All time"] = "Total",
    ["Today"] = "Aujourd'hui",
    ["today"] = "aujourd'hui",
    ["since %s"] = "depuis le %s",
    ["Every scroll"] = "Tous les parchemins",
    ["Scrolls that need %s %d"] = "Parchemins qui demandent %s %d",
    ["%d deciphered"] = "%d déchiffrés",
    ["%d deciphered#1"] = "%d déchiffré",
    ["%d backfired (%s)"] = "%d ratés (%s)",
    ["%d backfired (%s)#1"] = "%d raté (%s)",
    ["%d rare (%s)"] = "%d rares (%s)",
    ["%d rare (%s)#1"] = "%d rare (%s)",
    ["% = out of every 100 scrolls deciphered"] = "% = sur 100 parchemins déchiffrés",
    ["%d rare in %d scrolls deciphered: 1 in %s"] = "%d rares sur %d parchemins déchiffrés : 1 sur %s",
    ["%d rare in %d scrolls deciphered: 1 in %s#1"] = "%d rare sur %d parchemins déchiffrés : 1 sur %s",
    ["Scrolls"] = "Parchemins",
    ["What they gave"] = "Ce qu'ils ont donné",
    ["By item"] = "Par objet",
    ["One by one"] = "Un par un",
    ["nothing"] = "rien",
    ["Nothing yet. Decipher a scroll!"] = "Rien pour l'instant. Déchiffrez un parchemin !",
    ["No rare items yet."] = "Aucun objet rare pour l'instant.",
    ["%d more (mouse wheel)"] = "%d de plus (molette)",
    ["Times: %d · in total: %d"] = "Fois : %d · au total : %d",
    ["From %s"] = "Provient de %s",
    ["%s %d · level %d"] = "%s %d · niveau %d",
    ["Clear everything"] = "Tout effacer",
    ["Sure? Click again"] = "Sûr ? Recliquez",
    ["log cleared."] = "journal effacé.",
    ["rare! %s from %s"] = "rare ! %s de %s",
    ["Today: %s, %s"] = "Aujourd'hui : %s, %s",
    ["%d rare"] = "%d rares",
    ["%d rare#1"] = "%d rare",
    ["/comp log: what each scroll gave you."] = "/comp log : ce que chaque parchemin vous a donné.",
    ["the log arrives after restarting the game: a /reload is not enough this time."] =
        "le journal arrive après un redémarrage du jeu : cette fois, /reload ne suffit pas.",
}

ns.L.itIT = {
    ["yes"] = "sì",
    ["no"] = "no",
    ["none"] = "nessuna",
    ["not found"] = "non trovato",
    ["no spell"] = "nessun incantesimo",
    ["no scrolls to decipher"] = "niente da decifrare",
    ["%d need %s %d"] = "%d richiedono %s %d",
    ["%d need %s %d#1"] = "%d richiede %s %d",
    ["Requires %s (%d)"] = "Richiede %s (%d)",
    ["Options"] = "Opzioni",

    ["Left click: decipher the scroll shown."] = "Clic sinistro: decifra la pergamena mostrata.",
    ["The hardest one you can read goes first: it gives the most skill."] =
        "Prima va la più difficile che puoi leggere: è quella che fa salire di più l'abilità.",
    ["Right click and drag: move the button."] = "Clic destro e trascina: sposta il pulsante.",
    ["If it backfires you spend a few seconds as a sheep, and the scroll is kept."] =
        "Se va male passi qualche secondo da pecora, e la pergamena non si perde.",
    ["/comp options opens the options window."] = "/comp options apre la finestra delle opzioni.",
    ["%s not found: every scroll counts, easiest first."] =
        "%s non trovata: contano tutte le pergamene, dalla più facile alla più difficile.",
    ["To decipher now"] = "Da decifrare ora",
    ["Need more skill"] = "Richiedono più abilità",
    ["The next ones open at %s %d."] = "Le prossime si aprono a %s %d.",

    ["button hidden. |cffffd100/comp|r brings it back."] = "pulsante nascosto. |cffffd100/comp|r lo riporta.",
    ["button shown."] = "pulsante visibile.",
    ["button locked."] = "pulsante bloccato.",
    ["button loose: move it with the right button."] = "pulsante libero: spostalo con il tasto destro.",
    ["button put back."] = "pulsante rimesso a posto.",
    ["the button will show when combat ends."] = "il pulsante apparirà alla fine del combattimento.",
    ["the button will hide when combat ends."] = "il pulsante sparirà alla fine del combattimento.",
    ["this mage does not know %s yet (mage trainer, level 6), so the button stays hidden until then. |cffffd100/comp|r shows it."] =
        "questo mago non conosce ancora %s (istruttore dei maghi, livello 6), quindi il pulsante resta nascosto fino ad allora. |cffffd100/comp|r lo mostra.",
    ["|cffff5555I cannot find the Comprehend Scroll spell|r. Type |cffffd100/comp status|r and send me what it says."] =
        "|cffff5555Non trovo l'incantesimo per decifrare le pergamene|r. Scrivi |cffffd100/comp status|r e mandami quello che appare.",

    ["status:"] = "stato:",
    ["  spell: %s"] = "  incantesimo: %s",
    ["  next: %s"] = "  prossima: %s",

    ["Show the button"] = "Mostra il pulsante",
    ["Lock in place"] = "Blocca la posizione",
    ["Reset position"] = "Ripristina posizione",
    ["Diagnosis to chat"] = "Diagnosi in chat",
    ["Skill: %d / %d"] = "Abilità: %d / %d",
    ["Skill not found on this character."] = "Questo personaggio non ha l'abilità.",
    ["%d to decipher now"] = "%d da decifrare ora",
    ["%d waiting for %d"] = "%d aspettano %d",
    ["%d waiting for %d#1"] = "%d aspetta %d",

    ["Gamepad mode (macro)"] = "Modalità gamepad (macro)",
    ["Create macro"] = "Crea macro",
    ["Keeps the macro \"%s\" aimed at the next scroll, with the button shown or hidden."] =
        "Tiene la macro \"%s\" puntata sulla prossima pergamena, con il pulsante visibile o nascosto.",
    ["Put it on an action bar or bind it to a gamepad button."] =
        "Mettila in una barra delle azioni o assegnala a un tasto del gamepad.",
    ["\"Create macro\" makes it and puts it on your cursor."] = "\"Crea macro\" la crea e te la mette sul cursore.",
    ["The addon rewrites it whenever your bags change."] = "L'addon la riscrive ogni volta che cambiano le tue borse.",
    ["gamepad mode on: the macro \"%s\" follows the next scroll, with the button shown or hidden."] =
        "modalità gamepad attiva: la macro \"%s\" segue la prossima pergamena, con il pulsante visibile o nascosto.",
    ["gamepad mode off: the macro \"%s\" does nothing until you turn it back on."] =
        "modalità gamepad disattivata: la macro \"%s\" non fa nulla finché non la riattivi.",
    ["turn on gamepad mode first: |cffffd100/comp gamepad|r or the options window."] =
        "attiva prima la modalità gamepad: |cffffd100/comp gamepad|r o la finestra delle opzioni.",
    ["macro \"%s\" ready and on your cursor: drop it on an action bar. It is also in /macro."] =
        "macro \"%s\" pronta e sul cursore: rilasciala in una barra delle azioni. La trovi anche in /macro.",
    ["macros cannot be made in combat."] = "non si possono creare macro in combattimento.",
    ["no free macro slots: delete one in /macro and try again."] =
        "nessuno spazio libero per le macro: eliminane una in /macro e riprova.",
    ["the game did not let me make the macro: %s"] = "il gioco non mi ha lasciato creare la macro: %s",

    ["commands:"] = "comandi:",
    ["  |cffffd100/comp options|r - open the options window"] =
        "  |cffffd100/comp options|r - apre la finestra delle opzioni",
    ["  |cffffd100/comp|r - show or hide the button"] = "  |cffffd100/comp|r - mostra o nasconde il pulsante",
    ["  |cffffd100/comp lock|r / |cffffd100reset|r - fix and reposition the button"] =
        "  |cffffd100/comp lock|r / |cffffd100reset|r - blocca e riposiziona il pulsante",
    ["  |cffffd100/comp gamepad|r - gamepad mode: a macro that follows the next scroll"] =
        "  |cffffd100/comp gamepad|r - modalità gamepad: una macro che segue la prossima pergamena",
    ["  |cffffd100/comp macro|r - make that macro and put it on your cursor"] =
        "  |cffffd100/comp macro|r - crea quella macro e te la mette sul cursore",
    ["  |cffffd100/comp status|r - diagnosis"] = "  |cffffd100/comp status|r - diagnosi",
    ["  |cffffd100/comp log|r - what each scroll gave you, by tier"] =
        "  |cffffd100/comp log|r - cosa ti ha dato ogni pergamena, per grado",

    -- minimapa
    ["Minimap button"] = "Pulsante della minimappa",
    ["Click: show or hide the button"] = "Clic: mostra o nasconde il pulsante",
    ["Right click: options"] = "Clic destro: opzioni",
    ["Drag: move it around the minimap"] = "Trascina: spostalo intorno alla minimappa",
    ["minimap button shown."] = "pulsante della minimappa visibile.",
    ["minimap button hidden. |cffffd100/comp minimap|r brings it back."] =
        "pulsante della minimappa nascosto. |cffffd100/comp minimap|r lo riporta.",
    ["  |cffffd100/comp minimap|r - show or hide the minimap button"] =
        "  |cffffd100/comp minimap|r - mostra o nasconde il pulsante della minimappa",

    -- alarma
    ["Alarm on a rare one"] = "Allarme per i rari",
    ["Try it"] = "Prova",
    ["A ship's horn, a big sign and blue screen edges when a scroll gives a rare (blue) item. It stays until you click it."] =
        "Una sirena di nave, un grande cartello e i bordi dello schermo in blu quando una pergamena dà un oggetto raro (blu). Resta finché non ci clicchi.",
    ["RARE!"] = "RARO!",
    ["Click to close"] = "Clicca per chiudere",
    ["This is only a test."] = "È solo una prova.",
    ["From %s · scroll %d in the log"] = "Da %s · pergamena %d del registro",
    ["  |cffffd100/comp alarm|r - try the alarm for rare ones"] =
        "  |cffffd100/comp alarm|r - prova l'allarme per gli oggetti rari",

    -- registro
    ["Log"] = "Registro",
    ["All"] = "Tutte",
    ["Rare items"] = "Rari",
    ["All time"] = "Sempre",
    ["Today"] = "Oggi",
    ["today"] = "oggi",
    ["since %s"] = "dal %s",
    ["Every scroll"] = "Tutte le pergamene",
    ["Scrolls that need %s %d"] = "Pergamene che richiedono %s %d",
    ["%d deciphered"] = "%d decifrate",
    ["%d deciphered#1"] = "%d decifrata",
    ["%d backfired (%s)"] = "%d andate male (%s)",
    ["%d backfired (%s)#1"] = "%d andata male (%s)",
    ["%d rare (%s)"] = "%d rari (%s)",
    ["%d rare (%s)#1"] = "%d raro (%s)",
    ["% = out of every 100 scrolls deciphered"] = "% = ogni 100 pergamene decifrate",
    ["%d rare in %d scrolls deciphered: 1 in %s"] = "%d rari su %d pergamene decifrate: 1 su %s",
    ["%d rare in %d scrolls deciphered: 1 in %s#1"] = "%d raro su %d pergamene decifrate: 1 su %s",
    ["Scrolls"] = "Pergamene",
    ["What they gave"] = "Cosa hanno dato",
    ["By item"] = "Per oggetto",
    ["One by one"] = "Uno per uno",
    ["nothing"] = "niente",
    ["Nothing yet. Decipher a scroll!"] = "Ancora niente. Decifra una pergamena!",
    ["No rare items yet."] = "Ancora nessun oggetto raro.",
    ["%d more (mouse wheel)"] = "altri %d (rotellina)",
    ["Times: %d · in total: %d"] = "Volte: %d · in totale: %d",
    ["From %s"] = "Da %s",
    ["%s %d · level %d"] = "%s %d · livello %d",
    ["Clear everything"] = "Cancella tutto",
    ["Sure? Click again"] = "Sicuro? Clicca ancora",
    ["log cleared."] = "registro cancellato.",
    ["rare! %s from %s"] = "raro! %s da %s",
    ["Today: %s, %s"] = "Oggi: %s, %s",
    ["%d rare"] = "%d rari",
    ["%d rare#1"] = "%d raro",
    ["/comp log: what each scroll gave you."] = "/comp log: cosa ti ha dato ogni pergamena.",
    ["the log arrives after restarting the game: a /reload is not enough this time."] =
        "il registro arriva dopo aver riavviato il gioco: stavolta /reload non basta.",
}

-- portugués de Portugal: el juego solo tiene un cliente portugués y dice ptBR en todas partes
ns.L.ptBR = {
    ["yes"] = "sim",
    ["no"] = "não",
    ["none"] = "nenhum",
    ["not found"] = "não encontrado",
    ["no spell"] = "sem feitiço",
    ["no scrolls to decipher"] = "nenhum pergaminho para decifrar",
    ["%d need %s %d"] = "%d pedem %s %d",
    ["%d need %s %d#1"] = "%d pede %s %d",
    ["Requires %s (%d)"] = "Requer %s (%d)",
    ["Options"] = "Opções",

    ["Left click: decipher the scroll shown."] = "Clique esquerdo: decifra o pergaminho mostrado.",
    ["The hardest one you can read goes first: it gives the most skill."] =
        "O mais difícil que já consegues ler vai primeiro: é o que mais aumenta a perícia.",
    ["Right click and drag: move the button."] = "Clique direito e arrastar: mover o botão.",
    ["If it backfires you spend a few seconds as a sheep, and the scroll is kept."] =
        "Se correr mal, passas alguns segundos transformado em ovelha, e o pergaminho não se perde.",
    ["/comp options opens the options window."] = "/comp options abre a janela de opções.",
    ["%s not found: every scroll counts, easiest first."] =
        "%s não encontrada: todos os pergaminhos contam, do mais fácil ao mais difícil.",
    ["To decipher now"] = "Para decifrar agora",
    ["Need more skill"] = "Pedem mais perícia",
    ["The next ones open at %s %d."] = "Os próximos abrem com %s %d.",

    ["button hidden. |cffffd100/comp|r brings it back."] = "botão oculto. |cffffd100/comp|r volta a mostrá-lo.",
    ["button shown."] = "botão visível.",
    ["button locked."] = "botão fixado.",
    ["button loose: move it with the right button."] = "botão solto: move-o com o botão direito do rato.",
    ["button put back."] = "botão de volta ao sítio.",
    ["the button will show when combat ends."] = "o botão vai aparecer quando o combate acabar.",
    ["the button will hide when combat ends."] = "o botão vai desaparecer quando o combate acabar.",
    ["this mage does not know %s yet (mage trainer, level 6), so the button stays hidden until then. |cffffd100/comp|r shows it."] =
        "este mago ainda não sabe %s (instrutor de magos, nível 6), por isso o botão fica oculto até lá. |cffffd100/comp|r mostra-o.",
    ["|cffff5555I cannot find the Comprehend Scroll spell|r. Type |cffffd100/comp status|r and send me what it says."] =
        "|cffff5555Não encontro o feitiço de Compreensão|r. Escreve |cffffd100/comp status|r e envia-me o que aparecer.",

    ["status:"] = "estado:",
    ["  spell: %s"] = "  feitiço: %s",
    ["  next: %s"] = "  próximo: %s",

    ["Show the button"] = "Mostrar o botão",
    ["Lock in place"] = "Fixar no sítio",
    ["Reset position"] = "Repor posição",
    ["Diagnosis to chat"] = "Diagnóstico no chat",
    ["Skill: %d / %d"] = "Perícia: %d / %d",
    ["Skill not found on this character."] = "Esta personagem não tem a perícia.",
    ["%d to decipher now"] = "%d para decifrar agora",
    ["%d waiting for %d"] = "%d esperam %d",
    ["%d waiting for %d#1"] = "%d espera %d",

    ["Gamepad mode (macro)"] = "Modo comando (macro)",
    ["Create macro"] = "Criar macro",
    ["Keeps the macro \"%s\" aimed at the next scroll, with the button shown or hidden."] =
        "Mantém a macro \"%s\" apontada ao próximo pergaminho, com o botão visível ou oculto.",
    ["Put it on an action bar or bind it to a gamepad button."] =
        "Coloca-a numa barra de ação ou atribui-a a um botão do comando.",
    ["\"Create macro\" makes it and puts it on your cursor."] = "\"Criar macro\" cria-a e deixa-a no cursor.",
    ["The addon rewrites it whenever your bags change."] = "O addon reescreve-a sempre que os teus sacos mudam.",
    ["gamepad mode on: the macro \"%s\" follows the next scroll, with the button shown or hidden."] =
        "modo comando ligado: a macro \"%s\" segue o próximo pergaminho, com o botão visível ou oculto.",
    ["gamepad mode off: the macro \"%s\" does nothing until you turn it back on."] =
        "modo comando desligado: a macro \"%s\" não faz nada até o voltares a ligar.",
    ["turn on gamepad mode first: |cffffd100/comp gamepad|r or the options window."] =
        "liga primeiro o modo comando: |cffffd100/comp gamepad|r ou a janela de opções.",
    ["macro \"%s\" ready and on your cursor: drop it on an action bar. It is also in /macro."] =
        "macro \"%s\" pronta e no cursor: larga-a numa barra de ação. Também está em /macro.",
    ["macros cannot be made in combat."] = "não é possível criar macros em combate.",
    ["no free macro slots: delete one in /macro and try again."] =
        "não há espaço para macros: apaga uma em /macro e tenta outra vez.",
    ["the game did not let me make the macro: %s"] = "o jogo não me deixou criar a macro: %s",

    ["commands:"] = "comandos:",
    ["  |cffffd100/comp options|r - open the options window"] = "  |cffffd100/comp options|r - abre a janela de opções",
    ["  |cffffd100/comp|r - show or hide the button"] = "  |cffffd100/comp|r - mostra ou oculta o botão",
    ["  |cffffd100/comp lock|r / |cffffd100reset|r - fix and reposition the button"] =
        "  |cffffd100/comp lock|r / |cffffd100reset|r - fixar e repor o botão",
    ["  |cffffd100/comp gamepad|r - gamepad mode: a macro that follows the next scroll"] =
        "  |cffffd100/comp gamepad|r - modo comando: uma macro que segue o próximo pergaminho",
    ["  |cffffd100/comp macro|r - make that macro and put it on your cursor"] =
        "  |cffffd100/comp macro|r - cria essa macro e deixa-a no cursor",
    ["  |cffffd100/comp status|r - diagnosis"] = "  |cffffd100/comp status|r - diagnóstico",
    ["  |cffffd100/comp log|r - what each scroll gave you, by tier"] =
        "  |cffffd100/comp log|r - o que cada pergaminho te deu, por grau",

    -- minimapa
    ["Minimap button"] = "Botão do minimapa",
    ["Click: show or hide the button"] = "Clique: mostrar ou ocultar o botão",
    ["Right click: options"] = "Clique direito: opções",
    ["Drag: move it around the minimap"] = "Arrastar: movê-lo à volta do minimapa",
    ["minimap button shown."] = "botão do minimapa visível.",
    ["minimap button hidden. |cffffd100/comp minimap|r brings it back."] =
        "botão do minimapa oculto. |cffffd100/comp minimap|r volta a mostrá-lo.",
    ["  |cffffd100/comp minimap|r - show or hide the minimap button"] =
        "  |cffffd100/comp minimap|r - mostra ou oculta o botão do minimapa",

    -- alarma
    ["Alarm on a rare one"] = "Alarme para os raros",
    ["Try it"] = "Testar",
    ["A ship's horn, a big sign and blue screen edges when a scroll gives a rare (blue) item. It stays until you click it."] =
        "A buzina de um navio, um cartaz grande e as margens do ecrã a azul quando um pergaminho dá um objeto raro (azul). Fica até clicares.",
    ["RARE!"] = "RARO!",
    ["Click to close"] = "Clica para fechar",
    ["This is only a test."] = "Isto é só um teste.",
    ["From %s · scroll %d in the log"] = "Veio de %s · pergaminho %d do registo",
    ["  |cffffd100/comp alarm|r - try the alarm for rare ones"] =
        "  |cffffd100/comp alarm|r - testa o alarme dos objetos raros",

    -- registro
    ["Log"] = "Registo",
    ["All"] = "Todos",
    ["Rare items"] = "Raros",
    ["All time"] = "Sempre",
    ["Today"] = "Hoje",
    ["today"] = "hoje",
    ["since %s"] = "desde %s",
    ["Every scroll"] = "Todos os pergaminhos",
    ["Scrolls that need %s %d"] = "Pergaminhos que pedem %s %d",
    ["%d deciphered"] = "%d decifrados",
    ["%d deciphered#1"] = "%d decifrado",
    ["%d backfired (%s)"] = "%d correram mal (%s)",
    ["%d backfired (%s)#1"] = "%d correu mal (%s)",
    ["%d rare (%s)"] = "%d raros (%s)",
    ["%d rare (%s)#1"] = "%d raro (%s)",
    ["% = out of every 100 scrolls deciphered"] = "% = a cada 100 pergaminhos decifrados",
    ["%d rare in %d scrolls deciphered: 1 in %s"] = "%d raros em %d pergaminhos decifrados: 1 a cada %s",
    ["%d rare in %d scrolls deciphered: 1 in %s#1"] = "%d raro em %d pergaminhos decifrados: 1 a cada %s",
    ["Scrolls"] = "Pergaminhos",
    ["What they gave"] = "O que deram",
    ["By item"] = "Por objeto",
    ["One by one"] = "Um a um",
    ["nothing"] = "nada",
    ["Nothing yet. Decipher a scroll!"] = "Ainda nada. Decifra um pergaminho!",
    ["No rare items yet."] = "Ainda nenhum objeto raro.",
    ["%d more (mouse wheel)"] = "mais %d (roda do rato)",
    ["Times: %d · in total: %d"] = "Vezes: %d · no total: %d",
    ["From %s"] = "Veio de %s",
    ["%s %d · level %d"] = "%s %d · nível %d",
    ["Clear everything"] = "Apagar tudo",
    ["Sure? Click again"] = "De certeza? Clica outra vez",
    ["log cleared."] = "registo apagado.",
    ["rare! %s from %s"] = "raro! %s de %s",
    ["Today: %s, %s"] = "Hoje: %s, %s",
    ["%d rare"] = "%d raros",
    ["%d rare#1"] = "%d raro",
    ["/comp log: what each scroll gave you."] = "/comp log: o que cada pergaminho te deu.",
    ["the log arrives after restarting the game: a /reload is not enough this time."] =
        "o registo chega depois de reiniciares o jogo: desta vez /reload não chega.",
}

ns.L.ruRU = {
    ["yes"] = "да",
    ["no"] = "нет",
    ["none"] = "нет",
    ["not found"] = "не найдено",
    ["no spell"] = "нет заклинания",
    ["no scrolls to decipher"] = "нет свитков для расшифровки",
    ["%d need %s %d"] = "%d ждут: %s %d",
    ["%d need %s %d#1"] = "%d ждёт: %s %d",
    ["Requires %s (%d)"] = "Требуется: %s (%d)",
    ["Options"] = "Настройки",

    ["Left click: decipher the scroll shown."] = "Левый щелчок: расшифровать показанный свиток.",
    ["The hardest one you can read goes first: it gives the most skill."] =
        "Первым идёт самый трудный из доступных: он лучше всего повышает навык.",
    ["Right click and drag: move the button."] = "Правый щелчок и перетаскивание: передвинуть кнопку.",
    ["If it backfires you spend a few seconds as a sheep, and the scroll is kept."] =
        "При неудаче вы на несколько секунд станете овцой, а свиток не пропадёт.",
    ["/comp options opens the options window."] = "/comp options открывает окно настроек.",
    ["%s not found: every scroll counts, easiest first."] =
        "Навык «%s» не найден: учитываются все свитки, начиная с самых лёгких.",
    ["To decipher now"] = "Можно расшифровать сейчас",
    ["Need more skill"] = "Нужен более высокий навык",
    ["The next ones open at %s %d."] = "Следующие откроются при навыке «%s» %d.",

    ["button hidden. |cffffd100/comp|r brings it back."] = "кнопка скрыта. |cffffd100/comp|r вернёт её.",
    ["button shown."] = "кнопка показана.",
    ["button locked."] = "кнопка закреплена.",
    ["button loose: move it with the right button."] = "кнопка откреплена: двигайте её правой кнопкой мыши.",
    ["button put back."] = "кнопка возвращена на место.",
    ["the button will show when combat ends."] = "кнопка появится после боя.",
    ["the button will hide when combat ends."] = "кнопка скроется после боя.",
    ["this mage does not know %s yet (mage trainer, level 6), so the button stays hidden until then. |cffffd100/comp|r shows it."] =
        "этот маг ещё не знает «%s» (учитель магов, 6-й уровень), поэтому кнопка пока скрыта. |cffffd100/comp|r покажет её.",
    ["|cffff5555I cannot find the Comprehend Scroll spell|r. Type |cffffd100/comp status|r and send me what it says."] =
        "|cffff5555Не могу найти заклинание Понимания|r. Введите |cffffd100/comp status|r и пришлите мне результат.",

    ["status:"] = "состояние:",
    ["  spell: %s"] = "  заклинание: %s",
    ["  next: %s"] = "  следующий: %s",

    ["Show the button"] = "Показывать кнопку",
    ["Lock in place"] = "Закрепить на месте",
    ["Reset position"] = "Сбросить положение",
    ["Diagnosis to chat"] = "Диагностика в чат",
    ["Skill: %d / %d"] = "Навык: %d / %d",
    ["Skill not found on this character."] = "У этого персонажа нет навыка.",
    ["%d to decipher now"] = "Можно расшифровать: %d",
    ["%d waiting for %d"] = "ждут: %d (нужно %d)",

    ["Gamepad mode (macro)"] = "Режим геймпада (макрос)",
    ["Create macro"] = "Создать макрос",
    ["Keeps the macro \"%s\" aimed at the next scroll, with the button shown or hidden."] =
        "Макрос «%s» всегда указывает на следующий свиток, видна кнопка или нет.",
    ["Put it on an action bar or bind it to a gamepad button."] =
        "Поместите его на панель команд или назначьте на кнопку геймпада.",
    ["\"Create macro\" makes it and puts it on your cursor."] = "«Создать макрос» создаёт его и помещает на курсор.",
    ["The addon rewrites it whenever your bags change."] = "Аддон переписывает его при каждом изменении в сумках.",
    ["gamepad mode on: the macro \"%s\" follows the next scroll, with the button shown or hidden."] =
        "режим геймпада включён: макрос «%s» следует за следующим свитком, видна кнопка или нет.",
    ["gamepad mode off: the macro \"%s\" does nothing until you turn it back on."] =
        "режим геймпада выключен: макрос «%s» ничего не делает, пока вы не включите режим снова.",
    ["turn on gamepad mode first: |cffffd100/comp gamepad|r or the options window."] =
        "сначала включите режим геймпада: |cffffd100/comp gamepad|r или окно настроек.",
    ["macro \"%s\" ready and on your cursor: drop it on an action bar. It is also in /macro."] =
        "макрос «%s» готов и на курсоре: поместите его на панель команд. Он есть и в /macro.",
    ["macros cannot be made in combat."] = "в бою нельзя создавать макросы.",
    ["no free macro slots: delete one in /macro and try again."] =
        "нет места для макросов: удалите один в /macro и попробуйте снова.",
    ["the game did not let me make the macro: %s"] = "игра не дала создать макрос: %s",

    ["commands:"] = "команды:",
    ["  |cffffd100/comp options|r - open the options window"] = "  |cffffd100/comp options|r - открыть окно настроек",
    ["  |cffffd100/comp|r - show or hide the button"] = "  |cffffd100/comp|r - показать или скрыть кнопку",
    ["  |cffffd100/comp lock|r / |cffffd100reset|r - fix and reposition the button"] =
        "  |cffffd100/comp lock|r / |cffffd100reset|r - закрепить кнопку и вернуть её на место",
    ["  |cffffd100/comp gamepad|r - gamepad mode: a macro that follows the next scroll"] =
        "  |cffffd100/comp gamepad|r - режим геймпада: макрос, который следует за следующим свитком",
    ["  |cffffd100/comp macro|r - make that macro and put it on your cursor"] =
        "  |cffffd100/comp macro|r - создать этот макрос и поместить его на курсор",
    ["  |cffffd100/comp status|r - diagnosis"] = "  |cffffd100/comp status|r - диагностика",
    ["  |cffffd100/comp log|r - what each scroll gave you, by tier"] =
        "  |cffffd100/comp log|r - что дал каждый свиток, по рангам",

    -- minimapa
    ["Minimap button"] = "Кнопка у миникарты",
    ["Click: show or hide the button"] = "Щелчок: показать или скрыть кнопку",
    ["Right click: options"] = "Правый щелчок: настройки",
    ["Drag: move it around the minimap"] = "Перетаскивание: двигать вокруг миникарты",
    ["minimap button shown."] = "кнопка у миникарты показана.",
    ["minimap button hidden. |cffffd100/comp minimap|r brings it back."] =
        "кнопка у миникарты скрыта. |cffffd100/comp minimap|r вернёт её.",
    ["  |cffffd100/comp minimap|r - show or hide the minimap button"] =
        "  |cffffd100/comp minimap|r - показать или скрыть кнопку у миникарты",

    -- alarma
    ["Alarm on a rare one"] = "Сигнал о редких",
    ["Try it"] = "Проверить",
    ["A ship's horn, a big sign and blue screen edges when a scroll gives a rare (blue) item. It stays until you click it."] =
        "Корабельный гудок, большая надпись и синие края экрана, когда свиток даёт редкий (синий) предмет. Остаётся, пока вы не щёлкнете.",
    ["RARE!"] = "РЕДКОЕ!",
    ["Click to close"] = "Щёлкните, чтобы закрыть",
    ["This is only a test."] = "Это только проверка.",
    ["From %s · scroll %d in the log"] = "Источник: %s · свиток %d в журнале",
    ["  |cffffd100/comp alarm|r - try the alarm for rare ones"] =
        "  |cffffd100/comp alarm|r - проверить сигнал о редких предметах",

    -- registro
    ["Log"] = "Журнал",
    ["All"] = "Все",
    ["Rare items"] = "Редкие",
    ["All time"] = "За всё время",
    ["Today"] = "Сегодня",
    ["today"] = "сегодня",
    ["since %s"] = "с %s",
    ["Every scroll"] = "Все свитки",
    ["Scrolls that need %s %d"] = "Свитки, для которых нужно: %s %d",
    ["%d deciphered"] = "расшифровано: %d",
    ["%d backfired (%s)"] = "неудач: %d (%s)",
    ["%d rare (%s)"] = "редких: %d (%s)",
    ["% = out of every 100 scrolls deciphered"] = "% = на каждые 100 расшифрованных свитков",
    ["%d rare in %d scrolls deciphered: 1 in %s"] = "Редких: %d, расшифровано свитков: %d, 1 из %s",
    ["Scrolls"] = "Свитки",
    ["What they gave"] = "Что они дали",
    ["By item"] = "По предметам",
    ["One by one"] = "По одному",
    ["nothing"] = "ничего",
    ["Nothing yet. Decipher a scroll!"] = "Пока ничего. Расшифруйте свиток!",
    ["No rare items yet."] = "Редких предметов пока нет.",
    ["%d more (mouse wheel)"] = "ещё %d (колесо мыши)",
    ["Times: %d · in total: %d"] = "Раз: %d · всего: %d",
    ["From %s"] = "Источник: %s",
    ["%s %d · level %d"] = "%s %d · уровень %d",
    ["Clear everything"] = "Очистить всё",
    ["Sure? Click again"] = "Точно? Щёлкните ещё",
    ["log cleared."] = "журнал очищен.",
    ["rare! %s from %s"] = "редкое! %s, источник: %s",
    ["Today: %s, %s"] = "Сегодня: %s, %s",
    ["%d rare"] = "редких: %d",
    ["/comp log: what each scroll gave you."] = "/comp log: что дал каждый свиток.",
    ["the log arrives after restarting the game: a /reload is not enough this time."] =
        "журнал появится после перезапуска игры: на этот раз /reload недостаточно.",
}

ns.L.koKR = {
    ["yes"] = "예",
    ["no"] = "아니요",
    ["none"] = "없음",
    ["not found"] = "찾을 수 없음",
    ["no spell"] = "주문 없음",
    ["no scrolls to decipher"] = "해독할 두루마리 없음",
    ["%d need %s %d"] = "%d장: %s %d 필요",
    ["Requires %s (%d)"] = "%s 필요 (%d)",
    ["Options"] = "설정",

    ["Left click: decipher the scroll shown."] = "왼쪽 클릭: 표시된 두루마리를 해독합니다.",
    ["The hardest one you can read goes first: it gives the most skill."] =
        "읽을 수 있는 것 중 가장 어려운 두루마리가 먼저입니다. 숙련도가 가장 잘 오릅니다.",
    ["Right click and drag: move the button."] = "오른쪽 클릭 후 끌기: 버튼을 옮깁니다.",
    ["If it backfires you spend a few seconds as a sheep, and the scroll is kept."] =
        "실패하면 몇 초 동안 양으로 변하지만 두루마리는 사라지지 않습니다.",
    ["/comp options opens the options window."] = "/comp options 로 설정 창을 엽니다.",
    ["%s not found: every scroll counts, easiest first."] = "%s 기술을 찾을 수 없음: 모든 두루마리를 쉬운 것부터 셉니다.",
    ["To decipher now"] = "지금 해독 가능",
    ["Need more skill"] = "숙련도 부족",
    ["The next ones open at %s %d."] = "다음 두루마리는 %s %d부터 읽을 수 있습니다.",

    ["button hidden. |cffffd100/comp|r brings it back."] = "버튼을 숨겼습니다. |cffffd100/comp|r 로 다시 표시합니다.",
    ["button shown."] = "버튼을 표시합니다.",
    ["button locked."] = "버튼을 고정했습니다.",
    ["button loose: move it with the right button."] = "버튼 고정을 풀었습니다. 마우스 오른쪽 버튼으로 옮기세요.",
    ["button put back."] = "버튼을 제자리로 돌렸습니다.",
    ["the button will show when combat ends."] = "전투가 끝나면 버튼이 나타납니다.",
    ["the button will hide when combat ends."] = "전투가 끝나면 버튼이 숨겨집니다.",
    ["this mage does not know %s yet (mage trainer, level 6), so the button stays hidden until then. |cffffd100/comp|r shows it."] =
        "이 마법사는 아직 %s 주문을 배우지 않아(마법사 상급자, 6레벨) 그때까지 버튼을 숨깁니다. |cffffd100/comp|r 로 표시합니다.",
    ["|cffff5555I cannot find the Comprehend Scroll spell|r. Type |cffffd100/comp status|r and send me what it says."] =
        "|cffff5555두루마리 해독 주문을 찾을 수 없습니다|r. |cffffd100/comp status|r 를 입력하고 나온 내용을 보내 주세요.",

    ["status:"] = "상태:",
    ["  spell: %s"] = "  주문: %s",
    ["  next: %s"] = "  다음: %s",

    ["Show the button"] = "버튼 표시",
    ["Lock in place"] = "위치 고정",
    ["Reset position"] = "위치 초기화",
    ["Diagnosis to chat"] = "진단을 대화창에 출력",
    ["Skill: %d / %d"] = "숙련도: %d / %d",
    ["Skill not found on this character."] = "이 캐릭터에게는 이 기술이 없습니다.",
    ["%d to decipher now"] = "지금 %d장 해독 가능",
    ["%d waiting for %d"] = "%d장은 숙련도 %d 필요",

    ["Gamepad mode (macro)"] = "게임패드 모드 (매크로)",
    ["Create macro"] = "매크로 만들기",
    ["Keeps the macro \"%s\" aimed at the next scroll, with the button shown or hidden."] =
        "버튼이 보이든 숨겨져 있든 \"%s\" 매크로가 항상 다음 두루마리를 가리킵니다.",
    ["Put it on an action bar or bind it to a gamepad button."] = "행동 단축바에 놓거나 게임패드 버튼에 지정하세요.",
    ["\"Create macro\" makes it and puts it on your cursor."] = "\"매크로 만들기\"를 누르면 매크로를 만들어 커서에 올려 줍니다.",
    ["The addon rewrites it whenever your bags change."] = "가방이 바뀔 때마다 애드온이 매크로를 다시 씁니다.",
    ["gamepad mode on: the macro \"%s\" follows the next scroll, with the button shown or hidden."] =
        "게임패드 모드 켜짐: 버튼이 보이든 숨겨져 있든 \"%s\" 매크로가 다음 두루마리를 따라갑니다.",
    ["gamepad mode off: the macro \"%s\" does nothing until you turn it back on."] =
        "게임패드 모드 꺼짐: 다시 켤 때까지 \"%s\" 매크로는 아무 일도 하지 않습니다.",
    ["turn on gamepad mode first: |cffffd100/comp gamepad|r or the options window."] =
        "먼저 게임패드 모드를 켜세요: |cffffd100/comp gamepad|r 또는 설정 창.",
    ["macro \"%s\" ready and on your cursor: drop it on an action bar. It is also in /macro."] =
        "매크로 \"%s\" 준비 완료, 커서에 있습니다. 행동 단축바에 놓으세요. /macro 에도 있습니다.",
    ["macros cannot be made in combat."] = "전투 중에는 매크로를 만들 수 없습니다.",
    ["no free macro slots: delete one in /macro and try again."] = "매크로 칸이 없습니다. /macro 에서 하나를 지우고 다시 시도하세요.",
    ["the game did not let me make the macro: %s"] = "게임에서 매크로를 만들지 못했습니다: %s",

    ["commands:"] = "명령어:",
    ["  |cffffd100/comp options|r - open the options window"] = "  |cffffd100/comp options|r - 설정 창 열기",
    ["  |cffffd100/comp|r - show or hide the button"] = "  |cffffd100/comp|r - 버튼 표시 또는 숨기기",
    ["  |cffffd100/comp lock|r / |cffffd100reset|r - fix and reposition the button"] =
        "  |cffffd100/comp lock|r / |cffffd100reset|r - 버튼 고정 및 위치 초기화",
    ["  |cffffd100/comp gamepad|r - gamepad mode: a macro that follows the next scroll"] =
        "  |cffffd100/comp gamepad|r - 게임패드 모드: 다음 두루마리를 따라가는 매크로",
    ["  |cffffd100/comp macro|r - make that macro and put it on your cursor"] =
        "  |cffffd100/comp macro|r - 매크로를 만들어 커서에 올리기",
    ["  |cffffd100/comp status|r - diagnosis"] = "  |cffffd100/comp status|r - 진단",
    ["  |cffffd100/comp log|r - what each scroll gave you, by tier"] = "  |cffffd100/comp log|r - 두루마리에서 나온 것을 등급별로 보기",

    -- minimapa
    ["Minimap button"] = "미니맵 버튼",
    ["Click: show or hide the button"] = "클릭: 버튼 표시 또는 숨기기",
    ["Right click: options"] = "오른쪽 클릭: 설정",
    ["Drag: move it around the minimap"] = "끌기: 미니맵 둘레로 옮기기",
    ["minimap button shown."] = "미니맵 버튼을 표시합니다.",
    ["minimap button hidden. |cffffd100/comp minimap|r brings it back."] =
        "미니맵 버튼을 숨겼습니다. |cffffd100/comp minimap|r 로 다시 표시합니다.",
    ["  |cffffd100/comp minimap|r - show or hide the minimap button"] =
        "  |cffffd100/comp minimap|r - 미니맵 버튼 표시 또는 숨기기",

    -- alarma
    ["Alarm on a rare one"] = "희귀 아이템 알림",
    ["Try it"] = "시험",
    ["A ship's horn, a big sign and blue screen edges when a scroll gives a rare (blue) item. It stays until you click it."] =
        "두루마리에서 희귀(파란색) 아이템이 나오면 뱃고동이 울리고 큰 알림이 뜨며 화면 가장자리가 파랗게 변합니다. 클릭할 때까지 유지됩니다.",
    ["RARE!"] = "희귀!",
    ["Click to close"] = "클릭하면 닫힘",
    ["This is only a test."] = "시험일 뿐입니다.",
    ["From %s · scroll %d in the log"] = "출처: %s · 기록의 %d번째 두루마리",
    ["  |cffffd100/comp alarm|r - try the alarm for rare ones"] = "  |cffffd100/comp alarm|r - 희귀 아이템 알림 시험",

    -- registro
    ["Log"] = "기록",
    ["All"] = "전체",
    ["Rare items"] = "희귀",
    ["All time"] = "전체 기간",
    ["Today"] = "오늘",
    ["today"] = "오늘",
    ["since %s"] = "%s부터",
    ["Every scroll"] = "모든 두루마리",
    ["Scrolls that need %s %d"] = "%s %d 필요 두루마리",
    ["%d deciphered"] = "해독 %d장",
    ["%d backfired (%s)"] = "실패 %d번 (%s)",
    ["%d rare (%s)"] = "희귀 %d개 (%s)",
    ["% = out of every 100 scrolls deciphered"] = "% = 해독한 두루마리 100장당",
    ["%d rare in %d scrolls deciphered: 1 in %s"] = "희귀 %d개 / 해독한 두루마리 %d장: %s장당 1개",
    ["Scrolls"] = "두루마리",
    ["What they gave"] = "나온 아이템",
    ["By item"] = "아이템별",
    ["One by one"] = "하나씩",
    ["nothing"] = "없음",
    ["Nothing yet. Decipher a scroll!"] = "아직 없습니다. 두루마리를 해독해 보세요!",
    ["No rare items yet."] = "아직 희귀 아이템이 없습니다.",
    ["%d more (mouse wheel)"] = "%d개 더 있음 (마우스 휠)",
    ["Times: %d · in total: %d"] = "횟수: %d · 합계: %d",
    ["From %s"] = "출처: %s",
    ["%s %d · level %d"] = "%s %d · 레벨 %d",
    ["Clear everything"] = "모두 지우기",
    ["Sure? Click again"] = "정말요? 다시 클릭",
    ["log cleared."] = "기록을 지웠습니다.",
    ["rare! %s from %s"] = "희귀! %s, 출처: %s",
    ["Today: %s, %s"] = "오늘: %s, %s",
    ["%d rare"] = "희귀 %d개",
    ["/comp log: what each scroll gave you."] = "/comp log: 두루마리에서 나온 것.",
    ["the log arrives after restarting the game: a /reload is not enough this time."] =
        "기록은 게임을 다시 시작해야 나옵니다. 이번에는 /reload 로는 부족합니다.",
}

ns.L.zhCN = {
    ["yes"] = "是",
    ["no"] = "否",
    ["none"] = "无",
    ["not found"] = "未找到",
    ["no spell"] = "没有法术",
    ["no scrolls to decipher"] = "没有可解读的卷轴",
    ["%d need %s %d"] = "%d 张需要%s %d",
    ["Requires %s (%d)"] = "需要%s（%d）",
    ["Options"] = "选项",

    ["Left click: decipher the scroll shown."] = "左键点击：解读显示的卷轴。",
    ["The hardest one you can read goes first: it gives the most skill."] = "优先解读你能读的最难的卷轴：它最能提升技能。",
    ["Right click and drag: move the button."] = "右键拖动：移动按钮。",
    ["If it backfires you spend a few seconds as a sheep, and the scroll is kept."] = "如果失败，你会变成几秒钟的羊，卷轴不会丢失。",
    ["/comp options opens the options window."] = "/comp options 打开选项窗口。",
    ["%s not found: every scroll counts, easiest first."] = "未找到%s技能：所有卷轴都计入，从最容易的开始。",
    ["To decipher now"] = "现在可解读",
    ["Need more skill"] = "技能不足",
    ["The next ones open at %s %d."] = "下一批需要%s %d。",

    ["button hidden. |cffffd100/comp|r brings it back."] = "按钮已隐藏。输入 |cffffd100/comp|r 可以找回。",
    ["button shown."] = "按钮已显示。",
    ["button locked."] = "按钮已锁定。",
    ["button loose: move it with the right button."] = "按钮已解锁：用鼠标右键移动。",
    ["button put back."] = "按钮已复位。",
    ["the button will show when combat ends."] = "战斗结束后按钮会显示。",
    ["the button will hide when combat ends."] = "战斗结束后按钮会隐藏。",
    ["this mage does not know %s yet (mage trainer, level 6), so the button stays hidden until then. |cffffd100/comp|r shows it."] =
        "该法师还没有学会%s（法师训练师，6级），因此按钮暂时隐藏。输入 |cffffd100/comp|r 可以显示。",
    ["|cffff5555I cannot find the Comprehend Scroll spell|r. Type |cffffd100/comp status|r and send me what it says."] =
        "|cffff5555找不到解读卷轴的法术|r。请输入 |cffffd100/comp status|r 并把结果发给我。",

    ["status:"] = "状态：",
    ["  spell: %s"] = "  法术：%s",
    ["  next: %s"] = "  下一张：%s",

    ["Show the button"] = "显示按钮",
    ["Lock in place"] = "锁定位置",
    ["Reset position"] = "重置位置",
    ["Diagnosis to chat"] = "诊断信息发到聊天框",
    ["Skill: %d / %d"] = "技能：%d / %d",
    ["Skill not found on this character."] = "该角色没有这项技能。",
    ["%d to decipher now"] = "%d 张现在可解读",
    ["%d waiting for %d"] = "%d 张需要技能 %d",

    ["Gamepad mode (macro)"] = "手柄模式（宏）",
    ["Create macro"] = "创建宏",
    ["Keeps the macro \"%s\" aimed at the next scroll, with the button shown or hidden."] =
        "无论按钮显示还是隐藏，宏“%s”都会指向下一张卷轴。",
    ["Put it on an action bar or bind it to a gamepad button."] = "把它放到动作条上，或绑定到手柄按键。",
    ["\"Create macro\" makes it and puts it on your cursor."] = "“创建宏”会创建它并放到你的鼠标上。",
    ["The addon rewrites it whenever your bags change."] = "每当背包发生变化，插件都会重写它。",
    ["gamepad mode on: the macro \"%s\" follows the next scroll, with the button shown or hidden."] =
        "手柄模式已开启：无论按钮显示还是隐藏，宏“%s”都会跟随下一张卷轴。",
    ["gamepad mode off: the macro \"%s\" does nothing until you turn it back on."] = "手柄模式已关闭：重新开启之前，宏“%s”不起作用。",
    ["turn on gamepad mode first: |cffffd100/comp gamepad|r or the options window."] =
        "请先开启手柄模式：|cffffd100/comp gamepad|r 或选项窗口。",
    ["macro \"%s\" ready and on your cursor: drop it on an action bar. It is also in /macro."] =
        "宏“%s”已就绪并在鼠标上：把它放到动作条上。也可以在 /macro 中找到。",
    ["macros cannot be made in combat."] = "战斗中无法创建宏。",
    ["no free macro slots: delete one in /macro and try again."] = "没有空余的宏栏位：请在 /macro 中删除一个再试。",
    ["the game did not let me make the macro: %s"] = "游戏不允许创建宏：%s",

    ["commands:"] = "命令：",
    ["  |cffffd100/comp options|r - open the options window"] = "  |cffffd100/comp options|r - 打开选项窗口",
    ["  |cffffd100/comp|r - show or hide the button"] = "  |cffffd100/comp|r - 显示或隐藏按钮",
    ["  |cffffd100/comp lock|r / |cffffd100reset|r - fix and reposition the button"] =
        "  |cffffd100/comp lock|r / |cffffd100reset|r - 锁定和复位按钮",
    ["  |cffffd100/comp gamepad|r - gamepad mode: a macro that follows the next scroll"] =
        "  |cffffd100/comp gamepad|r - 手柄模式：跟随下一张卷轴的宏",
    ["  |cffffd100/comp macro|r - make that macro and put it on your cursor"] =
        "  |cffffd100/comp macro|r - 创建该宏并放到鼠标上",
    ["  |cffffd100/comp status|r - diagnosis"] = "  |cffffd100/comp status|r - 诊断",
    ["  |cffffd100/comp log|r - what each scroll gave you, by tier"] = "  |cffffd100/comp log|r - 按等级查看每张卷轴给了什么",

    -- minimapa
    ["Minimap button"] = "小地图按钮",
    ["Click: show or hide the button"] = "点击：显示或隐藏按钮",
    ["Right click: options"] = "右键点击：选项",
    ["Drag: move it around the minimap"] = "拖动：沿小地图移动",
    ["minimap button shown."] = "小地图按钮已显示。",
    ["minimap button hidden. |cffffd100/comp minimap|r brings it back."] =
        "小地图按钮已隐藏。输入 |cffffd100/comp minimap|r 可以找回。",
    ["  |cffffd100/comp minimap|r - show or hide the minimap button"] = "  |cffffd100/comp minimap|r - 显示或隐藏小地图按钮",

    -- alarma
    ["Alarm on a rare one"] = "精良物品警报",
    ["Try it"] = "测试",
    ["A ship's horn, a big sign and blue screen edges when a scroll gives a rare (blue) item. It stays until you click it."] =
        "当卷轴给出精良（蓝色）物品时，会响起船笛、显示大标牌，屏幕边缘变蓝。点击后才会消失。",
    ["RARE!"] = "精良！",
    ["Click to close"] = "点击关闭",
    ["This is only a test."] = "这只是测试。",
    ["From %s · scroll %d in the log"] = "来自 %s · 记录中的第 %d 张卷轴",
    ["  |cffffd100/comp alarm|r - try the alarm for rare ones"] = "  |cffffd100/comp alarm|r - 测试精良物品警报",

    -- registro
    ["Log"] = "记录",
    ["All"] = "全部",
    ["Rare items"] = "精良",
    ["All time"] = "全部时间",
    ["Today"] = "今天",
    ["today"] = "今天",
    ["since %s"] = "自 %s 起",
    ["Every scroll"] = "所有卷轴",
    ["Scrolls that need %s %d"] = "需要%s %d 的卷轴",
    ["%d deciphered"] = "已解读 %d 张",
    ["%d backfired (%s)"] = "失败 %d 次（%s）",
    ["%d rare (%s)"] = "精良 %d 件（%s）",
    ["% = out of every 100 scrolls deciphered"] = "% = 每解读 100 张卷轴",
    ["%d rare in %d scrolls deciphered: 1 in %s"] = "精良 %d 件，共解读 %d 张卷轴：每 %s 张 1 件",
    ["Scrolls"] = "卷轴",
    ["What they gave"] = "获得的物品",
    ["By item"] = "按物品",
    ["One by one"] = "逐个",
    ["nothing"] = "无",
    ["Nothing yet. Decipher a scroll!"] = "还没有记录。去解读一张卷轴吧！",
    ["No rare items yet."] = "还没有精良物品。",
    ["%d more (mouse wheel)"] = "还有 %d 项（鼠标滚轮）",
    ["Times: %d · in total: %d"] = "次数：%d · 总数：%d",
    ["From %s"] = "来自 %s",
    ["%s %d · level %d"] = "%s %d · 等级 %d",
    ["Clear everything"] = "全部清除",
    ["Sure? Click again"] = "确定？再点一次",
    ["log cleared."] = "记录已清除。",
    ["rare! %s from %s"] = "精良！%s，来自 %s",
    ["Today: %s, %s"] = "今天：%s，%s",
    ["%d rare"] = "精良 %d 件",
    ["/comp log: what each scroll gave you."] = "/comp log：每张卷轴给了你什么。",
    ["the log arrives after restarting the game: a /reload is not enough this time."] =
        "记录功能需要重启游戏后才能使用：这次只用 /reload 不够。",
}

ns.L.zhTW = {
    ["yes"] = "是",
    ["no"] = "否",
    ["none"] = "無",
    ["not found"] = "找不到",
    ["no spell"] = "沒有法術",
    ["no scrolls to decipher"] = "沒有可解讀的卷軸",
    ["%d need %s %d"] = "%d 張需要%s %d",
    ["Requires %s (%d)"] = "需要%s（%d）",
    ["Options"] = "選項",

    ["Left click: decipher the scroll shown."] = "左鍵點擊：解讀顯示的卷軸。",
    ["The hardest one you can read goes first: it gives the most skill."] = "優先解讀你能讀的最難的卷軸：它最能提升技能。",
    ["Right click and drag: move the button."] = "右鍵拖曳：移動按鈕。",
    ["If it backfires you spend a few seconds as a sheep, and the scroll is kept."] = "如果失敗，你會變成幾秒鐘的羊，卷軸不會遺失。",
    ["/comp options opens the options window."] = "/comp options 開啟選項視窗。",
    ["%s not found: every scroll counts, easiest first."] = "找不到%s技能：所有卷軸都計入，從最容易的開始。",
    ["To decipher now"] = "現在可解讀",
    ["Need more skill"] = "技能不足",
    ["The next ones open at %s %d."] = "下一批需要%s %d。",

    ["button hidden. |cffffd100/comp|r brings it back."] = "按鈕已隱藏。輸入 |cffffd100/comp|r 可以找回。",
    ["button shown."] = "按鈕已顯示。",
    ["button locked."] = "按鈕已鎖定。",
    ["button loose: move it with the right button."] = "按鈕已解鎖：用滑鼠右鍵移動。",
    ["button put back."] = "按鈕已復位。",
    ["the button will show when combat ends."] = "戰鬥結束後按鈕會顯示。",
    ["the button will hide when combat ends."] = "戰鬥結束後按鈕會隱藏。",
    ["this mage does not know %s yet (mage trainer, level 6), so the button stays hidden until then. |cffffd100/comp|r shows it."] =
        "這個法師還沒有學會%s（法師訓練師，6級），所以按鈕暫時隱藏。輸入 |cffffd100/comp|r 可以顯示。",
    ["|cffff5555I cannot find the Comprehend Scroll spell|r. Type |cffffd100/comp status|r and send me what it says."] =
        "|cffff5555找不到解讀卷軸的法術|r。請輸入 |cffffd100/comp status|r 並把結果傳給我。",

    ["status:"] = "狀態：",
    ["  spell: %s"] = "  法術：%s",
    ["  next: %s"] = "  下一張：%s",

    ["Show the button"] = "顯示按鈕",
    ["Lock in place"] = "鎖定位置",
    ["Reset position"] = "重設位置",
    ["Diagnosis to chat"] = "診斷資訊傳到聊天視窗",
    ["Skill: %d / %d"] = "技能：%d / %d",
    ["Skill not found on this character."] = "這個角色沒有這項技能。",
    ["%d to decipher now"] = "%d 張現在可解讀",
    ["%d waiting for %d"] = "%d 張需要技能 %d",

    ["Gamepad mode (macro)"] = "手把模式（巨集）",
    ["Create macro"] = "建立巨集",
    ["Keeps the macro \"%s\" aimed at the next scroll, with the button shown or hidden."] =
        "無論按鈕顯示或隱藏，巨集「%s」都會指向下一張卷軸。",
    ["Put it on an action bar or bind it to a gamepad button."] = "把它放到快捷列上，或綁定到手把按鍵。",
    ["\"Create macro\" makes it and puts it on your cursor."] = "「建立巨集」會建立它並放到你的滑鼠上。",
    ["The addon rewrites it whenever your bags change."] = "每當背包有變化，插件都會重寫它。",
    ["gamepad mode on: the macro \"%s\" follows the next scroll, with the button shown or hidden."] =
        "手把模式已開啟：無論按鈕顯示或隱藏，巨集「%s」都會跟隨下一張卷軸。",
    ["gamepad mode off: the macro \"%s\" does nothing until you turn it back on."] = "手把模式已關閉：重新開啟之前，巨集「%s」不會有作用。",
    ["turn on gamepad mode first: |cffffd100/comp gamepad|r or the options window."] =
        "請先開啟手把模式：|cffffd100/comp gamepad|r 或選項視窗。",
    ["macro \"%s\" ready and on your cursor: drop it on an action bar. It is also in /macro."] =
        "巨集「%s」已就緒並在滑鼠上：把它放到快捷列上。也可以在 /macro 中找到。",
    ["macros cannot be made in combat."] = "戰鬥中無法建立巨集。",
    ["no free macro slots: delete one in /macro and try again."] = "沒有空的巨集欄位：請在 /macro 中刪除一個再試。",
    ["the game did not let me make the macro: %s"] = "遊戲不允許建立巨集：%s",

    ["commands:"] = "指令：",
    ["  |cffffd100/comp options|r - open the options window"] = "  |cffffd100/comp options|r - 開啟選項視窗",
    ["  |cffffd100/comp|r - show or hide the button"] = "  |cffffd100/comp|r - 顯示或隱藏按鈕",
    ["  |cffffd100/comp lock|r / |cffffd100reset|r - fix and reposition the button"] =
        "  |cffffd100/comp lock|r / |cffffd100reset|r - 鎖定和復位按鈕",
    ["  |cffffd100/comp gamepad|r - gamepad mode: a macro that follows the next scroll"] =
        "  |cffffd100/comp gamepad|r - 手把模式：跟隨下一張卷軸的巨集",
    ["  |cffffd100/comp macro|r - make that macro and put it on your cursor"] =
        "  |cffffd100/comp macro|r - 建立該巨集並放到滑鼠上",
    ["  |cffffd100/comp status|r - diagnosis"] = "  |cffffd100/comp status|r - 診斷",
    ["  |cffffd100/comp log|r - what each scroll gave you, by tier"] = "  |cffffd100/comp log|r - 依等級查看每張卷軸給了什麼",

    -- minimapa
    ["Minimap button"] = "小地圖按鈕",
    ["Click: show or hide the button"] = "點擊：顯示或隱藏按鈕",
    ["Right click: options"] = "右鍵點擊：選項",
    ["Drag: move it around the minimap"] = "拖曳：沿小地圖移動",
    ["minimap button shown."] = "小地圖按鈕已顯示。",
    ["minimap button hidden. |cffffd100/comp minimap|r brings it back."] =
        "小地圖按鈕已隱藏。輸入 |cffffd100/comp minimap|r 可以找回。",
    ["  |cffffd100/comp minimap|r - show or hide the minimap button"] = "  |cffffd100/comp minimap|r - 顯示或隱藏小地圖按鈕",

    -- alarma
    ["Alarm on a rare one"] = "精良物品警報",
    ["Try it"] = "測試",
    ["A ship's horn, a big sign and blue screen edges when a scroll gives a rare (blue) item. It stays until you click it."] =
        "當卷軸給出精良（藍色）物品時，會響起船笛、顯示大標牌，螢幕邊緣變藍。點擊後才會消失。",
    ["RARE!"] = "精良！",
    ["Click to close"] = "點擊關閉",
    ["This is only a test."] = "這只是測試。",
    ["From %s · scroll %d in the log"] = "來自 %s · 記錄中的第 %d 張卷軸",
    ["  |cffffd100/comp alarm|r - try the alarm for rare ones"] = "  |cffffd100/comp alarm|r - 測試精良物品警報",

    -- registro
    ["Log"] = "記錄",
    ["All"] = "全部",
    ["Rare items"] = "精良",
    ["All time"] = "全部時間",
    ["Today"] = "今天",
    ["today"] = "今天",
    ["since %s"] = "自 %s 起",
    ["Every scroll"] = "所有卷軸",
    ["Scrolls that need %s %d"] = "需要%s %d 的卷軸",
    ["%d deciphered"] = "已解讀 %d 張",
    ["%d backfired (%s)"] = "失敗 %d 次（%s）",
    ["%d rare (%s)"] = "精良 %d 件（%s）",
    ["% = out of every 100 scrolls deciphered"] = "% = 每解讀 100 張卷軸",
    ["%d rare in %d scrolls deciphered: 1 in %s"] = "精良 %d 件，共解讀 %d 張卷軸：每 %s 張 1 件",
    ["Scrolls"] = "卷軸",
    ["What they gave"] = "獲得的物品",
    ["By item"] = "依物品",
    ["One by one"] = "逐個",
    ["nothing"] = "無",
    ["Nothing yet. Decipher a scroll!"] = "還沒有記錄。去解讀一張卷軸吧！",
    ["No rare items yet."] = "還沒有精良物品。",
    ["%d more (mouse wheel)"] = "還有 %d 項（滑鼠滾輪）",
    ["Times: %d · in total: %d"] = "次數：%d · 總數：%d",
    ["From %s"] = "來自 %s",
    ["%s %d · level %d"] = "%s %d · 等級 %d",
    ["Clear everything"] = "全部清除",
    ["Sure? Click again"] = "確定？再點一次",
    ["log cleared."] = "記錄已清除。",
    ["rare! %s from %s"] = "精良！%s，來自 %s",
    ["Today: %s, %s"] = "今天：%s，%s",
    ["%d rare"] = "精良 %d 件",
    ["/comp log: what each scroll gave you."] = "/comp log：每張卷軸給了你什麼。",
    ["the log arrives after restarting the game: a /reload is not enough this time."] =
        "記錄功能需要重新啟動遊戲後才能使用：這次只用 /reload 不夠。",
}
