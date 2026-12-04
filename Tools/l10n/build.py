#!/usr/bin/env python3
"""Genera Resources/<lingua>.lproj/Localizable.strings per NineHA.

- estrae le chiavi NL(@"...") dai sorgenti;
- segnala chiavi senza traduzione e traduzioni non più usate;
- verifica che i segnaposto (%@, %ld, %lu, %%) coincidano;
- scrive plist binari, letti direttamente da NSBundle su iOS 9.
"""
import glob, os, plistlib, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from translations import T

LANGUAGES = ["en", "fr", "de", "es"]
CALL = re.compile(r'NL\(\s*@"((?:[^"\\]|\\.)*)"((?:\s*"(?:[^"\\]|\\.)*")*)\s*\)')
PIECE = re.compile(r'"((?:[^"\\]|\\.)*)"')
FORMAT = re.compile(r'%(?:%|[0-9]*l{0,2}[@dusxf])')

def unescape(text):
    return re.sub(r'\\(.)', lambda m: {'n': '\n', 't': '\t'}.get(m.group(1), m.group(1)), text)

def source_keys():
    keys = []
    for path in [os.path.join(ROOT, "main.m")] + sorted(glob.glob(os.path.join(ROOT, "Sources", "*.m"))):
        text = open(path, encoding="utf-8").read()
        for match in CALL.finditer(text):
            key = match.group(1) + "".join(PIECE.findall(match.group(2)))
            if key not in keys:
                keys.append(key)
    return keys

def main():
    keys = source_keys()
    problems = 0

    missing = [k for k in keys if k not in T]
    unused = [k for k in T if k not in keys]
    for k in missing:
        print("MANCA traduzione:", k); problems += 1
    for k in unused:
        print("non usata:", k)

    for key, values in T.items():
        if len(values) != len(LANGUAGES):
            print("numero lingue errato:", key); problems += 1
            continue
        expected = sorted(FORMAT.findall(key))
        for language, value in zip(LANGUAGES, values):
            if sorted(FORMAT.findall(value)) != expected:
                print("segnaposto diversi [%s]: %s -> %s" % (language, key, value)); problems += 1

    if problems:
        sys.exit("%d problemi: file non generati" % problems)

    for index, language in enumerate(LANGUAGES):
        table = {unescape(k): unescape(T[k][index]) for k in keys}
        write(language, table)
    write("it", {})   # l'italiano usa le chiavi stesse
    print("ok: %d chiavi, lingue it + %s" % (len(keys), ", ".join(LANGUAGES)))

def write(language, table):
    folder = os.path.join(ROOT, "Resources", language + ".lproj")
    os.makedirs(folder, exist_ok=True)
    with open(os.path.join(folder, "Localizable.strings"), "wb") as handle:
        plistlib.dump(table, handle, fmt=plistlib.FMT_BINARY)

if __name__ == "__main__":
    main()
