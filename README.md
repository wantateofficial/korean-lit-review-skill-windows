# 논문 선행연구용 스킬 (for Windows)

> [!WARNING]
> **Windows에서는 Python 3.9 이상이 꼭 필요합니다. 설치하지 않으면 작동하지 않습니다.**
>
> | 순서 | 할 일 |
> |---|---|
> | 1 | [python.org](https://www.python.org/downloads/windows/)에서 **Windows installer (64-bit)** 내려받기 |
> | 2 | 설치 첫 화면에서 **"Add python.exe to PATH" 체크** |
> | 3 | 명령 프롬프트에서 `py --version` 입력 → `Python 3.x.x`가 나오면 정상 |
>
> Microsoft Store의 python(앱 실행 별칭)은 사용하지 마세요.

Mac 사용자는 [korean-lit-review-skill (for Mac)](https://github.com/wantateofficial/korean-lit-review-skill)을 사용하세요.

Claude에게 "○○ 선행연구 찾아서 정리해 줘"라고 요청하면 국내외 논문을 검색해 표로 정리합니다.

---

## 한눈에 보기

| 항목 | 내용 |
|---|---|
| 대상 | Windows 10/11 + Claude Desktop 또는 Claude Code |
| 검색 범위 | KCI 학술지 논문, RISS 학위·국내학술논문, 해외 논문 |
| 필요한 것 | **Python 3.9 이상**, KCI Open API 키(무료) |
| 설치 | `install.ps1` 실행 (자동 설정) |
| 결과물 | 선행연구 표, 연구 흐름, 연구 공백, 우선 읽을 논문 |

## 작동 원리

```mermaid
flowchart TB
    A["주제 입력"] --> B["① 검색어 확장<br/>동의어, 영어"]
    B --> C["② 통합 검색<br/>KCI, RISS, 해외"]
    C --> D["③ 중복 제거<br/>본제목 기준"]
    D --> E["④ 선별<br/>초록, 피인용 수"]
    E --> F["⑤ 참고문헌 추적<br/>KCI 상세"]
    F --> G["⑥ 정리<br/>표, 흐름, 공백"]
    F -. "놓친 연구 재검색" .-> C
```

| 단계 | 처리 내용 | 담당 |
|---|---|---|
| ① 검색어 확장 | 동의어, 관련어, 영어 검색어 생성 (예: 신어 → 신조어, 새말, Korean neologism) | 스킬 |
| ② 통합 검색 | 세 출처를 한 번에 검색 | MCP 서버 |
| ③ 중복 제거 | 부제를 뺀 본제목으로 같은 논문을 합치고 다른 출처는 `also_in`에 기록 | MCP 서버 |
| ④ 선별 | 초록, 연구 대상, 방법, 피인용 수로 관련도 판단 | 스킬 |
| ⑤ 참고문헌 추적 | 핵심 KCI 논문의 키워드·참고문헌으로 재검색 | MCP 서버 + 스킬 |
| ⑥ 정리 | 선행연구 표, 연구 흐름, 연구 공백, 우선 읽을 논문 5편 | 스킬 |

## 데이터 출처

| 출처 | 범위 | 접근 방식 | 키 | 주요 정보 | 제약 |
|---|---|---|---|---|---|
| KCI | 국내 등재 학술지 | 공식 Open API | 필요(무료) | 초록, 키워드, 피인용 수, 참고문헌 | 신청 IP에서만 작동 |
| RISS | 석·박사 학위논문, 국내학술논문 | 공개 검색 화면 | 불필요 | 서지, 초록 일부 | 요청 간격 10초, 피인용 수 없음 |
| OpenAlex | 해외 논문 약 2.5억 편 | 공식 API | 선택(무료) | 초록, 피인용 수, DOI | 키 없으면 공용 사용량 제한 |
| Crossref | 해외 논문(DOI 등록분) | 공식 API | 불필요 | 서지, 피인용 수, DOI | OpenAlex가 막힐 때 대체 |
| Google Scholar | 해외 논문 | SerpAPI | 선택(유료) | 검색 결과, 피인용 수 | 직접 자동 검색은 금지되어 있어 기본은 링크만 제공 |

해외 검색 순서: **SerpAPI 키가 있으면 Google Scholar → 없으면 OpenAlex → 막히면 Crossref**

## 구성

| 구성 요소 | 파일 | 역할 |
|---|---|---|
| MCP 서버 | `research_mcp.py` | 검색 기능 전체. Python 표준 라이브러리만 사용 |
| 자동 설치 | `install.ps1` | Python 확인, 키 입력, 연결 점검, Claude 설정 추가 |
| 점검 | `test.bat` | 더블클릭으로 연결 점검과 예시 검색 |
| 설정 예시 | `claude_desktop_config.example.json` | 수동 설치용 설정 예시 |
| 스킬 | `skill/korean-lit-review/SKILL.md`, `korean-lit-review.zip` | 검색 순서와 정리 형식을 Claude에 지시 |

```mermaid
flowchart LR
    U["사용자"] --> C["Claude"]
    S["스킬<br/>작업 순서"] --> C
    C <--> M["MCP 서버<br/>research_mcp.py"]
    P["Python 3.9+"] -. "실행" .-> M
    M --> K["KCI API"]
    M --> R["RISS 검색 화면"]
    M --> O["OpenAlex / Crossref"]
```

## MCP 도구

| 도구 | 기능 |
|---|---|
| `search_all` | KCI + RISS + 해외 논문 통합 검색, 중복 제거 |
| `kci_search` | KCI 논문 검색 |
| `kci_article_detail` | KCI 논문 상세: 전체 초록, 키워드, 참고문헌 |
| `riss_search` | RISS 학위논문·국내학술논문 검색 |
| `scholar_search` | 해외 논문 검색 |

---

## 설치

### 0. Python 설치 (필수)

맨 위 경고 상자의 순서대로 설치합니다.

### 1. KCI Open API 키 발급 (무료, 약 1주일)

| 순서 | 할 일 |
|---|---|
| 1 | [KCI](https://www.kci.go.kr) 로그인 (한국연구재단 KRI 회원가입으로 계정 생성) |
| 2 | KCI 데이터 제공 → OPEN API → **OPEN API 키신청** |
| 3 | 이용 목적, 기간, **신청 IP**(현재 인터넷의 공인 IP) 입력 후 제출 |
| 4 | 승인 후 이메일로 키 수령 |

> 다른 네트워크에서 쓰려면 KCI 마이페이지에서 IP를 추가합니다.

### 2. 내려받기

이 페이지의 **Code → Download ZIP**을 누르고 `문서\korean-lit-review-skill-windows`에 압축을 풉니다.

### 3. 자동 설치

1. 압축을 푼 폴더 빈 곳에서 Shift + 오른쪽 클릭 → **PowerShell 창 열기**
2. 아래 명령을 붙여 넣고 Enter
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\install.ps1
   ```
3. KCI API 키를 입력합니다.
4. Claude Desktop을 트레이 아이콘에서 **Quit**으로 완전히 종료한 뒤 다시 실행합니다.

| install.ps1 단계 | 처리 내용 |
|---|---|
| 1/4 Python 확인 | 3.9 이상이 없으면 설치 페이지를 열고 중단 |
| 2/4 키 입력 | KCI API 키 입력 |
| 3/4 연결 점검 | KCI, 해외 검색 연결 확인 |
| 4/4 Claude 설정 | `%APPDATA%\Claude\claude_desktop_config.json`에 추가. 기존 파일은 `.bak`으로 백업, Store판 Claude 경로도 처리 |

### 4. 확인

`test.bat`을 더블클릭하고 키를 입력합니다. `[성공]`이 나오면 정상입니다.

### 5. 스킬 추가

| 환경 | 방법 |
|---|---|
| Claude Desktop / claude.ai | 설정 → Capabilities → Skills → `korean-lit-review.zip` 업로드 |
| Claude Code | `skill\korean-lit-review` 폴더를 `%USERPROFILE%\.claude\skills\`에 복사 |

### 6. 사용 예

> 신어 형성에 관한 선행연구를 2010년 이후로 찾아서 표로 정리하고, 연구 공백도 짚어 줘

<details>
<summary><b>수동 설치 (자동 설치가 안 될 때, Claude Code)</b></summary>

Claude Desktop → 설정 → 개발자 → **Edit Config**에 아래를 추가합니다.
Python 경로는 명령 프롬프트에서 `py -3 -c "import sys; print(sys.executable)"`로 확인합니다.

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
> JSON 경로에서는 `\`를 `\\`로 씁니다.

Claude Code:
```bat
claude mcp add korean-research -s user -e KCI_API_KEY=발급받은키 -e PYTHONUTF8=1 -- py -3 "%USERPROFILE%\Documents\korean-lit-review-skill-windows\research_mcp.py"
```

명령 프롬프트 테스트:
```bat
set KCI_API_KEY=발급받은키
py -3 research_mcp.py --check
py -3 research_mcp.py --test "신어 형성" "Korean neologism"
```
</details>

---

## 설정값

| 이름 | 필수 | 설명 |
|---|---|---|
| `KCI_API_KEY` | 필수 | KCI Open API 인증키 |
| `PYTHONUTF8` | 권장 | `1`로 두면 한글 입출력이 안전합니다 (install.ps1이 자동 설정) |
| `OPENALEX_API_KEY` | 선택 | OpenAlex 무료 키. 해외 검색을 자주 할 때 권장 |
| `OPENALEX_MAILTO` | 선택 | OpenAlex에 전달할 연락 이메일 |
| `SERPAPI_KEY` | 선택 | Google Scholar 결과 사용. 무료 한도 초과 시 유료 |
| `RISS_MIN_INTERVAL` | 선택 | RISS 요청 간격(초). 기본 10 |

## 자주 나는 문제

| 증상 | 해결 |
|---|---|
| `'py'은(는) 내부 또는 외부 명령...이 아닙니다` | Python 설치 프로그램을 다시 실행해 **Add python.exe to PATH**를 체크합니다. |
| `python` 입력 시 Microsoft Store가 열림 | 설정 → 앱 → 고급 앱 설정 → **앱 실행 별칭**에서 python.exe, python3.exe를 끕니다. |
| 도구 목록에 `korean-research`가 없음 | Claude를 트레이에서 Quit한 뒤 다시 실행합니다. |
| 한글이 깨짐 | 설정의 `env`에 `"PYTHONUTF8": "1"`이 있는지 확인합니다. |
| KCI만 실패 | 키 오타이거나 신청 IP와 현재 IP가 다릅니다. KCI 마이페이지에서 IP를 추가합니다. |
| 해외 결과가 Crossref로만 나옴 | OpenAlex 공용 사용량이 찼습니다. OpenAlex 무료 키를 넣습니다. |
| 검색이 10~20초 걸림 | 정상입니다. RISS robots.txt가 요청 간격 10초를 요구합니다. |

## 이용 수칙

| 수칙 | 이유 |
|---|---|
| API 키를 GitHub 등에 올리지 않기 | 키는 개인·IP별로 발급됩니다 |
| 검색 결과 데이터를 재배포하지 않기 | KCI 이용 조건상 원천 데이터의 제3자 제공·재배포 금지. 이 저장소에는 코드만 있습니다 |
| KCI 출처 표기 | KCI 데이터를 쓴 결과물에는 "KCI(한국학술지인용색인) 데이터 활용"을 밝혀야 합니다 |
| RISS 요청 간격 유지 | RISS 공식 API는 기관 전용이라 공개 검색 화면을 읽습니다. 서버 부담을 줄이기 위해 10초 간격을 지킵니다 |
| 인용 전 원문 대조 | 자동 수집한 서지 정보에는 오류가 있을 수 있습니다 |

## 라이선스

코드는 [MIT License](LICENSE)를 따릅니다.
검색 데이터의 권리와 이용 조건은 각 제공처(KCI, RISS, OpenAlex, Crossref, Google Scholar)를 따릅니다.
