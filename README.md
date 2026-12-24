# Comprehension Forever

**A button that always points at the next untranslated scroll your Comprehension can read.**

On WoW Forever, mages decipher untranslated scrolls with **Comprehend Scroll**
to raise Comprehension and to get imbues, familiars and the scrolls that turn
some weapons into mage-only weapons, like the Blade of Silverlaine into the
Coldflame Saber. Doing it by hand means: cast the spell, find the scroll in
your bags, click it, and check whether your skill is high enough. Every
single time.

Comprehension Forever collapses that into one click. The button shows the next
scroll it will decipher, and re-aims itself the moment the previous one is
gone.

## One click per scroll, and why it cannot be fewer

The game stops addons from casting spells on items on their own: only a real
click from you can do it. What *can* be removed is the hunting and the aiming.
The button carries a ready-made `/cast Comprehend Scroll` + `/use <bag> <slot>`
pointed at the next scroll, and rebuilds it after every change to your bags.

## Features

- **Knows which scrolls you can read.** Each untranslated scroll needs some
  Comprehension: 1, 15, 50 or 175. The addon reads your skill and only offers
  the ones you can read now. The others wait, and the button tells you how
  many there are and what skill opens them.
- **The best scroll first.** Of the scrolls you can read, the hardest goes
  first: it is the one that still gives skill when the easier ones stop.
- **Counter and skill.** The number on the button is how many you can read
  now. Under it, the scroll's name and your Comprehension, such as 47/300.
- **Only for mages.** On other classes the button stays hidden. A mage who has
  not learned Comprehend Scroll yet (mage trainer, level 6) gets one notice,
  and the button turns up by itself once the spell is learned. Hide or show it
  yourself and that choice is remembered for that character.
- **Gamepad and macros.** One option keeps a macro called *Comp. Forever*
  aimed at the next scroll, for an action bar or a gamepad button, with the
  button shown or hidden.
- **Combat-safe.** The game forbids changing, showing, hiding or moving a
  secure button mid-fight, so whatever you ask for then is applied as soon as
  you leave combat.
- **Movable and lockable.** Right-click drag to move it.
- **A minimap button.** Left click shows or hides the button, right click opens
  the options, and dragging moves it around the minimap. It only turns up on
  characters who know Comprehend Scroll, and it can be switched off.
- **A log of what each scroll gives.** Every decipher is written down: which
  scroll went, what came out and how many. `/comp log` shows it by tier (the
  scrolls that need 1, 15, 50 or 175), with how often each reward drops out of
  every 100 scrolls, today or since you started. Rare (blue) and better
  rewards get their own tab, one by one with date and scroll, and a line in
  chat the moment they drop.
- **An alarm you cannot miss.** When a scroll gives a rare item, such as the
  Scroll of the Saber, a ship's horn sounds, a big sign shows what it is and
  the screen edges flash blue until you click. There is a switch in the
  options, and `/comp alarm` tries it.
- **A diagnosis command**, `/comp status`, for when something misbehaves.

If a decipher backfires you spend a few seconds as a sheep. The scroll is not
lost, and the button stays on it.

## Commands

Responds to `/comp` and `/comprehension`. The commands are English on every
client; only the explanations are translated.

| Command | What it does |
| --- | --- |
| `/comp` | Show or hide the button, remembered per character |
| `/comp options` | Open the options window (also the gear on the button) |
| `/comp lock` / `/comp reset` | Fix the button in place, or put it back |
| `/comp minimap` | Show or hide the minimap button |
| `/comp gamepad` | Gamepad mode: a macro that follows the next scroll |
| `/comp macro` | Make that macro if missing and put it on your cursor |
| `/comp log` | Open the log: what each scroll gave, by tier, and every blue |
| `/comp alarm` | Try the alarm for rare items |
| `/comp status` | Report what the addon can see, for diagnosis |

## How it knows

The client marks every untranslated scroll as needing the Comprehension skill
(skill line 3012) at a given rank. The game does not hand that to addons
without reading tooltips, so the list ships with the addon in `Scrolls.lua`,
generated from the client data with `herramientas/actualizar_datos.py`. Run
it after each patch.

Scrolls are identified by item ID and the spell by its ID, never by name, so
the addon works on any client language. The one thing the game only gives by
name is your skill, so `Scrolls.lua` also carries the name of Comprehension in
every client language. If a skill header is folded in your skills window, the
addon unfolds it for a moment to read the skill and folds it back.

## How the log knows what a scroll gave

The game keeps no record of deciphers, so the log counts from the moment the
addon starts writing it down. Comprehend Scroll is instant, but all it does is
start a second spell that takes five seconds, and the scroll is only spent when
that one ends. So the addon does not go by time: from the moment you cast, it
watches your bags. When a scroll goes missing, that is the one you deciphered,
and whatever arrives with it (in the chat's loot lines, in a loot window or
simply in your bags) is what it gave. A backfire is told by the sheep spell
itself. If you move and the cast breaks, nothing is written.

Each decipher is one short line per character in the saved variables, with the
time, your level and your Comprehension, so the totals can be split by day.

## Languages

English, Spanish (Spain and Mexico), German, French, Italian, Portuguese
(European), Russian, Korean, and Simplified and Traditional Chinese.
Translations live in `Locales.lua`, one block per language; anything missing
there shows in English.

## Installation

1. Extract the `ComprehensionForever` folder into
   `World of Warcraft\_forever_\Interface\AddOns\`
2. Restart the game completely: a reload is not enough for a new addon.
3. Make sure it is ticked in the AddOns list on the character screen.

## Testing

`lua5.1 herramientas/prueba_boton.lua` loads the addon against a simulated
game API and checks which scroll the button points at for different skills,
folded skill headers, combat, hidden buttons and the gamepad macro.

## License

MIT, see [LICENSE](LICENSE).
