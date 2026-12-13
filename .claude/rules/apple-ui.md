# 화면(UI) 작업 규칙: Apple 디자인

화면을 만들거나 고칠 때(웹, iOS, macOS 모두)는 아래를 기본으로 적용한다. 임의로 "예쁘게" 바꾸지 않는다.

스킬 두 개를 쓴다. `apple-hig`는 화면 작업에 항상, `apple-motion`은 터치·드래그·시트·애니메이션·전환이 들어갈 때 추가로. 이 프로젝트에 두 스킬이 보이지 않으면 아래 규칙 중 스킬을 읽는 부분(1번, 리퀴드 글래스의 iOS 항목)만 건너뛰고, 스킬이 없다고 사용자에게 한 줄로 알린다. 나머지 규칙(2~4번)은 그대로 지킨다.

## 규칙

1. 화면 작업을 시작하기 전에 `apple-hig` 스킬의 `SKILL.md`를 읽는다. 움직임이 있으면 `apple-motion`도 읽는다.
2. 바꾼 이유는 규칙 이름으로 말한다. `apple-hig`는 `파일 › 제목`(예: `buttons.md › Style`), `apple-motion`은 섹션 이름(예: `Interruptibility`)으로 쓴다. 근거가 없는 변경은 "내 판단"이라고 밝힌다.
3. 요청하지 않은 색, 글꼴, 간격, 둥글기, 그림자는 바꾸지 않는다. 바꾸고 싶으면 근거와 함께 먼저 제안한다.
4. 모션은 `prefers-reduced-motion`, 투명 효과는 `prefers-reduced-transparency`와 `prefers-contrast: more`에 대한 대응을 함께 만든다.

## 리퀴드 글래스

- **웹:** [dashersw/liquid-glass-js](https://github.com/dashersw/liquid-glass-js)를 쓴다 (MIT, WebGL2, 페이지 캡처에 html2canvas 필요). npm에 배포되지 않아 파일(`container.js`, `button.js`, `glass.css`)을 직접 가져와야 한다. 접근성, 성능, 모바일 터치 최적화는 아직 로드맵 단계다.
  - 상단바, 탭바, 작은 컨트롤 같은 **떠 있는 기능 레이어에만** 쓴다. 본문 콘텐츠 위에는 쓰지 않는다 (`liquid-glass.md › The two layers`).
  - WebGL2가 없거나 `prefers-reduced-transparency`, `prefers-contrast: more`이면 CSS `backdrop-filter` 또는 불투명 배경으로 대체한다.
  - 같은 이름의 npm 패키지 `liquid-glass-js`는 다른 작성자의 별개 프로젝트다. 내용을 확인하기 전에는 쓰지 않는다.
- **iOS 앱:** HIG Liquid Glass 가이드를 따른다. `apple-hig` 스킬 폴더의 `references/hig/liquid-glass.md`와 `materials.md`.
