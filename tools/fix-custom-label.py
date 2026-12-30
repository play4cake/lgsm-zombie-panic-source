#!/usr/bin/env python3
"""EN: Removes the false "Custom" label from a vanilla ZPS 3.3.1 server (build 3188).

The game reads a flag that it never initialised (gamerules + 0x332, "auto balance blocked").
If random memory there is not zero, the server browser shows "ZPS 3.3.1 Custom" for a clean server.
This script changes one byte in serverfiles/zps/bin/server_srv.so: the jump that depends on
that flag becomes unconditional. The other "Custom" checks (addons, custom settings) still work.

It only touches the one build it knows, checked by SHA-256. Any other build is left alone.

The label is cosmetic: achievements do not depend on it.

Usage:  fix-custom-label.py <path to server_srv.so>      prints OK, PATCHED or WARN
RU: Убирает ложную метку "Custom" с сервера vanilla ZPS 3.3.1 (сборка 3188).

Игра читает флаг, которому не задала начальное значение (gamerules + 0x332, "auto balance blocked").
Если в памяти там случайно не ноль, список серверов показывает "ZPS 3.3.1 Custom" и у чистого сервера.
Скрипт меняет один байт в serverfiles/zps/bin/server_srv.so: переход, который зависит от
этого флага, становится безусловным. Остальные проверки "Custom" (addons, свои настройки) работают.

Скрипт трогает только одну известную ему сборку, проверяя её по SHA-256. Любую другую не меняет.

Метка ни на что не влияет: достижения от неё не зависят.

Запуск:  fix-custom-label.py <путь к server_srv.so>      выводит OK, PATCHED или WARN
"""
import hashlib
import os
import shutil
import sys

ORIGINAL = "a125654c1d3616b456097bb65fa91be25bebfd51d448be32529ca0ebcb4f7b08"
PATCHED = "45444c60b81354abb44c104032dff851c1b325ace538acb0e5afc6daf7348229"
OFFSET = 0x5AE115
CONTEXT = bytes.fromhex("80bb320300000074ae")  # cmp byte [ebx+0x332], 0 ; je · сравнение байта [ebx+0x332] с 0 ; je

if len(sys.argv) != 2:
    lang = os.environ.get("LC_ALL") or os.environ.get("LC_MESSAGES") or os.environ.get("LANG") or ""
    en, ru = __doc__.split("\nRU: ")
    sys.exit(ru if lang.startswith("ru") else en[4:])
path = sys.argv[1]
with open(path, "rb") as f:
    data = bytearray(f.read())
digest = hashlib.sha256(data).hexdigest()

if digest == PATCHED:
    print("OK: already patched")
    sys.exit(0)
if digest != ORIGINAL or bytes(data[OFFSET:OFFSET + len(CONTEXT)]) != CONTEXT:
    print(f"WARN: unknown server_srv.so build (sha256 {digest[:16]}...), not changed")
    sys.exit(0)

data[OFFSET + 7] = 0xEB  # je -> jmp · переход je -> jmp
if hashlib.sha256(data).hexdigest() != PATCHED:
    sys.exit("ERROR: unexpected result, nothing was written")
# EN: O_EXCL: never write through a file or link that is already there. The path stays relative on
#   purpose: setup.sh runs this as the game's user, who may not be able to read the parent folders.
# RU: O_EXCL: никогда не писать в уже существующий файл или ссылку. Путь намеренно остаётся
#   относительным: setup.sh запускает скрипт от пользователя игры, а у него может не быть доступа к папкам выше.
tmp = f"{path}.tmp{os.getpid()}"
fd = os.open(tmp, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
try:
    with os.fdopen(fd, "wb") as f:
        f.write(data)
    shutil.copymode(path, tmp)
    os.replace(tmp, path)
except BaseException:
    os.unlink(tmp)
    raise
print("PATCHED: the false Custom label is gone after a restart")
