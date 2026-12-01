# touchpad-tools

리눅스 노트북 터치패드를 맥북처럼 편하게 쓰기 위한 작은 도구 모음입니다.

- **타이핑 중 터치 잠금**: 키보드를 치는 동안 손바닥이 터치패드에 닿아도 커서가 튀지 않습니다.
- **Fn+F5 모드 전환**: 단축키 하나로 터치패드 모드를 바꾸고, 화면에 알림이 뜹니다.
- **네 손가락 스와이프 화면 잠금**: 네 손가락으로 아래로 쓸면 화면이 잠기고 꺼집니다.

Ubuntu, GNOME 46 (Wayland), 삼성 갤럭시북에서 만들고 테스트했습니다. 다른 GNOME 노트북에서도 대부분 그대로 동작합니다.

---

## 기능

### 1. 타이핑 중 터치 잠금 (`tp-typing-guard`)

GNOME 기본 설정 대신, 커널 입력 장치에서 직접 키 입력을 감지해서 키를 누르는 순간 터치패드를 막습니다.

- 키를 누르면 터치패드를 바로 막고, 마지막 키에서 **0.6초** 뒤에 풀어줍니다.
- Ctrl, Shift, Alt, Super, CapsLock 같은 보조키는 타이핑으로 치지 않습니다. 그래서 `Ctrl+클릭`이나 `Shift+스크롤`은 그대로 됩니다.
- 서비스가 시작될 때 연결되어 있던 키보드는 내장, 외장 모두 감지합니다. 나중에 연결한 키보드를 인식시키려면 Fn+F5로 모드를 한 바퀴 돌리거나 `systemctl --user restart tp-typing-guard`를 실행하세요.

### 2. Fn+F5 모드 전환 (`tp-hotkey`, `toggle-dwt`, `tp-osd`)

Fn+F5를 누를 때마다 터치패드 모드가 순서대로 바뀌고, 화면 아래쪽에 애니메이션 알림이 뜹니다.

```
터치패드 켜짐  →  타이핑 중 비활성화  →  터치패드 꺼짐  →  (처음으로)
```

| 모드 | 동작 |
|---|---|
| 터치패드 켜짐 | 평소처럼 사용 |
| 타이핑 중 비활성화 | `tp-typing-guard` 켜짐 |
| 터치패드 꺼짐 | 터치패드 완전히 끔 (마우스만 사용) |

갤럭시북의 Fn+F5는 `Ctrl+Super+F24`를 보냅니다. GNOME은 F24를 단축키로 잡지 못해서 `tp-hotkey`가 입력 장치에서 직접 읽습니다. 다른 노트북이라면 `bin/tp-hotkey`의 `KEY_F24` 값을 원하는 키 코드로 바꾸면 됩니다.

### 3. 네 손가락 스와이프 화면 잠금 (`tp-swipe-lock`)

네 손가락을 터치패드에 대고 **아래로 쓸면** 화면이 잠기고 꺼집니다. 자리를 비울 때 쓰기 좋습니다.

- 터치패드를 독점하지 않아서 GNOME의 세 손가락 제스처(작업 공간 전환, 개요 화면)는 그대로 동작합니다.
- 너무 짧거나 대각선으로 쓴 경우는 무시하고, 한 번 잠근 뒤 2초 동안은 다시 잠그지 않아 실수로 잠기는 일을 줄였습니다.
- 타이핑 중 터치 잠금이 터치패드를 막고 있을 때는 스와이프도 감지하지 않습니다. 그래서 타자를 치다 손이 스쳐도 잠기지 않습니다.
- GNOME 화면 보호기(`org.gnome.ScreenSaver.SetActive`)로 잠급니다. 그래서 잠금과 동시에 화면이 검게 꺼집니다. 이 방법이 실패하면 `loginctl lock-session`으로 잠급니다.

---

## 요구 사항

- Linux, GNOME (Wayland 또는 X11)
- Python 3. 추가로 설치할 패키지는 없습니다. 알림 창(`tp-osd`)에는 Ubuntu에 기본으로 깔려 있는 `python3-gi`와 `python3-cairo`가 필요합니다.
- `/dev/input`을 읽을 권한. 사용자가 `input` 그룹에 있어야 합니다.

```bash
sudo usermod -aG input $USER
```

그룹을 추가했다면 로그아웃한 뒤 다시 로그인하세요.

## 설치

```bash
git clone https://github.com/taehyeon03/touchpad-tools.git
cd touchpad-tools
./install.sh
```

`install.sh`가 하는 일은 다음과 같습니다.

1. `bin/`의 스크립트를 `~/.local/bin`에 복사합니다.
2. `systemd/`의 서비스 파일을 `~/.config/systemd/user`에 복사합니다.
3. `tp-hotkey`와 `tp-swipe-lock` 서비스를 켜고, 로그인할 때마다 자동으로 실행되게 합니다.

`tp-typing-guard`는 Fn+F5로 켜고 끄기 때문에 처음에는 꺼져 있습니다. 항상 켜 두려면 아래 명령을 실행하세요.

```bash
systemctl --user enable --now tp-typing-guard
```

## 설정

### 스와이프 잠금

아래 명령으로 설정 파일을 엽니다.

```bash
systemctl --user edit tp-swipe-lock
```

열린 파일에 필요한 값을 넣습니다.

```ini
[Service]
Environment=TP_LOCK_FINGERS=4     # 손가락 수: 3, 4, 5
Environment=TP_LOCK_DIR=down      # 방향: down 또는 up
Environment=TP_LOCK_DIST=0.30     # 쓸어야 하는 거리 (터치패드 높이 대비 비율)
```

> 세 손가락은 GNOME 기본 제스처와 겹치므로 4를 권장합니다.

### 타이핑 중 터치 잠금

`bin/tp-typing-guard` 맨 위의 `IDLE = 0.6`이 마지막 키 입력 뒤 터치패드를 다시 켜기까지 걸리는 시간(초)입니다.

## 테스트

실제로 잠그지 않고 스와이프가 감지되는지만 확인할 수 있습니다.

```bash
systemctl --user stop tp-swipe-lock
TP_LOCK_DRYRUN=1 ~/.local/bin/tp-swipe-lock
# 네 손가락으로 아래로 쓸면 "lock"이 출력됩니다
systemctl --user start tp-swipe-lock
```

서비스 로그는 아래 명령으로 봅니다.

```bash
journalctl --user -u tp-swipe-lock -u tp-hotkey -u tp-typing-guard -f
```

## 문제 해결

| 증상 | 해결 |
|---|---|
| `Permission denied: '/dev/input/...'` | `input` 그룹에 추가한 뒤 다시 로그인하세요. |
| `no touchpad found` | `cat /proc/bus/input/devices`에서 터치패드 이름을 확인하세요. 이름에 `Touchpad`가 들어가 있지 않다면 스크립트의 `'Touchpad'` 문자열을 그 이름으로 바꾸세요. |
| Fn+F5가 반응하지 않음 | `sudo evtest`로 해당 키의 코드를 확인한 뒤 `tp-hotkey`의 `KEY_F24` 값을 바꾸세요. |
| 스와이프해도 잠기지 않음 | 위의 DRYRUN 테스트로 감지되는지 먼저 확인하세요. 감지가 잘 안 되면 `TP_LOCK_DIST`를 낮추세요. |

## 제거

```bash
systemctl --user disable --now tp-hotkey tp-swipe-lock tp-typing-guard
rm ~/.local/bin/{tp-typing-guard,tp-hotkey,tp-osd,tp-swipe-lock,toggle-dwt}
rm ~/.config/systemd/user/{tp-hotkey,tp-typing-guard,tp-swipe-lock}.service
systemctl --user daemon-reload
```

## 파일 구조

```
bin/
  tp-typing-guard   타이핑 중 터치패드 막기
  tp-hotkey         Fn+F5 감지
  toggle-dwt        모드 전환 (켜짐 → 타이핑 중 비활성화 → 꺼짐)
  tp-osd            화면 알림 창
  tp-swipe-lock     네 손가락 스와이프 잠금
systemd/            사용자 서비스 파일
install.sh          설치 스크립트
```

## 동작 원리

모든 도구는 `/dev/input/event*`를 직접 읽습니다. 그래서 Wayland에서도 따로 데몬을 깔 필요가 없습니다.

- **타이핑 중 터치 잠금**: 키 입력이 들어오면 `EVIOCGRAB`으로 터치패드를 독점해서 다른 프로그램이 입력을 받지 못하게 합니다.
- **스와이프 잠금**: 터치패드를 독점하지 않고 읽기만 합니다. 커널이 보내는 손가락 수 신호(`BTN_TOOL_QUADTAP`)가 켜져 있는 동안 세로 이동 거리를 재고, 정해진 거리를 넘으면 잠급니다.

## 라이선스

MIT
