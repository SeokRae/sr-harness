---
name: finish
description: PR 머지 및 브랜치 정리 스킬. "머지해줘", "마무리해줘", "브랜치 정리", "완료 처리" 시 사용. submit으로 PR 생성 후 사용자 확인이 끝나면 실행. 머지 + 브랜치 삭제 + main pull까지 처리. 머지와 브랜치 삭제는 되돌리기 어려우므로 모델 자동 호출을 막았다. /finish 로만 진입한다.
disable-model-invocation: true
---

# finish

사용자가 PR을 확인하고 승인했다. 이제 진짜 마무리다.
머지 → 브랜치 삭제 → main 동기화 순서로 처리한다.

## 실행 순서

### 1. PR 상태 확인
```bash
gh pr view {PR-number}
```
→ 리뷰 코멘트나 미해결 이슈가 있으면 사용자에게 확인 후 진행.

### 2. 머지
머지 방식을 먼저 정한다. 방식 하나를 기본값으로 두지 않는다. 저장소마다 관례가 다르다.
아래 a부터 d까지 순서대로 보고, 처음 정해지는 방식을 쓴다.

**a. 저장소 문서**
```bash
git grep -niE -e '--squash|--rebase|--merge([^[:alnum:]_-]|$)|머지 방식|머지 전략|merge strategy|merge method' -- CLAUDE.md CONTRIBUTING.md README.md '.github/*.md'
```
→ 방식을 정한 문장이 있으면 따른다. 방식 이름이 없는 `gh pr merge`는 정한 것이 아니다.

**b. 머지 이력**
```bash
base=$(gh pr view {PR-number} --json baseRefName -q .baseRefName)
gh pr list --state merged --base "$base" --limit 10 \
  --json number,title,mergeCommit -q '.[] | "\(.number)\t\(.mergeCommit.oid)\t\(.title)"' |
while IFS=$'\t' read -r n oid title; do
  echo "#$n $(gh api "repos/{owner}/{repo}/commits/$oid" --jq '"parents=\(.parents | length) headline=\(.commit.message | split("\n")[0])"') title=$title"
done
```
→ PR마다 방식을 읽는다.
- `parents=2`: `--merge`
- `parents=1`이고 `headline`이 `title (#N)`과 같다: `--squash`
- `parents=1`이고 위에 해당하지 않는다: `--rebase`

→ 읽은 PR이 3개 이상이고, 가장 많은 방식이 80% 이상이면 그 방식으로 정한다. 아니면 다음으로 간다.

**c. 저장소 설정**
```bash
gh api 'repos/{owner}/{repo}' --jq '{allow_merge_commit, allow_squash_merge, allow_rebase_merge}'
```
→ `false`인 방식은 쓰지 않는다. a나 b가 정한 방식이 `false`이면, 그 방식으로 머지하지 않고 d로 간다.
→ a와 b가 정하지 못했고 `true`인 방식이 하나뿐이면, 그 방식으로 정한다.

**d. 사용자 질문**
→ 위에서 정하지 못했으면, `true`인 방식을 보여 주고 사용자가 고르게 한다. 기본값을 권하지 않는다.

정한 방식으로 머지한다.
```bash
gh pr merge {PR-number} {--merge|--squash|--rebase} --delete-branch
```

세 방식의 차이:
- `--merge`: 머지 커밋을 만든다. PR의 커밋이 main에 그대로 남는다
- `--squash`: PR의 커밋을 하나로 합쳐 main에 넣는다
- `--rebase`: 머지 커밋 없이 PR의 커밋을 main 끝에 다시 쌓는다

### 3. main 동기화
```bash
git checkout main
git pull origin main
```

### 4. 로컬 브랜치 삭제
```bash
git branch -d feature/{N}-{description}
```
→ `-d` 는 머지된 브랜치만 삭제 (안전). 미머지 브랜치는 `-D` 를 쓰되 사용자 확인 필수.
→ 머지된 브랜치 전체 일괄 정리:
```bash
git branch --merged main | grep -v '^\* main' | xargs git branch -d
```

### 5. 플랜 파일 삭제
```bash
rm -f .claude/session-plan.md
```
파일이 없으면 그냥 넘어간다.

### 6. 완료 보고
```
✅ PR #{PR-number} 머지 완료
✅ 머지 방식: {--merge|--squash|--rebase} (근거: {저장소 문서|머지 이력 N/M|저장소 설정|사용자 선택})
✅ Issue #{issue-number} close
✅ 브랜치 삭제: feature/{N}-{description}
✅ 로컬 브랜치 삭제: feature/{N}-{description}
✅ main 동기화 완료
✅ session-plan.md 삭제
```
