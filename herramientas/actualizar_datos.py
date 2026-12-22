#!/usr/bin/env python3
"""Regenera Scrolls.lua con las tablas del cliente (wago.tools).

  python3 herramientas/actualizar_datos.py              # build instalada (.build.info)
  python3 herramientas/actualizar_datos.py 1.60.1.71542

Hacerlo tras cada parche:
  * Los pergaminos sin traducir son los objetos que piden la habilidad Comprension (3012) en
    RequiredSkill de ItemSparse; RequiredSkillRank es lo que hace falta para leerlos. La API del
    juego no da ese requisito sin leer la ventanita, asi que va en una tabla.
  * El nombre de la habilidad en cada idioma (SkillLine), para encontrarla en GetSkillLineInfo,
    que solo da el nombre traducido.
"""

import csv
import io
import os
import sys
import urllib.request

AQUI = os.path.dirname(os.path.abspath(__file__))
ADDON = os.path.join(AQUI, "..", "ComprehensionForever")
WOW = os.path.expanduser("~/Games/battlenet/drive_c/Program Files (x86)/World of Warcraft")
URL = "https://wago.tools/db2/{tabla}/csv?build={build}"

COMPRENSION = 3012
IDIOMAS = ["enUS", "esES", "esMX", "deDE", "frFR", "itIT", "ptBR", "ruRU", "koKR", "zhCN", "zhTW"]


def build_instalada():
    with open(os.path.join(WOW, ".build.info"), encoding="utf-8") as f:
        filas = list(csv.reader(f, delimiter="|"))
    columnas = [c.split("!")[0] for c in filas[0]]
    versiones = [dict(zip(columnas, fila)).get("Version", "") for fila in filas[1:]]
    forever = [v for v in versiones if v.startswith("1.")]
    if not forever:
        sys.exit("no encuentro la build de Forever en .build.info; pasala a mano")
    return max(forever, key=lambda v: [int(x) for x in v.split(".")])


def tabla(nombre, build, idioma=None):
    url = URL.format(tabla=nombre, build=build)
    if idioma and idioma != "enUS":
        url += f"&locale={idioma}"
    # sin un User-Agent propio wago.tools responde 403
    peticion = urllib.request.Request(url, headers={"User-Agent": "comprehension-forever/1.0"})
    with urllib.request.urlopen(peticion, timeout=300) as r:
        texto = r.read().decode("utf-8-sig")
    filas = list(csv.DictReader(io.StringIO(texto)))
    if not filas:
        sys.exit(f"wago.tools no tiene {nombre} ({idioma or 'enUS'}) para la build {build}")
    return filas


def lua_texto(texto):
    return '"' + texto.replace("\\", "\\\\").replace('"', '\\"') + '"'


def main():
    build = sys.argv[1] if len(sys.argv) > 1 else build_instalada()
    print(f"build {build}")

    pergaminos = []
    for fila in tabla("ItemSparse", build):
        if int(fila["RequiredSkill"]) == COMPRENSION:
            pergaminos.append((int(fila["RequiredSkillRank"]), int(fila["ID"]), fila["Display_lang"]))
    if not pergaminos:
        sys.exit("ningun objeto pide Comprension: ha cambiado algo, revisalo a mano")
    pergaminos.sort()

    nombres = {}
    for idioma in IDIOMAS:
        for fila in tabla("SkillLine", build, idioma):
            if int(fila["ID"]) == COMPRENSION and fila["DisplayName_lang"]:
                nombres[idioma] = fila["DisplayName_lang"]
        if idioma not in nombres:
            print(f"OJO: sin nombre de la habilidad en {idioma}")

    with open(os.path.join(ADDON, "Scrolls.lua"), "w", encoding="utf-8", newline="\n") as f:
        f.write("-- Pergaminos sin traducir: los objetos que piden la habilidad Comprension (3012),\n")
        f.write("-- con el rango que hace falta para leerlos (RequiredSkillRank de ItemSparse).\n")
        f.write(f"-- Generado por herramientas/actualizar_datos.py con la build {build}: no tocar a mano.\n\n")
        f.write("local _, ns = ...\n\n")
        f.write(f"ns.SKILL_LINE = {COMPRENSION}\n\n")
        f.write("ns.scrolls = {\n")
        for rango, item, nombre in pergaminos:
            f.write(f"    [{item}] = {rango},{' ' * (4 - len(str(rango)))}-- {nombre}\n")
        f.write("}\n\n")
        f.write("-- el nombre de la habilidad en cada idioma: GetSkillLineInfo solo da el traducido\n")
        f.write("ns.skillNames = {\n")
        for idioma in IDIOMAS:
            if idioma in nombres:
                f.write(f"    {idioma} = {lua_texto(nombres[idioma])},\n")
        f.write("}\n")
    print(f"Scrolls.lua: {len(pergaminos)} pergaminos, nombre de la habilidad en {len(nombres)} idiomas")


if __name__ == "__main__":
    main()
