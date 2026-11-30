#!/usr/bin/env python3
"""Печатает фильтр dotnet test для одного шарда интеграционных тестов.

Использование: shard_tests.py <номер шарда> <всего шардов>
Классы делятся по хэшу имени, поэтому состав шарда не зависит от порядка файлов.
"""
import glob
import re
import sys
import zlib

shard, total = int(sys.argv[1]), int(sys.argv[2])
if not 0 <= shard < total:
    sys.exit("shard должен быть в диапазоне 0..total-1")

classes = set()
for path in glob.glob("Content.IntegrationTests/**/*.cs", recursive=True):
    with open(path, encoding="utf-8-sig") as f:
        text = f.read()
    classes.update(re.findall(r"\bclass\s+([A-Za-z_]\w*)", text))

mine = sorted(c for c in classes if zlib.crc32(c.encode()) % total == shard)
if not mine:
    sys.exit("пустой шард, проверь Content.IntegrationTests")

print("|".join(f"FullyQualifiedName~.{c}." for c in mine))
