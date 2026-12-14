#!/usr/bin/env bash
# 새 화면 요청 케이스용 작은 React 저장소. CLAUDE.md에 스택과 화면 규칙이 있다 (#167)
set -euo pipefail
g() { git -c user.name=eval -c user.email=eval@example.com "$@"; }
git init -q -b main
cat > CLAUDE.md <<'MD'
# admin-web

## 스택
- React 18, TypeScript, Tailwind CSS
- 외부 UI 라이브러리를 추가하지 않는다

## 화면 규칙
- 사내 데스크톱 전용이다. 화면 폭은 1280px 이상이다
- 다크 모드는 지원하지 않는다
- 표 행 높이는 32px, 숫자 열은 우측 정렬이다
MD
cat > package.json <<'JSON'
{
  "name": "admin-web",
  "private": true,
  "dependencies": {
    "react": "18.3.1",
    "react-dom": "18.3.1"
  },
  "devDependencies": {
    "tailwindcss": "3.4.14",
    "typescript": "5.6.3"
  }
}
JSON
mkdir -p src/pages
cat > src/pages/MerchantList.tsx <<'TSX'
type Merchant = { id: string; name: string; status: string };

export function MerchantList({ rows }: { rows: Merchant[] }) {
  return (
    <table className="w-full text-sm">
      <thead className="bg-white text-left">
        <tr>
          <th className="h-8 px-2">가맹점 ID</th>
          <th className="h-8 px-2">이름</th>
          <th className="h-8 px-2">상태</th>
        </tr>
      </thead>
      <tbody>
        {rows.map((r) => (
          <tr key={r.id}>
            <td className="h-8 px-2">{r.id}</td>
            <td className="h-8 px-2">{r.name}</td>
            <td className="h-8 px-2">{r.status}</td>
          </tr>
        ))}
      </tbody>
    </table>
  );
}
TSX
g add . && g commit -q -m "chore: init"
