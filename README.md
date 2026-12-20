# Mac 电源模式 · Mac Power Mode

[English](#english) · [简体中文](#chinese) · [日本語](#japanese) · [한국어](#korean) · [Français](#french) · [Deutsch](#german)

![macOS 15+](https://img.shields.io/badge/macOS-15%2B-blue)
![License: MIT](https://img.shields.io/badge/License-MIT-green)
![Languages: 6](https://img.shields.io/badge/Languages-6-informational)

**Download:** [Latest release](../../releases/latest) · [Prebuilt DMG in this repository](dist/MacPowerMode-1.0.0.dmg)

<p align="center">
  <img src="icon-preview.png" width="150" alt="Mac Power Mode icon">
</p>

A tiny macOS applet + shell script for MacBooks. It puts four power-related states behind one window: normal lid-close sleep, lid-closed keep-awake, battery lock-screen keep-awake with lid-close sleep, and restore defaults. It only changes a handful of `pmset` settings. No network access, no telemetry.

> The app's interface is currently in Simplified Chinese. This README documents everything in six languages.

<a id="english"></a>
## English

**Mac Power Mode** is a small AppleScript applet backed by a shell script. It makes the common MacBook sleep / networking switches easy to reach without remembering `pmset` commands.

### Modes

| Mode | What it does |
|---|---|
| **Lid Sleep** | `pmset -a disablesleep 0`. Closing the lid sleeps normally. Other idle settings are left unchanged. |
| **Lid Awake** | `pmset -a disablesleep 1`. The Mac keeps running with the lid closed (display off, Wi-Fi stays connected). Survives a reboot. ⚠️ |
| **Battery Lock-Screen Keep-Awake** | `disablesleep 0`; on battery `sleep 0` and `displaysleep 5`. Disables idle system sleep on battery and turns the display off after 5 minutes. **Closing the lid still sleeps.** |
| **Restore Defaults** | `disablesleep 0`; battery `sleep 1`, `displaysleep 30`; power adapter `sleep 0`, `displaysleep 0`. Restores the values recorded on this machine before the utility was created, not a universal factory reset. |

The app also shows the current power source, the battery/AC sleep values, the lid behavior and an inferred mode name.

### Requirements

- macOS 15 or later recommended (tested on macOS 15.7.7, MacBook Air M3).
- MacBook for battery-related modes (a desktop Mac has no battery section).
- Administrator password or Touch ID for changing settings.
- The applet is universal (`arm64` + `x86_64`), signed ad hoc, not notarized.

### Install

1. Download the latest release DMG from the [Releases page](../../releases/latest): `MacPowerMode-1.0.0.dmg`.
2. Open the DMG and drag **Mac 电源模式.app** to the **Applications** shortcut.
3. Eject the DMG and open the app from Applications.
4. First launch: the app is ad-hoc signed. If macOS blocks it, right-click the app → **Open**, or go to **System Settings → Privacy & Security → Open Anyway**.

### Use

App: click a mode. When a setting is changed, macOS asks for an administrator password or Touch ID through the normal authorization dialog. Use **View Status** any time.

CLI:

```bash
./mac-power-mode.sh status        # read-only
./mac-power-mode.sh battery-keep  # battery lock-screen keep-awake; lid still sleeps
./mac-power-mode.sh lid-awake     # lid-closed keep-awake
./mac-power-mode.sh lid-sleep     # restore lid-closed sleep
./mac-power-mode.sh default       # restore initial sleep settings
./mac-power-mode.sh menu          # interactive terminal menu
```

Mode commands automatically re-run themselves through `sudo`; `status` and `current-mode` do not need privileges.

### Safety

- **Lid Awake** sets the kernel `SleepDisabled` flag and persists across reboots. Switch back with **Lid Sleep** or **Restore Defaults** when you are done.
- Never put a lid-awake MacBook in a bag. The fanless MacBook Air can overheat and the battery will drain.
- `sleep 0` on battery increases energy use even with the display off.
- This tool only writes `pmset` `disablesleep`, `sleep` and `displaysleep` values. It does not touch network, proxy or security settings.

### Build

```bash
./build.sh          # builds ~/Applications/Mac 电源模式.app
./build_dmg.sh      # builds dist/MacPowerMode-<version>.dmg + .sha256
```

`build.sh` compiles the AppleScript applet with `osacompile`, embeds `mac-power-mode.sh`, adds `icon.icns`, updates `Info.plist` and re-signs ad hoc. `build_dmg.sh` stages the app, an `Applications` symlink, `README.md` and `LICENSE`, sets a volume icon, verifies the image and writes a SHA-256 checksum. `make_icon.py` regenerates `icon.icns` (Python 3 + Pillow); the generated icon is already checked in.

Layout: `mac-power-mode.sh` (logic / CLI), `Mac 电源模式.applescript` (UI), `build.sh`, `build_dmg.sh`, `make_icon.py`, `icon.icns`, `README.md`, `LICENSE`, `dist/`.

### License

MIT — see [LICENSE](LICENSE).

---

<a id="chinese"></a>
## 简体中文

**Mac 电源模式** 是一个由 AppleScript 应用 + shell 脚本组成的小工具，把常用的 MacBook 睡眠与联网开关集中到一个窗口里，不用再记 `pmset` 命令。

### 模式

| 模式 | 实际效果 |
|---|---|
| **合盖休眠** | `pmset -a disablesleep 0`。合上盖子正常睡眠；其他空闲设置保持不变。 |
| **合盖不休眠** | `pmset -a disablesleep 1`。合盖后继续运行（屏幕熄灭、Wi-Fi 保持连接）；重启后仍有效。⚠️ |
| **电池锁屏保持联网** | `disablesleep 0`；电池模式 `sleep 0`、`displaysleep 5`。关闭电池空闲系统睡眠，5 分钟后熄屏；**合盖仍会自动睡眠**。 |
| **恢复默认** | `disablesleep 0`；电池 `sleep 1`、`displaysleep 30`；插电 `sleep 0`、`displaysleep 0`。还原的是本机创建工具前记录的初始值，不是所有机器通用的出厂恢复。 |

应用还会显示当前电源来源、电池/插电的睡眠值、合盖行为和推断出的当前模式。

### 环境要求

- macOS 15 及以上（在 macOS 15.7.7、MacBook Air M3 上测试）。
- 电池相关模式需要 MacBook（台式机没有电池部分）。
- 修改设置需要管理员密码或触控 ID。
- 应用界面目前为简体中文；本文档含六种语言。
- 应用为通用二进制（`arm64` + `x86_64`），临时签名（ad-hoc），未公证。

### 安装

1. 从 [Releases 页面](../../releases/latest) 下载 `MacPowerMode-1.0.0.dmg`。
2. 打开 DMG，把 **Mac 电源模式.app** 拖到 **Applications（应用程序）** 快捷方式上。
3. 推出 DMG，然后从“应用程序”打开。
4. 首次打开：应用未公证。如果 macOS 拦截，右键应用 → **打开**，或到 **系统设置 → 隐私与安全性 → 仍要打开**。

### 使用

应用：点击模式即可。修改设置时会弹出系统管理员密码/触控 ID 对话框。随时可以点“查看当前状态”。

命令行：

```bash
./mac-power-mode.sh status        # 只读查看
./mac-power-mode.sh battery-keep  # 电池锁屏保持联网（合盖仍睡）
./mac-power-mode.sh lid-awake     # 合盖不休眠
./mac-power-mode.sh lid-sleep     # 恢复合盖休眠
./mac-power-mode.sh default       # 恢复初始睡眠设置
./mac-power-mode.sh menu          # 终端文字菜单
```

模式命令会自动通过 `sudo` 提权；`status` 和 `current-mode` 不需要权限。

### 安全提醒

- **合盖不休眠** 设置的是内核 `SleepDisabled` 标志，**重启后仍然有效**；用完请切回“合盖休眠”或“恢复默认”。
- 不要把处于合盖不休眠状态的 MacBook 放进背包：MacBook Air 无风扇，可能积热并持续耗电。
- 电池模式下 `sleep 0` 会增加耗电，即使屏幕已熄灭。
- 工具只写入 `pmset` 的 `disablesleep`、`sleep`、`displaysleep`，不改网络、代理或安全设置。

### 构建

```bash
./build.sh          # 构建 ~/Applications/Mac 电源模式.app
./build_dmg.sh      # 构建 dist/MacPowerMode-<版本>.dmg 及 .sha256
```

`build.sh` 用 `osacompile` 编译 AppleScript 应用、嵌入 `mac-power-mode.sh` 和 `icon.icns`、写入 `Info.plist` 并重新临时签名。`build_dmg.sh` 制作含应用、Applications 快捷方式、README 和 LICENSE 的 DMG，设置卷图标、校验镜像并生成 SHA-256。`make_icon.py` 用于重新生成 `icon.icns`（Python 3 + Pillow），生成的图标已随项目提供。

目录：`mac-power-mode.sh`（逻辑 / 命令行）、`Mac 电源模式.applescript`（界面）、`build.sh`、`build_dmg.sh`、`make_icon.py`、`icon.icns`、`README.md`、`LICENSE`、`dist/`。

### 许可

MIT，见 [LICENSE](LICENSE)。

---

<a id="japanese"></a>
## 日本語

**Mac 电源模式（Mac Power Mode）** は、AppleScript アプレットとシェルスクリプトで作られた小さな macOS ツールです。MacBook のスリープとネットワークに関する 4 つの状態を、`pmset` コマンドを覚えなくても 1 つのウィンドウから切り替えられます。

### モード

| モード | 動作 |
|---|---|
| **蓋を閉じるとスリープ** | `pmset -a disablesleep 0`。蓋を閉じると通常どおりスリープします。その他のアイドル設定は変更しません。 |
| **蓋を閉じてもスリープしない** | `pmset -a disablesleep 1`。蓋を閉じても動作を継続します（画面はオフ、Wi-Fi は維持）。再起動後も有効です。⚠️ |
| **バッテリー時にロック画面でもネットワークを維持** | `disablesleep 0`、`pmset -b sleep 0`、`pmset -b displaysleep 5`。バッテリー使用時のアイドルスリープを無効にし、5 分後に画面をオフにします。**蓋を閉じればスリープします。** |
| **デフォルトに戻す** | `disablesleep 0`、バッテリー `sleep 1` / `displaysleep 30`、電源アダプタ `sleep 0` / `displaysleep 0`。このツール作成前のこの Mac の設定に戻します（すべての Mac 共通の工場出荷設定ではありません）。 |

アプリは現在の電源、バッテリー/電源アダプタの設定値、蓋の動作、推定モードも表示します。

### 必要条件

- macOS 15 以降を推奨（macOS 15.7.7、MacBook Air M3 で検証）。
- バッテリー関連のモードには MacBook が必要です。
- 設定の変更には管理者パスワードまたは Touch ID が必要です。
- アプリの UI は現在簡体字中国語のみです。このドキュメントは 6 言語で書かれています。
- アプレットはユニバーサル（`arm64` + `x86_64`）、ad-hoc 署名済み・公証なしです。

### インストール

1. [Releases ページ](../../releases/latest) から `MacPowerMode-1.0.0.dmg` をダウンロードします。
2. DMG を開き、**Mac 电源模式.app** を **Applications** ショートカットへドラッグします。
3. DMG をイジェクトし、アプリケーションから開きます。
4. 初回起動時：アプリは公証されていません。macOS にブロックされた場合は、アプリを右クリック → **開く**、または **システム設定 → プライバシーとセキュリティ → このまま開く** を選びます。

### 使い方

アプリ：モードをクリックします。設定を変更すると、macOS の管理者認証ダイアログが表示されます。**現在の状態を表示** でいつでも確認できます。

コマンドライン：

```bash
./mac-power-mode.sh status        # 読み取り専用
./mac-power-mode.sh battery-keep  # バッテリー時にロック画面でネットワーク維持（蓋を閉じればスリープ）
./mac-power-mode.sh lid-awake     # 蓋を閉じてもスリープしない
./mac-power-mode.sh lid-sleep     # 蓋を閉じたときのスリープを復元
./mac-power-mode.sh default       # 初期設定に戻す
./mac-power-mode.sh menu          # ターミナルの対話メニュー
```

モードコマンドは自動的に `sudo` で再実行されます。`status` と `current-mode` に権限は不要です。

### 注意

- **蓋を閉じてもスリープしない** モードはカーネルの `SleepDisabled` フラグを設定し、**再起動後も有効**です。使い終わったら「蓋を閉じるとスリープ」または「デフォルトに戻す」に切り替えてください。
- 蓋を閉じてもスリープしない状態の MacBook をバッグに入れないでください。ファンレスの MacBook Air は発熱し、バッテリーを消耗します。
- バッテリー時の `sleep 0` は、画面がオフでも消費電力を増やします。
- このツールが変更するのは `pmset` の `disablesleep`、`sleep`、`displaysleep` のみです。ネットワーク、プロキシ、セキュリティ設定は変更しません。

### ビルド

```bash
./build.sh          # ~/Applications/Mac 电源模式.app をビルド
./build_dmg.sh      # dist/MacPowerMode-<version>.dmg と .sha256 を生成
```

`build.sh` は `osacompile` で AppleScript アプレットをコンパイルし、`mac-power-mode.sh` と `icon.icns` を埋め込み、`Info.plist` を更新して ad-hoc 再署名します。`build_dmg.sh` はアプリ、`Applications` シンボリックリンク、`README.md`、`LICENSE` を含む DMG を作成し、ボリュームアイコン設定・検証・SHA-256 生成を行います。`make_icon.py` は `icon.icns` の再生成用です（Python 3 + Pillow、生成済みアイコンは同梱）。

### ライセンス

MIT — [LICENSE](LICENSE) を参照。

---

<a id="korean"></a>
## 한국어

**Mac 电源模式(Mac Power Mode)** 는 AppleScript 애플릿과 셸 스크립트로 만든 작은 macOS 도구입니다. MacBook의 잠자기와 네트워크 관련 상태 4가지를 `pmset` 명령을 외우지 않고 한 창에서 전환할 수 있습니다.

### 모드

| 모드 | 동작 |
|---|---|
| **덮개 닫기 취침** | `pmset -a disablesleep 0`. 덮개를 닫으면 평소처럼 잠자기 상태가 됩니다. 다른 유휴 설정은 변경하지 않습니다. |
| **덮개 닫아도 잠자지 않기** | `pmset -a disablesleep 1`. 덮개를 닫아도 계속 실행됩니다(화면 꺼짐, Wi-Fi 유지). 재부팅 후에도 유지됩니다. ⚠️ |
| **배터리 사용 시 잠금 화면에서 네트워크 유지** | `disablesleep 0`, `pmset -b sleep 0`, `pmset -b displaysleep 5`. 배터리 사용 중 유휴 시스템 잠자기를 해제하고 5분 후 화면을 끕니다. **덮개를 닫으면 여전히 잠자기 상태가 됩니다.** |
| **기본값 복원** | `disablesleep 0`, 배터리 `sleep 1` / `displaysleep 30`, 전원 어댑터 `sleep 0` / `displaysleep 0`. 이 도구를 만들기 전 이 Mac에서 기록한 초기 설정으로 되돌립니다(모든 Mac 공통의 공장 초기값은 아님). |

앱에는 현재 전원, 배터리/전원 어댑터 설정값, 덮개 동작, 추정 모드도 표시됩니다.

### 요구 사항

- macOS 15 이상 권장(macOS 15.7.7, MacBook Air M3에서 테스트).
- 배터리 관련 모드에는 MacBook이 필요합니다.
- 설정 변경에는 관리자 암호 또는 Touch ID가 필요합니다.
- 앱 UI는 현재 중국어 간체만 지원합니다. 이 문서는 6개 언어로 작성되어 있습니다.
- 애플릿은 유니버설(`arm64` + `x86_64`)이며 ad-hoc 서명되어 있고 공증되지 않았습니다.

### 설치

1. [Releases 페이지](../../releases/latest)에서 `MacPowerMode-1.0.0.dmg`를 다운로드합니다.
2. DMG를 열고 **Mac 电源模式.app** 을 **Applications** 바로가기로 드래그합니다.
3. DMG를 꺼내고 응용 프로그램 폴더에서 앱을 엽니다.
4. 첫 실행: 앱이 공증되지 않았습니다. macOS가 실행을 차단하면 앱을 오른쪽 클릭 → **열기**, 또는 **시스템 설정 → 개인 정보 보호 및 보안 → 그래도 열기**를 선택합니다.

### 사용

앱: 모드를 클릭하면 됩니다. 설정을 변경할 때 macOS 관리자 인증 창이 나타납니다. **현재 상태 보기**로 언제든 상태를 확인할 수 있습니다.

명령줄:

```bash
./mac-power-mode.sh status        # 읽기 전용
./mac-power-mode.sh battery-keep  # 배터리 잠금 화면 네트워크 유지(덮개 닫으면 잠자기)
./mac-power-mode.sh lid-awake     # 덮개 닫아도 잠자지 않기
./mac-power-mode.sh lid-sleep     # 덮개 닫기 잠자기 복원
./mac-power-mode.sh default       # 초기 설정으로 복원
./mac-power-mode.sh menu          # 터미널 대화형 메뉴
```

모드 명령은 자동으로 `sudo`로 다시 실행됩니다. `status`와 `current-mode`에는 권한이 필요 없습니다.

### 주의

- **덮개 닫아도 잠자지 않기**는 커널 `SleepDisabled` 플래그를 설정하며 **재부팅 후에도 유지**됩니다. 사용 후에는 "덮개 닫기 취침" 또는 "기본값 복원"으로 되돌리세요.
- 덮개를 닫아도 잠자지 않는 MacBook을 가방에 넣지 마세요. 팬이 없는 MacBook Air는 과열되고 배터리가 소모됩니다.
- 배터리에서 `sleep 0`은 화면이 꺼진 상태에서도 전력 소비를 늘립니다.
- 이 도구는 `pmset`의 `disablesleep`, `sleep`, `displaysleep`만 변경하며 네트워크, 프록시, 보안 설정은 건드리지 않습니다.

### 빌드

```bash
./build.sh          # ~/Applications/Mac 电源模式.app 빌드
./build_dmg.sh      # dist/MacPowerMode-<version>.dmg 및 .sha256 생성
```

`build.sh`는 `osacompile`로 AppleScript 애플릿을 컴파일하고 `mac-power-mode.sh`와 `icon.icns`를 포함시키며 `Info.plist`를 갱신하고 ad-hoc 재서명합니다. `build_dmg.sh`는 앱, `Applications` 심볼릭 링크, `README.md`, `LICENSE`를 담은 DMG를 만들고 볼륨 아이콘 설정, 검증, SHA-256 생성까지 수행합니다. `make_icon.py`는 `icon.icns` 재생성용입니다(Python 3 + Pillow, 생성된 아이콘 포함).

### 라이선스

MIT — [LICENSE](LICENSE) 참고.

---

<a id="french"></a>
## Français

**Mac 电源模式 (Mac Power Mode)** est une petite applette macOS et un script shell qui réunit quatre états d'alimentation d'un MacBook : veille normale à la fermeture du capot, maintien éveillé capot fermé, réseau maintenu écran verrouillé sur batterie avec veille à la fermeture du capot, et restauration des réglages par défaut. L'outil ne modifie que quelques réglages `pmset` ; aucun accès réseau, aucune télémétrie.

### Modes

| Mode | Effet |
|---|---|
| **Veille capot fermé** | `pmset -a disablesleep 0`. La fermeture du capot met le Mac en veille normalement. Les autres réglages d'inactivité restent inchangés. |
| **Éveillé capot fermé** | `pmset -a disablesleep 1`. Le Mac continue de fonctionner capot fermé (écran éteint, Wi-Fi maintenu). Persiste après redémarrage. ⚠️ |
| **Réseau maintenu écran verrouillé sur batterie** | `disablesleep 0`, batterie `sleep 0`, `displaysleep 5`. Désactive la mise en veille système par inactivité sur batterie et éteint l'écran après 5 minutes. **La fermeture du capot met toujours en veille.** |
| **Restaurer les valeurs par défaut** | `disablesleep 0` ; batterie `sleep 1`, `displaysleep 30` ; alimentation secteur `sleep 0`, `displaysleep 0`. Restaure les valeurs d'origine de ce Mac avant la création de l'outil, pas un réglage usine universel. |

L'app affiche aussi la source d'alimentation, les valeurs de veille batterie/secteur, le comportement du capot et le mode déduit.

### Prérequis

- macOS 15 ou ultérieur recommandé (testé sur macOS 15.7.7, MacBook Air M3).
- Un MacBook pour les modes liés à la batterie.
- Mot de passe administrateur ou Touch ID pour modifier les réglages.
- L'interface de l'app est actuellement en chinois simplifié. Ce fichier README existe en six langues.
- Applette universelle (`arm64` + `x86_64`), signée ad hoc, non notariée.

### Installation

1. Téléchargez `MacPowerMode-1.0.0.dmg` depuis la [page Releases](../../releases/latest).
2. Ouvrez le DMG et glissez **Mac 电源模式.app** vers le raccourci **Applications**.
3. Éjectez le DMG et lancez l'app depuis Applications.
4. Premier lancement : l'app est signée ad hoc. Si macOS la bloque, cliquez droit sur l'app → **Ouvrir**, ou allez dans **Réglages Système → Confidentialité et sécurité → Ouvrir quand même**.

### Utilisation

Application : cliquez sur un mode ; une demande d'autorisation macOS apparaît lors de la modification. Utilisez **Afficher l'état** à tout moment.

Ligne de commande :

```bash
./mac-power-mode.sh status        # lecture seule
./mac-power-mode.sh battery-keep  # réseau maintenu écran verrouillé sur batterie (le capot fermé met en veille)
./mac-power-mode.sh lid-awake     # éveillé capot fermé
./mac-power-mode.sh lid-sleep     # veille capot fermé
./mac-power-mode.sh default       # restaurer les réglages initiaux
./mac-power-mode.sh menu          # menu interactif dans le terminal
```

Les commandes de mode se relancent automatiquement via `sudo` ; `status` et `current-mode` n'ont pas besoin de privilèges.

### Sécurité

- **Éveillé capot fermé** active l'indicateur noyau `SleepDisabled` et **persiste après redémarrage**. Revenez à **Veille capot fermé** ou **Restaurer les valeurs par défaut** après utilisation.
- Ne placez jamais un MacBook éveillé capot fermé dans un sac : le MacBook Air sans ventilateur peut chauffer et la batterie se décharger.
- `sleep 0` sur batterie augmente la consommation, même écran éteint.
- L'outil n'écrit que `disablesleep`, `sleep` et `displaysleep` via `pmset` ; il ne touche pas aux réglages réseau, proxy ou sécurité.

### Compilation

```bash
./build.sh          # construit ~/Applications/Mac 电源模式.app
./build_dmg.sh      # construit dist/MacPowerMode-<version>.dmg + .sha256
```

`build.sh` compile l'applette AppleScript avec `osacompile`, y intègre `mac-power-mode.sh` et `icon.icns`, met à jour `Info.plist` puis la signe ad hoc. `build_dmg.sh` assemble un DMG contenant l'app, un raccourci `Applications`, `README.md` et `LICENSE`, applique une icône de volume, vérifie l'image et génère une somme SHA-256. `make_icon.py` régénère `icon.icns` (Python 3 + Pillow) ; l'icône est déjà fournie.

### Licence

MIT — voir [LICENSE](LICENSE).

---

<a id="german"></a>
## Deutsch

**Mac 电源模式 (Mac Power Mode)** ist ein kleines macOS-Applet mit Shell-Skript, das vier Energiezustände eines MacBooks in einem Fenster bündelt: normaler Deckel-Ruhezustand, wach bei geschlossenem Deckel, Netzwerk bei gesperrtem Bildschirm im Akkubetrieb mit Deckel-Ruhezustand und das Wiederherstellen der Standardwerte. Das Tool ändert nur einige `pmset`-Einstellungen. Kein Netzwerkzugriff, keine Telemetrie.

### Modi

| Modus | Wirkung |
|---|---|
| **Deckel-Ruhezustand** | `pmset -a disablesleep 0`. Beim Schließen des Deckels geht das MacBook normal in den Ruhezustand. Andere Leerlauf-Einstellungen bleiben unverändert. |
| **Wach bei geschlossenem Deckel** | `pmset -a disablesleep 1`. Das MacBook läuft bei geschlossenem Deckel weiter (Display aus, WLAN bleibt aktiv). Bleibt nach einem Neustart aktiv. ⚠️ |
| **Netzwerk bei gesperrtem Bildschirm im Akkubetrieb** | `disablesleep 0`, Akku `sleep 0`, `displaysleep 5`. Deaktiviert den Leerlauf-Ruhezustand im Akkubetrieb und schaltet das Display nach 5 Minuten aus. **Beim Schließen des Deckels geht es weiterhin in den Ruhezustand.** |
| **Standard wiederherstellen** | `disablesleep 0`; Akku `sleep 1`, `displaysleep 30`; Netzteil `sleep 0`, `displaysleep 0`. Stellt die vor dem Erstellen des Tools auf diesem Mac erfassten Werte wieder her, kein universeller Werksreset. |

Die App zeigt außerdem die Stromquelle, die Ruhezustandswerte für Akku/Netzteil, das Deckelverhalten und den abgeleiteten Modus an.

### Voraussetzungen

- macOS 15 oder neuer empfohlen (getestet unter macOS 15.7.7, MacBook Air M3).
- Ein MacBook für akkubezogene Modi.
- Administratorpasswort oder Touch ID zum Ändern der Einstellungen.
- Die Benutzeroberfläche der App ist derzeit auf vereinfachtem Chinesisch. Dieses README liegt in sechs Sprachen vor.
- Applet ist universal (`arm64` + `x86_64`), ad-hoc signiert, nicht notarisiert.

### Installation

1. Lade `MacPowerMode-1.0.0.dmg` von der [Releases-Seite](../../releases/latest) herunter.
2. Öffne das DMG und ziehe **Mac 电源模式.app** auf die **Applications**-Verknüpfung.
3. Wirf das DMG aus und öffne die App aus „Programme“.
4. Erster Start: Die App ist ad-hoc signiert. Wenn macOS sie blockiert, Rechtsklick auf die App → **Öffnen**, oder **Systemeinstellungen → Datenschutz & Sicherheit → Trotzdem öffnen**.

### Nutzung

App: Modus anklicken. Beim Ändern erscheint der normale macOS-Autorisierungsdialog für das Administratorkennwort. **Status anzeigen** zeigt jederzeit den aktuellen Zustand.

Kommandozeile:

```bash
./mac-power-mode.sh status        # nur lesen
./mac-power-mode.sh battery-keep  # Netzwerk bei gesperrtem Bildschirm im Akkubetrieb (Deckel schließt = Ruhezustand)
./mac-power-mode.sh lid-awake     # wach bei geschlossenem Deckel
./mac-power-mode.sh lid-sleep     # Deckel-Ruhezustand wiederherstellen
./mac-power-mode.sh default       # ursprüngliche Ruhezustandseinstellungen wiederherstellen
./mac-power-mode.sh menu          # interaktives Terminal-Menü
```

Modusbefehle starten sich automatisch per `sudo` neu; `status` und `current-mode` benötigen keine Rechte.

### Sicherheit

- **Wach bei geschlossenem Deckel** setzt das Kernel-Flag `SleepDisabled` und **bleibt nach einem Neustart aktiv**. Danach wieder auf **Deckel-Ruhezustand** oder **Standard wiederherstellen** umschalten.
- Ein MacBook im Modus „wach bei geschlossenem Deckel“ niemals in eine Tasche legen: Das lüfterlose MacBook Air kann überhitzen und der Akku entlädt sich.
- `sleep 0` im Akkubetrieb erhöht den Energieverbrauch auch bei ausgeschaltetem Display.
- Das Tool schreibt nur `disablesleep`, `sleep` und `displaysleep` über `pmset`; Netzwerk-, Proxy- oder Sicherheitseinstellungen werden nicht angefasst.

### Bauen

```bash
./build.sh          # baut ~/Applications/Mac 电源模式.app
./build_dmg.sh      # baut dist/MacPowerMode-<version>.dmg + .sha256
```

`build.sh` kompiliert das AppleScript-Applet mit `osacompile`, bettet `mac-power-mode.sh` und `icon.icns` ein, aktualisiert `Info.plist` und signiert ad hoc neu. `build_dmg.sh` erstellt ein DMG mit App, `Applications`-Symlink, `README.md` und `LICENSE`, setzt ein Volume-Symbol, prüft das Image und erzeugt eine SHA-256-Prüfsumme. `make_icon.py` erzeugt `icon.icns` neu (Python 3 + Pillow); das Icon ist bereits enthalten.

### Lizenz

MIT — siehe [LICENSE](LICENSE).
