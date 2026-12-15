#!/usr/bin/env python3
"""Install or remove Report-Maker's Typst packages in the active package path."""

import argparse
import json
import shutil
import subprocess
import sys
import tempfile
import tomllib
from pathlib import Path

from report_tools import default_package_root, package_info


def report_packages() -> list[tuple[str, str, Path | None]]:
    assets = Path(__file__).resolve().parents[1] / "assets"
    packages: list[tuple[str, str, Path | None]] = []
    for name in ("gost-table", "tituls"):
        source = assets / name
        manifest = tomllib.loads((source / "typst.toml").read_text(encoding="utf-8"))
        packages.append((name, manifest["package"]["version"], source))
    packages.extend([("modern-g7-32", "0.2.0", None), ("cetz", "0.5.3", None)])
    return packages


def install_package(root: Path, cache: Path, name: str, version: str, source: Path | None = None) -> None:
    target = root / name / version
    valid, message = package_info(root, name, version)
    if valid:
        print(message)
        return
    if target.exists() or target.is_symlink():
        raise RuntimeError(f"Existing Typst package at {target}: {message}")

    target.parent.mkdir(parents=True, exist_ok=True)
    try:
        if source is not None:
            target.symlink_to(source, target_is_directory=True)
        else:
            uri = f"@preview/{name}:{version}"
            subprocess.run(["typst", "eval", f'{{ import "{uri}"; none }}'], check=True, stdout=subprocess.DEVNULL)
            preview = cache / name / version
            available, _ = package_info(root.parent / "preview", name, version)
            if available:
                preview = root.parent / "preview" / name / version
            available, message = package_info(preview.parents[1], name, version)
            if not available:
                raise RuntimeError(message)
            with tempfile.TemporaryDirectory(prefix=f".{name}-", dir=target.parent) as temp_dir:
                staged = shutil.copytree(preview, Path(temp_dir) / version)
                staged.rename(target)
    except OSError:
        if not package_info(root, name, version)[0]:
            raise

    valid, message = package_info(root, name, version)
    if not valid:
        raise RuntimeError(message)
    print(message)


def remove_packages(root: Path, packages: list[tuple[str, str, Path | None]]) -> None:
    targets = []
    for name, version, source in packages:
        target = root / name / version
        if not target.exists() and not target.is_symlink():
            continue
        if source is not None and target.is_symlink() and target.resolve() != source:
            raise RuntimeError(f"Existing Typst package points outside this checkout: {target}")
        valid, message = package_info(root, name, version)
        if not valid:
            raise RuntimeError(message)
        targets.append(target)

    if not targets:
        print(f"Пакеты Typst уже отсутствуют в {root}")
    for target in targets:
        if target.is_symlink():
            target.unlink()
        else:
            with tempfile.TemporaryDirectory(prefix=".remove-", dir=target.parent) as temp_dir:
                target.rename(Path(temp_dir) / target.name)
        print(f"Удалён пакет Typst: {target}")


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--remove", action="store_true", help="Remove the exact Report-Maker versions from @local")
    args = parser.parse_args()
    packages = report_packages()

    if args.remove and shutil.which("typst") is None:
        remove_packages(default_package_root(), packages)
        return

    info = subprocess.check_output(["typst", "info", "--format", "json"], text=True)
    paths = json.loads(info)["packages"]
    root = Path(paths["package-path"]) / "local"
    if args.remove:
        remove_packages(root, packages)
        return

    cache = Path(paths["package-cache-path"]) / "preview"
    for name, version, source in packages:
        install_package(root, cache, name, version, source)


if __name__ == "__main__":
    try:
        main()
    except (OSError, KeyError, TypeError, ValueError, RuntimeError, subprocess.CalledProcessError) as exc:
        print(f"Report-Maker: {exc}", file=sys.stderr)
        sys.exit(1)
