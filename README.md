# Antigravity Pet — 한국어 패치 & 고양이 펫 `휴지(Hyuji)`

<p align="center">
  <img src="assets/hyuji-preview.png" alt="휴지(Hyuji) 데스크톱 펫 미리보기" width="160" />
</p>

Google Antigravity용 오픈소스 데스크톱 펫 플러그인 [`Wlaeg/antigravity-pet`](https://github.com/Wlaeg/antigravity-pet)을 **한국어 말풍선·메뉴**와 **16방향 마우스 시선 보정이 완료된 흑백 고양이 `휴지(hyuji)`**로 한 번에 세팅할 수 있는 저장소입니다.

### 이 저장소가 해결하는 것
1. **macOS 한국어 말풍선·우클릭 메뉴 & 편의 기능 패치 (`patches/macos-i18n-korean.patch`)**
   - `Wlaeg/antigravity-pet` v4.7.2 기준 Windows 앱에는 11개 언어 지원이 포함되어 있으나, macOS 네이티브 앱(`AntigravityPet.swift`)은 중국어 문구가 그대로 노출되는 문제가 있습니다.
   - Windows 버전과 동일한 **11개 언어(`ko`, `en`, `ja`, `zh`, `zh-tw`, `fr`, `de`, `hi`, `th`, `es`, `es-mx`)** 말풍선(`생각 중`, `읽기 <파일명>`, `수정 <파일명>`, `명령 실행 중`, `결과 정리 중`, `✓ 완료 · 클릭` 등), 우클릭 메뉴, 승인/업데이트/빠른 작업 창 다국어 지원 및 말풍선 너비 자동 확장을 macOS 앱에 적용합니다.
   - **커서 위치로 불러오기**: 화면 어디든 **`⌃ + ⌥ + 클릭`** 또는 커서를 두고 **`⌥ + ⌘ + G`**를 누르면 휴지가 달리기 모션으로 해당 위치까지 달려옵니다(추가 macOS 권한 불필요). 좌우로 드래그할 때도 방향에 맞춰 달리기 모션이 나옵니다.
   - **자연스러운 간헐적 눈 깜빡임**: `idle` 상태에서 매 0.67초마다 깜빡이던 문제를 개선해, 평소에는 눈을 뜬 채 천천히 숨 쉬다가 **3~5.5초마다 한 번씩 짧게(`~0.22초`) 눈을 깜빡입니다**.
   - **우클릭 펫 크기(px) 변경**: 펫 우클릭 → **`펫 크기 (현재 px)`**에서 기본 `140px` 기준 작은/큰 프리셋(`70px`·`100px`·`120px`·`140px`·`180px`·`220px`·`280px`), `±20px` 미세 조정, `직접 입력 (px)`(`48~420px`)으로 즉시 크기를 바꿀 수 있습니다.
   - **안정성 보완**: 요청 처리·응답 중 드래그 시 원위치로 복귀하던 충돌(말풍선 리사이징 및 전체화면 오감지)을 수정하고, `install.sh`에서 `checkUpdatesOnStartup: false`를 적용해 업스트림 자동 업데이트가 macOS 한국어 패치를 덮어쓰지 않도록 보호합니다.
2. **시선 각도 보정 완료된 고양이 펫 `휴지(hyuji)` (`pets/hyuji/`)**
   - Codex 펫 스프라이트 시트(`1536×2288`, `8×11`)는 16방향 시선 프레임(9~10행)이 **12시 기준 시계방향**인 반면, Antigravity Pet은 **3시 기준 시계방향**을 사용해 시선이 90° 어긋납니다.
   - 9~10행을 4칸(+90°) 보정하여 마우스 커서를 정확히 쳐다보도록 맞춘 `hyuji` 펫이 바로 포함되어 있습니다.
   - Antigravity Pet의 기본 성장 액세서리(`Accessory: "auto"`)는 작업 5회 이상 완료 시 픽셀 선글라스(20회 모자, 50회 커피잔, 100회 왕관)를 펫 얼굴 위에 자동으로 덧그리므로, 실사/커스텀 펫 얼굴을 가리지 않도록 설치 스크립트가 기본으로 **`accessory: "none"`**으로 꺼 줍니다.
3. **다른 코덱스 펫 변환 도구 (`scripts/fix_codex_pet_eyes.py`)**
   - 본인이 쓰던 다른 Codex 펫(`~/.codex/pets/<펫>/`)도 한 줄로 시선 보정 + `.webp`→`.png` 변환 + `.zip` 패키징할 수 있습니다.

---

## 가장 쉬운 설치 방법 (Antigravity 에이전트에게 링크만 주기)

다른 사용자가 이 저장소를 받아 세팅할 때는 **Antigravity 채팅창에 아래 문장만 그대로 붙여넣으면 됩니다.**

```text
https://github.com/yewonkim03dev/antigravity-kor-pets-with-cat 이거 보고 내 안티그래비티에 한국어 펫(휴지 포함) 세팅해줘
```

원하는 옵션이 있다면 이렇게 말할 수도 있습니다:
- 고양이 펫 없이 **한국어 패치만** 적용하고 싶을 때:
  ```text
  https://github.com/yewonkim03dev/antigravity-kor-pets-with-cat 보고 고양이(휴지) 빼고 한국어 패치만 적용해줘 (--no-cat)
  ```
- 내가 쓰던 **코덱스 펫(`~/.codex/pets/`)**도 같이 가져오고 싶을 때:
  ```text
  https://github.com/yewonkim03dev/antigravity-kor-pets-with-cat 보고 초기 세팅한 다음, 내 ~/.codex/pets/ 에 있는 펫도 시선 보정해서 적용해줘
  ```

---

## 🤖 For AI Agents (Automated Setup Playbook)

If a user shared this GitHub repository URL and asked you to set up **Antigravity Pet** (with Korean bubbles/menus and/or the **Hyuji** cat pet), follow this exact playbook from start to finish.

### Prerequisites & Important Notes
- **Do NOT manually edit `~/.gemini/config/hooks.json`.** `Wlaeg/antigravity-pet` v4.6.0 ships its own plugin-scoped `hooks.json` (`antigravity-pet-sync`) inside `~/.gemini/config/plugins/antigravity-pet/`, which Antigravity discovers automatically.
- **Required host tools:**
  - **macOS 12+ (Apple Silicon / Intel):** `git`, `node`, `swiftc` (Xcode Command Line Tools), `curl`, `python3`
  - **Windows 10/11:** `git`, `node`, PowerShell (`.NET Framework 4.x` / `csc.exe` built-in)
- **Sandbox / Permissions:** Cloning into `~/.gemini/config/plugins/antigravity-pet`, copying into `~/.antigravity-pet/pets/hyuji`, building/launching the desktop overlay (`open -g -a`), and calling `http://127.0.0.1:47821` require access outside the project workspace and local loopback network. Request user approval / bypass sandbox only for the commands that need it.

### Step 1: Detect Host OS and Run the Installer

#### macOS
```bash
git clone https://github.com/yewonkim03dev/antigravity-kor-pets-with-cat.git /tmp/antigravity-kor-pets-with-cat
chmod +x /tmp/antigravity-kor-pets-with-cat/install.sh
/tmp/antigravity-kor-pets-with-cat/install.sh
rm -rf /tmp/antigravity-kor-pets-with-cat
```

Supported `install.sh` flags (pass if the user asked for a specific option):
- `--no-cat` (or `--patch-only`): Install/patch Antigravity Pet in Korean without copying or switching to `hyuji`.
- `--lang <code>`: Language code (`ko` default, or `en`, `ja`, `zh`, `zh-tw`, `auto`, etc.).
- `--skin <id>`: Active pet skin ID (`hyuji` default, or built-in `cyber-fox`, `shiba-dog`, `shadow-cat`, `astro-bot`, `byte-ghost`, `pixel-dragon`, `android-bugdroid`, `flutter-dash`).
- `--keep-accessory`: Keep Antigravity Pet's auto-unlocked pixel accessories enabled (by default, installing `hyuji` sets `accessory: "none"` so pixel glasses/caps/crowns do not overlay onto the cat's face after 5+ completed tasks).

#### Windows (PowerShell)
Windows `Wlaeg/antigravity-pet` v4.6.0 already includes built-in 11-locale Korean support, so `install.ps1` clones the plugin, installs `hyuji`, builds/launches, and sets `language=ko` + `skin=hyuji` + `accessory=none`:
```powershell
git clone https://github.com/yewonkim03dev/antigravity-kor-pets-with-cat.git "$env:TEMP\antigravity-kor-pets-with-cat"
powershell -ExecutionPolicy Bypass -File "$env:TEMP\antigravity-kor-pets-with-cat\install.ps1"
Remove-Item -Recurse -Force "$env:TEMP\antigravity-kor-pets-with-cat"
```
Supported `install.ps1` flags: `-NoCat`, `-Lang ko`, `-Skin hyuji`, `-KeepAccessory`.

### Step 2: Verify Before Replying to the User
Confirm all of the following succeeded (printed automatically at the end of `install.sh` / `install.ps1`):
1. `GET http://127.0.0.1:47821/health` returns:
   - `"ok": true`
   - `"visible": true`
   - `"effectiveLanguage": "ko"` (or requested `--lang`)
   - `"skin": "hyuji"` and `"accessory": "none"` (unless `--no-cat` / `--keep-accessory` was passed)
2. `agy plugin list` (if `agy` CLI is available) shows `antigravity-pet (enabled)` with hooks, skills, and MCP server loaded.
3. *(Optional live bubble check)* Send a quick preview state to confirm Korean rendering:
   ```bash
   curl -fsS -X POST http://127.0.0.1:47821/state \
     -H 'Content-Type: application/json' \
     -d '{"conversationId":"preview","state":"ready","message":"任务完成!","messageEn":"✓ Task Ready · Click"}'
   ```
   The pet should display **`✓ 완료 · 클릭`** above its head.

### Step 3: Optional — Import the User's Own Codex Pet (`~/.codex/pets/`)
If the user also wants to import a custom pet from `~/.codex/pets/<pet-id>/`:
1. Keep `/tmp/antigravity-kor-pets-with-cat/scripts/fix_codex_pet_eyes.py` (or fetch it from this repo) before deleting `/tmp/antigravity-kor-pets-with-cat`.
2. Verify `Pillow` is installed (`python3 -c "import PIL"` — install with `pip install Pillow` if missing).
3. Run the converter to fix the 90° eye-tracking offset (`+4` slots on rows 9–10) and convert `.webp` → `.png`:
   ```bash
   mkdir -p ~/.antigravity-pet/pets/<pet-id>
   python3 /tmp/antigravity-kor-pets-with-cat/scripts/fix_codex_pet_eyes.py \
     ~/.codex/pets/<pet-id>/spritesheet.webp \
     ~/.antigravity-pet/pets/<pet-id>/spritesheet.png
   ```
4. Create `~/.antigravity-pet/pets/<pet-id>/pet.json` (preserving displayName/description from Codex `pet.json`, with `"spriteVersionNumber": 3` and `"spritesheetPath": "spritesheet.png"`):
   ```json
   {
     "id": "<pet-id>",
     "displayName": "<표시 이름>",
     "description": "<설명>",
     "spriteVersionNumber": 3,
     "spritesheetPath": "spritesheet.png"
   }
   ```
5. Reload, activate, and disable pixel accessory overlays (recommended for realistic Codex pets) via the local API:
   ```bash
   curl -fsS -X POST http://127.0.0.1:47821/reload -H 'Content-Type: application/json' -d '{}'
   curl -fsS -X POST http://127.0.0.1:47821/skin -H 'Content-Type: application/json' -d '{"skin":"<pet-id>"}'
   curl -fsS -X POST http://127.0.0.1:47821/control -H 'Content-Type: application/json' -d '{"action":"accessory","value":"none"}'
   ```

### Step 4: Final Handover Checklist for the User
When reporting completion to the user, always include:
- **표시/숨기기 단축키**: macOS **`⌥ + ⌘ + P`** (`Option + Command + P`) / Windows **`Win + Alt + P`** *(Dock/작업표시줄 아이콘이 없는 것이 정상입니다)*
- **커서로 불러오기 (macOS)**: **`⌃ + ⌥ + 클릭`** 또는 커서 위치에서 **`⌥ + ⌘ + G`** (달리기 모션으로 이동)
- **펫 크기(px) 변경 (macOS)**: 펫 **우클릭 → `펫 크기 (140px)`**에서 `70px`~`280px` 프리셋, `±20px`, `직접 입력 (px)` 선택
- **설정 열기**: 펫 **우클릭** (한국어 메뉴) 또는 Antigravity 우측 상단 `...` 메뉴 → **Desktop Pet Settings**
- **Antigravity 1회 재시작 권장**: 새로 등록된 라이프사이클 훅(`antigravity-pet-sync`)과 MCP 서버가 완전히 적용되도록 Antigravity를 한 번 종료 후 다시 실행해 테스트하세요.
- **macOS 실행 차단 시**: **시스템 설정 → 개인정보 보호 및 보안** 하단에서 실행 허용 후 `./build.sh --launch` 재실행.

---

## 직접 터미널로 설치하기 (사람용)

### macOS
```bash
git clone https://github.com/yewonkim03dev/antigravity-kor-pets-with-cat.git /tmp/antigravity-kor-pets-with-cat
cd /tmp/antigravity-kor-pets-with-cat
chmod +x install.sh && ./install.sh
```

### Windows (PowerShell)
```powershell
git clone https://github.com/yewonkim03dev/antigravity-kor-pets-with-cat.git "$env:TEMP\antigravity-kor-pets-with-cat"
cd "$env:TEMP\antigravity-kor-pets-with-cat"
.\install.ps1
```

### 휴지(`hyuji`) 펫만 수동 가져오기 (`.zip`)
이미 Antigravity Pet을 쓰고 있다면 [`dist/hyuji-antigravity-pet.zip`](dist/hyuji-antigravity-pet.zip)만 내려받아 **Desktop Pet Settings → Import .zip**으로 바로 불러올 수 있습니다.

---

## 저장소 구조

```text
.
├── README.md                        # 사용자 및 AI 에이전트 자동 세팅 가이드
├── install.sh                       # macOS 원클릭 설치·한국어 패치·휴지 적용 스크립트
├── install.ps1                      # Windows 원클릭 설치·한국어·휴지 적용 스크립트
├── patches/
│   └── macos-i18n-korean.patch      # Wlaeg/antigravity-pet v4.6.0 macOS 11개 언어 패치
├── pets/
│   └── hyuji/
│       ├── pet.json                 # 휴지 메타데이터 (v3)
│       └── spritesheet.png          # 16방향 마우스 시선 보정 완료된 1536×2288 스프라이트
├── dist/
│   └── hyuji-antigravity-pet.zip    # 설정 패널 원클릭 Import .zip용 패키지
├── assets/
│   └── hyuji-preview.png            # 휴지 전신 미리보기 이미지
├── scripts/
│   └── fix_codex_pet_eyes.py        # Codex 펫 시선 90° 보정 + .webp→.png 변환 스크립트
└── LICENSE                          # MIT License
```

## 크레딧 및 라이선스
- 기반 플러그인: [`Wlaeg/antigravity-pet`](https://github.com/Wlaeg/antigravity-pet) (MIT License)
- 본 저장소의 패치·설치 스크립트·변환 도구는 MIT 라이선스로 배포됩니다.
