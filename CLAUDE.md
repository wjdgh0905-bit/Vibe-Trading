# 화면(UI) 작업 규칙: Apple 디자인

화면을 만들거나 고칠 때(웹, iOS, macOS 모두)는 아래를 기본으로 적용한다. 임의로 "예쁘게" 바꾸지 않는다.

## 스킬 두 개 (둘 다 원래 이름이 `apple-design`이라 이름을 바꿔 설치함)

| 스킬 | 언제 | 내용 | 출처 |
| --- | --- | --- | --- |
| `apple-hig` | 화면을 만들거나 고치거나 검토할 때 항상 | 애플 HIG 기반 규칙: 여백, 글자 크기, 색, 레이아웃, 다크 모드, Dynamic Type, 접근성, Liquid Glass | dickwu/apple-design-skill (commit 244c446) |
| `apple-motion` | 터치, 드래그, 시트, 애니메이션, 전환이 들어갈 때 추가로 | WWDC 기반 움직임: 누르는 즉시 반응, 스프링, 중단 가능한 모션, 제스처 | emilkowalski/skills 의 `apple-design` |

업데이트하려고 `npx skills add`를 다시 실행하면 둘 다 `apple-design`으로 설치되어 서로 덮어쓴다. 설치 직후 폴더 이름과 `SKILL.md`의 `name:`을 위 이름으로 다시 바꿀 것. `skills-lock.json`은 이 둘을 추적하지 않는다. `apple-hig`는 업스트림 저장소 전체가 복사되어 와서, 유지보수용 파일(`AGENTS.md`, `plugin/`, `.github/` 등)은 지웠다. 이름이 겹치는 복사본과 읽을 때마다 컨텍스트에 끼어드는 안내 파일을 막기 위해서다.

## 규칙

1. 화면 작업을 시작하기 전에 `apple-hig`의 `SKILL.md`를 읽는다. 움직임이 있으면 `apple-motion`도 읽는다.
2. 바꾼 이유는 규칙 이름으로 말한다. `apple-hig`는 `파일 › 제목`(예: `buttons.md › Style`), `apple-motion`은 섹션 이름(예: `Interruptibility`)으로 쓴다. 근거가 없는 변경은 "내 판단"이라고 밝힌다.
3. 요청하지 않은 색, 글꼴, 간격, 둥글기, 그림자는 바꾸지 않는다. 바꾸고 싶으면 근거와 함께 먼저 제안한다.
4. 모션은 `prefers-reduced-motion`, 투명 효과는 `prefers-reduced-transparency`와 `prefers-contrast: more`에 대한 대응을 함께 만든다.

## 리퀴드 글래스

- **웹:** [dashersw/liquid-glass-js](https://github.com/dashersw/liquid-glass-js)를 쓴다 (MIT, WebGL2, 페이지 캡처에 html2canvas 필요). npm에 배포되지 않아 파일(`container.js`, `button.js`, `glass.css`)을 직접 가져와야 한다. 접근성, 성능, 모바일 터치 최적화는 아직 로드맵 단계다.
  - 상단바, 탭바, 작은 컨트롤 같은 **떠 있는 기능 레이어에만** 쓴다. 본문 콘텐츠 위에는 쓰지 않는다 (`liquid-glass.md › The two layers`).
  - WebGL2가 없거나 `prefers-reduced-transparency`, `prefers-contrast: more`이면 CSS `backdrop-filter` 또는 불투명 배경으로 대체한다.
  - 같은 이름의 npm 패키지 `liquid-glass-js`는 다른 작성자의 별개 프로젝트다. 내용을 확인하기 전에는 쓰지 않는다.
- **iOS 앱:** HIG Liquid Glass 가이드를 따른다. `.claude/skills/apple-hig/references/hig/liquid-glass.md`와 `materials.md`.
