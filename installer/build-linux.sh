#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
BUILD_DIR="${PROJECT_ROOT}/.linux-build"
DIST_DIR="${PROJECT_ROOT}/dist-linux"
PYTHON_BIN="${PYTHON_BIN:-python3}"

VERSION="${1:-}"
if [[ -z "${VERSION}" ]]; then
  VERSION="$("${PYTHON_BIN}" -c "import re, pathlib; m = re.search(r\"APP_VERSION\s*=\s*'([^']+)'\", pathlib.Path('${PROJECT_ROOT}/Vdroi.pyw').read_text(encoding='utf-8')); print(m.group(1))")"
fi

HOST_ARCH="$(uname -m)"
if [[ "${HOST_ARCH}" != "x86_64" ]]; then
  echo "Warning: building Linux package on ${HOST_ARCH}"
fi

echo "=== Vdroi Linux x64 Build ==="
echo "Version      : ${VERSION}"
echo "Architecture : ${HOST_ARCH}"

rm -rf "${BUILD_DIR}"
mkdir -p "${BUILD_DIR}" "${DIST_DIR}"

ICON_SRC="${PROJECT_ROOT}/Vdroi.png"
ICON_PNG="${BUILD_DIR}/Vdroi-icon.png"
cp "${ICON_SRC}" "${ICON_PNG}"

echo "=== 1. Dong goi Vdroi bang PyInstaller (--onedir) ==="
cd "${PROJECT_ROOT}"
"${PYTHON_BIN}" -m PyInstaller \
  --noconfirm \
  --clean \
  --onedir \
  --windowed \
  --collect-data certifi \
  --name Vdroi \
  --add-data "${PROJECT_ROOT}/Vdroi.ico:." \
  --add-data "${PROJECT_ROOT}/Vdroi-ui.png:." \
  --add-data "${PROJECT_ROOT}/Vdroi-glow.png:." \
  --add-data "${ICON_PNG}:." \
  --add-data "${PROJECT_ROOT}/README.md:." \
  --add-data "${PROJECT_ROOT}/LICENSE:." \
  --workpath "${BUILD_DIR}/work" \
  --specpath "${BUILD_DIR}" \
  --distpath "${BUILD_DIR}/dist" \
  "${PROJECT_ROOT}/Vdroi.pyw"

APP_DIR="${BUILD_DIR}/dist/Vdroi"
chmod +x "${APP_DIR}/Vdroi"

echo "=== 2. Kiem thu chay thu (headless self-test) ==="
SELF_TEST_OUT="$("${APP_DIR}/Vdroi" --self-test)"
echo "SELF_TEST: ${SELF_TEST_OUT}"
"${PYTHON_BIN}" - "${SELF_TEST_OUT}" "${VERSION}" <<'PY'
import json, sys
data = json.loads(sys.argv[1])
assert data['version'] == sys.argv[2], f"Version mismatch: {data}"
assert data['abi'] == 'x86_64', f"ABI mismatch: {data}"
assert data['model_count'] == 100, f"Model count mismatch: {data}"
assert data['platform'].startswith('linux'), f"Platform mismatch: {data}"
print("LINUX_SELF_TEST_PASSED:", data['abi'], data['model_count'], "models")
PY

echo "=== 3. Tao goi pho thong .tar.gz ==="
TAR_STAGE="${BUILD_DIR}/tar-staging/Vdroi-${VERSION}"
mkdir -p "${TAR_STAGE}"
cp -a "${APP_DIR}" "${TAR_STAGE}/app"
cp "${ICON_PNG}" "${TAR_STAGE}/vdroi.png"

cat > "${TAR_STAGE}/install.sh" <<'SH'
#!/usr/bin/env bash
set -euo pipefail
SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_DIR="${HOME}/.local/share/vdroi-app"
BIN_DIR="${HOME}/.local/bin"
APPS_DIR="${HOME}/.local/share/applications"

rm -rf "${INSTALL_DIR}"
mkdir -p "${INSTALL_DIR}" "${BIN_DIR}" "${APPS_DIR}"
cp -a "${SRC_DIR}/app/." "${INSTALL_DIR}/"
cp "${SRC_DIR}/vdroi.png" "${INSTALL_DIR}/vdroi.png"
chmod +x "${INSTALL_DIR}/Vdroi"

ln -sf "${INSTALL_DIR}/Vdroi" "${BIN_DIR}/vdroi"

cat > "${APPS_DIR}/vdroi.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=Vdroi
Comment=Android 14 Emulator Manager (Free Forever)
Exec=${INSTALL_DIR}/Vdroi %U
Icon=${INSTALL_DIR}/vdroi.png
Terminal=false
Categories=Development;Utility;
DESKTOP
chmod 644 "${APPS_DIR}/vdroi.desktop"

echo "Da cai xong Vdroi vao ${INSTALL_DIR}"
echo "Ban co the mo Vdroi tu menu ung dung hoac chay: ${INSTALL_DIR}/Vdroi"
SH
chmod +x "${TAR_STAGE}/install.sh"

cat > "${TAR_STAGE}/uninstall.sh" <<'SH'
#!/usr/bin/env bash
set -euo pipefail
rm -rf "${HOME}/.local/share/vdroi-app"
rm -f "${HOME}/.local/bin/vdroi" "${HOME}/.local/share/applications/vdroi.desktop"
echo "Da go cai dat Vdroi. Du lieu may ao tai ~/Vdroi-AVD van duoc giu lai."
SH
chmod +x "${TAR_STAGE}/uninstall.sh"

cat > "${TAR_STAGE}/Huong-dan-Linux.txt" <<'TXT'
VDROI CHO LINUX (x86_64) - HUONG DAN NHANH
==============================================

1. Cai dat nhanh (khong can quyen root):
   ./install.sh
   (Hoac chay truc tiep: ./app/Vdroi)

2. Bat tang toc ao hoa KVM (bat buoc de chay Android Emulator):
   sudo usermod -aG kvm "$USER"
   Sau do dang xuat va dang nhap lai Linux.

3. Mo Vdroi va bam "Cai Android 14" de tu dong tai Android 14 goc tu Google.

Ban chinh sua cuc bo tu VietDroid (GPL-3.0, ban quyen goc © 2026 Vietdroid.com)
TXT

VERSIONED_TAR="${DIST_DIR}/Vdroi-Linux-x64-${VERSION}.tar.gz"
LATEST_TAR="${DIST_DIR}/Vdroi-Linux-x64.tar.gz"
rm -f "${VERSIONED_TAR}" "${LATEST_TAR}"
tar -C "${BUILD_DIR}/tar-staging" -czf "${VERSIONED_TAR}" "Vdroi-${VERSION}"
cp "${VERSIONED_TAR}" "${LATEST_TAR}"

echo "=== 4. Tao goi cai dat .deb (Ubuntu / Debian / Mint) ==="
DEB_ROOT="${BUILD_DIR}/deb-staging"
mkdir -p \
  "${DEB_ROOT}/DEBIAN" \
  "${DEB_ROOT}/opt/vdroi" \
  "${DEB_ROOT}/usr/bin" \
  "${DEB_ROOT}/usr/share/applications" \
  "${DEB_ROOT}/usr/share/icons/hicolor/256x256/apps"

cp -a "${APP_DIR}/." "${DEB_ROOT}/opt/vdroi/"
cp "${ICON_PNG}" "${DEB_ROOT}/usr/share/icons/hicolor/256x256/apps/vdroi.png"
ln -s /opt/vdroi/Vdroi "${DEB_ROOT}/usr/bin/vdroi"

cat > "${DEB_ROOT}/usr/share/applications/vdroi.desktop" <<'DESKTOP'
[Desktop Entry]
Type=Application
Name=Vdroi
Comment=Android 14 Emulator Manager (Free Forever)
Exec=/opt/vdroi/Vdroi %U
Icon=vdroi
Terminal=false
Categories=Development;Utility;
DESKTOP

cat > "${DEB_ROOT}/DEBIAN/control" <<CONTROL
Package: vdroi
Version: ${VERSION}
Section: utils
Priority: optional
Architecture: amd64
Maintainer: Vdroi Local Build <local@vdroi.local>
Homepage: https://github.com/svfuns/Vietdroid
Description: Vdroi - Lightweight Android 14 Emulator Manager
 Free Forever Android 14 emulator manager with 100 realistic phone models,
 automatic weak-PC optimization, 3D Game mode, and Ed25519 signed updates.
CONTROL

VERSIONED_DEB="${DIST_DIR}/Vdroi-Linux-x64-${VERSION}.deb"
LATEST_DEB="${DIST_DIR}/Vdroi-Linux-x64.deb"
rm -f "${VERSIONED_DEB}" "${LATEST_DEB}"
dpkg-deb --build --root-owner-group "${DEB_ROOT}" "${VERSIONED_DEB}"
cp "${VERSIONED_DEB}" "${LATEST_DEB}"

TAR_SHA256="$(sha256sum "${VERSIONED_TAR}" | awk '{print $1}')"
TAR_SIZE="$(stat -c%s "${VERSIONED_TAR}")"
DEB_SHA256="$(sha256sum "${VERSIONED_DEB}" | awk '{print $1}')"
DEB_SIZE="$(stat -c%s "${VERSIONED_DEB}")"

"${PYTHON_BIN}" - "${DIST_DIR}/release-linux_x64.json" "${VERSION}" "$(basename "${VERSIONED_TAR}")" "${TAR_SHA256}" "${TAR_SIZE}" "$(basename "${VERSIONED_DEB}")" "${DEB_SHA256}" "${DEB_SIZE}" <<'PY'
import json, pathlib, sys
out_path, version, tar_name, tar_sha, tar_size, deb_name, deb_sha, deb_size = sys.argv[1:]
payload = {
    'platform': 'linux_x64',
    'version': version,
    'filename': tar_name,
    'url': f'https://example.invalid/vdroi/downloads/{tar_name}',
    'sha256': tar_sha,
    'size_bytes': int(tar_size),
    'deb': {
        'filename': deb_name,
        'url': f'https://example.invalid/vdroi/downloads/{deb_name}',
        'sha256': deb_sha,
        'size_bytes': int(deb_size),
    },
}
pathlib.Path(out_path).write_text(json.dumps(payload, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
print('METADATA_WRITTEN:', out_path)
PY

echo "=== HOAN TAT LINUX ==="
echo "TAR.GZ : ${VERSIONED_TAR} (${TAR_SIZE} bytes) SHA256=${TAR_SHA256}"
echo "DEB    : ${VERSIONED_DEB} (${DEB_SIZE} bytes) SHA256=${DEB_SHA256}"
