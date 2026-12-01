#!/usr/bin/env python3
"""Disegna l'icona 1024x1024 (alba + nota musicale) in PNG senza librerie esterne.
uso: make_icon.py <output.png>"""
import struct
import sys
import zlib

S = 1024
TOP, BOT = (255, 138, 76), (122, 46, 142)
SUN, SEA, NOTE = (255, 214, 102), (46, 22, 72), (30, 215, 96)


def inside_note(x, y):
    if ((x - 450) / 70) ** 2 + ((y - 385) / 55) ** 2 <= 1:  # testa
        return True
    if 488 <= x <= 528 and 150 <= y <= 390:  # gambo
        return True
    if 528 <= x <= 680:  # bandiera
        t = (x - 528) / 152
        return 150 + 60 * t <= y <= 215 + 55 * t
    return False


def pixel(x, y):
    if inside_note(x, y):
        return NOTE
    if y >= 690:
        for i, yy in enumerate((730, 790, 850)):
            if yy <= y <= yy + 18 and 180 + i * 60 <= x <= 844 - i * 60:
                return SUN
        return SEA
    if (x - 512) ** 2 + (y - 660) ** 2 <= 240 ** 2:
        return SUN
    t = y / S
    return tuple(int(TOP[i] * (1 - t) + BOT[i] * t) for i in range(3))


rows = bytearray()
for y in range(S):
    rows.append(0)
    for x in range(S):
        rows.extend(pixel(x, y))


def chunk(tag, data):
    return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)


png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", S, S, 8, 2, 0, 0, 0))
png += chunk(b"IDAT", zlib.compress(bytes(rows), 9)) + chunk(b"IEND", b"")
open(sys.argv[1], "wb").write(png)
