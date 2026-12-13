# 화면(UI) 작업 규칙: Apple 디자인

화면을 만들거나 고칠 때(웹, iOS, macOS 모두)는 `.claude/rules/apple-ui.md`의 규칙을 기본으로 적용한다. 규칙 본문은 그 파일에 있고, 자동으로 읽힌다. 임의로 "예쁘게" 바꾸지 않는다.

## 스킬 두 개 (둘 다 원래 이름이 `apple-design`이라 이름을 바꿔 설치함)

| 스킬 | 언제 | 내용 | 출처 |
| --- | --- | --- | --- |
| `apple-hig` | 화면을 만들거나 고치거나 검토할 때 항상 | 애플 HIG 기반 규칙: 여백, 글자 크기, 색, 레이아웃, 다크 모드, Dynamic Type, 접근성, Liquid Glass | dickwu/apple-design-skill (commit 244c446) |
| `apple-motion` | 터치, 드래그, 시트, 애니메이션, 전환이 들어갈 때 추가로 | WWDC 기반 움직임: 누르는 즉시 반응, 스프링, 중단 가능한 모션, 제스처 | emilkowalski/skills 의 `apple-design` |

업데이트하려고 `npx skills add`를 다시 실행하면 둘 다 `apple-design`으로 설치되어 서로 덮어쓴다. 설치 직후 폴더 이름과 `SKILL.md`의 `name:`을 위 이름으로 다시 바꿀 것. `skills-lock.json`은 이 둘을 추적하지 않는다. `apple-hig`는 업스트림 저장소 전체가 복사되어 와서, 유지보수용 파일(`AGENTS.md`, `plugin/`, `.github/` 등)은 지웠다. 이름이 겹치는 복사본과 읽을 때마다 컨텍스트에 끼어드는 안내 파일을 막기 위해서다.

## 다른 프로젝트·세션에 적용하는 방법

- **이 컴퓨터의 모든 프로젝트:** `setup-skills-global.ps1`(동기화 .bat)이 스킬을 `~/.claude/skills`로, 규칙 파일을 `~/.claude/rules/`로 복사한다. 동기화 후 Claude Code를 새로 시작하면 모든 프로젝트에 적용된다.
- **클라우드 세션으로 여는 다른 저장소:** 클라우드 세션은 컴퓨터의 `~/.claude`를 읽지 못한다. 그 저장소 폴더에서 `powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.claude\apply-apple-to-project.ps1"`(cmd에서는 `%USERPROFILE%`)을 실행해 스킬과 규칙을 저장소 안(`.claude/skills`, `.claude/rules`)에 복사하고 커밋·푸시한다. 그냥 `.ps1`을 실행하면 기본 실행 정책에 막힌다.
- 규칙 본문은 `.claude/rules/apple-ui.md` 한 곳만 고친다. 동기화는 `~/.claude/rules`를 갱신하지만, 프로젝트에 이미 복사해 둔 사본은 그대로 남는다. 규칙을 고친 뒤에는 동기화를 돌리고, 이미 적용한 프로젝트마다 위 명령을 다시 실행해 커밋·푸시한다. 안 그러면 한 세션에 옛 규칙과 새 규칙이 함께 읽힌다.
- 규칙 파일은 세션을 시작할 때만 읽힌다. 이미 열려 있는 세션은 새로 시작해야 적용된다.
