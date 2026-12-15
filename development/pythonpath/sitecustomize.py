from pathlib import Path
import re
import sys

apps_dir = Path("/home/frappe/frappe-bench/apps")
allowlist = Path("/opt/development/approved-apps.txt")

if not allowlist.is_file():
    raise RuntimeError(f"Approved apps list is missing: {allowlist}")

for raw_name in allowlist.read_text(encoding="utf-8").splitlines():
    name = raw_name.strip()
    if not name or name.startswith("#"):
        continue
    if not re.fullmatch(r"[A-Za-z0-9_]+", name):
        raise RuntimeError(f"Invalid app name in {allowlist}: {name!r}")

    app_dir = apps_dir / name
    if not app_dir.exists():
        continue
    if not (app_dir / "pyproject.toml").is_file():
        raise RuntimeError(f"Approved app has no pyproject.toml: {app_dir}")
    sys.path.insert(0, str(app_dir))
