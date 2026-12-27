import hashlib
import json
import os

import pytest

from cashsolo import auth
from cashsolo.cli import Paths, backup, lock, main, system_root
from cashsolo.config import Fault
from cashsolo.db import db, migrate


def test_cli_identity(capsys):
    with pytest.raises(SystemExit) as exit_info:
        main(["--help"])
    assert exit_info.value.code == 0
    help_text = capsys.readouterr().out
    assert "usage: cashsolo " in help_text
    assert "CashSolo · BCH Solo Mining" in help_text
    assert system_root().name == ("CashSolo" if os.name == "nt" else "cashsolo")


def test_maintenance(tmp_path):
    root = tmp_path / "data"
    assert main(["--dev-dir", str(root), "initialize"]) == 0
    p = Paths(root)
    assert Paths(root, True).key == p.key
    for file in ("core/core.db", "core/stats.db", "web/web.db"):
        migrate(root / file)
    path = root / "web/web.db"
    code = auth.issue(path)
    assert auth.issue(path) != code
    with db(path) as d:
        with pytest.raises(Fault):
            auth.verify(d, code)
    dest = tmp_path / "backup"
    with lock(root, "web"):
        with pytest.raises(Fault):
            backup(p, dest)
    backup(p, dest)
    manifest = json.loads((dest / "manifest.json").read_text())
    assert len(manifest["files"]) == 5
    for name, data in manifest["files"].items():
        assert hashlib.sha256((dest / name).read_bytes()).hexdigest() == data["sha256"]
    p.bootstrap.write_text(p.bootstrap.read_text().replace("127.0.0.1", "0.0.0.0"))
    with pytest.raises(ValueError):
        Paths(root)
