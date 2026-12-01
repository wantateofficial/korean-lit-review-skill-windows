# 논문 선행연구용 스킬 (for Windows)

> ## ⚠️ 반드시 먼저 읽어 주세요: Windows에서는 Python 설치가 꼭 필요합니다
>
> 이 도구는 **Python 3.9 이상**으로 실행됩니다. Windows에는 Python이 기본으로 들어 있지 않아서, **설치하지 않으면 아예 작동하지 않습니다.**
>
> - [python.org/downloads](https://www.python.org/downloads/windows/)에서 **Windows installer (64-bit)** 를 받아 설치하세요.
> - 설치 첫 화면 아래쪽의 **"Add python.exe to PATH"를 반드시 체크**하세요. 체크하지 않으면 Claude가 Python을 찾지 못합니다.
> - **Microsoft Store의 "python"(앱 실행 별칭)은 쓰지 마세요.** 명령 프롬프트에서 `python`을 쳤을 때 Store가 열리면 진짜 Python이 아닙니다.
> - 설치 확인: 명령 프롬프트(cmd)에서 `py --version` → `Python 3.x.x`가 나오면 정상입니다.

Mac 사용자는 Mac 버전 저장소를 쓰세요 → [korean-lit-review-skill (for Mac)](https://github.com/wantateofficial/korean-lit-review-skill)

---

Claude에게 **"○○ 선행연구 찾아서 정리해줘"** 한마디로 국내외 선행연구를 찾고 표로 정리하게 해 주는 도구입니다.
KCI(한국학술지인용색인), RISS(학위논문·국내학술논문), 해외 논문(OpenAlex·Crossref, 선택적으로 Google Scholar)을 한 번에 검색합니다.

## 왜 만들었나

논문을 쓸 때 선행연구 조사는 시간이 가장 많이 드는 일 중 하나입니다.

- KCI, RISS, Google Scholar를 **각각 따로** 들어가서 같은 검색어를 몇 번씩 바꿔 넣어야 합니다.
- 학위논문은 KCI에 없고, 학술지 논문의 피인용 정보는 RISS에 없어서 **한 곳만 봐서는 빠지는 연구**가 생깁니다.
- 찾은 논문을 엑셀에 옮기고, 참고문헌을 따라가며 또 찾는 일이 반복됩니다.

이 도구는 그 반복 작업을 Claude에게 맡기기 위해 만들었습니다. 연구자는 주제와 기간만 말하고, **어떤 논문을 읽을지 판단하는 일**에 시간을 쓰면 됩니다.

## 무엇을 할 수 있나

| 단계 | Claude가 하는 일 |
|---|---|
| 1. 검색어 넓히기 | 동의어·관련어·영어 검색어를 만듦 (예: 신어 → 신조어, 새말, Korean neologism) |
| 2. 통합 검색 | KCI + RISS(학위·국내학술) + 해외 논문을 한 번에 검색하고 중복을 합침 |
| 3. 고르기 | 초록·대상·방법·피인용 수를 보고 관련도 순으로 추림 |
| 4. 거슬러 올라가기 | 핵심 KCI 논문의 키워드와 참고문헌을 보고 놓친 연구를 더 찾음 |
| 5. 정리 | 선행연구 표, 연구 흐름, 연구 공백, 먼저 읽을 논문 5편 |

| 도구 | 하는 일 |
|---|---|
| `search_all` | KCI + RISS + 해외 논문 통합 검색, 본제목 기준 중복 제거 |
| `kci_search` | KCI 논문 검색 (초록, KCI 피인용 수, 학술지, 링크) |
| `kci_article_detail` | KCI 논문 상세: 전체 초록, 키워드, 참고문헌 목록 |
| `riss_search` | RISS 학위논문(석·박사)·국내학술논문 검색 |
| `scholar_search` | 해외 논문 검색 (OpenAlex → 막히면 Crossref, SerpAPI 키가 있으면 Google Scholar) |

**할 수 없는 것**: 논문 원문(PDF)은 가져오지 않습니다(서지·초록까지). Google Scholar는 자동 검색을 허용하지 않아 기본으로는 쓰지 않고, 검색 링크만 함께 줍니다. RISS 논문은 피인용 수가 나오지 않습니다.

---

## 설치 순서 (Windows)

### 0. Python 설치 (필수)
위 경고 상자대로 Python 3.9 이상을 설치하고 `py --version`으로 확인하세요.

### 1. KCI Open API 키 받기 (필수, 무료)
1. [KCI](https://www.kci.go.kr) 로그인 (KCI 개인회원은 한국연구재단 KRI 회원가입으로 만듭니다)
2. KCI 데이터 제공 → OPEN API → **OPEN API 키신청**
3. 이용 목적·기간·**신청 IP**(지금 쓰는 인터넷의 공인 IP)를 적어 제출
4. 담당자 승인 후(보통 1주일 안) 이메일로 키가 옵니다

> 개인 연구용은 온라인 신청으로 충분합니다. 기관 명의로 쓰려면 공문이 따로 필요합니다.
> 키는 신청한 IP에서만 작동할 수 있습니다. 다른 네트워크에서 쓰려면 KCI 마이페이지에서 IP를 추가하세요.

### 2. 내려받기
이 페이지 위쪽 초록색 **Code → Download ZIP** → 압축을 `문서\korean-lit-review-skill-windows` 폴더에 풉니다.
(또는 `git clone https://github.com/wantateofficial/korean-lit-review-skill-windows.git`)

### 3. 자동 설치 (권장)
1. 압축을 푼 폴더에서 빈 곳을 Shift + 오른쪽 클릭 → **"PowerShell 창 열기"** (또는 "터미널에서 열기")
2. 아래 명령을 붙여 넣고 Enter:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\install.ps1
   ```
3. KCI API 키를 물으면 붙여 넣습니다. 스크립트가 다음을 알아서 합니다.
   - Python 3.9 이상이 있는지 확인 (없으면 설치 페이지를 열고 멈춤)
   - KCI·해외 검색 연결 점검
   - Claude Desktop 설정 파일(`%APPDATA%\Claude\claude_desktop_config.json`)에 `korean-research` 추가 (기존 설정은 `.bak`으로 백업하고 다른 항목은 그대로 둠)
4. **Claude Desktop을 완전히 종료**(작업 표시줄 트레이 아이콘 → Quit)한 뒤 다시 실행합니다.

### 3-1. 수동 설치 (자동 설치가 안 될 때)
Claude Desktop → 설정 → 개발자(Developer) → **Edit Config**로 열고 아래를 넣습니다 (`claude_desktop_config.example.json` 참고).
`command`에는 Python 실행 파일의 **전체 경로**를 넣는 것이 가장 확실합니다. 경로는 cmd에서 `py -3 -c "import sys; print(sys.executable)"`로 확인하세요.

```json
{
  "mcpServers": {
    "korean-research": {
      "command": "C:\\Users\\내이름\\AppData\\Local\\Programs\\Python\\Python312\\python.exe",
      "args": ["C:\\Users\\내이름\\Documents\\korean-lit-review-skill-windows\\research_mcp.py"],
      "env": {
        "KCI_API_KEY": "발급받은키",
        "PYTHONUTF8": "1",
        "PYTHONIOENCODING": "utf-8"
      }
    }
  }
}
```
> JSON에서는 경로의 `\`를 `\\`로 두 번 써야 합니다.

### 4. 잘 되는지 확인
- 폴더의 **`test.bat`** 를 더블클릭 → KCI 키 입력 → `[성공]`이 나오면 정상입니다.
- 또는 cmd에서:
  ```bat
  set KCI_API_KEY=발급받은키
  py -3 research_mcp.py --test "신어 형성" "Korean neologism"
  ```
  RISS 규칙 때문에 10~20초쯤 걸립니다.

### 5. 스킬 넣기
- **Claude Desktop / claude.ai**: 설정 → Capabilities(기능) → Skills → 업로드에서 `korean-lit-review.zip` 올리기
- **Claude Code**: `skill\korean-lit-review` 폴더를 `%USERPROFILE%\.claude\skills\` 안에 복사

### 6. Claude Code(터미널)에서 쓰는 경우
```bat
claude mcp add korean-research -s user -e KCI_API_KEY=발급받은키 -e PYTHONUTF8=1 -- py -3 "%USERPROFILE%\Documents\korean-lit-review-skill-windows\research_mcp.py"
```

### 7. 써 보기
> 신어 형성에 관한 선행연구를 2010년 이후로 찾아서 표로 정리하고, 연구 공백도 짚어줘

---

## 자주 나는 문제 (Windows)

| 증상 | 해결 |
|---|---|
| `'py'은(는) 내부 또는 외부 명령...이 아닙니다` | Python이 없거나 PATH에 없습니다. python.org 설치 프로그램을 다시 실행해 **Add python.exe to PATH**를 체크하세요. |
| `python`을 치면 Microsoft Store가 열림 | Store 별칭입니다. 설정 → 앱 → 고급 앱 설정 → **앱 실행 별칭**에서 python.exe / python3.exe를 끄고, python.org 버전을 설치하세요. |
| Claude 도구 목록에 `korean-research`가 안 보임 | Claude를 트레이에서 완전히 종료 후 재실행. 그래도 안 되면 설정 → 개발자에서 서버 로그를 확인하세요. |
| 결과의 한글이 깨짐 | 설정의 `env`에 `"PYTHONUTF8": "1"`이 있는지 확인하세요 (install.ps1은 자동으로 넣습니다). |
| KCI만 실패 (`등록되지 않은 key` 등) | 키 오타, 또는 신청 IP와 지금 인터넷 IP가 다릅니다. KCI 마이페이지에서 IP를 추가하세요. |
| 해외 검색이 Crossref로만 나옴 | OpenAlex 무료 공용 사용량이 다 찬 것입니다. [openalex.org](https://openalex.org/settings/api)에서 무료 키를 받아 `env`에 `"OPENALEX_API_KEY"`로 넣으세요. |
| Microsoft Store 버전 Claude 사용 | 설정 파일 위치가 다를 수 있습니다. install.ps1은 Store 경로도 찾아서 함께 적용합니다. |

## 선택 설정 (환경 변수)

| 이름 | 필수 | 설명 |
|---|---|---|
| `KCI_API_KEY` | 필수 | KCI Open API 인증키 |
| `PYTHONUTF8` | 권장 | `1`로 두면 Windows에서 한글 입출력이 안전합니다 |
| `SERPAPI_KEY` | 선택 | 넣으면 해외 검색에 Google Scholar 결과를 씀 (무료 한도를 넘으면 유료) |
| `OPENALEX_API_KEY` | 선택 | OpenAlex 무료 키 (해외 검색을 많이 할 때) |
| `OPENALEX_MAILTO` | 선택 | OpenAlex에 알릴 연락 이메일 |
| `RISS_MIN_INTERVAL` | 선택 | RISS 요청 간격(초). 기본 10 (riss.kr robots.txt의 Crawl-delay) |

## 왜 검색이 10~20초 걸리나요?
RISS가 robots.txt로 **요청 사이 10초 간격**(Crawl-delay 10)을 요구해서, 학위논문과 국내학술논문을 차례로 가져오는 데 최소 10초가 걸립니다. KCI와 해외 검색은 그동안 동시에 진행됩니다. RISS 서버에 부담을 주지 않기 위한 것이니 간격을 줄이지 않는 것을 권합니다.

## 꼭 지켜 주세요

- **키를 GitHub에 올리지 마세요.** KCI 키는 개인별·IP별로 발급됩니다. Claude 설정 파일에만 두세요.
- **검색 결과 데이터를 다시 배포하지 마세요.** KCI 이용 조건상 받은 원천 데이터를 제3자에게 넘기거나 재배포할 수 없습니다. 이 저장소에는 코드만 있습니다.
- **출처를 밝혀 주세요.** KCI 데이터를 쓴 결과물(논문, AI 모델, 서비스)에는 "KCI(한국학술지인용색인) 데이터 활용"을 명시해야 합니다.
- **RISS에 무리를 주지 마세요.** RISS 공식 API는 기관·대학에만 발급되므로, 이 도구는 누구나 볼 수 있는 RISS 검색 화면을 읽습니다. RISS 화면 구조가 바뀌면 검색 부분을 고쳐야 할 수 있습니다.
- 도구가 돌려준 서지 정보는 반드시 원문과 대조해 확인한 뒤 인용하세요.

## 라이선스

코드는 [MIT License](LICENSE)입니다. 검색으로 가져온 데이터의 권리와 이용 조건은 각 제공처(KCI·RISS·OpenAlex·Crossref·Google Scholar)를 따릅니다.
