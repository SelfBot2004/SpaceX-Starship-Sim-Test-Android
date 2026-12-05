#!/usr/bin/env python3
"""Inspect, verify and safely install Starship Flight Simulator APK builds.

Uses Android SDK tools (apkanalyzer, apksigner, adb). It never embeds signing keys.
"""
from __future__ import annotations
import argparse
import hashlib
import os
import re
import shutil
import subprocess
import sys
import zipfile
from pathlib import Path

EXPECTED_PACKAGE = "com.selfbot.starshipflightsimulator"

class ApkError(RuntimeError):
    pass

def _version_key(path: Path) -> tuple[int, ...]:
    """Sort Android Build Tools versions numerically, not lexicographically."""
    parts = re.findall(r"\d+", path.name)
    return tuple(int(part) for part in parts) or (0,)


def tool(name: str) -> str:
    found = shutil.which(name)
    if found:
        return found
    sdk = os.environ.get("ANDROID_HOME") or os.environ.get("ANDROID_SDK_ROOT")
    if sdk:
        suffix = ".bat" if os.name == "nt" else ""
        build_tools = Path(sdk) / "build-tools"
        candidates = [version / (name + suffix)
                      for version in sorted((p for p in build_tools.glob("*") if p.is_dir()),
                                            key=_version_key, reverse=True)]
        candidates += [Path(sdk) / "cmdline-tools" / "latest" / "bin" / (name + suffix)]
        for candidate in candidates:
            if candidate.is_file():
                return str(candidate)
    raise ApkError(f"Required Android SDK tool not found: {name}. Install Android SDK Build Tools / Command-line Tools.")

def run(args: list[str]) -> str:
    proc = subprocess.run(args, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    if proc.returncode:
        raise ApkError(proc.stdout.strip() or f"Command failed: {' '.join(args)}")
    return proc.stdout.strip()

def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()

def metadata(apk: Path) -> dict[str, str]:
    analyzer = tool("apkanalyzer")
    package = run([analyzer, "manifest", "application-id", str(apk)])
    version_code = run([analyzer, "manifest", "version-code", str(apk)])
    version_name = run([analyzer, "manifest", "version-name", str(apk)])
    return {"package": package, "version_code": version_code, "version_name": version_name}

def inspect_apk(apk: Path) -> dict[str, str]:
    if not apk.is_file():
        raise ApkError(f"APK does not exist: {apk}")
    try:
        with zipfile.ZipFile(apk) as archive:
            names = set(archive.namelist())
            if "AndroidManifest.xml" not in names:
                raise ApkError("APK is missing AndroidManifest.xml")
            if "classes.dex" not in names:
                raise ApkError("APK is missing classes.dex")
            if not any(name.startswith("META-INF/") for name in names) and not any(
                name.endswith(".so") for name in names
            ):
                # v2/v3 signatures live in the APK signing block, not META-INF.
                pass
    except zipfile.BadZipFile as exc:
        raise ApkError(f"Not a valid APK/ZIP archive: {exc}") from exc
    info = metadata(apk)
    info["file"] = str(apk.resolve())
    info["size_bytes"] = str(apk.stat().st_size)
    info["sha256"] = sha256(apk)
    return info

def verify_apk(apk: Path, expected_package: str, expected_sha256: str | None,
               expected_cert: str | None) -> dict[str, str]:
    info = inspect_apk(apk)
    if info["package"] != expected_package:
        raise ApkError(f"Package mismatch: expected {expected_package}, found {info['package']}")
    if not info["version_code"].isdigit() or int(info["version_code"]) < 1:
        raise ApkError(f"Invalid versionCode: {info['version_code']}")
    signature = run([tool("apksigner"), "verify", "--verbose", "--print-certs", str(apk)])
    match = re.search(r"SHA-256 digest:\s*([0-9a-fA-F:]+)", signature, re.IGNORECASE)
    if not match and expected_cert:
        raise ApkError("APK signature verified but signer certificate SHA-256 digest was not reported; cannot enforce the requested certificate pin")
    cert = match.group(1).replace(":", "").lower() if match else "not-reported"
    if expected_sha256 and info["sha256"].lower() != expected_sha256.lower():
        raise ApkError("SHA-256 checksum mismatch")
    if expected_cert and cert != expected_cert.replace(":", "").lower():
        raise ApkError("Signing certificate fingerprint mismatch")
    info["signer_sha256"] = cert
    info["signature"] = "VALID"
    info["verification"] = "PASS"
    return info

def adb_command(serial: str | None, *args: str) -> list[str]:
    command = [tool("adb")]
    if serial:
        command += ["-s", serial]
    return command + list(args)

def parse_installed_package_info(output: str, package: str) -> dict[str, str]:
    """Parse dumpsys package output; keep missing metadata distinct from an absent package."""
    version = re.search(r"\bversionName=([^\s]+)", output)
    code = re.search(r"\bversionCode=(\d+)", output)
    if not version and not code:
        raise ApkError(f"Android returned no version metadata for installed package {package}")
    return {"installed_version_name": version.group(1) if version else "unknown",
            "installed_version_code": code.group(1) if code else "unknown"}


def installed_package_info(serial: str | None, package: str) -> dict[str, str]:
    """Read the installed package's version metadata; Android enforces signer continuity."""
    output = run(adb_command(serial, "shell", "dumpsys", "package", package))
    if f"Package [{package}]" not in output and f"Package {{{package}}}" not in output:
        raise ApkError(f"Package {package} is not installed")
    return parse_installed_package_info(output, package)

def main() -> int:
    parser = argparse.ArgumentParser(description="Starship Flight Simulator APK handler and verifier")
    sub = parser.add_subparsers(dest="command", required=True)
    for name in ("inspect", "verify"):
        p = sub.add_parser(name)
        p.add_argument("apk", type=Path)
        if name == "verify":
            p.add_argument("--package", default=EXPECTED_PACKAGE)
            p.add_argument("--sha256")
            p.add_argument("--cert-sha256")
    p = sub.add_parser("install", help="Verify, then install or update without uninstalling")
    p.add_argument("apk", type=Path)
    p.add_argument("--serial", help="ADB device serial when more than one device is connected")
    p.add_argument("--package", default=EXPECTED_PACKAGE)
    p.add_argument("--cert-sha256", help="Optional pinned signing certificate SHA-256")
    p = sub.add_parser("device-check", help="Check ADB connection and app installation")
    p.add_argument("--serial")
    p.add_argument("--package", default=EXPECTED_PACKAGE)
    args = parser.parse_args()

    try:
        if args.command == "inspect":
            result = inspect_apk(args.apk)
        elif args.command == "verify":
            result = verify_apk(args.apk, args.package, args.sha256, args.cert_sha256)
        elif args.command == "install":
            result = verify_apk(args.apk, args.package, None, args.cert_sha256)
            devices = run(adb_command(args.serial, "devices"))
            if not re.search(r"\n[^\s]+\s+device(?:\n|$)", "\n" + devices + "\n"):
                raise ApkError("No authorised Android device found. Enable USB debugging and approve this computer.")
            try:
                installed = installed_package_info(args.serial, args.package)
                result.update(installed)
                old_code = installed.get("installed_version_code", "unknown")
                if old_code.isdigit() and int(result["version_code"]) < int(old_code):
                    raise ApkError(
                        f"Downgrade blocked before install: APK versionCode {result['version_code']} "
                        f"is lower than installed versionCode {old_code}"
                    )
            except ApkError as exc:
                if "not installed" not in str(exc) and "no package metadata" not in str(exc):
                    raise
            install_result = run(adb_command(args.serial, "install", "-r", str(args.apk.resolve())))
            result["install_result"] = install_result
            result["installed_package_path"] = run(adb_command(args.serial, "shell", "pm", "path", args.package))
            result["install_mode"] = "in-place update (-r); Android validates signing-certificate continuity and preserves app data"
        else:
            result = {"adb_devices": run(adb_command(args.serial, "devices"))}
            result["package_path"] = run(adb_command(args.serial, "shell", "pm", "path", args.package))
        for key, value in result.items():
            print(f"{key}: {value}")
        return 0
    except (ApkError, OSError) as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        return 2

if __name__ == "__main__":
    raise SystemExit(main())
